/**
 * gui4cj Native Layer - OpenGL/GLFW Wrapper
 * 
 * This header provides C bindings for the gui4cj library,
 * wrapping GLFW and OpenGL functionality for window management
 * and graphics rendering.
 */

#ifndef GUI4CJ_NATIVE_H
#define GUI4CJ_NATIVE_H

#ifdef __cplusplus
extern "C" {
#endif

#include <stdint.h>
#include <stdbool.h>

/* ============================================================================
 * Type Definitions
 * ============================================================================ */

typedef void* Gui4CJWindow;
typedef void* Gui4CJContext;
typedef uint32_t Gui4CJTexture;
typedef uint32_t Gui4CJShader;
typedef uint32_t Gui4CJVAO;
typedef uint32_t Gui4CJVBO;

/* Color structure (RGBA) */
typedef struct {
    float r;
    float g;
    float b;
    float a;
} Gui4CJColor;

/* Position/Size structure */
typedef struct {
    float x;
    float y;
} Gui4CJPoint;

typedef struct {
    float width;
    float height;
} Gui4CJSize;

typedef struct {
    float x;
    float y;
    float width;
    float height;
} Gui4CJRect;

/* Event types */
typedef enum {
    GUI4CJ_EVENT_NONE = 0,
    GUI4CJ_EVENT_MOUSE_MOVE,
    GUI4CJ_EVENT_MOUSE_BUTTON,
    GUI4CJ_EVENT_MOUSE_SCROLL,
    GUI4CJ_EVENT_KEY,
    GUI4CJ_EVENT_CHAR,
    GUI4CJ_EVENT_RESIZE,
    GUI4CJ_EVENT_CLOSE,
    GUI4CJ_EVENT_FOCUS,
    GUI4CJ_EVENT_DROP
} Gui4CJEventType;

/* Mouse button codes */
typedef enum {
    GUI4CJ_MOUSE_BUTTON_LEFT = 0,
    GUI4CJ_MOUSE_BUTTON_RIGHT = 1,
    GUI4CJ_MOUSE_BUTTON_MIDDLE = 2
} Gui4CJMouseButton;

/* Key action */
typedef enum {
    GUI4CJ_ACTION_RELEASE = 0,
    GUI4CJ_ACTION_PRESS = 1,
    GUI4CJ_ACTION_REPEAT = 2
} Gui4CJAction;

/* Modifier keys */
typedef enum {
    GUI4CJ_MOD_SHIFT = 0x0001,
    GUI4CJ_MOD_CONTROL = 0x0002,
    GUI4CJ_MOD_ALT = 0x0004,
    GUI4CJ_MOD_SUPER = 0x0008,
    GUI4CJ_MOD_CAPS_LOCK = 0x0010,
    GUI4CJ_MOD_NUM_LOCK = 0x0020
} Gui4CJModifier;

/* Event structure */
typedef struct {
    Gui4CJEventType type;
    union {
        struct {
            double x;
            double y;
        } mouse_move;
        struct {
            int button;
            int action;
            int mods;
        } mouse_button;
        struct {
            double xoffset;
            double yoffset;
        } scroll;
        struct {
            int key;
            int scancode;
            int action;
            int mods;
        } key;
        struct {
            unsigned int codepoint;
        } character;
        struct {
            int width;
            int height;
        } resize;
        struct {
            int focused;
        } focus;
    } data;
} Gui4CJEvent;

/* Callback function types */
typedef void (*Gui4CJMouseCallback)(Gui4CJWindow window, double x, double y);
typedef void (*Gui4CJMouseButtonCallback)(Gui4CJWindow window, int button, int action, int mods);
typedef void (*Gui4CJScrollCallback)(Gui4CJWindow window, double xoffset, double yoffset);
typedef void (*Gui4CJKeyCallback)(Gui4CJWindow window, int key, int scancode, int action, int mods);
typedef void (*Gui4CJCharCallback)(Gui4CJWindow window, unsigned int codepoint);
typedef void (*Gui4CJResizeCallback)(Gui4CJWindow window, int width, int height);
typedef void (*Gui4CJCloseCallback)(Gui4CJWindow window);

/* ============================================================================
 * Initialization and Termination
 * ============================================================================ */

/**
 * Initialize the gui4cj native library
 * @return true on success, false on failure
 */
bool gui4cj_init(void);

/**
 * Terminate the gui4cj native library
 */
void gui4cj_terminate(void);

/**
 * Get the last error message
 * @return Error message string
 */
const char* gui4cj_get_error(void);

/* ============================================================================
 * Window Management
 * ============================================================================ */

/**
 * Set hint for next window's resizable state (call before gui4cj_window_create)
 * @param resizable true for resizable, false for fixed size
 */
void gui4cj_window_hint_resizable(bool resizable);

/**
 * Create a new window
 * @param width Window width in pixels
 * @param height Window height in pixels
 * @param title Window title
 * @return Window handle, or NULL on failure
 */
Gui4CJWindow gui4cj_window_create(int width, int height, const char* title);

/**
 * Destroy a window
 * @param window Window handle
 */
void gui4cj_window_destroy(Gui4CJWindow window);

/**
 * Check if window should close
 * @param window Window handle
 * @return true if window should close
 */
bool gui4cj_window_should_close(Gui4CJWindow window);

/**
 * Set window should close flag
 * @param window Window handle
 * @param value Close flag value
 */
void gui4cj_window_set_should_close(Gui4CJWindow window, bool value);

/**
 * Make window's OpenGL context current
 * @param window Window handle
 */
void gui4cj_window_make_current(Gui4CJWindow window);

/**
 * Swap window buffers
 * @param window Window handle
 */
void gui4cj_window_swap_buffers(Gui4CJWindow window);

/**
 * Get window size
 * @param window Window handle
 * @param width Output width
 * @param height Output height
 */
void gui4cj_window_get_size(Gui4CJWindow window, int* width, int* height);

/**
 * Set window size
 * @param window Window handle
 * @param width New width
 * @param height New height
 */
void gui4cj_window_set_size(Gui4CJWindow window, int width, int height);

/**
 * Get window position
 * @param window Window handle
 * @param x Output x position
 * @param y Output y position
 */
void gui4cj_window_get_pos(Gui4CJWindow window, int* x, int* y);

/**
 * Set window position
 * @param window Window handle
 * @param x New x position
 * @param y New y position
 */
void gui4cj_window_set_pos(Gui4CJWindow window, int x, int y);

/**
 * Set window resizable
 * @param window Window handle
 * @param resizable true for resizable, false for fixed size
 */
void gui4cj_window_set_resizable(Gui4CJWindow window, bool resizable);

/**
 * Set window size limits (use same min/max to fix size)
 * @param window Window handle
 * @param min_width Minimum width
 * @param min_height Minimum height
 * @param max_width Maximum width
 * @param max_height Maximum height
 */
void gui4cj_window_set_size_limits(Gui4CJWindow window, int min_width, int min_height, int max_width, int max_height);

/**
 * Set window title
 * @param window Window handle
 * @param title New title
 */
void gui4cj_window_set_title(Gui4CJWindow window, const char* title);

/**
 * Show window
 * @param window Window handle
 */
void gui4cj_window_show(Gui4CJWindow window);

/**
 * Hide window
 * @param window Window handle
 */
void gui4cj_window_hide(Gui4CJWindow window);

/**
 * Maximize window
 * @param window Window handle
 */
void gui4cj_window_maximize(Gui4CJWindow window);

/**
 * Minimize window
 * @param window Window handle
 */
void gui4cj_window_minimize(Gui4CJWindow window);

/**
 * Restore window from maximized/minimized state
 * @param window Window handle
 */
void gui4cj_window_restore(Gui4CJWindow window);

/**
 * Set window fullscreen mode
 * @param window Window handle
 * @param fullscreen true for fullscreen, false for windowed
 */
void gui4cj_window_set_fullscreen(Gui4CJWindow window, bool fullscreen);

/**
 * Get content scale factor (for HiDPI displays)
 * @param window Window handle
 * @param xscale Output x scale
 * @param yscale Output y scale
 */
void gui4cj_window_get_content_scale(Gui4CJWindow window, float* xscale, float* yscale);

/* ============================================================================
 * Event Handling
 * ============================================================================ */

/**
 * Poll for events
 */
void gui4cj_poll_events(void);

/**
 * Wait for events
 */
void gui4cj_wait_events(void);

/**
 * Wait for events with timeout
 * @param timeout Timeout in seconds
 */
void gui4cj_wait_events_timeout(double timeout);

/**
 * Post an empty event to wake up the event loop
 */
void gui4cj_post_empty_event(void);

/* Callback setters */
void gui4cj_set_mouse_callback(Gui4CJWindow window, Gui4CJMouseCallback callback);
void gui4cj_set_mouse_button_callback(Gui4CJWindow window, Gui4CJMouseButtonCallback callback);
void gui4cj_set_scroll_callback(Gui4CJWindow window, Gui4CJScrollCallback callback);
void gui4cj_set_key_callback(Gui4CJWindow window, Gui4CJKeyCallback callback);
void gui4cj_set_char_callback(Gui4CJWindow window, Gui4CJCharCallback callback);
void gui4cj_set_resize_callback(Gui4CJWindow window, Gui4CJResizeCallback callback);
void gui4cj_set_close_callback(Gui4CJWindow window, Gui4CJCloseCallback callback);

/* ============================================================================
 * OpenGL Rendering
 * ============================================================================ */

/**
 * Clear the screen with the specified color
 * @param r Red component (0-1)
 * @param g Green component (0-1)
 * @param b Blue component (0-1)
 * @param a Alpha component (0-1)
 */
void gui4cj_clear(float r, float g, float b, float a);

/**
 * Set the viewport
 * @param x Viewport x
 * @param y Viewport y
 * @param width Viewport width
 * @param height Viewport height
 */
void gui4cj_viewport(int x, int y, int width, int height);

/**
 * Enable blending
 */
void gui4cj_enable_blend(void);

/**
 * Disable blending
 */
void gui4cj_disable_blend(void);

/**
 * Enable scissor test
 */
void gui4cj_enable_scissor(void);

/**
 * Disable scissor test
 */
void gui4cj_disable_scissor(void);

/**
 * Set scissor rectangle
 * @param x Scissor x
 * @param y Scissor y
 * @param width Scissor width
 * @param height Scissor height
 */
void gui4cj_scissor(int x, int y, int width, int height);

/* ============================================================================
 * Shader Management
 * ============================================================================ */

/**
 * Create a shader program
 * @param vertex_src Vertex shader source
 * @param fragment_src Fragment shader source
 * @return Shader program handle, or 0 on failure
 */
Gui4CJShader gui4cj_shader_create(const char* vertex_src, const char* fragment_src);

/**
 * Destroy a shader program
 * @param shader Shader handle
 */
void gui4cj_shader_destroy(Gui4CJShader shader);

/**
 * Use a shader program
 * @param shader Shader handle
 */
void gui4cj_shader_use(Gui4CJShader shader);

/**
 * Set shader uniform (mat4)
 * @param shader Shader handle
 * @param name Uniform name
 * @param value Matrix values (16 floats)
 */
void gui4cj_shader_set_mat4(Gui4CJShader shader, const char* name, const float* value);

/**
 * Set shader uniform (vec4)
 * @param shader Shader handle
 * @param name Uniform name
 * @param x X component
 * @param y Y component
 * @param z Z component
 * @param w W component
 */
void gui4cj_shader_set_vec4(Gui4CJShader shader, const char* name, float x, float y, float z, float w);

/**
 * Set shader uniform (float)
 * @param shader Shader handle
 * @param name Uniform name
 * @param value Float value
 */
void gui4cj_shader_set_float(Gui4CJShader shader, const char* name, float value);

/**
 * Set shader uniform (int)
 * @param shader Shader handle
 * @param name Uniform name
 * @param value Int value
 */
void gui4cj_shader_set_int(Gui4CJShader shader, const char* name, int value);

/* ============================================================================
 * Texture Management
 * ============================================================================ */

/**
 * Create a texture from RGBA data
 * @param width Texture width
 * @param height Texture height
 * @param data RGBA pixel data
 * @return Texture handle, or 0 on failure
 */
Gui4CJTexture gui4cj_texture_create(int width, int height, const unsigned char* data);

/**
 * Create a texture from file
 * @param path File path
 * @param width Output texture width
 * @param height Output texture height
 * @return Texture handle, or 0 on failure
 */
Gui4CJTexture gui4cj_texture_load(const char* path, int* width, int* height);

/**
 * Destroy a texture
 * @param texture Texture handle
 */
void gui4cj_texture_destroy(Gui4CJTexture texture);

/**
 * Bind a texture
 * @param texture Texture handle
 * @param unit Texture unit
 */
void gui4cj_texture_bind(Gui4CJTexture texture, int unit);

/**
 * Update texture data
 * @param texture Texture handle
 * @param x X offset
 * @param y Y offset
 * @param width Update width
 * @param height Update height
 * @param data RGBA pixel data
 */
void gui4cj_texture_update(Gui4CJTexture texture, int x, int y, int width, int height, const unsigned char* data);

/* ============================================================================
 * Geometry Rendering
 * ============================================================================ */

/**
 * Create a VAO/VBO for rendering
 * @param vao Output VAO handle
 * @param vbo Output VBO handle
 */
void gui4cj_create_buffers(Gui4CJVAO* vao, Gui4CJVBO* vbo);

/**
 * Destroy VAO/VBO
 * @param vao VAO handle
 * @param vbo VBO handle
 */
void gui4cj_destroy_buffers(Gui4CJVAO vao, Gui4CJVBO vbo);

/**
 * Draw a filled rectangle
 * @param x Rectangle x
 * @param y Rectangle y
 * @param width Rectangle width
 * @param height Rectangle height
 * @param color Fill color
 */
void gui4cj_draw_rect(float x, float y, float width, float height, Gui4CJColor color);

/**
 * Draw a rectangle outline
 * @param x Rectangle x
 * @param y Rectangle y
 * @param width Rectangle width
 * @param height Rectangle height
 * @param thickness Line thickness
 * @param color Stroke color
 */
void gui4cj_draw_rect_outline(float x, float y, float width, float height, float thickness, Gui4CJColor color);

/**
 * Draw a rounded rectangle
 * @param x Rectangle x
 * @param y Rectangle y
 * @param width Rectangle width
 * @param height Rectangle height
 * @param radius Corner radius
 * @param color Fill color
 */
void gui4cj_draw_rounded_rect(float x, float y, float width, float height, float radius, Gui4CJColor color);

/**
 * Draw a filled circle
 * @param cx Center x
 * @param cy Center y
 * @param radius Circle radius
 * @param color Fill color
 */
void gui4cj_draw_circle(float cx, float cy, float radius, Gui4CJColor color);

/**
 * Draw a circle outline
 * @param cx Center x
 * @param cy Center y
 * @param radius Circle radius
 * @param thickness Line thickness
 * @param color Stroke color
 */
void gui4cj_draw_circle_outline(float cx, float cy, float radius, float thickness, Gui4CJColor color);

/**
 * Draw a line
 * @param x1 Start x
 * @param y1 Start y
 * @param x2 End x
 * @param y2 End y
 * @param thickness Line thickness
 * @param color Line color
 */
void gui4cj_draw_line(float x1, float y1, float x2, float y2, float thickness, Gui4CJColor color);

/**
 * Draw a textured rectangle
 * @param x Rectangle x
 * @param y Rectangle y
 * @param width Rectangle width
 * @param height Rectangle height
 * @param texture Texture handle
 * @param color Tint color (use white for no tint)
 */
void gui4cj_draw_texture(float x, float y, float width, float height, Gui4CJTexture texture, Gui4CJColor color);

/**
 * Draw a textured rectangle with UV coordinates
 * @param x Rectangle x
 * @param y Rectangle y
 * @param width Rectangle width
 * @param height Rectangle height
 * @param texture Texture handle
 * @param u0 UV start x
 * @param v0 UV start y
 * @param u1 UV end x
 * @param v1 UV end y
 * @param color Tint color
 */
void gui4cj_draw_texture_uv(float x, float y, float width, float height, Gui4CJTexture texture,
                            float u0, float v0, float u1, float v1, Gui4CJColor color);

/* ============================================================================
 * Text Rendering
 * ============================================================================ */

/**
 * Initialize the font system
 * @param font_path Path to a TTF font file
 * @param font_size Font size in pixels
 * @return true on success
 */
bool gui4cj_font_init(const char* font_path, float font_size);

/**
 * Destroy the font system
 */
void gui4cj_font_destroy(void);

/**
 * Set current font size
 * @param size Font size in pixels
 */
void gui4cj_font_set_size(float size);

/**
 * Draw text
 * @param text UTF-8 text string
 * @param x Text x position
 * @param y Text y position
 * @param color Text color
 */
void gui4cj_draw_text(const char* text, float x, float y, Gui4CJColor color);

/**
 * Measure text dimensions
 * @param text UTF-8 text string
 * @param width Output text width
 * @param height Output text height
 */
void gui4cj_measure_text(const char* text, float* width, float* height);

/**
 * Get font metrics
 * @param ascender Output ascender
 * @param descender Output descender
 * @param line_height Output line height
 */
void gui4cj_font_metrics(float* ascender, float* descender, float* line_height);

/* ============================================================================
 * Clipboard
 * ============================================================================ */

/**
 * Get clipboard content
 * @param window Window handle
 * @return Clipboard string (must be freed by caller)
 */
char* gui4cj_clipboard_get(Gui4CJWindow window);

/**
 * Set clipboard content
 * @param window Window handle
 * @param text Text to set
 */
void gui4cj_clipboard_set(Gui4CJWindow window, const char* text);

/* ============================================================================
 * Cursor
 * ============================================================================ */

typedef enum {
    GUI4CJ_CURSOR_ARROW = 0,
    GUI4CJ_CURSOR_IBEAM,
    GUI4CJ_CURSOR_CROSSHAIR,
    GUI4CJ_CURSOR_HAND,
    GUI4CJ_CURSOR_HRESIZE,
    GUI4CJ_CURSOR_VRESIZE
} Gui4CJCursorType;

/**
 * Set cursor type
 * @param window Window handle
 * @param cursor Cursor type
 */
void gui4cj_cursor_set(Gui4CJWindow window, Gui4CJCursorType cursor);

/**
 * Hide cursor
 * @param window Window handle
 */
void gui4cj_cursor_hide(Gui4CJWindow window);

/**
 * Show cursor
 * @param window Window handle
 */
void gui4cj_cursor_show(Gui4CJWindow window);

/* ============================================================================
 * Time
 * ============================================================================ */

/**
 * Get time in seconds since library initialization
 * @return Time in seconds
 */
double gui4cj_get_time(void);

/**
 * Set time
 * @param time Time in seconds
 */
void gui4cj_set_time(double time);

/* ============================================================================
 * Monitor
 * ============================================================================ */

/**
 * Get primary monitor size
 * @param width Output width
 * @param height Output height
 */
void gui4cj_get_primary_monitor_size(int* width, int* height);

#ifdef __cplusplus
}
#endif

#endif /* GUI4CJ_NATIVE_H */
