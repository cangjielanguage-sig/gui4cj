/**
 * gui4cj - 画布
 * 
 * 本文件定义了画布及画布对象的核心接口。
 */

package gui4cj

import std.collection.*

// ============================================================================
// 画布接口
// ============================================================================

/**
 * 画布接口
 * 
 * 画布是承载所有可视元素的容器。
 */
public interface Canvas {
    /**
     * 获取画布内容
     */
    func content(): ?CanvasObject
    
    /**
     * 设置画布内容
     */
    func setContent(content: CanvasObject): Unit
    
    /**
     * 获取画布尺寸
     */
    func size(): Size
    
    /**
     * 刷新画布
     */
    func refresh(): Unit
    
    /**
     * 刷新指定对象
     */
    func refreshObject(object: CanvasObject): Unit
    
    /**
     * 获取焦点对象
     */
    func focused(): ?CanvasObject
    
    /**
     * 设置焦点对象
     */
    func focus(object: CanvasObject): Unit
    
    /**
     * 取消焦点
     */
    func unfocus(): Unit
}

// ============================================================================
// 画布实现
// ============================================================================

/**
 * 应用程序画布实现
 */
internal class AppCanvas <: Canvas {
    private var _window: ?AppWindow
    private var _content: ?CanvasObject
    private var _size: Size
    private var _focused: ?CanvasObject
    private var _hovered: ?CanvasObject
    private var _mousePos: Position
    
    /**
     * 创建画布（无窗口引用）
     */
    public init() {
        _window = None
        _content = None
        _size = Size(800.0, 600.0)
        _focused = None
        _hovered = None
        _mousePos = Position()
    }
    
    /**
     * 设置关联的窗口
     */
    internal func setWindow(window: AppWindow): Unit {
        _window = Some(window)
    }
    
    public func content(): ?CanvasObject {
        return _content
    }
    
    public func setContent(content: CanvasObject): Unit {
        _content = Some(content)
        
        // 设置位置和尺寸
        content.move(Position(0.0, 0.0))
        content.resize(_size)
    }
    
    public func size(): Size {
        return _size
    }
    
    /**
     * 调整画布大小
     */
    public func resize(size: Size): Unit {
        _size = size
        
        match (_content) {
            case Some(content) =>
                content.resize(size)
            case None => ()
        }
    }
    
    public func refresh(): Unit {
        // 触发重绘
        match (_content) {
            case Some(content) =>
                content.refresh()
            case None => ()
        }
    }
    
    public func refreshObject(object: CanvasObject): Unit {
        object.refresh()
    }
    
    public func focused(): ?CanvasObject {
        return _focused
    }
    
    /**
     * 获取当前鼠标位置
     */
    public func mousePosition(): Position {
        return _mousePos
    }
    
    public func focus(object: CanvasObject): Unit {
        // 取消旧焦点
        match (_focused) {
            case Some(old) =>
                old.refresh()
            case None => ()
        }
        
        // 设置新焦点
        _focused = Some(object)
        object.refresh()
    }
    
    public func unfocus(): Unit {
        match (_focused) {
            case Some(old) =>
                old.refresh()
            case None => ()
        }
        _focused = None
    }
    
    /**
     * 处理鼠标移动
     */
    internal func handleMouseMove(pos: Position): Unit {
        _mousePos = pos
        
        match (_content) {
            case Some(content) =>
                // 查找鼠标下的对象
                let hit = hitTest(content, pos)
                
                // 处理鼠标进入/离开
                if (!isSameObject(hit, _hovered)) {
                    match (_hovered) {
                        case Some(old) =>
                            // 调用mouseOut
                            callMouseOut(old)
                        case None => ()
                    }
                    
                    _hovered = hit
                    
                    match (hit) {
                        case Some(newObj) =>
                            // 调用mouseIn
                            callMouseIn(newObj)
                        case None => ()
                    }
                }
                
                // 发送移动事件
                match (hit) {
                    case Some(obj) =>
                        // 调用mouseMoved
                        callMouseMoved(obj, pos)
                    case None => ()
                }
            case None => ()
        }
    }
    
    /**
     * 处理鼠标按钮
     */
    internal func handleMouseButton(button: MouseButton, pressed: Bool, mods: Int32): Unit {
        match (_content) {
            case Some(content) =>
                let hit = hitTest(content, _mousePos)
                
                match (hit) {
                    case Some(obj) =>
                        if (pressed) {
                            callTapped(obj)
                            callFocus(obj)
                        }
                    case None =>
                        if (pressed) {
                            unfocus()
                        }
                }
            case None => ()
        }
    }
    
