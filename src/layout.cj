/**
 * gui4cj - 布局系统
 * 
 * 本文件定义了各种布局容器组件。
 */

package gui4cj

import std.collection.*

// ============================================================================
// 布局接口
// ============================================================================

/**
 * 布局接口
 * 
 * 定义布局算法。
 */
public interface Layout {
    /**
     * 计算布局所需的最小尺寸
     * 
     * @param objects 子对象列表
     * @return 最小尺寸
     */
    func minSize(objects: ArrayList<CanvasObject>): Size
    
    /**
     * 执行布局
     * 
     * @param objects 子对象列表
     * @param size 可用空间
     */
    func layout(objects: ArrayList<CanvasObject>, size: Size): Unit
}

// ============================================================================
// 容器基类
// ============================================================================

/**
 * 容器基类
 * 
 * 可以包含多个子组件的容器。
 */
public open class Container <: BaseObject {
    protected var _layout: Layout
    protected var _padding: Insets
    
    /**
     * 创建容器
     */
    public init() {
        super()
        _layout = BoxLayout(Orientation.Vertical)
        _padding = Insets()
    }
    
    /**
     * 创建带布局的容器
     * 
     * @param layout 布局对象
     */
    public init(layout: Layout) {
        super()
        _layout = layout
        _padding = Insets()
    }
    
    /**
     * 获取布局
     */
    public func layout(): Layout {
        return _layout
    }
    
    /**
     * 设置布局
     */
    public func setLayout(layout: Layout): Unit {
        _layout = layout
        doLayout()
    }
    
    /**
     * 获取内边距
     */
    public func padding(): Insets {
        return _padding
    }
    
    /**
     * 设置内边距
     */
    public func setPadding(padding: Insets): Unit {
        _padding = padding
        doLayout()
    }
    
    /**
     * 设置统一内边距
     */
    public func setPaddingAll(value: Float32): Unit {
        _padding = Insets(value, value, value, value)
        doLayout()
    }
    
    /**
     * 添加子组件
     */
    public override func addChild(child: CanvasObject): Unit {
        super.addChild(child)
        doLayout()
    }
    
    /**
     * 移除子组件
     */
    public override func removeChild(child: CanvasObject): Unit {
        super.removeChild(child)
        doLayout()
    }
    
    /**
     * 执行布局
     */
    public func doLayout(): Unit {
        let availableSize = Size(
            _size.width - _padding.horizontal,
            _size.height - _padding.vertical
        )
        _layout.layout(_objects, availableSize)
        
        // 调整子对象位置以考虑内边距
        for (child in _objects) {
            let pos = child.position()
            child.move(Position(pos.x + _padding.left, pos.y + _padding.top))
        }
    }
    
    public override func resize(size: Size): Unit {
        super.resize(size)
        doLayout()
    }
    
    public override func minSize(): Size {
        let contentSize = _layout.minSize(_objects)
        return Size(
            contentSize.width + _padding.horizontal,
            contentSize.height + _padding.vertical
        )
    }
    
    public open override func render(painter: Painter, bounds: Rect): Unit {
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
}

// ============================================================================
// Box布局
// ============================================================================

/**
 * 盒子布局
 * 
 * 将子组件按水平或垂直方向排列。
 */
public class BoxLayout <: Layout {
    private var _orientation: Orientation
    private var _spacing: Float32
    
    /**
     * 创建盒子布局
     * 
     * @param orientation 方向
     */
    public init(orientation: Orientation) {
        _orientation = orientation
        _spacing = 8.0
    }
    
    /**
     * 创建带间距的盒子布局
     * 
     * @param orientation 方向
     * @param spacing 间距
     */
    public init(orientation: Orientation, spacing: Float32) {
        _orientation = orientation
        _spacing = spacing
    }
    
    /**
     * 获取方向
     */
    public func orientation(): Orientation {
        return _orientation
    }
    
    /**
     * 设置方向
     */
    public func setOrientation(orientation: Orientation): Unit {
        _orientation = orientation
    }
    
    /**
     * 获取间距
     */
    public func spacing(): Float32 {
        return _spacing
    }
    
    /**
     * 设置间距
     */
    public func setSpacing(spacing: Float32): Unit {
        _spacing = spacing
    }
    
