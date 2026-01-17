/**
 * gui4cj Native Layer - OpenGL/GLFW Implementation
 * 
 * This implementation provides the native layer for gui4cj,
 * using GLFW for window management and OpenGL for rendering.
 */

#define GLAD_GL_IMPLEMENTATION
#include "glad/glad.h"

// Prevent GLFW from including gl.h since we use GLAD
#define GLFW_INCLUDE_NONE
#include <GLFW/glfw3.h>

#define STB_IMAGE_IMPLEMENTATION
#include "stb_image.h"

#define STB_TRUETYPE_IMPLEMENTATION
#include "stb_truetype.h"


#include "gui4cj_native.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

/* ============================================================================
 * Global State
 * ============================================================================ */

static char g_error_buffer[1024] = {0};
static bool g_initialized = false;

/* Rendering state */
static Gui4CJShader g_basic_shader = 0;
static Gui4CJShader g_texture_shader = 0;
static Gui4CJShader g_text_shader = 0;
static Gui4CJVAO g_quad_vao = 0;
static Gui4CJVBO g_quad_vbo = 0;
static float g_projection[16] = {0};
static int g_viewport_width = 800;
static int g_viewport_height = 600;

/* Font rendering state */
static stbtt_fontinfo g_font_info;
static unsigned char* g_font_buffer = NULL;
static Gui4CJTexture g_font_texture = 0;
static float g_font_size = 16.0f;
static float g_font_scale = 1.0f;
static int g_font_atlas_width = 1024;
static int g_font_atlas_height = 1024;
static stbtt_bakedchar g_font_cdata[96]; /* ASCII 32..126 */

/* Unicode character cache for dynamic rendering */
#define GLYPH_CACHE_SIZE 1024
typedef struct {
    int codepoint;
    GLuint texture;
    int width, height;
    int xoff, yoff;
    float advance;
    bool valid;
} CachedGlyph;
static CachedGlyph g_glyph_cache[GLYPH_CACHE_SIZE];
static int g_glyph_cache_count = 0;

/* Callback storage per window */
typedef struct {
    Gui4CJMouseCallback mouse_callback;
    Gui4CJMouseButtonCallback mouse_button_callback;
    Gui4CJScrollCallback scroll_callback;
    Gui4CJKeyCallback key_callback;
    Gui4CJCharCallback char_callback;
    Gui4CJResizeCallback resize_callback;
    Gui4CJCloseCallback close_callback;
} WindowCallbacks;

/* ============================================================================
 * Shader Sources
 * ============================================================================ */

static const char* basic_vertex_shader = 
    "#version 330 core\n"
    "layout (location = 0) in vec2 aPos;\n"
    "uniform mat4 projection;\n"
    "uniform mat4 model;\n"
    "void main() {\n"
    "    gl_Position = projection * model * vec4(aPos, 0.0, 1.0);\n"
    "}\n";

static const char* basic_fragment_shader = 
    "#version 330 core\n"
    "out vec4 FragColor;\n"
    "uniform vec4 color;\n"
    "void main() {\n"
    "    FragColor = color;\n"
    "}\n";

static const char* texture_vertex_shader = 
    "#version 330 core\n"
    "layout (location = 0) in vec2 aPos;\n"
    "layout (location = 1) in vec2 aTexCoord;\n"
    "out vec2 TexCoord;\n"
    "uniform mat4 projection;\n"
    "uniform mat4 model;\n"
    "void main() {\n"
    "    gl_Position = projection * model * vec4(aPos, 0.0, 1.0);\n"
    "    TexCoord = aTexCoord;\n"
    "}\n";

static const char* texture_fragment_shader = 
    "#version 330 core\n"
    "in vec2 TexCoord;\n"
    "out vec4 FragColor;\n"
    "uniform sampler2D tex;\n"
    "uniform vec4 color;\n"
    "void main() {\n"
    "    FragColor = texture(tex, TexCoord) * color;\n"
    "}\n";

static const char* text_vertex_shader = 
    "#version 330 core\n"
    "layout (location = 0) in vec4 vertex;\n"
    "out vec2 TexCoords;\n"
    "uniform mat4 projection;\n"
    "void main() {\n"
    "    gl_Position = projection * vec4(vertex.xy, 0.0, 1.0);\n"
    "    TexCoords = vertex.zw;\n"
    "}\n";

static const char* text_fragment_shader = 
    "#version 330 core\n"
    "in vec2 TexCoords;\n"
    "out vec4 FragColor;\n"
    "uniform sampler2D text;\n"
    "uniform vec4 textColor;\n"
    "void main() {\n"
    "    float alpha = texture(text, TexCoords).a;\n"
    "    FragColor = vec4(textColor.rgb, textColor.a * alpha);\n"
    "}\n";

/* ============================================================================
 * Internal Helper Functions
 * ============================================================================ */

/* UTF-8 decoding - returns codepoint and advances pointer */
static int decode_utf8(const char** text) {
    const unsigned char* s = (const unsigned char*)*text;
    int codepoint;
    
    if (s[0] < 0x80) {
        codepoint = s[0];
        *text += 1;
    } else if ((s[0] & 0xE0) == 0xC0) {
        codepoint = ((s[0] & 0x1F) << 6) | (s[1] & 0x3F);
        *text += 2;
    } else if ((s[0] & 0xF0) == 0xE0) {
        codepoint = ((s[0] & 0x0F) << 12) | ((s[1] & 0x3F) << 6) | (s[2] & 0x3F);
        *text += 3;
    } else if ((s[0] & 0xF8) == 0xF0) {
        codepoint = ((s[0] & 0x07) << 18) | ((s[1] & 0x3F) << 12) | ((s[2] & 0x3F) << 6) | (s[3] & 0x3F);
        *text += 4;
    } else {
        codepoint = '?';
        *text += 1;
    }
    return codepoint;
}

