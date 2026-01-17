/**
 * GLAD - Multi-Language GL Loader-Generator
 * OpenGL Core Profile loader for gui4cj
 * 
 * Generated from glad.dav1d.de for OpenGL 3.3 Core
 * This is a minimal stub - for full functionality use the GLAD generator
 */

#ifndef GLAD_H
#define GLAD_H

#ifdef __cplusplus
extern "C" {
#endif

#include <stddef.h>

/* OpenGL type definitions */
typedef unsigned int GLenum;
typedef unsigned char GLboolean;
typedef unsigned int GLbitfield;
typedef void GLvoid;
typedef signed char GLbyte;
typedef short GLshort;
typedef int GLint;
typedef int GLclampx;
typedef unsigned char GLubyte;
typedef unsigned short GLushort;
typedef unsigned int GLuint;
typedef int GLsizei;
typedef float GLfloat;
typedef float GLclampf;
typedef double GLdouble;
typedef double GLclampd;
typedef void *GLeglClientBufferEXT;
typedef void *GLeglImageOES;
typedef char GLchar;
typedef char GLcharARB;
typedef ptrdiff_t GLintptr;
typedef ptrdiff_t GLsizeiptr;
typedef ptrdiff_t GLintptrARB;
typedef ptrdiff_t GLsizeiptrARB;
typedef long long GLint64;
typedef long long GLint64EXT;
typedef unsigned long long GLuint64;
typedef unsigned long long GLuint64EXT;
typedef struct __GLsync *GLsync;

typedef void (*GLDEBUGPROC)(GLenum source, GLenum type, GLuint id, GLenum severity,
                            GLsizei length, const GLchar *message, const void *userParam);
typedef void (*GLDEBUGPROCARB)(GLenum source, GLenum type, GLuint id, GLenum severity,
                               GLsizei length, const GLchar *message, const void *userParam);
typedef void (*GLDEBUGPROCKHR)(GLenum source, GLenum type, GLuint id, GLenum severity,
                               GLsizei length, const GLchar *message, const void *userParam);

/* Boolean values */
#define GL_FALSE 0
#define GL_TRUE 1

/* Data types */
#define GL_BYTE                           0x1400
#define GL_UNSIGNED_BYTE                  0x1401
#define GL_SHORT                          0x1402
#define GL_UNSIGNED_SHORT                 0x1403
#define GL_INT                            0x1404
#define GL_UNSIGNED_INT                   0x1405
#define GL_FLOAT                          0x1406
#define GL_DOUBLE                         0x140A

/* Primitives */
#define GL_POINTS                         0x0000
#define GL_LINES                          0x0001
#define GL_LINE_LOOP                      0x0002
#define GL_LINE_STRIP                     0x0003
#define GL_TRIANGLES                      0x0004
#define GL_TRIANGLE_STRIP                 0x0005
#define GL_TRIANGLE_FAN                   0x0006

/* Clear buffer bits */
#define GL_COLOR_BUFFER_BIT               0x00004000
#define GL_DEPTH_BUFFER_BIT               0x00000100
#define GL_STENCIL_BUFFER_BIT             0x00000400

/* Enable capabilities */
#define GL_BLEND                          0x0BE2
#define GL_CULL_FACE                      0x0B44
#define GL_DEPTH_TEST                     0x0B71
#define GL_SCISSOR_TEST                   0x0C11
#define GL_STENCIL_TEST                   0x0B90
#define GL_TEXTURE_2D                     0x0DE1

/* Blend functions */
#define GL_ZERO                           0
#define GL_ONE                            1
#define GL_SRC_COLOR                      0x0300
#define GL_ONE_MINUS_SRC_COLOR            0x0301
#define GL_SRC_ALPHA                      0x0302
#define GL_ONE_MINUS_SRC_ALPHA            0x0303
#define GL_DST_ALPHA                      0x0304
#define GL_ONE_MINUS_DST_ALPHA            0x0305
#define GL_DST_COLOR                      0x0306
#define GL_ONE_MINUS_DST_COLOR            0x0307

/* Texture parameters */
#define GL_TEXTURE_WRAP_S                 0x2802
#define GL_TEXTURE_WRAP_T                 0x2803
#define GL_TEXTURE_MIN_FILTER             0x2801
#define GL_TEXTURE_MAG_FILTER             0x2800
#define GL_CLAMP_TO_EDGE                  0x812F
#define GL_REPEAT                         0x2901
#define GL_NEAREST                        0x2600
#define GL_LINEAR                         0x2601
#define GL_LINEAR_MIPMAP_LINEAR           0x2703

/* Texture formats */
#define GL_RED                            0x1903
#define GL_RGB                            0x1907
#define GL_RGBA                           0x1908

/* Texture units */
#define GL_TEXTURE0                       0x84C0
#define GL_TEXTURE1                       0x84C1
#define GL_TEXTURE2                       0x84C2
#define GL_TEXTURE3                       0x84C3

/* Shaders */
#define GL_FRAGMENT_SHADER                0x8B30
#define GL_VERTEX_SHADER                  0x8B31
#define GL_COMPILE_STATUS                 0x8B81
#define GL_LINK_STATUS                    0x8B82
#define GL_INFO_LOG_LENGTH                0x8B84

/* Buffer objects */
#define GL_ARRAY_BUFFER                   0x8892
#define GL_ELEMENT_ARRAY_BUFFER           0x8893
#define GL_STATIC_DRAW                    0x88E4
#define GL_DYNAMIC_DRAW                   0x88E8
#define GL_STREAM_DRAW                    0x88E0

/* Framebuffer */
#define GL_FRAMEBUFFER                    0x8D40
#define GL_READ_FRAMEBUFFER               0x8CA8
#define GL_DRAW_FRAMEBUFFER               0x8CA9
#define GL_RENDERBUFFER                   0x8D41
#define GL_FRAMEBUFFER_COMPLETE           0x8CD5
#define GL_COLOR_ATTACHMENT0              0x8CE0
#define GL_DEPTH_ATTACHMENT               0x8D00
#define GL_STENCIL_ATTACHMENT             0x8D20
#define GL_DEPTH_STENCIL_ATTACHMENT       0x821A

/* Error codes */
#define GL_NO_ERROR                       0
#define GL_INVALID_ENUM                   0x0500
#define GL_INVALID_VALUE                  0x0501
#define GL_INVALID_OPERATION              0x0502
#define GL_OUT_OF_MEMORY                  0x0505

/* Function pointer loader */
typedef void* (*GLADloadproc)(const char *name);

/* GLAD initialization */
int gladLoadGLLoader(GLADloadproc load);

/* OpenGL function declarations as function pointers */
extern void (*glClear)(GLbitfield mask);
extern void (*glClearColor)(GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha);
extern void (*glViewport)(GLint x, GLint y, GLsizei width, GLsizei height);
extern void (*glScissor)(GLint x, GLint y, GLsizei width, GLsizei height);
extern void (*glEnable)(GLenum cap);
extern void (*glDisable)(GLenum cap);
extern void (*glBlendFunc)(GLenum sfactor, GLenum dfactor);
extern GLenum (*glGetError)(void);
extern const GLubyte* (*glGetString)(GLenum name);
extern void (*glGetIntegerv)(GLenum pname, GLint *data);

/* Texture functions */
extern void (*glGenTextures)(GLsizei n, GLuint *textures);
extern void (*glDeleteTextures)(GLsizei n, const GLuint *textures);
extern void (*glBindTexture)(GLenum target, GLuint texture);
extern void (*glTexImage2D)(GLenum target, GLint level, GLint internalformat,
                            GLsizei width, GLsizei height, GLint border,
                            GLenum format, GLenum type, const void *pixels);
extern void (*glTexSubImage2D)(GLenum target, GLint level, GLint xoffset, GLint yoffset,
                               GLsizei width, GLsizei height, GLenum format,
                               GLenum type, const void *pixels);
extern void (*glTexParameteri)(GLenum target, GLenum pname, GLint param);
extern void (*glActiveTexture)(GLenum texture);
extern void (*glGenerateMipmap)(GLenum target);

/* Shader functions */
extern GLuint (*glCreateShader)(GLenum type);
extern void (*glDeleteShader)(GLuint shader);
extern void (*glShaderSource)(GLuint shader, GLsizei count, const GLchar *const*string, const GLint *length);
extern void (*glCompileShader)(GLuint shader);
extern void (*glGetShaderiv)(GLuint shader, GLenum pname, GLint *params);
extern void (*glGetShaderInfoLog)(GLuint shader, GLsizei bufSize, GLsizei *length, GLchar *infoLog);

/* Program functions */
extern GLuint (*glCreateProgram)(void);
extern void (*glDeleteProgram)(GLuint program);
extern void (*glAttachShader)(GLuint program, GLuint shader);
extern void (*glLinkProgram)(GLuint program);
extern void (*glUseProgram)(GLuint program);
extern void (*glGetProgramiv)(GLuint program, GLenum pname, GLint *params);
extern void (*glGetProgramInfoLog)(GLuint program, GLsizei bufSize, GLsizei *length, GLchar *infoLog);
extern GLint (*glGetUniformLocation)(GLuint program, const GLchar *name);
extern GLint (*glGetAttribLocation)(GLuint program, const GLchar *name);

/* Uniform functions */
extern void (*glUniform1i)(GLint location, GLint v0);
extern void (*glUniform1f)(GLint location, GLfloat v0);
extern void (*glUniform2f)(GLint location, GLfloat v0, GLfloat v1);
extern void (*glUniform3f)(GLint location, GLfloat v0, GLfloat v1, GLfloat v2);
extern void (*glUniform4f)(GLint location, GLfloat v0, GLfloat v1, GLfloat v2, GLfloat v3);
extern void (*glUniformMatrix4fv)(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value);

/* Vertex array functions */
extern void (*glGenVertexArrays)(GLsizei n, GLuint *arrays);
extern void (*glDeleteVertexArrays)(GLsizei n, const GLuint *arrays);
extern void (*glBindVertexArray)(GLuint array);

/* Buffer functions */
extern void (*glGenBuffers)(GLsizei n, GLuint *buffers);
extern void (*glDeleteBuffers)(GLsizei n, const GLuint *buffers);
extern void (*glBindBuffer)(GLenum target, GLuint buffer);
extern void (*glBufferData)(GLenum target, GLsizeiptr size, const void *data, GLenum usage);
extern void (*glBufferSubData)(GLenum target, GLintptr offset, GLsizeiptr size, const void *data);

/* Vertex attribute functions */
extern void (*glVertexAttribPointer)(GLuint index, GLint size, GLenum type,
                                     GLboolean normalized, GLsizei stride, const void *pointer);
extern void (*glEnableVertexAttribArray)(GLuint index);
extern void (*glDisableVertexAttribArray)(GLuint index);

/* Drawing functions */
extern void (*glDrawArrays)(GLenum mode, GLint first, GLsizei count);
extern void (*glDrawElements)(GLenum mode, GLsizei count, GLenum type, const void *indices);

/* Framebuffer functions */
extern void (*glGenFramebuffers)(GLsizei n, GLuint *framebuffers);
extern void (*glDeleteFramebuffers)(GLsizei n, const GLuint *framebuffers);
extern void (*glBindFramebuffer)(GLenum target, GLuint framebuffer);
extern void (*glFramebufferTexture2D)(GLenum target, GLenum attachment, GLenum textarget,
                                      GLuint texture, GLint level);
extern GLenum (*glCheckFramebufferStatus)(GLenum target);

/* Renderbuffer functions */
extern void (*glGenRenderbuffers)(GLsizei n, GLuint *renderbuffers);
extern void (*glDeleteRenderbuffers)(GLsizei n, const GLuint *renderbuffers);
extern void (*glBindRenderbuffer)(GLenum target, GLuint renderbuffer);
extern void (*glRenderbufferStorage)(GLenum target, GLenum internalformat, GLsizei width, GLsizei height);
extern void (*glFramebufferRenderbuffer)(GLenum target, GLenum attachment, GLenum renderbuffertarget, GLuint renderbuffer);

#ifdef __cplusplus
}
#endif