    /**
     * 处理滚轮
     */
    internal func handleScroll(xoffset: Float32, yoffset: Float32): Unit {
        match (_content) {
            case Some(content) =>
                let hit = hitTest(content, _mousePos)
                
                match (hit) {
                    case Some(obj) =>
                        callScrolled(obj, xoffset, yoffset)
                    case None => ()
                }
            case None => ()
        }
    }
    
    /**
     * 处理键盘
     */
    internal func handleKey(key: KeyCode, pressed: Bool, mods: Int32): Unit {
        match (_focused) {
            case Some(focused) =>
                // 简化实现：刷新焦点对象
                focused.refresh()
            case None => ()
        }
    }
    
    /**
     * 处理字符输入
     */
    internal func handleChar(codepoint: UInt32): Unit {
        match (_focused) {
            case Some(focused) =>
                // 简化实现
                focused.refresh()
            case None => ()
        }
    }
    
    /**
     * 命中测试
     */
    private func hitTest(object: CanvasObject, pos: Position): ?CanvasObject {
        // 检查是否在对象范围内
        let objPos = object.position()
        let objSize = object.size()
        let rect = Rect(objPos, objSize)
        
        if (!rect.contains(pos)) {
            return None
        }
        
        // 递归检查子对象
        let children = object.objects()
        for (i in (children.size - 1)..=0 : -1) {
            let child = children[i]
            let hit = hitTest(child, pos)
            if (hit.isSome()) {
                return hit
            }
        }
        
        return Some(object)
    }
    
    /**
     * 判断是否是同一个对象
     */
    private func isSameObject(a: ?CanvasObject, b: ?CanvasObject): Bool {
        match ((a, b)) {
            case (Some(_), Some(_)) => true  // 简化比较
            case (None, None) => true
            case _ => false
        }
    }
    
    // ========== 类型安全的事件调用辅助函数 ==========
    
    private func callMouseOut(obj: CanvasObject): Unit {
        if (obj is Hoverable) {
            // 简化实现：直接调用refresh
            obj.refresh()
        }
    }
    
    private func callMouseIn(obj: CanvasObject): Unit {
        if (obj is Hoverable) {
            obj.refresh()
        }
    }
    
    private func callMouseMoved(obj: CanvasObject, pos: Position): Unit {
        match (obj) {
            case hoverable: Hoverable =>
                hoverable.mouseMoved(pos)
            case _ => ()
        }
    }
    
    private func callTapped(obj: CanvasObject): Unit {
        match (obj) {
            case tappable: Tappable =>
                tappable.tapped()
            case _ => ()
        }
    }
    
    private func callFocus(obj: CanvasObject): Unit {
        if (obj is Focusable) {
            _focused = Some(obj)
            obj.refresh()
        }
    }
    
    private func callScrolled(obj: CanvasObject, x: Float32, y: Float32): Unit {
        if (obj is Scrollable) {
            obj.refresh()
        }
    }
    
    private func callKeyDown(obj: CanvasObject, key: KeyCode): Unit {
        if (obj is TypedKey) {
            obj.refresh()
        }
    }
    
    private func callKeyUp(obj: CanvasObject, key: KeyCode): Unit {
        if (obj is TypedKey) {
            obj.refresh()
        }
    }
    
    private func callTypedRune(obj: CanvasObject, codepoint: UInt32): Unit {
        if (obj is TypedRune) {
            obj.refresh()
        }
    }
}

// ============================================================================
// 画布对象接口
// ============================================================================

/**
 * 画布对象接口
 * 
 * 所有可在画布上显示的对象都需要实现此接口。
 */
public interface CanvasObject {
    /**
     * 获取最小尺寸
     */
    func minSize(): Size
    
    /**
     * 获取当前尺寸
     */
    func size(): Size
    
    /**
     * 调整尺寸
     */
    func resize(size: Size): Unit
    
    /**
     * 获取位置
     */
    func position(): Position
    
    /**
     * 移动位置
     */
    func move(position: Position): Unit
    
    /**
     * 是否可见
     */
    func visible(): Bool
    
    /**
     * 设置可见性
     */
    func setVisible(visible: Bool): Unit
    