    public func minSize(objects: ArrayList<CanvasObject>): Size {
        var width: Float32 = 0.0
        var height: Float32 = 0.0
        
        for (i in 0..(objects.size)) {
            let child = objects[i]
            let childMin = child.minSize()
            
            match (_orientation) {
                case Orientation.Horizontal =>
                    width += childMin.width
                    if (i > 0) {
                        width += _spacing
                    }
                    if (childMin.height > height) {
                        height = childMin.height
                    }
                case Orientation.Vertical =>
                    height += childMin.height
                    if (i > 0) {
                        height += _spacing
                    }
                    if (childMin.width > width) {
                        width = childMin.width
                    }
            }
        }
        
        return Size(width, height)
    }
    
    public func layout(objects: ArrayList<CanvasObject>, size: Size): Unit {
        if (objects.isEmpty()) {
            return
        }
        
        var pos: Float32 = 0.0
        
        for (i in 0..(objects.size)) {
            let child = objects[i]
            let childMin = child.minSize()
            
            match (_orientation) {
                case Orientation.Horizontal =>
                    child.move(Position(pos, 0.0))
                    child.resize(Size(childMin.width, size.height))
                    pos += childMin.width + _spacing
                case Orientation.Vertical =>
                    child.move(Position(0.0, pos))
                    child.resize(Size(size.width, childMin.height))
                    pos += childMin.height + _spacing
            }
        }
    }
}

/**
 * 水平盒子容器
 */
public class HBox <: Container {
    /**
     * 创建水平盒子
     */
    public init() {
        super(BoxLayout(Orientation.Horizontal))
    }
    
    /**
     * 创建带子组件的水平盒子
     * 
     * @param children 子组件列表
     */
    public init(children: Array<CanvasObject>) {
        super(BoxLayout(Orientation.Horizontal))
        for (child in children) {
            addChild(child)
        }
    }
}

/**
 * 垂直盒子容器
 */
public class VBox <: Container {
    /**
     * 创建垂直盒子
     */
    public init() {
        super(BoxLayout(Orientation.Vertical))
    }
    
    /**
     * 创建带子组件的垂直盒子
     * 
     * @param children 子组件列表
     */
    public init(children: Array<CanvasObject>) {
        super(BoxLayout(Orientation.Vertical))
        for (child in children) {
            addChild(child)
        }
    }
}

// ============================================================================
// 网格布局
// ============================================================================

/**
 * 网格布局
 * 
 * 将子组件按网格排列。
 */
public class GridLayout <: Layout {
    private var _columns: Int64
    private var _rowSpacing: Float32
    private var _columnSpacing: Float32
    
    /**
     * 创建网格布局
     * 
     * @param columns 列数
     */
    public init(columns: Int64) {
        _columns = columns
        _rowSpacing = 8.0
        _columnSpacing = 8.0
    }
    
    /**
     * 创建带间距的网格布局
     * 
     * @param columns 列数
     * @param rowSpacing 行间距
     * @param columnSpacing 列间距
     */
    public init(columns: Int64, rowSpacing: Float32, columnSpacing: Float32) {
        _columns = columns
        _rowSpacing = rowSpacing
        _columnSpacing = columnSpacing
    }
    
    /**
     * 获取列数
     */
    public func columns(): Int64 {
        return _columns
    }
    
    /**
     * 设置列数
     */
    public func setColumns(columns: Int64): Unit {
        _columns = columns
    }
    
    public func minSize(objects: ArrayList<CanvasObject>): Size {
        if (objects.isEmpty()) {
            return Size()
        }
        
        let rows = (Int64(objects.size) + _columns - 1) / _columns
        
        // 简化实现：使用固定的单元格大小
        var width: Float32 = 100.0 * Float32(_columns)
        var height: Float32 = 30.0 * Float32(rows)
        
        width += _columnSpacing * Float32(_columns - 1)
        height += _rowSpacing * Float32(rows - 1)
        
        return Size(width, height)
    }
    