#ifdef GLAD_GL_IMPLEMENTATION

/* Function pointer definitions */
void (*glClear)(GLbitfield mask) = NULL;
void (*glClearColor)(GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha) = NULL;
void (*glViewport)(GLint x, GLint y, GLsizei width, GLsizei height) = NULL;
void (*glScissor)(GLint x, GLint y, GLsizei width, GLsizei height) = NULL;
void (*glEnable)(GLenum cap) = NULL;
void (*glDisable)(GLenum cap) = NULL;
void (*glBlendFunc)(GLenum sfactor, GLenum dfactor) = NULL;
GLenum (*glGetError)(void) = NULL;
const GLubyte* (*glGetString)(GLenum name) = NULL;
void (*glGetIntegerv)(GLenum pname, GLint *data) = NULL;

void (*glGenTextures)(GLsizei n, GLuint *textures) = NULL;
void (*glDeleteTextures)(GLsizei n, const GLuint *textures) = NULL;
void (*glBindTexture)(GLenum target, GLuint texture) = NULL;
void (*glTexImage2D)(GLenum target, GLint level, GLint internalformat,
                     GLsizei width, GLsizei height, GLint border,
                     GLenum format, GLenum type, const void *pixels) = NULL;
void (*glTexSubImage2D)(GLenum target, GLint level, GLint xoffset, GLint yoffset,
                        GLsizei width, GLsizei height, GLenum format,
                        GLenum type, const void *pixels) = NULL;
