/**
 * gui4cj - Native Bindings
 * 
 * 本文件包含与C原生层的FFI绑定，仅供内部使用。
 * 用户不应直接调用这些接口。
 */

package gui4cj

// ============================================================================
// 类型定义
// ============================================================================

/**
 * 窗口句柄类型
 */
internal type NativeWindow = CPointer<Unit>

/**
 * 纹理句柄类型
 */
internal type NativeTexture = UInt32

/**
 * 着色器句柄类型
 */
internal type NativeShader = UInt32

/**
 * VAO句柄类型
 */
internal type NativeVAO = UInt32

/**
 * VBO句柄类型
 */
internal type NativeVBO = UInt32

// ============================================================================
// C结构体映射
// ============================================================================

/**
 * 颜色结构 (RGBA)
 */
@C
internal struct NativeColor {
    var r: Float32
    var g: Float32
    var b: Float32
    var a: Float32
    
    public init() {
        r = 0.0
        g = 0.0
        b = 0.0
        a = 1.0
    }
    
    public init(r: Float32, g: Float32, b: Float32, a: Float32) {
        this.r = r
        this.g = g
        this.b = b
        this.a = a
    }
}

// ============================================================================
// 回调函数类型
// ============================================================================

internal type MouseCallbackFunc = CFunc<(NativeWindow, Float32, Float32) -> Unit>
internal type MouseButtonCallbackFunc = CFunc<(NativeWindow, Int32, Int32, Int32) -> Unit>
internal type ScrollCallbackFunc = CFunc<(NativeWindow, Float32, Float32) -> Unit>
internal type KeyCallbackFunc = CFunc<(NativeWindow, Int32, Int32, Int32, Int32) -> Unit>
internal type CharCallbackFunc = CFunc<(NativeWindow, UInt32) -> Unit>
internal type ResizeCallbackFunc = CFunc<(NativeWindow, Int32, Int32) -> Unit>
internal type CloseCallbackFunc = CFunc<(NativeWindow) -> Unit>

// ============================================================================
// FFI外部函数声明 - 初始化和终止
// ============================================================================

@C
foreign func gui4cj_init(): Bool

@C
foreign func gui4cj_terminate(): Unit

@C
foreign func gui4cj_get_error(): CPointer<UInt8>

@C
foreign func gui4cj_poll_events(): Unit

@C
foreign func gui4cj_get_time(): Float64

// ============================================================================
// FFI外部函数声明 - 窗口管理
// ============================================================================

@C
foreign func gui4cj_window_hint_resizable(resizable: Bool): Unit

@C
foreign func gui4cj_window_create(width: Int32, height: Int32, title: CPointer<UInt8>): NativeWindow

@C
foreign func gui4cj_window_destroy(window: NativeWindow): Unit

@C
foreign func gui4cj_window_should_close(window: NativeWindow): Bool

@C
foreign func gui4cj_window_set_should_close(window: NativeWindow, value: Bool): Unit

@C
foreign func gui4cj_window_make_current(window: NativeWindow): Unit

@C
foreign func gui4cj_window_swap_buffers(window: NativeWindow): Unit

@C
foreign func gui4cj_window_get_size(window: NativeWindow, width: CPointer<Int32>, height: CPointer<Int32>): Unit

@C
foreign func gui4cj_window_set_size(window: NativeWindow, width: Int32, height: Int32): Unit

@C
foreign func gui4cj_window_set_title(window: NativeWindow, title: CPointer<UInt8>): Unit

@C
foreign func gui4cj_window_set_position(window: NativeWindow, x: Int32, y: Int32): Unit

@C
foreign func gui4cj_window_set_pos(window: NativeWindow, x: Int32, y: Int32): Unit

@C
foreign func gui4cj_window_show(window: NativeWindow): Unit

@C
foreign func gui4cj_window_hide(window: NativeWindow): Unit

@C
foreign func gui4cj_window_set_fullscreen(window: NativeWindow, fullscreen: Bool): Unit

@C
foreign func gui4cj_window_set_resizable(window: NativeWindow, resizable: Bool): Unit

@C
foreign func gui4cj_window_set_size_limits(window: NativeWindow, minWidth: Int32, minHeight: Int32, maxWidth: Int32, maxHeight: Int32): Unit

@C
foreign func gui4cj_get_primary_monitor_size(width: CPointer<Int32>, height: CPointer<Int32>): Unit

// ============================================================================
// FFI外部函数声明 - 窗口回调
// ============================================================================

@C
foreign func gui4cj_window_set_mouse_callback(window: NativeWindow, callback: MouseCallbackFunc): Unit

@C
foreign func gui4cj_window_set_mouse_button_callback(window: NativeWindow, callback: MouseButtonCallbackFunc): Unit

@C
foreign func gui4cj_set_mouse_callback(window: NativeWindow, callback: MouseCallbackFunc): Unit

@C
foreign func gui4cj_set_mouse_button_callback(window: NativeWindow, callback: MouseButtonCallbackFunc): Unit

@C
foreign func gui4cj_set_scroll_callback(window: NativeWindow, callback: ScrollCallbackFunc): Unit

@C
foreign func gui4cj_set_key_callback(window: NativeWindow, callback: KeyCallbackFunc): Unit

@C
foreign func gui4cj_set_char_callback(window: NativeWindow, callback: CharCallbackFunc): Unit

@C
foreign func gui4cj_set_resize_callback(window: NativeWindow, callback: ResizeCallbackFunc): Unit

@C
foreign func gui4cj_set_close_callback(window: NativeWindow, callback: CloseCallbackFunc): Unit

@C
foreign func gui4cj_window_set_scroll_callback(window: NativeWindow, callback: ScrollCallbackFunc): Unit