    /**
     * 显示
     */
    func show(): Unit
    
    /**
     * 隐藏
     */
    func hide(): Unit
    
    /**
     * 刷新
     */
    func refresh(): Unit
    
    /**
     * 渲染对象
     */
    func render(painter: Painter, bounds: Rect): Unit
    
    /**
     * 获取子对象
     */
    func objects(): ArrayList<CanvasObject>
}

// ============================================================================
// 可交互接口
// ============================================================================

/**
 * 可获得焦点的对象
 */
public interface Focusable {
    /**
     * 获得焦点时调用
     */
    func focusGained(): Unit
    
    /**
     * 失去焦点时调用
     */
    func focusLost(): Unit
}

/**
 * 可点击的对象
 */
public interface Tappable {
    /**
     * 被点击时调用
     */
    func tapped(): Unit
}

/**
 * 可悬停的对象
 */
public interface Hoverable {
    /**
     * 鼠标进入时调用
     */
    func mouseIn(): Unit
    
    /**
     * 鼠标离开时调用
     */
    func mouseOut(): Unit
    
    /**
     * 鼠标移动时调用
     */
    func mouseMoved(pos: Position): Unit
}

/**
 * 可滚动的对象
 */
public interface Scrollable {
    /**
     * 滚动时调用
     */
    func scrolled(xoffset: Float32, yoffset: Float32): Unit
}

/**
 * 可接收按键的对象
 */
public interface TypedKey {
    /**
     * 按键按下
     */
    func keyDown(key: KeyCode): Unit
    
    /**
     * 按键释放
     */
    func keyUp(key: KeyCode): Unit
}

/**
 * 可接收字符输入的对象
 */
public interface TypedRune {
    /**
     * 输入字符
     */
    func typedRune(r: Rune): Unit
}

/**
 * 可拖拽的对象
 */
public interface Draggable {
    /**
     * 开始拖拽
     */
    func dragStart(): Unit
    
    /**
     * 拖拽中
     */
    func dragged(pos: Position): Unit
    
    /**
     * 结束拖拽
     */
    func dragEnd(): Unit
}

// ============================================================================
// 基础画布对象
// ============================================================================

/**
 * 基础画布对象
 * 
 * 提供画布对象的基本实现。
 */
public open class BaseObject <: CanvasObject {
    protected var _size: Size
    protected var _position: Position
    protected var _minSize: Size
    protected var _visible: Bool
    protected var _objects: ArrayList<CanvasObject>
    
    /**
     * 创建基础对象
     */
    public init() {
        _size = Size()
        _position = Position()
        _minSize = Size(1.0, 1.0)
        _visible = true
        _objects = ArrayList<CanvasObject>()
    }
    
    public open func minSize(): Size {
        return _minSize
    }
    
    public func size(): Size {
        return _size
    }
    
    public open func resize(size: Size): Unit {
        _size = size
    }
    
    public func position(): Position {
        return _position
    }
    
    public func move(position: Position): Unit {
        _position = position
    }
    
    public func visible(): Bool {
        return _visible
    }
    
    public func setVisible(visible: Bool): Unit {
        _visible = visible
    }
    
    public open func show(): Unit {
        _visible = true
    }
    
    public open func hide(): Unit {
        _visible = false
    }
    
    public func refresh(): Unit {
        // 默认实现：什么都不做
    }
    
    public open func render(painter: Painter, bounds: Rect): Unit {
        if (!_visible) {
            return
        }
        
        // 渲染子对象
        for (child in _objects) {
            let childPos = child.position()
            let childSize = child.size()
            let childBounds = Rect(
                bounds.x + childPos.x,
                bounds.y + childPos.y,
                childSize.width,
                childSize.height
            )
            child.render(painter, childBounds)
        }
    }
    
    public func objects(): ArrayList<CanvasObject> {
        return _objects
    }
    
    /**
     * 添加子对象
     */
    public open func addChild(child: CanvasObject): Unit {
        _objects.add(child)
    }
    
    /**
     * 移除子对象
     */
    public open func removeChild(child: CanvasObject): Unit {
        // 简化实现：移除第一个对象
        if (!_objects.isEmpty()) {
            _objects.remove(0..1)
        }
    }
    
    /**
     * 清除所有子对象
     */
    public func clearChildren(): Unit {
        _objects.clear()
    }
}