void (*glTexParameteri)(GLenum target, GLenum pname, GLint param) = NULL;
void (*glActiveTexture)(GLenum texture) = NULL;
void (*glGenerateMipmap)(GLenum target) = NULL;

GLuint (*glCreateShader)(GLenum type) = NULL;
void (*glDeleteShader)(GLuint shader) = NULL;
void (*glShaderSource)(GLuint shader, GLsizei count, const GLchar *const*string, const GLint *length) = NULL;
void (*glCompileShader)(GLuint shader) = NULL;
void (*glGetShaderiv)(GLuint shader, GLenum pname, GLint *params) = NULL;
void (*glGetShaderInfoLog)(GLuint shader, GLsizei bufSize, GLsizei *length, GLchar *infoLog) = NULL;

GLuint (*glCreateProgram)(void) = NULL;
void (*glDeleteProgram)(GLuint program) = NULL;
void (*glAttachShader)(GLuint program, GLuint shader) = NULL;
void (*glLinkProgram)(GLuint program) = NULL;
void (*glUseProgram)(GLuint program) = NULL;
void (*glGetProgramiv)(GLuint program, GLenum pname, GLint *params) = NULL;
void (*glGetProgramInfoLog)(GLuint program, GLsizei bufSize, GLsizei *length, GLchar *infoLog) = NULL;
GLint (*glGetUniformLocation)(GLuint program, const GLchar *name) = NULL;
GLint (*glGetAttribLocation)(GLuint program, const GLchar *name) = NULL;