/* Find or create cached glyph for Unicode codepoint */
static CachedGlyph* get_cached_glyph(int codepoint) {
    /* Search existing cache */
    for (int i = 0; i < g_glyph_cache_count; i++) {
        if (g_glyph_cache[i].codepoint == codepoint && g_glyph_cache[i].valid) {
            return &g_glyph_cache[i];
        }
    }
    
    /* Cache miss - render new glyph */
    if (g_glyph_cache_count >= GLYPH_CACHE_SIZE || !g_font_buffer) {
        return NULL;
    }
    
    CachedGlyph* glyph = &g_glyph_cache[g_glyph_cache_count];
    
    int advance, lsb;
    stbtt_GetCodepointHMetrics(&g_font_info, codepoint, &advance, &lsb);
    
    int x0, y0, x1, y1;
    stbtt_GetCodepointBitmapBox(&g_font_info, codepoint, g_font_scale, g_font_scale, &x0, &y0, &x1, &y1);
    
    int w = x1 - x0;
    int h = y1 - y0;
    
    if (w <= 0 || h <= 0) {
        /* No visible glyph (e.g., space) */
        fprintf(stderr, "  -> No visible glyph (w=%d, h=%d)\n", w, h);
        glyph->codepoint = codepoint;
        glyph->texture = 0;
        glyph->width = 0;
        glyph->height = 0;
        glyph->xoff = 0;
        glyph->yoff = 0;
        glyph->advance = advance * g_font_scale;
        glyph->valid = true;
        g_glyph_cache_count++;
        return glyph;
    }
    
    /* Render glyph bitmap */
    unsigned char* bitmap = (unsigned char*)calloc(w * h, 1);
    if (!bitmap) return NULL;
    
    stbtt_MakeCodepointBitmap(&g_font_info, bitmap, w, h, w, g_font_scale, g_font_scale, codepoint);
    
    /* Expand bitmap to RGBA for better compatibility */
    unsigned char* rgba = (unsigned char*)malloc(w * h * 4);
    for (int i = 0; i < w * h; i++) {
        rgba[i * 4 + 0] = 255;  /* R */
        rgba[i * 4 + 1] = 255;  /* G */
        rgba[i * 4 + 2] = 255;  /* B */
        rgba[i * 4 + 3] = bitmap[i];  /* A */
    }
    
    /* Create texture */
    GLuint tex;
    glGenTextures(1, &tex);
    glBindTexture(GL_TEXTURE_2D, tex);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, w, h, 0, GL_RGBA, GL_UNSIGNED_BYTE, rgba);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    glBindTexture(GL_TEXTURE_2D, 0);
    
    free(rgba);
    
    free(bitmap);
    
    glyph->codepoint = codepoint;
    glyph->texture = tex;
    glyph->width = w;
    glyph->height = h;
    glyph->xoff = x0;
    glyph->yoff = y0;
    glyph->advance = advance * g_font_scale;
    glyph->valid = true;
    g_glyph_cache_count++;
    
    return glyph;
}

static void set_error(const char* msg) {
    strncpy(g_error_buffer, msg, sizeof(g_error_buffer) - 1);
    g_error_buffer[sizeof(g_error_buffer) - 1] = '\0';
}

static void glfw_error_callback(int error, const char* description) {
    snprintf(g_error_buffer, sizeof(g_error_buffer), "GLFW Error %d: %s", error, description);
}

static void update_projection_matrix(int width, int height) {
    g_viewport_width = width;
    g_viewport_height = height;
    
    /* Orthographic projection matrix */
    memset(g_projection, 0, sizeof(g_projection));
    g_projection[0] = 2.0f / width;
    g_projection[5] = -2.0f / height;  /* Flip Y so origin is top-left */
    g_projection[10] = -1.0f;
    g_projection[12] = -1.0f;
    g_projection[13] = 1.0f;
    g_projection[15] = 1.0f;
}

static void init_default_shaders(void) {
    g_basic_shader = gui4cj_shader_create(basic_vertex_shader, basic_fragment_shader);
    if (!g_basic_shader) {
        fprintf(stderr, "Failed to create basic shader: %s\n", g_error_buffer);
    }
    
    g_texture_shader = gui4cj_shader_create(texture_vertex_shader, texture_fragment_shader);
    if (!g_texture_shader) {
        fprintf(stderr, "Failed to create texture shader: %s\n", g_error_buffer);
    }
    
    g_text_shader = gui4cj_shader_create(text_vertex_shader, text_fragment_shader);
    if (!g_text_shader) {
        fprintf(stderr, "Failed to create text shader: %s\n", g_error_buffer);
    }
}

static void init_quad_buffers(void) {
    float vertices[] = {
        0.0f, 0.0f,
        1.0f, 0.0f,
        1.0f, 1.0f,
        0.0f, 1.0f
    };
    
    glGenVertexArrays(1, &g_quad_vao);
    glGenBuffers(1, &g_quad_vbo);
    
    glBindVertexArray(g_quad_vao);
    glBindBuffer(GL_ARRAY_BUFFER, g_quad_vbo);
    glBufferData(GL_ARRAY_BUFFER, sizeof(vertices), vertices, GL_STATIC_DRAW);
    
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 2 * sizeof(float), (void*)0);
    glEnableVertexAttribArray(0);
    
    glBindBuffer(GL_ARRAY_BUFFER, 0);
    glBindVertexArray(0);
}

static void set_model_matrix(Gui4CJShader shader, float x, float y, float width, float height) {
    float model[16] = {0};
    model[0] = width;
    model[5] = height;
    model[10] = 1.0f;
    model[12] = x;
    model[13] = y;
    model[15] = 1.0f;
    gui4cj_shader_set_mat4(shader, "model", model);
}

/* GLFW callbacks that dispatch to user callbacks */
static void internal_cursor_pos_callback(GLFWwindow* window, double xpos, double ypos) {
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer(window);
    if (cb && cb->mouse_callback) {
        cb->mouse_callback(window, xpos, ypos);
    }
}

static void internal_mouse_button_callback(GLFWwindow* window, int button, int action, int mods) {
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer(window);
    if (cb && cb->mouse_button_callback) {
        cb->mouse_button_callback(window, button, action, mods);
    }
}

static void internal_scroll_callback(GLFWwindow* window, double xoffset, double yoffset) {
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer(window);
    if (cb && cb->scroll_callback) {
        cb->scroll_callback(window, xoffset, yoffset);
    }
}

static void internal_key_callback(GLFWwindow* window, int key, int scancode, int action, int mods) {
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer(window);
    if (cb && cb->key_callback) {
        cb->key_callback(window, key, scancode, action, mods);
    }
}

static void internal_char_callback(GLFWwindow* window, unsigned int codepoint) {
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer(window);
    if (cb && cb->char_callback) {
        cb->char_callback(window, codepoint);
    }
}

