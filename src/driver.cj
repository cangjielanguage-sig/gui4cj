/**
 * gui4cj - 驱动层
 * 
 * 本文件定义了图形驱动接口和OpenGL实现。
 * 驱动层是内部实现，用户不应直接调用。
 */

package gui4cj

import std.sync.*
import std.collection.*

// ============================================================================
// 驱动接口
// ============================================================================

/**
 * 图形驱动接口
 * 
 * 驱动层负责与操作系统和图形API交互。
 */
internal interface Driver {
    /**
     * 运行主循环
     * 
     * @param app 应用程序实例
     */
    func run(app: App): Unit
    
    /**
     * 停止驱动
     */
    func stop(): Unit
    
    /**
     * 获取当前时间（秒）
     */
    func currentTime(): Float64
    
    /**
     * 获取主显示器尺寸
     */
    func screenSize(): Size
}

// ============================================================================
// OpenGL驱动实现
// ============================================================================

/**
 * OpenGL图形驱动
 * 
 * 使用OpenGL进行渲染的驱动实现。
 */
internal class GLDriver <: Driver {
    private var _running: Bool
    private var _initialized: Bool
    
    /**
     * 创建OpenGL驱动
     */
    public init() {
        _running = false
        _initialized = false
    }
    
    /**
     * 运行主循环
     */
    public func run(app: App): Unit {
        // 初始化原生库（如果还没有初始化）
        if (!_initialized) {
            let success = unsafe { gui4cj_init() }
            if (!success) {
                return
            }
            _initialized = true
        }
        
        _running = true
        
        // 主循环
        while (_running) {
            // 轮询事件
            unsafe {
                gui4cj_poll_events()
            }
            
            // 获取窗口列表
            let currentWindows = app.windows()
            
            if (currentWindows.isEmpty()) {
                _running = false
                break
            }
            
            // 收集需要关闭的窗口（避免在遍历时修改列表）
            var windowsToClose = ArrayList<AppWindow>()
            var allClosed = true
            
            for (w in currentWindows) {
                match (w) {
                    case appWindow: AppWindow =>
                        let nativeWindow = appWindow.nativeWindow()
                        if (!nativeWindow.isNull()) {
                            let shouldClose = unsafe { gui4cj_window_should_close(nativeWindow) }
                            if (shouldClose) {
                                windowsToClose.add(appWindow)
                            } else {
                                allClosed = false
                                renderWindow(appWindow)
                            }
                        }
                    case _ => ()
                }
            }
            
            // 在遍历结束后处理需要关闭的窗口
            for (window in windowsToClose) {
                window.close()
            }
            
            if (allClosed) {
                _running = false
            }
        }
        
        // 清理
        unsafe {
            gui4cj_terminate()
        }
    }
    
    /**
     * 停止驱动
     */
    public func stop(): Unit {
        _running = false
    }
    
    /**
     * 获取当前时间
     */
    public func currentTime(): Float64 {
        return unsafe { gui4cj_get_time() }
    }
    
    /**
     * 获取屏幕尺寸
     */
    public func screenSize(): Size {
        // TODO: 从原生层获取屏幕尺寸
        return Size(1920.0, 1080.0)
    }
    
    /**
     * 渲染窗口
     */
    private func renderWindow(window: AppWindow): Unit {
        let nativeWindow = window.nativeWindow()
        if (nativeWindow.isNull()) {
            return
        }
        
        // 设为当前上下文
        unsafe {
            gui4cj_window_make_current(nativeWindow)
        }
        
        // 获取窗口大小
        var w: Int32 = 0
        var h: Int32 = 0
        unsafe {
            gui4cj_window_get_size(nativeWindow, CPointer<Int32>(inout w), CPointer<Int32>(inout h))
        }
        
        let size = Size(Float32(w), Float32(h))
        
        // 设置视口
        unsafe {
            gui4cj_viewport(0, 0, w, h)
        }
        
        // 获取主题背景色
        let theme = currentTheme()
        let bgColor = theme.backgroundColor()
        unsafe {
            gui4cj_clear(bgColor.r, bgColor.g, bgColor.b, bgColor.a)
        }
        
        // 渲染内容
        match (window.content()) {
            case Some(content) =>
                // 先调整内容大小以触发布局计算
                content.resize(size)
                
                let painter = GLPainter()
                let bounds = Rect(0.0, 0.0, size.width, size.height)
                content.render(painter, bounds)
            case None => ()
        }
        
        // 交换缓冲区
        unsafe {
            gui4cj_window_swap_buffers(nativeWindow)
        }
    }
}

// ============================================================================
// OpenGL绘制器
// ============================================================================

/**
 * OpenGL绘制器
 * 
 * 使用OpenGL进行实际绘制操作。
 */
internal class GLPainter <: Painter {
    /**
     * 创建OpenGL绘制器
     */
    public init() {}
    