void (*glUniform1i)(GLint location, GLint v0) = NULL;
void (*glUniform1f)(GLint location, GLfloat v0) = NULL;
void (*glUniform2f)(GLint location, GLfloat v0, GLfloat v1) = NULL;
void (*glUniform3f)(GLint location, GLfloat v0, GLfloat v1, GLfloat v2) = NULL;
void (*glUniform4f)(GLint location, GLfloat v0, GLfloat v1, GLfloat v2, GLfloat v3) = NULL;
void (*glUniformMatrix4fv)(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) = NULL;

void (*glGenVertexArrays)(GLsizei n, GLuint *arrays) = NULL;
void (*glDeleteVertexArrays)(GLsizei n, const GLuint *arrays) = NULL;
void (*glBindVertexArray)(GLuint array) = NULL;

void (*glGenBuffers)(GLsizei n, GLuint *buffers) = NULL;
void (*glDeleteBuffers)(GLsizei n, const GLuint *buffers) = NULL;
void (*glBindBuffer)(GLenum target, GLuint buffer) = NULL;
void (*glBufferData)(GLenum target, GLsizeiptr size, const void *data, GLenum usage) = NULL;
void (*glBufferSubData)(GLenum target, GLintptr offset, GLsizeiptr size, const void *data) = NULL;