static void internal_framebuffer_size_callback(GLFWwindow* window, int width, int height) {
    glViewport(0, 0, width, height);
    update_projection_matrix(width, height);
    
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer(window);
    if (cb && cb->resize_callback) {
        cb->resize_callback(window, width, height);
    }
}

static void internal_close_callback(GLFWwindow* window) {
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer(window);
    if (cb && cb->close_callback) {
        cb->close_callback(window);
    }
}

/* ============================================================================
 * Initialization and Termination
 * ============================================================================ */

bool gui4cj_init(void) {
    if (g_initialized) {
        return true;
    }
    
    glfwSetErrorCallback(glfw_error_callback);
    
    if (!glfwInit()) {
        set_error("Failed to initialize GLFW");
        return false;
    }
    
    /* Set OpenGL version hints */
    glfwWindowHint(GLFW_CONTEXT_VERSION_MAJOR, 3);
    glfwWindowHint(GLFW_CONTEXT_VERSION_MINOR, 3);
    glfwWindowHint(GLFW_OPENGL_PROFILE, GLFW_OPENGL_CORE_PROFILE);
    
#ifdef __APPLE__
    glfwWindowHint(GLFW_OPENGL_FORWARD_COMPAT, GL_TRUE);
#endif
    
    g_initialized = true;
    return true;
}

void gui4cj_terminate(void) {
    if (!g_initialized) {
        return;
    }
    
    if (g_basic_shader) {
        gui4cj_shader_destroy(g_basic_shader);
        g_basic_shader = 0;
    }
    if (g_texture_shader) {
        gui4cj_shader_destroy(g_texture_shader);
        g_texture_shader = 0;
    }
    if (g_text_shader) {
        gui4cj_shader_destroy(g_text_shader);
        g_text_shader = 0;
    }
    if (g_quad_vao) {
        gui4cj_destroy_buffers(g_quad_vao, g_quad_vbo);
        g_quad_vao = 0;
        g_quad_vbo = 0;
    }
    
    gui4cj_font_destroy();
    
    glfwTerminate();
    g_initialized = false;
}

const char* gui4cj_get_error(void) {
    return g_error_buffer;
}

/* ============================================================================
 * Window Management
 * ============================================================================ */

/* Global flag for next window's resizable state */
static bool g_next_window_resizable = true;

void gui4cj_window_hint_resizable(bool resizable) {
    g_next_window_resizable = resizable;
    fprintf(stderr, "gui4cj: window_hint_resizable(%s)\n", resizable ? "true" : "false");
}

Gui4CJWindow gui4cj_window_create(int width, int height, const char* title) {
    if (!g_initialized) {
        set_error("Library not initialized");
        return NULL;
    }
    
    fprintf(stderr, "gui4cj: Creating window with RESIZABLE=%s\n", g_next_window_resizable ? "true" : "false");
    
    glfwWindowHint(GLFW_VISIBLE, GLFW_FALSE);  /* Start hidden */
    glfwWindowHint(GLFW_RESIZABLE, g_next_window_resizable ? GLFW_TRUE : GLFW_FALSE);
    
    /* Reset for next window */
    g_next_window_resizable = true;
    
    GLFWwindow* window = glfwCreateWindow(width, height, title, NULL, NULL);
    if (!window) {
        set_error("Failed to create GLFW window");
        return NULL;
    }
    
    /* Allocate and store callbacks structure */
    WindowCallbacks* cb = (WindowCallbacks*)calloc(1, sizeof(WindowCallbacks));
    glfwSetWindowUserPointer(window, cb);
    
    /* Set internal callbacks */
    glfwSetCursorPosCallback(window, internal_cursor_pos_callback);
    glfwSetMouseButtonCallback(window, internal_mouse_button_callback);
    glfwSetScrollCallback(window, internal_scroll_callback);
    glfwSetKeyCallback(window, internal_key_callback);
    glfwSetCharCallback(window, internal_char_callback);
    glfwSetFramebufferSizeCallback(window, internal_framebuffer_size_callback);
    glfwSetWindowCloseCallback(window, internal_close_callback);
    
    /* Make context current and load OpenGL */
    glfwMakeContextCurrent(window);
    
    if (!gladLoadGLLoader((GLADloadproc)glfwGetProcAddress)) {
        set_error("Failed to initialize GLAD");
        glfwDestroyWindow(window);
        free(cb);
        return NULL;
    }
    
    /* Initialize rendering state */
    if (!g_basic_shader) {
        init_default_shaders();
        init_quad_buffers();
        
        /* Try to load default font - prefer CJK fonts for Chinese support */
        const char* font_paths[] = {
            "/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc",
            "/usr/share/fonts/truetype/noto/NotoSansCJK-Regular.ttc",
            "/usr/share/fonts/noto-cjk/NotoSansCJK-Regular.ttc",
            "/usr/share/fonts/truetype/ubuntu/Ubuntu-R.ttf",
            "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
            "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
            "/System/Library/Fonts/Helvetica.ttc",
            "C:\\Windows\\Fonts\\msyh.ttc",  /* Microsoft YaHei for Chinese */
            "C:\\Windows\\Fonts\\arial.ttf",
            NULL
        };
        
        int font_loaded = 0;
        for (int i = 0; font_paths[i] != NULL; i++) {
            if (gui4cj_font_init(font_paths[i], 20.0f)) {
                fprintf(stderr, "Font loaded: %s\n", font_paths[i]);
                font_loaded = 1;
                break;
            }
        }
        if (!font_loaded) {
            fprintf(stderr, "WARNING: No font could be loaded!\n");
        }
    }
    
    update_projection_matrix(width, height);
    
    /* Enable blending */
    glEnable(GL_BLEND);
    glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
    
    /* Enable vsync */
    glfwSwapInterval(1);
    
    return (Gui4CJWindow)window;
}

void gui4cj_window_destroy(Gui4CJWindow window) {
    if (!window) return;
    
    GLFWwindow* w = (GLFWwindow*)window;
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer(w);
    if (cb) {
        free(cb);
    }
    glfwDestroyWindow(w);
}

bool gui4cj_window_should_close(Gui4CJWindow window) {
    if (!window) return true;
    return glfwWindowShouldClose((GLFWwindow*)window);
}