@C
foreign func gui4cj_window_set_key_callback(window: NativeWindow, callback: KeyCallbackFunc): Unit

@C
foreign func gui4cj_window_set_char_callback(window: NativeWindow, callback: CharCallbackFunc): Unit

@C
foreign func gui4cj_window_set_resize_callback(window: NativeWindow, callback: ResizeCallbackFunc): Unit

@C
foreign func gui4cj_window_set_close_callback(window: NativeWindow, callback: CloseCallbackFunc): Unit

// ============================================================================
// FFI外部函数声明 - 绘图
// ============================================================================

@C
foreign func gui4cj_viewport(x: Int32, y: Int32, width: Int32, height: Int32): Unit

@C
foreign func gui4cj_enable_blend(): Unit

@C
foreign func gui4cj_disable_blend(): Unit

@C
foreign func gui4cj_clear(r: Float32, g: Float32, b: Float32, a: Float32): Unit

@C
foreign func gui4cj_draw_rect(x: Float32, y: Float32, width: Float32, height: Float32, color: NativeColor): Unit

@C
foreign func gui4cj_draw_rect_outline(x: Float32, y: Float32, width: Float32, height: Float32, thickness: Float32, color: NativeColor): Unit

@C
foreign func gui4cj_draw_rounded_rect(x: Float32, y: Float32, width: Float32, height: Float32, radius: Float32, color: NativeColor): Unit

@C
foreign func gui4cj_draw_circle(cx: Float32, cy: Float32, radius: Float32, color: NativeColor): Unit

@C
foreign func gui4cj_draw_circle_outline(cx: Float32, cy: Float32, radius: Float32, thickness: Float32, color: NativeColor): Unit

@C
foreign func gui4cj_draw_line(x1: Float32, y1: Float32, x2: Float32, y2: Float32, thickness: Float32, color: NativeColor): Unit

// ============================================================================
// FFI外部函数声明 - 文本渲染
// ============================================================================

@C
foreign func gui4cj_font_init(font_path: CPointer<UInt8>, font_size: Float32): Bool

@C
foreign func gui4cj_font_destroy(): Unit

@C
foreign func gui4cj_font_set_size(size: Float32): Unit

@C
foreign func gui4cj_draw_text(text: CPointer<UInt8>, x: Float32, y: Float32, color: NativeColor): Unit

@C
foreign func gui4cj_measure_text(text: CPointer<UInt8>, width: CPointer<Float32>, height: CPointer<Float32>): Unit

// ============================================================================
// FFI外部函数声明 - 纹理
// ============================================================================

@C
foreign func gui4cj_texture_create(width: Int32, height: Int32, data: CPointer<UInt8>): NativeTexture

@C
foreign func gui4cj_texture_load(path: CPointer<UInt8>, width: CPointer<Int32>, height: CPointer<Int32>): NativeTexture

@C
foreign func gui4cj_texture_destroy(texture: NativeTexture): Unit

@C
foreign func gui4cj_draw_texture(x: Float32, y: Float32, width: Float32, height: Float32, texture: NativeTexture, tint: NativeColor): Unit

// ============================================================================
// FFI外部函数声明 - 裁剪
// ============================================================================

@C
foreign func gui4cj_enable_scissor(): Unit

@C
foreign func gui4cj_disable_scissor(): Unit

@C
foreign func gui4cj_scissor(x: Int32, y: Int32, width: Int32, height: Int32): Unit

// ============================================================================
// 辅助函数
// ============================================================================

/**
 * 将 String 转换为 C 字符串指针
 */
internal func toCString(str: String): CPointer<UInt8> {
    return unsafe { LibC.mallocCString(str).getChars() }
}

/**
 * 将 C 字符串指针转换为 String
 */
internal func fromCString(ptr: CPointer<UInt8>): String {
    if (ptr.isNull()) {
        return ""
    }
    return unsafe { CString(ptr).toString() }
}

// ============================================================================
// 纹理类
// ============================================================================

/**
 * 纹理类
 */
public class Texture {
    private var _id: NativeTexture
    private var _width: Int32
    private var _height: Int32
    
    /**
     * 从文件加载纹理
     */
    public init(path: String) {
        unsafe {
            var w: Int32 = 0
            var h: Int32 = 0
            _id = gui4cj_texture_load(toCString(path), CPointer<Int32>(inout w), CPointer<Int32>(inout h))
            _width = w
            _height = h
        }
    }
    
    /**
     * 从像素数据创建纹理
     */
    public init(width: Int32, height: Int32, data: Array<UInt8>) {
        // 暂时不支持从像素数据创建纹理
        _id = 0
        _width = width
        _height = height
    }
    
    public func nativeTexture(): NativeTexture {
        return _id
    }
    
    public func width(): Int32 {
        return _width
    }
    
    public func height(): Int32 {
        return _height
    }
    
    public func size(): Size {
        return Size(Float32(_width), Float32(_height))
    }
    
    public func destroy(): Unit {
        unsafe {
            gui4cj_texture_destroy(_id)
            _id = 0
        }
    }
}

// ============================================================================
// 常量定义
// ============================================================================

/* 鼠标按钮 */
internal let MOUSE_BUTTON_LEFT: Int32 = 0
internal let MOUSE_BUTTON_RIGHT: Int32 = 1
internal let MOUSE_BUTTON_MIDDLE: Int32 = 2

/* 动作 */
internal let ACTION_RELEASE: Int32 = 0
internal let ACTION_PRESS: Int32 = 1
internal let ACTION_REPEAT: Int32 = 2

/* 修饰键 */
internal let MOD_SHIFT: Int32 = 0x0001
internal let MOD_CONTROL: Int32 = 0x0002
internal let MOD_ALT: Int32 = 0x0004
internal let MOD_SUPER: Int32 = 0x0008