void (*glVertexAttribPointer)(GLuint index, GLint size, GLenum type,
                              GLboolean normalized, GLsizei stride, const void *pointer) = NULL;
void (*glEnableVertexAttribArray)(GLuint index) = NULL;
void (*glDisableVertexAttribArray)(GLuint index) = NULL;

void (*glDrawArrays)(GLenum mode, GLint first, GLsizei count) = NULL;
void (*glDrawElements)(GLenum mode, GLsizei count, GLenum type, const void *indices) = NULL;

void (*glGenFramebuffers)(GLsizei n, GLuint *framebuffers) = NULL;
void (*glDeleteFramebuffers)(GLsizei n, const GLuint *framebuffers) = NULL;
void (*glBindFramebuffer)(GLenum target, GLuint framebuffer) = NULL;
void (*glFramebufferTexture2D)(GLenum target, GLenum attachment, GLenum textarget,
                               GLuint texture, GLint level) = NULL;
GLenum (*glCheckFramebufferStatus)(GLenum target) = NULL;

void (*glGenRenderbuffers)(GLsizei n, GLuint *renderbuffers) = NULL;
void (*glDeleteRenderbuffers)(GLsizei n, const GLuint *renderbuffers) = NULL;
void (*glBindRenderbuffer)(GLenum target, GLuint renderbuffer) = NULL;
void (*glRenderbufferStorage)(GLenum target, GLenum internalformat, GLsizei width, GLsizei height) = NULL;
void (*glFramebufferRenderbuffer)(GLenum target, GLenum attachment, GLenum renderbuffertarget, GLuint renderbuffer) = NULL;