void gui4cj_window_set_should_close(Gui4CJWindow window, bool value) {
    if (!window) return;
    glfwSetWindowShouldClose((GLFWwindow*)window, value ? GLFW_TRUE : GLFW_FALSE);
}

void gui4cj_window_make_current(Gui4CJWindow window) {
    if (!window) return;
    glfwMakeContextCurrent((GLFWwindow*)window);
}

void gui4cj_window_swap_buffers(Gui4CJWindow window) {
    if (!window) return;
    glfwSwapBuffers((GLFWwindow*)window);
}

void gui4cj_window_get_size(Gui4CJWindow window, int* width, int* height) {
    if (!window) return;
    glfwGetWindowSize((GLFWwindow*)window, width, height);
}

void gui4cj_window_set_size(Gui4CJWindow window, int width, int height) {
    if (!window) return;
    glfwSetWindowSize((GLFWwindow*)window, width, height);
}

void gui4cj_window_get_pos(Gui4CJWindow window, int* x, int* y) {
    if (!window) return;
    glfwGetWindowPos((GLFWwindow*)window, x, y);
}

void gui4cj_window_set_pos(Gui4CJWindow window, int x, int y) {
    if (!window) return;
    glfwSetWindowPos((GLFWwindow*)window, x, y);
}

void gui4cj_window_set_resizable(Gui4CJWindow window, bool resizable) {
    if (!window) return;
    glfwSetWindowAttrib((GLFWwindow*)window, GLFW_RESIZABLE, resizable ? GLFW_TRUE : GLFW_FALSE);
}

void gui4cj_window_set_size_limits(Gui4CJWindow window, int min_width, int min_height, int max_width, int max_height) {
    if (!window) return;
    glfwSetWindowSizeLimits((GLFWwindow*)window, min_width, min_height, max_width, max_height);
}

void gui4cj_window_set_title(Gui4CJWindow window, const char* title) {
    if (!window) return;
    glfwSetWindowTitle((GLFWwindow*)window, title);
}

void gui4cj_window_show(Gui4CJWindow window) {
    if (!window) return;
    glfwShowWindow((GLFWwindow*)window);
}

void gui4cj_window_hide(Gui4CJWindow window) {
    if (!window) return;
    glfwHideWindow((GLFWwindow*)window);
}

void gui4cj_window_maximize(Gui4CJWindow window) {
    if (!window) return;
    glfwMaximizeWindow((GLFWwindow*)window);
}

void gui4cj_window_minimize(Gui4CJWindow window) {
    if (!window) return;
    glfwIconifyWindow((GLFWwindow*)window);
}

void gui4cj_window_restore(Gui4CJWindow window) {
    if (!window) return;
    glfwRestoreWindow((GLFWwindow*)window);
}

void gui4cj_window_set_fullscreen(Gui4CJWindow window, bool fullscreen) {
    if (!window) return;
    
    GLFWwindow* w = (GLFWwindow*)window;
    GLFWmonitor* monitor = glfwGetPrimaryMonitor();
    const GLFWvidmode* mode = glfwGetVideoMode(monitor);
    
    if (fullscreen) {
        glfwSetWindowMonitor(w, monitor, 0, 0, mode->width, mode->height, mode->refreshRate);
    } else {
        glfwSetWindowMonitor(w, NULL, 100, 100, 800, 600, 0);
    }
}

void gui4cj_window_get_content_scale(Gui4CJWindow window, float* xscale, float* yscale) {
    if (!window) return;
    glfwGetWindowContentScale((GLFWwindow*)window, xscale, yscale);
}

/* ============================================================================
 * Event Handling
 * ============================================================================ */

void gui4cj_poll_events(void) {
    glfwPollEvents();
}

void gui4cj_wait_events(void) {
    glfwWaitEvents();
}

void gui4cj_wait_events_timeout(double timeout) {
    glfwWaitEventsTimeout(timeout);
}

void gui4cj_post_empty_event(void) {
    glfwPostEmptyEvent();
}

void gui4cj_set_mouse_callback(Gui4CJWindow window, Gui4CJMouseCallback callback) {
    if (!window) return;
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer((GLFWwindow*)window);
    if (cb) cb->mouse_callback = callback;
}

void gui4cj_set_mouse_button_callback(Gui4CJWindow window, Gui4CJMouseButtonCallback callback) {
    if (!window) return;
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer((GLFWwindow*)window);
    if (cb) cb->mouse_button_callback = callback;
}

void gui4cj_set_scroll_callback(Gui4CJWindow window, Gui4CJScrollCallback callback) {
    if (!window) return;
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer((GLFWwindow*)window);
    if (cb) cb->scroll_callback = callback;
}

void gui4cj_set_key_callback(Gui4CJWindow window, Gui4CJKeyCallback callback) {
    if (!window) return;
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer((GLFWwindow*)window);
    if (cb) cb->key_callback = callback;
}

void gui4cj_set_char_callback(Gui4CJWindow window, Gui4CJCharCallback callback) {
    if (!window) return;
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer((GLFWwindow*)window);
    if (cb) cb->char_callback = callback;
}

void gui4cj_set_resize_callback(Gui4CJWindow window, Gui4CJResizeCallback callback) {
    if (!window) return;
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer((GLFWwindow*)window);
    if (cb) cb->resize_callback = callback;
}

void gui4cj_set_close_callback(Gui4CJWindow window, Gui4CJCloseCallback callback) {
    if (!window) return;
    WindowCallbacks* cb = (WindowCallbacks*)glfwGetWindowUserPointer((GLFWwindow*)window);
    if (cb) cb->close_callback = callback;
}

/* ============================================================================
 * OpenGL Rendering
 * ============================================================================ */

void gui4cj_clear(float r, float g, float b, float a) {
    glClearColor(r, g, b, a);
    glClear(GL_COLOR_BUFFER_BIT);
}

void gui4cj_viewport(int x, int y, int width, int height) {
    glViewport(x, y, width, height);
    update_projection_matrix(width, height);
}

void gui4cj_enable_blend(void) {
    glEnable(GL_BLEND);
    glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
}

void gui4cj_disable_blend(void) {
    glDisable(GL_BLEND);
}

void gui4cj_enable_scissor(void) {
    glEnable(GL_SCISSOR_TEST);
}

