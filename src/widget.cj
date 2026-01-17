/**
 * gui4cj - 组件基类
 * 
 * 本文件定义了所有UI组件的基类Widget。
 */

package gui4cj

import std.collection.*

// ============================================================================
// Widget基类
// ============================================================================

/**
 * Widget组件基类
 * 
 * 所有UI组件都应继承此类。Widget封装了行为和状态，
 * 而将渲染细节交给渲染器处理。
 */
public open class Widget <: BaseObject & Tappable & Hoverable & Focusable {
    protected var _disabled: Bool
    protected var _hovered: Bool
    protected var _focused: Bool
    protected var _hidden: Bool
    protected var _theme: Theme
    protected var _renderer: ?WidgetRenderer
    
    /**
     * 创建组件
     */
    public init() {
        super()
        _disabled = false
        _hovered = false
        _focused = false
        _hidden = false
        _theme = DefaultTheme()
        _renderer = None
    }
    
    /**
     * 获取是否禁用
     */
    public func disabled(): Bool {
        return _disabled
    }
    
    /**
     * 设置是否禁用
     */
    public func setDisabled(disabled: Bool): Unit {
        _disabled = disabled
        refresh()
    }
    
    /**
     * 启用组件
     */
    public func enable(): Unit {
        setDisabled(false)
    }
    
    /**
     * 禁用组件
     */
    public func disable(): Unit {
        setDisabled(true)
    }
    
    /**
     * 获取是否悬停
     */
    public func hovered(): Bool {
        return _hovered
    }
    
    /**
     * 获取是否获得焦点
     */
    public func focused(): Bool {
        return _focused
    }
    
    /**
     * 获取主题
     */
    public func theme(): Theme {
        return _theme
    }
    
    /**
     * 设置主题
     */
    public func setTheme(theme: Theme): Unit {
        _theme = theme
        refresh()
    }
    
    /**
     * 创建渲染器
     * 
     * 子类应重写此方法以提供自定义渲染器。
     */
    public open func createRenderer(): WidgetRenderer {
        return DefaultWidgetRenderer(this)
    }
    
    /**
     * 获取渲染器
     */
    public func renderer(): WidgetRenderer {
        match (_renderer) {
            case Some(r) => return r
            case None =>
                let r = createRenderer()
                _renderer = Some(r)
                return r
        }
    }
    
    // ========== Tappable接口实现 ==========
    
    public open func tapped(): Unit {
        // 默认实现：什么都不做
    }
    
    // ========== Hoverable接口实现 ==========
    
    public func mouseIn(): Unit {
        if (!_disabled) {
            _hovered = true
            refresh()
        }
    }
    
    public func mouseOut(): Unit {
        _hovered = false
        refresh()
    }
    
    public func mouseMoved(pos: Position): Unit {
        // 默认实现：什么都不做
    }
    
    // ========== Focusable接口实现 ==========
    
    public func focusGained(): Unit {
        _focused = true
        refresh()
    }
    
    public func focusLost(): Unit {
        _focused = false
        refresh()
    }
    
    // ========== CanvasObject重写 ==========
    
    public override func render(painter: Painter, bounds: Rect): Unit {
        if (!visible()) {
            return
        }
        
        // 使用渲染器渲染
        let r = renderer()
        r.render(painter, bounds)
    }
    
    public override func minSize(): Size {
        return renderer().minSize()
    }
}

// ============================================================================
// 组件渲染器接口
// ============================================================================

/**
 * 组件渲染器接口
 * 
 * 负责组件的实际渲染工作。
 */
public interface WidgetRenderer {
    /**
     * 获取最小尺寸
     */
    func minSize(): Size
    
    /**
     * 布局
     */
    func layout(size: Size): Unit
    
    /**
     * 渲染
     */
    func render(painter: Painter, bounds: Rect): Unit
    
    /**
     * 刷新
     */
    func refresh(): Unit
    
    /**
     * 销毁
     */
    func destroy(): Unit
    
    /**
     * 获取对象
     */
    func objects(): ArrayList<CanvasObject>
}

/**
 * 默认组件渲染器
 */
internal class DefaultWidgetRenderer <: WidgetRenderer {
    private var _widget: Widget
    
    public init(widget: Widget) {
        _widget = widget
    }
    
    public func minSize(): Size {
        return Size(1.0, 1.0)
    }
    
    public func layout(size: Size): Unit {
        // 默认实现：什么都不做
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        // 默认实现：什么都不做
    }
    
    public func refresh(): Unit {
        // 默认实现：什么都不做
    }
    
    public func destroy(): Unit {
        // 默认实现：什么都不做
    }
    
    public func objects(): ArrayList<CanvasObject> {
        return ArrayList<CanvasObject>()
    }
}

// ============================================================================
// 简单渲染器
// ============================================================================

/**
 * 简单渲染器
 * 
 * 用于只包含单个CanvasObject的简单组件。
 */
public class SimpleRenderer <: WidgetRenderer {
    private var _object: CanvasObject
    
    /**
     * 创建简单渲染器
     * 
     * @param object 要渲染的对象
     */
    public init(object: CanvasObject) {
        _object = object
    }
    
    public func minSize(): Size {
        return _object.minSize()
    }
    
    public func layout(size: Size): Unit {
        _object.resize(size)
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        _object.render(painter, bounds)
    }
    
    public func refresh(): Unit {
        _object.refresh()
    }
    
    public func destroy(): Unit {
        // 什么都不做
    }
    
    public func objects(): ArrayList<CanvasObject> {
        let list = ArrayList<CanvasObject>()
        list.add(_object)
        return list
    }
}

// ============================================================================
// 可扩展组件
// ============================================================================

/**
 * 水平扩展策略
 */
public enum HorizontalExpand {
    /**
     * 不扩展
     */
    None
    
    /**
     * 填充可用空间
     */
    | Fill
}

/**
 * 垂直扩展策略
 */
public enum VerticalExpand {
    /**
     * 不扩展
     */
    None
    
    /**
     * 填充可用空间
     */
    | Fill
}