int gladLoadGLLoader(GLADloadproc load) {
    if (load == NULL) return 0;

    glClear = (void (*)(GLbitfield))load("glClear");
    glClearColor = (void (*)(GLfloat, GLfloat, GLfloat, GLfloat))load("glClearColor");
    glViewport = (void (*)(GLint, GLint, GLsizei, GLsizei))load("glViewport");
    glScissor = (void (*)(GLint, GLint, GLsizei, GLsizei))load("glScissor");
    glEnable = (void (*)(GLenum))load("glEnable");
    glDisable = (void (*)(GLenum))load("glDisable");
    glBlendFunc = (void (*)(GLenum, GLenum))load("glBlendFunc");
    glGetError = (GLenum (*)(void))load("glGetError");
    glGetString = (const GLubyte* (*)(GLenum))load("glGetString");
    glGetIntegerv = (void (*)(GLenum, GLint*))load("glGetIntegerv");

    glGenTextures = (void (*)(GLsizei, GLuint*))load("glGenTextures");
    glDeleteTextures = (void (*)(GLsizei, const GLuint*))load("glDeleteTextures");
    glBindTexture = (void (*)(GLenum, GLuint))load("glBindTexture");
    glTexImage2D = (void (*)(GLenum, GLint, GLint, GLsizei, GLsizei, GLint, GLenum, GLenum, const void*))load("glTexImage2D");
    glTexSubImage2D = (void (*)(GLenum, GLint, GLint, GLint, GLsizei, GLsizei, GLenum, GLenum, const void*))load("glTexSubImage2D");
    glTexParameteri = (void (*)(GLenum, GLenum, GLint))load("glTexParameteri");
    glActiveTexture = (void (*)(GLenum))load("glActiveTexture");
    glGenerateMipmap = (void (*)(GLenum))load("glGenerateMipmap");

    glCreateShader = (GLuint (*)(GLenum))load("glCreateShader");
    glDeleteShader = (void (*)(GLuint))load("glDeleteShader");
    glShaderSource = (void (*)(GLuint, GLsizei, const GLchar *const*, const GLint*))load("glShaderSource");
    glCompileShader = (void (*)(GLuint))load("glCompileShader");
    glGetShaderiv = (void (*)(GLuint, GLenum, GLint*))load("glGetShaderiv");
    glGetShaderInfoLog = (void (*)(GLuint, GLsizei, GLsizei*, GLchar*))load("glGetShaderInfoLog");

    glCreateProgram = (GLuint (*)(void))load("glCreateProgram");
    glDeleteProgram = (void (*)(GLuint))load("glDeleteProgram");
    glAttachShader = (void (*)(GLuint, GLuint))load("glAttachShader");
    glLinkProgram = (void (*)(GLuint))load("glLinkProgram");
    glUseProgram = (void (*)(GLuint))load("glUseProgram");
    glGetProgramiv = (void (*)(GLuint, GLenum, GLint*))load("glGetProgramiv");
    glGetProgramInfoLog = (void (*)(GLuint, GLsizei, GLsizei*, GLchar*))load("glGetProgramInfoLog");
    glGetUniformLocation = (GLint (*)(GLuint, const GLchar*))load("glGetUniformLocation");
    glGetAttribLocation = (GLint (*)(GLuint, const GLchar*))load("glGetAttribLocation");

    glUniform1i = (void (*)(GLint, GLint))load("glUniform1i");
    glUniform1f = (void (*)(GLint, GLfloat))load("glUniform1f");
    glUniform2f = (void (*)(GLint, GLfloat, GLfloat))load("glUniform2f");
    glUniform3f = (void (*)(GLint, GLfloat, GLfloat, GLfloat))load("glUniform3f");
    glUniform4f = (void (*)(GLint, GLfloat, GLfloat, GLfloat, GLfloat))load("glUniform4f");
    glUniformMatrix4fv = (void (*)(GLint, GLsizei, GLboolean, const GLfloat*))load("glUniformMatrix4fv");

    glGenVertexArrays = (void (*)(GLsizei, GLuint*))load("glGenVertexArrays");
    glDeleteVertexArrays = (void (*)(GLsizei, const GLuint*))load("glDeleteVertexArrays");
    glBindVertexArray = (void (*)(GLuint))load("glBindVertexArray");

    glGenBuffers = (void (*)(GLsizei, GLuint*))load("glGenBuffers");
    glDeleteBuffers = (void (*)(GLsizei, const GLuint*))load("glDeleteBuffers");
    glBindBuffer = (void (*)(GLenum, GLuint))load("glBindBuffer");
    glBufferData = (void (*)(GLenum, GLsizeiptr, const void*, GLenum))load("glBufferData");
    glBufferSubData = (void (*)(GLenum, GLintptr, GLsizeiptr, const void*))load("glBufferSubData");

    glVertexAttribPointer = (void (*)(GLuint, GLint, GLenum, GLboolean, GLsizei, const void*))load("glVertexAttribPointer");
    glEnableVertexAttribArray = (void (*)(GLuint))load("glEnableVertexAttribArray");
    glDisableVertexAttribArray = (void (*)(GLuint))load("glDisableVertexAttribArray");

    glDrawArrays = (void (*)(GLenum, GLint, GLsizei))load("glDrawArrays");
    glDrawElements = (void (*)(GLenum, GLsizei, GLenum, const void*))load("glDrawElements");

    glGenFramebuffers = (void (*)(GLsizei, GLuint*))load("glGenFramebuffers");
    glDeleteFramebuffers = (void (*)(GLsizei, const GLuint*))load("glDeleteFramebuffers");
    glBindFramebuffer = (void (*)(GLenum, GLuint))load("glBindFramebuffer");
    glFramebufferTexture2D = (void (*)(GLenum, GLenum, GLenum, GLuint, GLint))load("glFramebufferTexture2D");
    glCheckFramebufferStatus = (GLenum (*)(GLenum))load("glCheckFramebufferStatus");

    glGenRenderbuffers = (void (*)(GLsizei, GLuint*))load("glGenRenderbuffers");
    glDeleteRenderbuffers = (void (*)(GLsizei, const GLuint*))load("glDeleteRenderbuffers");
    glBindRenderbuffer = (void (*)(GLenum, GLuint))load("glBindRenderbuffer");
    glRenderbufferStorage = (void (*)(GLenum, GLenum, GLsizei, GLsizei))load("glRenderbufferStorage");
    glFramebufferRenderbuffer = (void (*)(GLenum, GLenum, GLenum, GLuint))load("glFramebufferRenderbuffer");

    return glClear != NULL;
}

#endif /* GLAD_GL_IMPLEMENTATION */

#endif /* GLAD_H */