void gui4cj_disable_scissor(void) {
    glDisable(GL_SCISSOR_TEST);
}

void gui4cj_scissor(int x, int y, int width, int height) {
    /* Convert from top-left origin to OpenGL bottom-left origin */
    glScissor(x, g_viewport_height - y - height, width, height);
}

/* ============================================================================
 * Shader Management
 * ============================================================================ */

Gui4CJShader gui4cj_shader_create(const char* vertex_src, const char* fragment_src) {
    int success;
    char info_log[512];
    
    /* Compile vertex shader */
    GLuint vertex = glCreateShader(GL_VERTEX_SHADER);
    glShaderSource(vertex, 1, &vertex_src, NULL);
    glCompileShader(vertex);
    glGetShaderiv(vertex, GL_COMPILE_STATUS, &success);
    if (!success) {
        glGetShaderInfoLog(vertex, 512, NULL, info_log);
        snprintf(g_error_buffer, sizeof(g_error_buffer), "Vertex shader error: %s", info_log);
        glDeleteShader(vertex);
        return 0;
    }
    
    /* Compile fragment shader */
    GLuint fragment = glCreateShader(GL_FRAGMENT_SHADER);
    glShaderSource(fragment, 1, &fragment_src, NULL);
    glCompileShader(fragment);
    glGetShaderiv(fragment, GL_COMPILE_STATUS, &success);
    if (!success) {
        glGetShaderInfoLog(fragment, 512, NULL, info_log);
        snprintf(g_error_buffer, sizeof(g_error_buffer), "Fragment shader error: %s", info_log);
        glDeleteShader(vertex);
        glDeleteShader(fragment);
        return 0;
    }
    
    /* Link program */
    GLuint program = glCreateProgram();
    glAttachShader(program, vertex);
    glAttachShader(program, fragment);
    glLinkProgram(program);
    glGetProgramiv(program, GL_LINK_STATUS, &success);
    if (!success) {
        glGetProgramInfoLog(program, 512, NULL, info_log);
        snprintf(g_error_buffer, sizeof(g_error_buffer), "Shader link error: %s", info_log);
        glDeleteShader(vertex);
        glDeleteShader(fragment);
        glDeleteProgram(program);
        return 0;
    }
    
    glDeleteShader(vertex);
    glDeleteShader(fragment);
    
    return program;
}

void gui4cj_shader_destroy(Gui4CJShader shader) {
    if (shader) {
        glDeleteProgram(shader);
    }
}

void gui4cj_shader_use(Gui4CJShader shader) {
    glUseProgram(shader);
}

void gui4cj_shader_set_mat4(Gui4CJShader shader, const char* name, const float* value) {
    glUniformMatrix4fv(glGetUniformLocation(shader, name), 1, GL_FALSE, value);
}

void gui4cj_shader_set_vec4(Gui4CJShader shader, const char* name, float x, float y, float z, float w) {
    glUniform4f(glGetUniformLocation(shader, name), x, y, z, w);
}

void gui4cj_shader_set_float(Gui4CJShader shader, const char* name, float value) {
    glUniform1f(glGetUniformLocation(shader, name), value);
}

void gui4cj_shader_set_int(Gui4CJShader shader, const char* name, int value) {
    glUniform1i(glGetUniformLocation(shader, name), value);
}

/* ============================================================================
 * Texture Management
 * ============================================================================ */

Gui4CJTexture gui4cj_texture_create(int width, int height, const unsigned char* data) {
    GLuint texture;
    glGenTextures(1, &texture);
    glBindTexture(GL_TEXTURE_2D, texture);
    
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, width, height, 0, GL_RGBA, GL_UNSIGNED_BYTE, data);
    
    glBindTexture(GL_TEXTURE_2D, 0);
    
    return texture;
}

Gui4CJTexture gui4cj_texture_load(const char* path, int* width, int* height) {
    int channels;
    stbi_set_flip_vertically_on_load(0);
    unsigned char* data = stbi_load(path, width, height, &channels, 4);
    
    if (!data) {
        snprintf(g_error_buffer, sizeof(g_error_buffer), "Failed to load image: %s", path);
        return 0;
    }
    
    Gui4CJTexture texture = gui4cj_texture_create(*width, *height, data);
    stbi_image_free(data);
    
    return texture;
}

void gui4cj_texture_destroy(Gui4CJTexture texture) {
    if (texture) {
        glDeleteTextures(1, &texture);
    }
}

void gui4cj_texture_bind(Gui4CJTexture texture, int unit) {
    glActiveTexture(GL_TEXTURE0 + unit);
    glBindTexture(GL_TEXTURE_2D, texture);
}

void gui4cj_texture_update(Gui4CJTexture texture, int x, int y, int width, int height, const unsigned char* data) {
    glBindTexture(GL_TEXTURE_2D, texture);
    glTexSubImage2D(GL_TEXTURE_2D, 0, x, y, width, height, GL_RGBA, GL_UNSIGNED_BYTE, data);
    glBindTexture(GL_TEXTURE_2D, 0);
}

/* ============================================================================
 * Geometry Rendering
 * ============================================================================ */

void gui4cj_create_buffers(Gui4CJVAO* vao, Gui4CJVBO* vbo) {
    glGenVertexArrays(1, vao);
    glGenBuffers(1, vbo);
}

void gui4cj_destroy_buffers(Gui4CJVAO vao, Gui4CJVBO vbo) {
    if (vbo) glDeleteBuffers(1, &vbo);
    if (vao) glDeleteVertexArrays(1, &vao);
}

void gui4cj_draw_rect(float x, float y, float width, float height, Gui4CJColor color) {
    gui4cj_shader_use(g_basic_shader);
    gui4cj_shader_set_mat4(g_basic_shader, "projection", g_projection);
    set_model_matrix(g_basic_shader, x, y, width, height);
    gui4cj_shader_set_vec4(g_basic_shader, "color", color.r, color.g, color.b, color.a);
    
    glBindVertexArray(g_quad_vao);
    glDrawArrays(GL_TRIANGLE_FAN, 0, 4);
    glBindVertexArray(0);
}