    /**
     * 绘制填充矩形
     */
    public func fillRect(rect: Rect, color: Color): Unit {
        unsafe {
            gui4cj_draw_rect(rect.x, rect.y, rect.width, rect.height, color.toNative())
        }
    }
    
    /**
     * 绘制矩形边框
     */
    public func strokeRect(rect: Rect, color: Color, thickness: Float32): Unit {
        unsafe {
            gui4cj_draw_rect_outline(rect.x, rect.y, rect.width, rect.height, thickness, color.toNative())
        }
    }
    
    /**
     * 绘制圆角矩形
     */
    public func fillRoundedRect(rect: Rect, radius: Float32, color: Color): Unit {
        unsafe {
            gui4cj_draw_rounded_rect(rect.x, rect.y, rect.width, rect.height, radius, color.toNative())
        }
    }
    
    /**
     * 绘制填充圆
     */
    public func fillCircle(center: Position, radius: Float32, color: Color): Unit {
        unsafe {
            gui4cj_draw_circle(center.x, center.y, radius, color.toNative())
        }
    }
    
    /**
     * 绘制圆形边框
     */
    public func strokeCircle(center: Position, radius: Float32, color: Color, thickness: Float32): Unit {
        unsafe {
            gui4cj_draw_circle_outline(center.x, center.y, radius, thickness, color.toNative())
        }
    }
    
    /**
     * 绘制直线
     */
    public func drawLine(start: Position, end: Position, color: Color, thickness: Float32): Unit {
        unsafe {
            gui4cj_draw_line(start.x, start.y, end.x, end.y, thickness, color.toNative())
        }
    }
    
    /**
     * 绘制文本
     */
    public func drawText(text: String, position: Position, color: Color): Unit {
        unsafe {
            gui4cj_draw_text(toCString(text), position.x, position.y, color.toNative())
        }
    }
    
    /**
     * 测量文本尺寸
     */
    public func measureText(text: String): Size {
        var width: Float32 = 0.0
        var height: Float32 = 0.0
        unsafe {
            gui4cj_measure_text(toCString(text), CPointer<Float32>(inout width), CPointer<Float32>(inout height))
        }
        return Size(width, height)
    }
    
    /**
     * 绘制纹理
     */
    public func drawTexture(texture: Texture, rect: Rect): Unit {
        unsafe {
            gui4cj_draw_texture(rect.x, rect.y, rect.width, rect.height, 
                               texture.nativeTexture(), Colors.white.toNative())
        }
    }
    
    /**
     * 绘制带色调的纹理
     */
    public func drawTextureTinted(texture: Texture, rect: Rect, tint: Color): Unit {
        unsafe {
            gui4cj_draw_texture(rect.x, rect.y, rect.width, rect.height,
                               texture.nativeTexture(), tint.toNative())
        }
    }
    
    /**
     * 设置裁剪区域
     */
    public func setClipRect(rect: Rect): Unit {
        unsafe {
            gui4cj_enable_scissor()
            gui4cj_scissor(Int32(rect.x), Int32(rect.y), Int32(rect.width), Int32(rect.height))
        }
    }
    
    /**
     * 清除裁剪区域
     */
    public func clearClipRect(): Unit {
        unsafe {
            gui4cj_disable_scissor()
        }
    }
}

// ============================================================================
// 绘制器接口
// ============================================================================

/**
 * 绘制器接口
 * 
 * 定义了所有绘图操作的抽象接口。
 */
public interface Painter {
    /**
     * 绘制填充矩形
     */
    func fillRect(rect: Rect, color: Color): Unit
    
    /**
     * 绘制矩形边框
     */
    func strokeRect(rect: Rect, color: Color, thickness: Float32): Unit
    
    /**
     * 绘制圆角矩形
     */
    func fillRoundedRect(rect: Rect, radius: Float32, color: Color): Unit
    
    /**
     * 绘制填充圆
     */
    func fillCircle(center: Position, radius: Float32, color: Color): Unit
    
    /**
     * 绘制圆形边框
     */
    func strokeCircle(center: Position, radius: Float32, color: Color, thickness: Float32): Unit
    
    /**
     * 绘制直线
     */
    func drawLine(start: Position, end: Position, color: Color, thickness: Float32): Unit
    
    /**
     * 绘制文本
     */
    func drawText(text: String, position: Position, color: Color): Unit
    
    /**
     * 测量文本尺寸
     */
    func measureText(text: String): Size
    
    /**
     * 绘制纹理
     */
    func drawTexture(texture: Texture, rect: Rect): Unit
    
    /**
     * 绘制带色调的纹理
     */
    func drawTextureTinted(texture: Texture, rect: Rect, tint: Color): Unit
    
    /**
     * 设置裁剪区域
     */
    func setClipRect(rect: Rect): Unit
    
    /**
     * 清除裁剪区域
     */
    func clearClipRect(): Unit
}

// ============================================================================
// 全局驱动实例
// ============================================================================

internal var _currentDriver: GLDriver = GLDriver()

internal func currentDriver(): GLDriver {
    return _currentDriver
}