    public func layout(objects: ArrayList<CanvasObject>, size: Size): Unit {
        if (objects.isEmpty()) {
            return
        }
        
        let rows = (Int64(objects.size) + _columns - 1) / _columns
        
        // 计算每列宽度和每行高度（均分）
        let colWidth = (size.width - _columnSpacing * Float32(_columns - 1)) / Float32(_columns)
        let rowHeight = (size.height - _rowSpacing * Float32(rows - 1)) / Float32(rows)
        
        // 布局子对象
        var y: Float32 = 0.0
        for (row in 0..(rows)) {
            var x: Float32 = 0.0
            for (col in 0..(_columns)) {
                let idx = row * _columns + col
                if (idx >= Int64(objects.size)) {
                    break
                }
                
                let child = objects[idx]
                child.move(Position(x, y))
                child.resize(Size(colWidth, rowHeight))
                
                x += colWidth + _columnSpacing
            }
            y += rowHeight + _rowSpacing
        }
    }
}

/**
 * 网格容器
 */
public class Grid <: Container {
    /**
     * 创建网格容器
     * 
     * @param columns 列数
     */
    public init(columns: Int64) {
        super(GridLayout(columns))
    }
    
    /**
     * 创建带子组件的网格容器
     * 
     * @param columns 列数
     * @param children 子组件列表
     */
    public init(columns: Int64, children: Array<CanvasObject>) {
        super(GridLayout(columns))
        for (child in children) {
            addChild(child)
        }
    }
}

// ============================================================================
// 边框布局
// ============================================================================

/**
 * 边框布局
 * 
 * 将容器分为上、下、左、右、中心五个区域。
 */
public class BorderLayout <: Layout {
    private var _top: ?CanvasObject
    private var _bottom: ?CanvasObject
    private var _left: ?CanvasObject
    private var _right: ?CanvasObject
    private var _center: ?CanvasObject
    private var _spacing: Float32
    
    /**
     * 创建边框布局
     */
    public init() {
        _top = None
        _bottom = None
        _left = None
        _right = None
        _center = None
        _spacing = 8.0
    }
    
    /**
     * 设置顶部组件
     */
    public func setTop(obj: CanvasObject): Unit {
        _top = Some(obj)
    }
    
    /**
     * 设置底部组件
     */
    public func setBottom(obj: CanvasObject): Unit {
        _bottom = Some(obj)
    }
    
    /**
     * 设置左侧组件
     */
    public func setLeft(obj: CanvasObject): Unit {
        _left = Some(obj)
    }
    
    /**
     * 设置右侧组件
     */
    public func setRight(obj: CanvasObject): Unit {
        _right = Some(obj)
    }
    
    /**
     * 设置中心组件
     */
    public func setCenter(obj: CanvasObject): Unit {
        _center = Some(obj)
    }
    
    public func minSize(objects: ArrayList<CanvasObject>): Size {
        var width: Float32 = 0.0
        var height: Float32 = 0.0
        
        // 顶部
        match (_top) {
            case Some(obj) =>
                let min = obj.minSize()
                if (min.width > width) { width = min.width }
                height += min.height + _spacing
            case None => ()
        }
        
        // 底部
        match (_bottom) {
            case Some(obj) =>
                let min = obj.minSize()
                if (min.width > width) { width = min.width }
                height += min.height + _spacing
            case None => ()
        }
        
        // 中间部分
        var middleWidth: Float32 = 0.0
        var middleHeight: Float32 = 0.0
        
        match (_left) {
            case Some(obj) =>
                let min = obj.minSize()
                middleWidth += min.width + _spacing
                if (min.height > middleHeight) { middleHeight = min.height }
            case None => ()
        }
        
        match (_right) {
            case Some(obj) =>
                let min = obj.minSize()
                middleWidth += min.width + _spacing
                if (min.height > middleHeight) { middleHeight = min.height }
            case None => ()
        }
        
        match (_center) {
            case Some(obj) =>
                let min = obj.minSize()
                middleWidth += min.width
                if (min.height > middleHeight) { middleHeight = min.height }
            case None => ()
        }
        
        if (middleWidth > width) { width = middleWidth }
        height += middleHeight
        
        return Size(width, height)
    }
    