void gui4cj_draw_rect_outline(float x, float y, float width, float height, float thickness, Gui4CJColor color) {
    /* Draw four rectangles for the outline */
    gui4cj_draw_rect(x, y, width, thickness, color);                     /* Top */
    gui4cj_draw_rect(x, y + height - thickness, width, thickness, color); /* Bottom */
    gui4cj_draw_rect(x, y, thickness, height, color);                     /* Left */
    gui4cj_draw_rect(x + width - thickness, y, thickness, height, color); /* Right */
}

void gui4cj_draw_rounded_rect(float x, float y, float width, float height, float radius, Gui4CJColor color) {
    /* For simplicity, draw a regular rectangle. 
       A full implementation would use a more complex shader or generate geometry */
    /* TODO: Implement proper rounded rectangle rendering */
    gui4cj_draw_rect(x, y, width, height, color);
}

void gui4cj_draw_circle(float cx, float cy, float radius, Gui4CJColor color) {
    const int segments = 32;
    float vertices[(segments + 2) * 2];
    
    /* Center point */
    vertices[0] = cx;
    vertices[1] = cy;
    
    /* Circle points */
    for (int i = 0; i <= segments; i++) {
        float angle = (float)i / segments * 2.0f * 3.14159265359f;
        vertices[(i + 1) * 2] = cx + cosf(angle) * radius;
        vertices[(i + 1) * 2 + 1] = cy + sinf(angle) * radius;
    }
    
    GLuint vao, vbo;
    glGenVertexArrays(1, &vao);
    glGenBuffers(1, &vbo);
    
    glBindVertexArray(vao);
    glBindBuffer(GL_ARRAY_BUFFER, vbo);
    glBufferData(GL_ARRAY_BUFFER, sizeof(vertices), vertices, GL_STATIC_DRAW);
    
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 2 * sizeof(float), (void*)0);
    glEnableVertexAttribArray(0);
    
    gui4cj_shader_use(g_basic_shader);
    gui4cj_shader_set_mat4(g_basic_shader, "projection", g_projection);
    
    float model[16] = {0};
    model[0] = 1.0f;
    model[5] = 1.0f;
    model[10] = 1.0f;
    model[15] = 1.0f;
    gui4cj_shader_set_mat4(g_basic_shader, "model", model);
    gui4cj_shader_set_vec4(g_basic_shader, "color", color.r, color.g, color.b, color.a);
    
    glDrawArrays(GL_TRIANGLE_FAN, 0, segments + 2);
    
    glBindVertexArray(0);
    glDeleteBuffers(1, &vbo);
    glDeleteVertexArrays(1, &vao);
}

void gui4cj_draw_circle_outline(float cx, float cy, float radius, float thickness, Gui4CJColor color) {
    const int segments = 32;
    
    for (int i = 0; i < segments; i++) {
        float angle1 = (float)i / segments * 2.0f * 3.14159265359f;
        float angle2 = (float)(i + 1) / segments * 2.0f * 3.14159265359f;
        
        float x1 = cx + cosf(angle1) * radius;
        float y1 = cy + sinf(angle1) * radius;
        float x2 = cx + cosf(angle2) * radius;
        float y2 = cy + sinf(angle2) * radius;
        
        gui4cj_draw_line(x1, y1, x2, y2, thickness, color);
    }
}

void gui4cj_draw_line(float x1, float y1, float x2, float y2, float thickness, Gui4CJColor color) {
    float dx = x2 - x1;
    float dy = y2 - y1;
    float length = sqrtf(dx * dx + dy * dy);
    
    if (length < 0.001f) return;
    
    /* Normalize and perpendicular */
    float nx = -dy / length * thickness * 0.5f;
    float ny = dx / length * thickness * 0.5f;
    
    float vertices[] = {
        x1 + nx, y1 + ny,
        x1 - nx, y1 - ny,
        x2 - nx, y2 - ny,
        x2 + nx, y2 + ny
    };
    
    GLuint vao, vbo;
    glGenVertexArrays(1, &vao);
    glGenBuffers(1, &vbo);
    
    glBindVertexArray(vao);
    glBindBuffer(GL_ARRAY_BUFFER, vbo);
    glBufferData(GL_ARRAY_BUFFER, sizeof(vertices), vertices, GL_STATIC_DRAW);
    
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 2 * sizeof(float), (void*)0);
    glEnableVertexAttribArray(0);
    
    gui4cj_shader_use(g_basic_shader);
    gui4cj_shader_set_mat4(g_basic_shader, "projection", g_projection);
    
    float model[16] = {0};
    model[0] = 1.0f;
    model[5] = 1.0f;
    model[10] = 1.0f;
    model[15] = 1.0f;
    gui4cj_shader_set_mat4(g_basic_shader, "model", model);
    gui4cj_shader_set_vec4(g_basic_shader, "color", color.r, color.g, color.b, color.a);
    
    glDrawArrays(GL_TRIANGLE_FAN, 0, 4);
    
    glBindVertexArray(0);
    glDeleteBuffers(1, &vbo);
    glDeleteVertexArrays(1, &vao);
}

void gui4cj_draw_texture(float x, float y, float width, float height, Gui4CJTexture texture, Gui4CJColor color) {
    gui4cj_draw_texture_uv(x, y, width, height, texture, 0.0f, 0.0f, 1.0f, 1.0f, color);
}

void gui4cj_draw_texture_uv(float x, float y, float width, float height, Gui4CJTexture texture,
                            float u0, float v0, float u1, float v1, Gui4CJColor color) {
    float vertices[] = {
        /* pos */       /* tex */
        0.0f, 0.0f,     u0, v0,
        1.0f, 0.0f,     u1, v0,
        1.0f, 1.0f,     u1, v1,
        0.0f, 1.0f,     u0, v1
    };
    
    GLuint vao, vbo;
    glGenVertexArrays(1, &vao);
    glGenBuffers(1, &vbo);
    
    glBindVertexArray(vao);
    glBindBuffer(GL_ARRAY_BUFFER, vbo);
    glBufferData(GL_ARRAY_BUFFER, sizeof(vertices), vertices, GL_STATIC_DRAW);
    
    glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 4 * sizeof(float), (void*)0);
    glEnableVertexAttribArray(0);
    glVertexAttribPointer(1, 2, GL_FLOAT, GL_FALSE, 4 * sizeof(float), (void*)(2 * sizeof(float)));
    glEnableVertexAttribArray(1);
    
    gui4cj_shader_use(g_texture_shader);
    gui4cj_shader_set_mat4(g_texture_shader, "projection", g_projection);
    set_model_matrix(g_texture_shader, x, y, width, height);
    gui4cj_shader_set_vec4(g_texture_shader, "color", color.r, color.g, color.b, color.a);
    
    gui4cj_texture_bind(texture, 0);
    gui4cj_shader_set_int(g_texture_shader, "tex", 0);
    
    glDrawArrays(GL_TRIANGLE_FAN, 0, 4);
    
    glBindVertexArray(0);
    glDeleteBuffers(1, &vbo);
    glDeleteVertexArrays(1, &vao);
}

/* ============================================================================
 * Text Rendering
 * ============================================================================ */

bool gui4cj_font_init(const char* font_path, float font_size) {
    /* Load font file */
    FILE* f = fopen(font_path, "rb");
    if (!f) {
        snprintf(g_error_buffer, sizeof(g_error_buffer), "Failed to open font: %s", font_path);
        return false;
    }
    
    fseek(f, 0, SEEK_END);
    long size = ftell(f);
    fseek(f, 0, SEEK_SET);
    
    g_font_buffer = (unsigned char*)malloc(size);
    if (!g_font_buffer) {
        fclose(f);
        set_error("Failed to allocate font buffer");
        return false;
    }
    
    if (fread(g_font_buffer, 1, size, f) != (size_t)size) {
        fclose(f);
        free(g_font_buffer);
        g_font_buffer = NULL;
        set_error("Failed to read font file");
        return false;
    }
    fclose(f);
    
    /* Get font offset - supports both TTF and TTC formats */
    int font_offset = stbtt_GetFontOffsetForIndex(g_font_buffer, 0);
    if (font_offset < 0) {
        font_offset = 0;  /* Fallback for simple TTF */
    }
    
    /* Initialize font */
    if (!stbtt_InitFont(&g_font_info, g_font_buffer, font_offset)) {
        free(g_font_buffer);
        g_font_buffer = NULL;
        set_error("Failed to initialize font");
        return false;
    }
    
    g_font_size = font_size;
    g_font_scale = stbtt_ScaleForPixelHeight(&g_font_info, font_size);
    
    /* Create font atlas texture for ASCII */
    unsigned char* atlas_data = (unsigned char*)calloc(g_font_atlas_width * g_font_atlas_height, 1);
    if (!atlas_data) {
        free(g_font_buffer);
        g_font_buffer = NULL;
        set_error("Failed to allocate font atlas");
        return false;
    }
    
    stbtt_BakeFontBitmap(g_font_buffer, font_offset, font_size, atlas_data,
                         g_font_atlas_width, g_font_atlas_height, 32, 96, g_font_cdata);
    
    /* Convert to RGBA for consistency with dynamic glyphs */
    int atlas_size = g_font_atlas_width * g_font_atlas_height;
    unsigned char* rgba_atlas = (unsigned char*)malloc(atlas_size * 4);
    for (int i = 0; i < atlas_size; i++) {
        rgba_atlas[i * 4 + 0] = 255;
        rgba_atlas[i * 4 + 1] = 255;
        rgba_atlas[i * 4 + 2] = 255;
        rgba_atlas[i * 4 + 3] = atlas_data[i];
    }
    
    /* Create OpenGL texture */
    glGenTextures(1, &g_font_texture);
    glBindTexture(GL_TEXTURE_2D, g_font_texture);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, g_font_atlas_width, g_font_atlas_height, 0,
                 GL_RGBA, GL_UNSIGNED_BYTE, rgba_atlas);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    glBindTexture(GL_TEXTURE_2D, 0);
    
    free(rgba_atlas);
    
    free(atlas_data);
    
    return true;
}

void gui4cj_font_destroy(void) {
    if (g_font_texture) {
        glDeleteTextures(1, &g_font_texture);
        g_font_texture = 0;
    }
    /* Clean up glyph cache */
    for (int i = 0; i < g_glyph_cache_count; i++) {
        if (g_glyph_cache[i].texture) {
            glDeleteTextures(1, &g_glyph_cache[i].texture);
        }
        g_glyph_cache[i].valid = false;
    }
    g_glyph_cache_count = 0;
    
    if (g_font_buffer) {
        free(g_font_buffer);
        g_font_buffer = NULL;
    }
}

void gui4cj_font_set_size(float size) {
    g_font_size = size;
    g_font_scale = stbtt_ScaleForPixelHeight(&g_font_info, size);
}