    public func layout(objects: ArrayList<CanvasObject>, size: Size): Unit {
        var topHeight: Float32 = 0.0
        var bottomHeight: Float32 = 0.0
        var leftWidth: Float32 = 0.0
        var rightWidth: Float32 = 0.0
        
        // 计算各区域尺寸
        match (_top) {
            case Some(obj) => topHeight = obj.minSize().height
            case None => ()
        }
        
        match (_bottom) {
            case Some(obj) => bottomHeight = obj.minSize().height
            case None => ()
        }
        
        match (_left) {
            case Some(obj) => leftWidth = obj.minSize().width
            case None => ()
        }
        
        match (_right) {
            case Some(obj) => rightWidth = obj.minSize().width
            case None => ()
        }
        
        let middleHeight = size.height - topHeight - bottomHeight - if (topHeight > 0.0) { _spacing } else { 0.0 } - if (bottomHeight > 0.0) { _spacing } else { 0.0 }
        let centerWidth = size.width - leftWidth - rightWidth - if (leftWidth > 0.0) { _spacing } else { 0.0 } - if (rightWidth > 0.0) { _spacing } else { 0.0 }
        
        // 布局各区域
        match (_top) {
            case Some(obj) =>
                obj.move(Position(0.0, 0.0))
                obj.resize(Size(size.width, topHeight))
            case None => ()
        }
        
        match (_bottom) {
            case Some(obj) =>
                obj.move(Position(0.0, size.height - bottomHeight))
                obj.resize(Size(size.width, bottomHeight))
            case None => ()
        }
        
        let middleY = topHeight + if (topHeight > 0.0) { _spacing } else { 0.0 }
        
        match (_left) {
            case Some(obj) =>
                obj.move(Position(0.0, middleY))
                obj.resize(Size(leftWidth, middleHeight))
            case None => ()
        }
        
        match (_right) {
            case Some(obj) =>
                obj.move(Position(size.width - rightWidth, middleY))
                obj.resize(Size(rightWidth, middleHeight))
            case None => ()
        }
        
        match (_center) {
            case Some(obj) =>
                let centerX = leftWidth + if (leftWidth > 0.0) { _spacing } else { 0.0 }
                obj.move(Position(centerX, middleY))
                obj.resize(Size(centerWidth, middleHeight))
            case None => ()
        }
    }
}

/**
 * 边框容器
 */
public class Border <: Container {
    /**
     * 创建边框容器
     */
    public init() {
        super(BorderLayout())
    }
    
    private func borderLayout(): BorderLayout {
        match (_layout) {
            case bl: BorderLayout => return bl
            case _ => return BorderLayout()
        }
    }
    
    /**
     * 设置顶部组件
     */
    public func setTop(obj: CanvasObject): Unit {
        borderLayout().setTop(obj)
        addChild(obj)
    }
    
    /**
     * 设置底部组件
     */
    public func setBottom(obj: CanvasObject): Unit {
        borderLayout().setBottom(obj)
        addChild(obj)
    }
    
    /**
     * 设置左侧组件
     */
    public func setLeft(obj: CanvasObject): Unit {
        borderLayout().setLeft(obj)
        addChild(obj)
    }
    
    /**
     * 设置右侧组件
     */
    public func setRight(obj: CanvasObject): Unit {
        borderLayout().setRight(obj)
        addChild(obj)
    }
    
    /**
     * 设置中心组件
     */
    public func setCenter(obj: CanvasObject): Unit {
        borderLayout().setCenter(obj)
        addChild(obj)
    }
}

// ============================================================================
// 堆叠布局
// ============================================================================

/**
 * 堆叠布局
 * 
 * 将所有子组件堆叠在同一位置。
 */
public class StackLayout <: Layout {
    public init() {}
    
    public func minSize(objects: ArrayList<CanvasObject>): Size {
        var width: Float32 = 0.0
        var height: Float32 = 0.0
        
        for (child in objects) {
            let childMin = child.minSize()
            if (childMin.width > width) {
                width = childMin.width
            }
            if (childMin.height > height) {
                height = childMin.height
            }
        }
        
        return Size(width, height)
    }
    
    public func layout(objects: ArrayList<CanvasObject>, size: Size): Unit {
        for (child in objects) {
            child.move(Position(0.0, 0.0))
            child.resize(size)
        }
    }
}

/**
 * 堆叠容器
 */
public class Stack <: Container {
    /**
     * 创建堆叠容器
     */
    public init() {
        super(StackLayout())
    }
    
    /**
     * 创建带子组件的堆叠容器
     */
    public init(children: Array<CanvasObject>) {
        super(StackLayout())
        for (child in children) {
            addChild(child)
        }
    }
}

// ============================================================================
// 表单布局
// ============================================================================

/**
 * 表单项
 */
public class FormItem {
    /**
     * 标签
     */
    public var label: String
    
    /**
     * 组件
     */
    public var widget: Widget
    
    /**
     * 提示文本
     */
    public var hint: String
    
    /**
     * 创建表单项
     */
    public init(label: String, widget: Widget) {
        this.label = label
        this.widget = widget
        this.hint = ""
    }
    
    /**
     * 创建带提示的表单项
     */
    public init(label: String, widget: Widget, hint: String) {
        this.label = label
        this.widget = widget
        this.hint = hint
    }
}

/**
 * 表单容器
 * 
 * 用于创建表单界面。
 */
public class Form <: Container {
    private var _items: ArrayList<FormItem>
    private var _submitLabel: String
    private var _cancelLabel: String
    private var _onSubmit: ?(() -> Unit)
    private var _onCancel: ?(() -> Unit)
    
    /**
     * 创建表单
     */
    public init() {
        super(BoxLayout(Orientation.Vertical))
        _items = ArrayList<FormItem>()
        _submitLabel = "提交"
        _cancelLabel = "取消"
        _onSubmit = None
        _onCancel = None
    }
    
    /**
     * 添加表单项
     */
    public func append(label: String, widget: Widget): Unit {
        _items.add(FormItem(label, widget))
        rebuildForm()
    }
    
    /**
     * 添加带提示的表单项
     */
    public func appendWithHint(label: String, widget: Widget, hint: String): Unit {
        _items.add(FormItem(label, widget, hint))
        rebuildForm()
    }
    
    /**
     * 设置提交按钮文本
     */
    public func setSubmitLabel(label: String): Unit {
        _submitLabel = label
        rebuildForm()
    }
    
    /**
     * 设置取消按钮文本
     */
    public func setCancelLabel(label: String): Unit {
        _cancelLabel = label
        rebuildForm()
    }
    
    /**
     * 设置提交回调
     */
    public func setOnSubmit(handler: () -> Unit): Unit {
        _onSubmit = Some(handler)
    }
    
    /**
     * 设置取消回调
     */
    public func setOnCancel(handler: () -> Unit): Unit {
        _onCancel = Some(handler)
    }
    
    private func rebuildForm(): Unit {
        clearChildren()
        
        // 添加表单项
        for (item in _items) {
            let row = HBox()
            let labelWidget = Label(item.label)
            row.addChild(labelWidget)
            row.addChild(item.widget)
            addChild(row)
        }
        
        // 添加按钮行
        let buttonRow = HBox()
        
        let submitBtn = Button(_submitLabel) {
            match (this._onSubmit) {
                case Some(handler) => handler()
                case None => ()
            }
        }
        submitBtn.setImportance(ButtonImportance.High)
        buttonRow.addChild(submitBtn)
        
        let cancelBtn = Button(_cancelLabel) {
            match (this._onCancel) {
                case Some(handler) => handler()
                case None => ()
            }
        }
        buttonRow.addChild(cancelBtn)
        
        addChild(buttonRow)
    }
}

// ============================================================================
// 便捷函数
// ============================================================================

/**
 * 创建水平盒子
 */
public func hBox(children: Array<CanvasObject>): HBox {
    return HBox(children)
}

/**
 * 创建垂直盒子
 */
public func vBox(children: Array<CanvasObject>): VBox {
    return VBox(children)
}

/**
 * 创建网格
 */
public func grid(columns: Int64, children: Array<CanvasObject>): Grid {
    return Grid(columns, children)
}

/**
 * 创建堆叠容器
 */
public func stack(children: Array<CanvasObject>): Stack {
    return Stack(children)
}

/**
 * 创建居中容器
 */
public func center(child: CanvasObject): Container {
    let container = Container(CenterLayout())
    container.addChild(child)
    return container
}

/**
 * 居中布局
 */
public class CenterLayout <: Layout {
    public init() {}
    
    public func minSize(objects: ArrayList<CanvasObject>): Size {
        if (objects.isEmpty()) {
            return Size()
        }
        return objects[0].minSize()
    }
    
    public func layout(objects: ArrayList<CanvasObject>, size: Size): Unit {
        if (objects.isEmpty()) {
            return
        }
        
        let child = objects[0]
        let childMin = child.minSize()
        let x = (size.width - childMin.width) / 2.0
        let y = (size.height - childMin.height) / 2.0
        child.move(Position(x, y))
        child.resize(childMin)
    }
}

/**
 * 创建带内边距的容器
 */
public func padded(padding: Float32, child: CanvasObject): Container {
    let container = Container(StackLayout())
    container.setPaddingAll(padding)
    container.addChild(child)
    return container
}