void gui4cj_draw_text(const char* text, float x, float y, Gui4CJColor color) {
    if (!g_font_buffer || !text) return;
    
    /* Enable blending for text */
    glEnable(GL_BLEND);
    glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
    
    gui4cj_shader_use(g_text_shader);
    gui4cj_shader_set_mat4(g_text_shader, "projection", g_projection);
    gui4cj_shader_set_vec4(g_text_shader, "textColor", color.r, color.g, color.b, color.a);
    glUniform1i(glGetUniformLocation(g_text_shader, "text"), 0);
    
    GLuint vao, vbo;
    glGenVertexArrays(1, &vao);
    glGenBuffers(1, &vbo);
    glBindVertexArray(vao);
    glBindBuffer(GL_ARRAY_BUFFER, vbo);
    glBufferData(GL_ARRAY_BUFFER, sizeof(float) * 6 * 4, NULL, GL_DYNAMIC_DRAW);
    glEnableVertexAttribArray(0);
    glVertexAttribPointer(0, 4, GL_FLOAT, GL_FALSE, 4 * sizeof(float), 0);
    
    /* Calculate baseline: y is top of text area, baseline is ascent below that */
    int ascent, descent, line_gap;
    stbtt_GetFontVMetrics(&g_font_info, &ascent, &descent, &line_gap);
    float scaled_ascent = ascent * g_font_scale;
    float baseline = y + scaled_ascent;
    
    float xpos = x;
    
    glActiveTexture(GL_TEXTURE0);
    
    while (*text) {
        int codepoint = decode_utf8(&text);
        if (codepoint <= 0) continue;
        
        /* Fast path for ASCII using baked atlas */
        if (codepoint >= 32 && codepoint < 128 && g_font_texture) {
            glBindTexture(GL_TEXTURE_2D, g_font_texture);
            stbtt_aligned_quad q;
            float tmpx = xpos, tmpy = baseline;
            stbtt_GetBakedQuad(g_font_cdata, g_font_atlas_width, g_font_atlas_height,
                               codepoint - 32, &tmpx, &tmpy, &q, 1);
            
            float vertices[6][4] = {
                { q.x0, q.y0, q.s0, q.t0 },
                { q.x0, q.y1, q.s0, q.t1 },
                { q.x1, q.y1, q.s1, q.t1 },
                { q.x0, q.y0, q.s0, q.t0 },
                { q.x1, q.y1, q.s1, q.t1 },
                { q.x1, q.y0, q.s1, q.t0 }
            };
            
            glBufferSubData(GL_ARRAY_BUFFER, 0, sizeof(vertices), vertices);
            glDrawArrays(GL_TRIANGLES, 0, 6);
            xpos = tmpx;
        } else {
            /* Dynamic rendering for Unicode characters */
            CachedGlyph* glyph = get_cached_glyph(codepoint);
            if (!glyph) {
                int advance, lsb;
                stbtt_GetCodepointHMetrics(&g_font_info, codepoint, &advance, &lsb);
                xpos += advance * g_font_scale;
                continue;
            }
            
            if (glyph->texture) {
                glBindTexture(GL_TEXTURE_2D, glyph->texture);
                
                float gx = xpos + glyph->xoff;
                float gy = baseline + glyph->yoff;
                float gw = (float)glyph->width;
                float gh = (float)glyph->height;
                
                float vertices[6][4] = {
                    { gx,      gy,      0.0f, 0.0f },
                    { gx,      gy + gh, 0.0f, 1.0f },
                    { gx + gw, gy + gh, 1.0f, 1.0f },
                    { gx,      gy,      0.0f, 0.0f },
                    { gx + gw, gy + gh, 1.0f, 1.0f },
                    { gx + gw, gy,      1.0f, 0.0f }
                };
                
                glBufferSubData(GL_ARRAY_BUFFER, 0, sizeof(vertices), vertices);
                glDrawArrays(GL_TRIANGLES, 0, 6);
            }
            xpos += glyph->advance;
        }
    }
    
    glBindVertexArray(0);
    glBindTexture(GL_TEXTURE_2D, 0);
    glDeleteBuffers(1, &vbo);
    glDeleteVertexArrays(1, &vao);
}

void gui4cj_measure_text(const char* text, float* width, float* height) {
    if (!text || !g_font_buffer) {
        *width = 0;
        *height = 0;
        return;
    }
    
    float w = 0;
    int ascent, descent, line_gap;
    stbtt_GetFontVMetrics(&g_font_info, &ascent, &descent, &line_gap);
    
    while (*text) {
        int codepoint = decode_utf8(&text);
        if (codepoint > 0) {
            int advance, lsb;
            stbtt_GetCodepointHMetrics(&g_font_info, codepoint, &advance, &lsb);
            w += advance * g_font_scale;
        }
    }
    
    *width = w;
    *height = (ascent - descent) * g_font_scale;
}

void gui4cj_font_metrics(float* ascender, float* descender, float* line_height) {
    if (!g_font_buffer) {
        *ascender = 0;
        *descender = 0;
        *line_height = 0;
        return;
    }
    
    int asc, desc, gap;
    stbtt_GetFontVMetrics(&g_font_info, &asc, &desc, &gap);
    
    *ascender = asc * g_font_scale;
    *descender = desc * g_font_scale;
    *line_height = (asc - desc + gap) * g_font_scale;
}

/* ============================================================================
 * Clipboard
 * ============================================================================ */

char* gui4cj_clipboard_get(Gui4CJWindow window) {
    if (!window) return NULL;
    const char* text = glfwGetClipboardString((GLFWwindow*)window);
    if (!text) return NULL;
    return strdup(text);
}

void gui4cj_clipboard_set(Gui4CJWindow window, const char* text) {
    if (!window || !text) return;
    glfwSetClipboardString((GLFWwindow*)window, text);
}

/* ============================================================================
 * Cursor
 * ============================================================================ */

static GLFWcursor* g_cursors[6] = {NULL};

void gui4cj_cursor_set(Gui4CJWindow window, Gui4CJCursorType cursor) {
    if (!window) return;
    
    if (!g_cursors[cursor]) {
        int shape;
        switch (cursor) {
            case GUI4CJ_CURSOR_ARROW:     shape = GLFW_ARROW_CURSOR; break;
            case GUI4CJ_CURSOR_IBEAM:     shape = GLFW_IBEAM_CURSOR; break;
            case GUI4CJ_CURSOR_CROSSHAIR: shape = GLFW_CROSSHAIR_CURSOR; break;
            case GUI4CJ_CURSOR_HAND:      shape = GLFW_HAND_CURSOR; break;
            case GUI4CJ_CURSOR_HRESIZE:   shape = GLFW_HRESIZE_CURSOR; break;
            case GUI4CJ_CURSOR_VRESIZE:   shape = GLFW_VRESIZE_CURSOR; break;
            default: shape = GLFW_ARROW_CURSOR;
        }
        g_cursors[cursor] = glfwCreateStandardCursor(shape);
    }
    
    glfwSetCursor((GLFWwindow*)window, g_cursors[cursor]);
}

void gui4cj_cursor_hide(Gui4CJWindow window) {
    if (!window) return;
    glfwSetInputMode((GLFWwindow*)window, GLFW_CURSOR, GLFW_CURSOR_HIDDEN);
}

void gui4cj_cursor_show(Gui4CJWindow window) {
    if (!window) return;
    glfwSetInputMode((GLFWwindow*)window, GLFW_CURSOR, GLFW_CURSOR_NORMAL);
}

/* ============================================================================
 * Time
 * ============================================================================ */

double gui4cj_get_time(void) {
    return glfwGetTime();
}

void gui4cj_set_time(double time) {
    glfwSetTime(time);
}

/* ============================================================================
 * Monitor
 * ============================================================================ */

void gui4cj_get_primary_monitor_size(int* width, int* height) {
    GLFWmonitor* monitor = glfwGetPrimaryMonitor();
    if (!monitor) {
        *width = 0;
        *height = 0;
        return;
    }
    
    const GLFWvidmode* mode = glfwGetVideoMode(monitor);
    *width = mode->width;
    *height = mode->height;
}
