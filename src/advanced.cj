/**
 * gui4cj - 高级组件
 * 
 * 本文件定义了List、ProgressBar、Dialog等高级组件。
 */

package gui4cj

import std.collection.*

// ============================================================================
// 列表组件
// ============================================================================

/**
 * 列表组件
 * 
 * 用于显示可滚动的项目列表。
 * 
 * 示例用法：
 * ```
 * let list = List(["项目1", "项目2", "项目3"]) { index =>
 *     println("选中: ${index}")
 * }
 * ```
 */
public class List <: Widget & Scrollable {
    private var _items: ArrayList<String>
    private var _selectedIndex: Int64
    private var _onSelected: ?((Int64) -> Unit)
    private var _itemHeight: Float32
    private var _scrollOffset: Float32
    
    /**
     * 创建列表
     */
    public init() {
        super()
        _items = ArrayList<String>()
        _selectedIndex = -1
        _onSelected = None
        _itemHeight = 32.0
        _scrollOffset = 0.0
    }
    
    /**
     * 创建带项目的列表
     * 
     * @param items 项目列表
     */
    public init(items: Array<String>) {
        super()
        _items = ArrayList<String>()
        for (item in items) {
            _items.add(item)
        }
        _selectedIndex = -1
        _onSelected = None
        _itemHeight = 32.0
        _scrollOffset = 0.0
    }
    
    /**
     * 创建带回调的列表
     * 
     * @param items 项目列表
     * @param onSelected 选择回调
     */
    public init(items: Array<String>, onSelected: (Int64) -> Unit) {
        super()
        _items = ArrayList<String>()
        for (item in items) {
            _items.add(item)
        }
        _selectedIndex = -1
        _onSelected = Some(onSelected)
        _itemHeight = 32.0
        _scrollOffset = 0.0
    }
    
    /**
     * 获取项目列表
     */
    public func items(): ArrayList<String> {
        return _items
    }
    
    /**
     * 设置项目列表
     */
    public func setItems(items: Array<String>): Unit {
        _items.clear()
        for (item in items) {
            _items.add(item)
        }
        _selectedIndex = -1
        _scrollOffset = 0.0
        refresh()
    }
    
    /**
     * 添加项目
     */
    public func appendItem(item: String): Unit {
        _items.add(item)
        refresh()
    }
    
    /**
     * 移除项目
     */
    public func removeItem(index: Int64): Unit {
        if (index >= 0 && index < Int64(_items.size)) {
            _items.remove(index..(index + 1))
            if (_selectedIndex == index) {
                _selectedIndex = -1
            } else if (_selectedIndex > index) {
                _selectedIndex -= 1
            }
            refresh()
        }
    }
    
    /**
     * 获取选中索引
     */
    public func selectedIndex(): Int64 {
        return _selectedIndex
    }
    
    /**
     * 设置选中索引
     */
    public func setSelectedIndex(index: Int64): Unit {
        if (index >= -1 && index < Int64(_items.size)) {
            _selectedIndex = index
            refresh()
            notifySelected()
        }
    }
    
    /**
     * 获取选中项目
     */
    public func selected(): ?String {
        if (_selectedIndex >= 0 && _selectedIndex < Int64(_items.size)) {
            return Some(_items[_selectedIndex])
        }
        return None
    }
    
    /**
     * 设置选择回调
     */
    public func setOnSelected(handler: (Int64) -> Unit): Unit {
        _onSelected = Some(handler)
    }
    
    /**
     * 获取项目高度
     */
    public func itemHeight(): Float32 {
        return _itemHeight
    }
    
    /**
     * 设置项目高度
     */
    public func setItemHeight(height: Float32): Unit {
        _itemHeight = height
        refresh()
    }
    
    // ========== Scrollable接口实现 ==========
    
    public func scrolled(xoffset: Float32, yoffset: Float32): Unit {
        let totalHeight = Float32(_items.size) * _itemHeight
        let visibleHeight = _size.height
        let maxOffset = totalHeight - visibleHeight
        
        _scrollOffset -= yoffset * 20.0
        if (_scrollOffset < 0.0) {
            _scrollOffset = 0.0
        }
        if (_scrollOffset > maxOffset) {
            _scrollOffset = maxOffset
        }
        
        refresh()
    }
    
    private func notifySelected(): Unit {
        match (_onSelected) {
            case Some(handler) => handler(_selectedIndex)
            case None => ()
        }
    }
    
    public override func createRenderer(): WidgetRenderer {
        return ListRenderer(this)
    }
}

/**
 * 列表渲染器
 */
internal class ListRenderer <: WidgetRenderer {
    private var _list: List
    
    public init(list: List) {
        _list = list
    }
    
    public func minSize(): Size {
        return Size(200.0, 150.0)
    }
    
    public func layout(size: Size): Unit {
        _list.resize(size)
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        let theme = _list.theme()
        let padding = theme.padding()
        
        // 绘制背景
        painter.fillRoundedRect(bounds, theme.cornerRadius(), theme.inputBackgroundColor())
        painter.strokeRect(bounds, theme.inputBorderColor(), theme.borderWidth())
        
        // 设置裁剪区域
        painter.setClipRect(bounds)
        
        // 绘制项目
        let items = _list.items()
        let itemHeight = _list.itemHeight()
        var y = bounds.y - 0.0  // 使用滚动偏移
        
        for (i in 0..(items.size)) {
            let itemY = y + Float32(i) * itemHeight
            
            // 跳过不可见的项目
            if (itemY + itemHeight < bounds.y || itemY > bounds.y + bounds.height) {
                continue
            }
            
            let isSelected = Int64(i) == _list.selectedIndex()
            
            // 绘制选中背景
            if (isSelected) {
                let itemRect = Rect(bounds.x + 1.0, itemY, bounds.width - 2.0, itemHeight)
                painter.fillRect(itemRect, theme.selectionColor())
            }
            
            // 绘制文本
            let text = items[i]
            let textSize = painter.measureText(text)
            let textX = bounds.x + padding
            let textY = itemY + (itemHeight - textSize.height) / 2.0
            painter.drawText(text, Position(textX, textY), theme.foregroundColor())
        }
        
        // 清除裁剪区域
        painter.clearClipRect()
    }
    
    public func refresh(): Unit {}
    
    public func destroy(): Unit {}
    
    public func objects(): ArrayList<CanvasObject> {
        return ArrayList<CanvasObject>()
    }
}

// ============================================================================
// 进度条组件
// ============================================================================

/**
 * 进度条组件
 * 
 * 显示任务进度。
 * 
 * 示例用法：
 * ```
 * let progress = ProgressBar()
 * progress.setValue(0.5)  // 50%
 * ```
 */
public class ProgressBar <: Widget {
    private var _value: Float64
    private var _min: Float64
    private var _max: Float64
    private var _indeterminate: Bool
    
    /**
     * 创建进度条
     */
    public init() {
        super()
        _value = 0.0
        _min = 0.0
        _max = 1.0
        _indeterminate = false
    }
    
    /**
     * 获取当前值
     */
    public func value(): Float64 {
        return _value
    }
    
    /**
     * 设置当前值
     */
    public func setValue(value: Float64): Unit {
        _value = if (value < _min) { _min } else if (value > _max) { _max } else { value }
        refresh()
    }
    
    /**
     * 获取最小值
     */
    public func min(): Float64 {
        return _min
    }
    
    /**
     * 设置最小值
     */
    public func setMin(min: Float64): Unit {
        _min = min
        refresh()
    }
    
    /**
     * 获取最大值
     */
    public func max(): Float64 {
        return _max
    }
    
    /**
     * 设置最大值
     */
    public func setMax(max: Float64): Unit {
        _max = max
        refresh()
    }
    
    /**
     * 是否不确定模式
     */
    public func indeterminate(): Bool {
        return _indeterminate
    }
    
    /**
     * 设置不确定模式
     */
    public func setIndeterminate(indeterminate: Bool): Unit {
        _indeterminate = indeterminate
        refresh()
    }
    
    /**
     * 获取进度百分比
     */
    public func percentage(): Float64 {
        if (_max == _min) {
            return 0.0
        }
        return (_value - _min) / (_max - _min)
    }
    
    public override func createRenderer(): WidgetRenderer {
        return ProgressBarRenderer(this)
    }
}

/**
 * 进度条渲染器
 */
internal class ProgressBarRenderer <: WidgetRenderer {
    private var _progress: ProgressBar
    
    public init(progress: ProgressBar) {
        _progress = progress
    }
    
    public func minSize(): Size {
        return Size(200.0, 8.0)
    }
    
    public func layout(size: Size): Unit {
        _progress.resize(size)
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        let theme = _progress.theme()
        let cornerRadius = bounds.height / 2.0
        
        // 绘制背景轨道
        painter.fillRoundedRect(bounds, cornerRadius, theme.inputBorderColor())
        
        // 绘制进度
        if (!_progress.indeterminate()) {
            let pct = Float32(_progress.percentage())
            let filledWidth = bounds.width * pct
            if (filledWidth > 0.0) {
                let filledRect = Rect(bounds.x, bounds.y, filledWidth, bounds.height)
                let color = if (_progress.disabled()) { theme.disabledColor() } else { theme.primaryColor() }
                painter.fillRoundedRect(filledRect, cornerRadius, color)
            }
        }
    }
    
    public func refresh(): Unit {}
    
    public func destroy(): Unit {}
    
    public func objects(): ArrayList<CanvasObject> {
        return ArrayList<CanvasObject>()
    }
}

// ============================================================================
// 分隔符组件
// ============================================================================

/**
 * 分隔符组件
 */
public class Separator <: Widget {
    private var _orientation: Orientation
    
    /**
     * 创建分隔符
     */
    public init() {
        super()
        _orientation = Orientation.Horizontal
    }
    
    /**
     * 创建指定方向的分隔符
     */
    public init(orientation: Orientation) {
        super()
        _orientation = orientation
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
        refresh()
    }
    
    public override func createRenderer(): WidgetRenderer {
        return SeparatorRenderer(this)
    }
}

/**
 * 分隔符渲染器
 */
internal class SeparatorRenderer <: WidgetRenderer {
    private var _separator: Separator
    
    public init(separator: Separator) {
        _separator = separator
    }
    
    public func minSize(): Size {
        match (_separator.orientation()) {
            case Orientation.Horizontal => return Size(1.0, 1.0)
            case Orientation.Vertical => return Size(1.0, 1.0)
        }
    }
    
    public func layout(size: Size): Unit {
        _separator.resize(size)
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        let theme = _separator.theme()
        
        match (_separator.orientation()) {
            case Orientation.Horizontal =>
                let y = bounds.y + bounds.height / 2.0
                painter.drawLine(
                    Position(bounds.x, y),
                    Position(bounds.x + bounds.width, y),
                    theme.separatorColor(),
                    1.0
                )
            case Orientation.Vertical =>
                let x = bounds.x + bounds.width / 2.0
                painter.drawLine(
                    Position(x, bounds.y),
                    Position(x, bounds.y + bounds.height),
                    theme.separatorColor(),
                    1.0
                )
        }
    }
    
    public func refresh(): Unit {}
    
    public func destroy(): Unit {}
    
    public func objects(): ArrayList<CanvasObject> {
        return ArrayList<CanvasObject>()
    }
}

// ============================================================================
// 工具栏组件
// ============================================================================

/**
 * 工具栏组件
 */
public class Toolbar <: Container {
    /**
     * 创建工具栏
     */
    public init() {
        super(BoxLayout(Orientation.Horizontal, 4.0))
    }
    
    /**
     * 添加工具栏项
     */
    public func appendItem(item: CanvasObject): Unit {
        addChild(item)
    }
    
    /**
     * 添加分隔符
     */
    public func appendSeparator(): Unit {
        addChild(Separator(Orientation.Vertical))
    }
}

// ============================================================================
// 便捷函数
// ============================================================================

/**
 * 创建列表
 */
public func list(items: Array<String>, onSelected: (Int64) -> Unit): List {
    return List(items, onSelected)
}

/**
 * 创建进度条
 */
public func progressBar(): ProgressBar {
    return ProgressBar()
}

/**
 * 创建无限进度条
 */
public func infiniteProgressBar(): ProgressBar {
    let p = ProgressBar()
    p.setIndeterminate(true)
    return p
}

/**
 * 创建水平分隔符
 */
public func separator(): Separator {
    return Separator(Orientation.Horizontal)
}

/**
 * 创建垂直分隔符
 */
public func verticalSeparator(): Separator {
    return Separator(Orientation.Vertical)
}

/**
 * 创建工具栏
 */
public func toolbar(): Toolbar {
    return Toolbar()
}

// ============================================================================
// 对话框组件
// ============================================================================

/**
 * 对话框类型
 */
public enum DialogType {
    Information
    | Warning
    | Error
    | Confirmation
    | Custom
}

/**
 * 对话框结果
 */
public enum DialogResult {
    Confirm
    | Cancel
    | Yes
    | No
    | Custom(String)
}

/**
 * 对话框组件
 * 
 * 模态对话框，用于显示提示信息或获取用户确认。
 * 
 * 示例用法：
 * ```
 * let dialog = Dialog("提示", "操作已完成！")
 * dialog.show()
 * ```
 */
public class Dialog <: Container {
    private var _title: String
    private var _message: String
    private var _dialogType: DialogType
    private var _buttons: ArrayList<Button>
    private var _onResult: ?((DialogResult) -> Unit)
    private var _parent: ?Window
    private var _customContent: ?CanvasObject
    
    /**
     * 创建对话框
     * 
     * @param title 标题
     * @param message 消息内容
     */
    public init(title: String, message: String) {
        super(BoxLayout(Orientation.Vertical, 16.0))
        _title = title
        _message = message
        _dialogType = DialogType.Information
        _buttons = ArrayList<Button>()
        _onResult = None
        _parent = None
        _customContent = None
        hide()  // 使用父类的hide方法
        
        // 添加默认确定按钮
        addDefaultButton("确定", DialogResult.Confirm)
    }
    
    /**
     * 创建指定类型的对话框
     */
    public init(title: String, message: String, dialogType: DialogType) {
        super(BoxLayout(Orientation.Vertical, 16.0))
        _title = title
        _message = message
        _dialogType = dialogType
        _buttons = ArrayList<Button>()
        _onResult = None
        _visible = false
        _parent = None
        _customContent = None
        
        // 根据类型添加默认按钮
        match (dialogType) {
            case DialogType.Confirmation =>
                addDefaultButton("确定", DialogResult.Confirm)
                addDefaultButton("取消", DialogResult.Cancel)
            case _ =>
                addDefaultButton("确定", DialogResult.Confirm)
        }
    }
    
    /**
     * 获取标题
     */
    public func title(): String {
        return _title
    }
    
    /**
     * 设置标题
     */
    public func setTitle(title: String): Unit {
        _title = title
    }
    
    /**
     * 获取消息
     */
    public func message(): String {
        return _message
    }
    
    /**
     * 设置消息
     */
    public func setMessage(message: String): Unit {
        _message = message
    }
    
    /**
     * 获取对话框类型
     */
    public func dialogType(): DialogType {
        return _dialogType
    }
    
    /**
     * 设置对话框类型
     */
    public func setDialogType(dialogType: DialogType): Unit {
        _dialogType = dialogType
    }
    
    /**
     * 设置自定义内容
     */
    public func setCustomContent(content: CanvasObject): Unit {
        _customContent = Some(content)
    }
    
    /**
     * 添加按钮
     */
    public func addButton(text: String, result: DialogResult): Unit {
        let btn = Button(text) {
            this.handleResult(result)
        }
        _buttons.add(btn)
    }
    
    /**
     * 清除所有按钮
     */
    public func clearButtons(): Unit {
        _buttons.clear()
    }
    
    /**
     * 设置结果回调
     */
    public func setOnResult(handler: (DialogResult) -> Unit): Unit {
        _onResult = Some(handler)
    }
    
    /**
     * 设置父窗口
     */
    public func setParent(window: Window): Unit {
        _parent = Some(window)
    }
    
    /**
     * 是否可见
     */
    /**
     * 显示对话框
     */
    public override func show(): Unit {
        super.show()
        buildContent()
        refresh()
    }
    
    /**
     * 隐藏对话框
     */
    public override func hide(): Unit {
        super.hide()
        refresh()
    }
    
    /**
     * 关闭对话框
     */
    public func dismiss(): Unit {
        hide()
    }
    
    /**
     * 处理结果
     */
    private func handleResult(result: DialogResult): Unit {
        match (_onResult) {
            case Some(handler) => handler(result)
            case None => ()
        }
        dismiss()
    }
    
    /**
     * 添加默认按钮
     */
    private func addDefaultButton(text: String, result: DialogResult): Unit {
        let btn = Button(text) {
            this.handleResult(result)
        }
        _buttons.add(btn)
    }
    
    /**
     * 构建对话框内容
     */
    private func buildContent(): Unit {
        // 清除现有子对象
        while (!_objects.isEmpty()) {
            _objects.remove(0..1)
        }
        
        // 添加标题
        let titleLabel = Label(_title)
        titleLabel.setTextStyle(TextStyle.Heading)
        addChild(titleLabel)
        
        // 添加分隔符
        addChild(Separator())
        
        // 添加消息或自定义内容
        match (_customContent) {
            case Some(content) => addChild(content)
            case None =>
                let msgLabel = Label(_message)
                msgLabel.setWrapping(TextWrapping.Word)
                addChild(msgLabel)
        }
        
        // 添加按钮容器
        let buttonBox = HBox()
        for (btn in _buttons) {
            buttonBox.addChild(btn)
        }
        addChild(buttonBox)
    }
    
    public override func render(painter: Painter, bounds: Rect): Unit {
        if (!_visible) {
            return
        }
        
        let currentTheme = DefaultTheme()
        
        // 计算对话框尺寸和位置
        let dialogWidth: Float32 = 400.0
        let dialogHeight: Float32 = 200.0
        let dialogX = bounds.x + (bounds.width - dialogWidth) / 2.0
        let dialogY = bounds.y + (bounds.height - dialogHeight) / 2.0
        let dialogBounds = Rect(dialogX, dialogY, dialogWidth, dialogHeight)
        
        // 绘制半透明背景遮罩
        painter.fillRect(bounds, Color(0.0, 0.0, 0.0, 0.5))
        
        // 绘制对话框背景
        painter.fillRoundedRect(dialogBounds, currentTheme.cornerRadius(), currentTheme.backgroundColor())
        painter.strokeRect(dialogBounds, currentTheme.inputBorderColor(), currentTheme.borderWidth())
        
        // 绘制图标（根据类型）
        let iconColor = match (_dialogType) {
            case DialogType.Information => currentTheme.primaryColor()
            case DialogType.Warning => Color(1.0, 0.8, 0.0, 1.0)
            case DialogType.Error => Color(1.0, 0.0, 0.0, 1.0)
            case DialogType.Confirmation => currentTheme.primaryColor()
            case DialogType.Custom => currentTheme.foregroundColor()
        }
        
        // 绘制标题
        let titleY = dialogY + 16.0
        painter.drawText(_title, Position(dialogX + 16.0, titleY), currentTheme.foregroundColor())
        
        // 绘制分隔线
        let lineY = titleY + 24.0
        painter.drawLine(
            Position(dialogX + 16.0, lineY),
            Position(dialogX + dialogWidth - 16.0, lineY),
            currentTheme.separatorColor(),
            1.0
        )
        
        // 绘制消息
        let messageY = lineY + 16.0
        painter.drawText(_message, Position(dialogX + 16.0, messageY), currentTheme.foregroundColor())
        
        // 绘制按钮（居中）
        let btnWidth: Float32 = 80.0
        let btnHeight: Float32 = 32.0
        let btnSpacing: Float32 = 16.0
        let buttonCount = Int64(_buttons.size)
        let totalBtnWidth = Float32(buttonCount) * btnWidth + Float32(buttonCount - 1) * btnSpacing
        var buttonX = dialogX + (dialogWidth - totalBtnWidth) / 2.0
        let buttonY = dialogY + dialogHeight - 48.0
        
        for (i in 0..buttonCount) {
            let btn = _buttons[i]
            
            let btnBounds = Rect(buttonX, buttonY, btnWidth, btnHeight)
            btn.move(Position(buttonX, buttonY))
            btn.resize(Size(btnWidth, btnHeight))
            
            // 绘制按钮背景 (第一个按钮用主色，其他用灰色)
            let bgColor = if (i == 0) {
                currentTheme.primaryColor()
            } else {
                currentTheme.buttonColor()
            }
            painter.fillRoundedRect(btnBounds, currentTheme.cornerRadius(), bgColor)
            
            // 绘制按钮文本
            let textSize = painter.measureText(btn.text())
            let textX = buttonX + (btnWidth - textSize.width) / 2.0
            let textY = buttonY + (btnHeight - textSize.height) / 2.0
            let textColor = if (i == 0) {
                Colors.white
            } else {
                currentTheme.foregroundColor()
            }
            painter.drawText(btn.text(), Position(textX, textY), textColor)
            
            buttonX += btnWidth + btnSpacing
        }
    }
}

/**
 * 对话框渲染器
 */
internal class DialogRenderer <: WidgetRenderer {
    private var _dialog: Dialog
    
    public init(dialog: Dialog) {
        _dialog = dialog
    }
    
    public func minSize(): Size {
        return Size(400.0, 200.0)
    }
    
    public func layout(size: Size): Unit {
        _dialog.resize(size)
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        _dialog.render(painter, bounds)
    }
    
    public func refresh(): Unit {}
    
    public func destroy(): Unit {}
    
    public func objects(): ArrayList<CanvasObject> {
        return ArrayList<CanvasObject>()
    }
}

// ============================================================================
// 对话框便捷函数
// ============================================================================

/**
 * 显示信息对话框
 */
public func showInfo(title: String, message: String): Dialog {
    return Dialog(title, message, DialogType.Information)
}

/**
 * 显示警告对话框
 */
public func showWarning(title: String, message: String): Dialog {
    return Dialog(title, message, DialogType.Warning)
}

/**
 * 显示错误对话框
 */
public func showError(title: String, message: String): Dialog {
    return Dialog(title, message, DialogType.Error)
}

/**
 * 显示确认对话框
 */
public func showConfirm(title: String, message: String, onResult: (DialogResult) -> Unit): Dialog {
    let dialog = Dialog(title, message, DialogType.Confirmation)
    dialog.setOnResult(onResult)
    return dialog
}

/**
 * 创建自定义对话框
 */
public func customDialog(title: String, content: CanvasObject): Dialog {
    let dialog = Dialog(title, "", DialogType.Custom)
    dialog.setCustomContent(content)
    return dialog
}

// ============================================================================
// 表格组件
// ============================================================================

/**
 * 表格列定义
 */
public class TableColumn {
    /**
     * 列标题
     */
    public var header: String
    
    /**
     * 列宽度
     */
    public var width: Float32
    
    /**
     * 是否可调整大小
     */
    public var resizable: Bool
    
    /**
     * 创建表格列
     */
    public init(header: String, width: Float32) {
        this.header = header
        this.width = width
        this.resizable = true
    }
}

/**
 * 表格组件
 * 
 * 用于显示二维数据表格。
 * 
 * 示例用法：
 * ```
 * let table = Table()
 * table.setColumns([
 *     TableColumn("姓名", 100.0),
 *     TableColumn("年龄", 60.0),
 *     TableColumn("城市", 120.0)
 * ])
 * table.setData([
 *     ["张三", "25", "北京"],
 *     ["李四", "30", "上海"]
 * ])
 * ```
 */
public class Table <: Widget & Scrollable {
    private var _columns: ArrayList<TableColumn>
    private var _data: ArrayList<ArrayList<String>>
    private var _selectedRow: Int64
    private var _onSelected: ?((Int64) -> Unit)
    private var _rowHeight: Float32
    private var _headerHeight: Float32
    private var _scrollOffset: Float32
    private var _showHeader: Bool
    
    /**
     * 创建表格
     */
    public init() {
        super()
        _columns = ArrayList<TableColumn>()
        _data = ArrayList<ArrayList<String>>()
        _selectedRow = -1
        _onSelected = None
        _rowHeight = 32.0
        _headerHeight = 36.0
        _scrollOffset = 0.0
        _showHeader = true
    }
    
    /**
     * 设置列定义
     */
    public func setColumns(columns: Array<TableColumn>): Unit {
        _columns.clear()
        for (col in columns) {
            _columns.add(col)
        }
        refresh()
    }
    
    /**
     * 获取列定义
     */
    public func columns(): ArrayList<TableColumn> {
        return _columns
    }
    
    /**
     * 设置表格数据
     */
    public func setData(data: Array<Array<String>>): Unit {
        _data.clear()
        for (row in data) {
            let rowList = ArrayList<String>()
            for (cell in row) {
                rowList.add(cell)
            }
            _data.add(rowList)
        }
        refresh()
    }
    
    /**
     * 获取表格数据
     */
    public func data(): ArrayList<ArrayList<String>> {
        return _data
    }
    
    /**
     * 添加行
     */
    public func addRow(row: Array<String>): Unit {
        let rowList = ArrayList<String>()
        for (cell in row) {
            rowList.add(cell)
        }
        _data.add(rowList)
        refresh()
    }
    
    /**
     * 移除行
     */
    public func removeRow(index: Int64): Unit {
        if (index >= 0 && index < Int64(_data.size)) {
            _data.remove(index..(index + 1))
            if (_selectedRow == index) {
                _selectedRow = -1
            } else if (_selectedRow > index) {
                _selectedRow -= 1
            }
            refresh()
        }
    }
    
    /**
     * 获取选中行索引
     */
    public func selectedRow(): Int64 {
        return _selectedRow
    }
    
    /**
     * 设置选中行
     */
    public func setSelectedRow(index: Int64): Unit {
        if (index >= -1 && index < Int64(_data.size)) {
            _selectedRow = index
            refresh()
            notifySelected()
        }
    }
    
    /**
     * 设置行选中回调
     */
    public func setOnSelected(handler: (Int64) -> Unit): Unit {
        _onSelected = Some(handler)
    }
    
    /**
     * 是否显示表头
     */
    public func showHeader(): Bool {
        return _showHeader
    }
    
    /**
     * 设置是否显示表头
     */
    public func setShowHeader(show: Bool): Unit {
        _showHeader = show
        refresh()
    }
    
    /**
     * 行高度
     */
    public func rowHeight(): Float32 {
        return _rowHeight
    }
    
    /**
     * 设置行高度
     */
    public func setRowHeight(height: Float32): Unit {
        _rowHeight = height
        refresh()
    }
    
    public func scrolled(xoffset: Float32, yoffset: Float32): Unit {
        _scrollOffset -= yoffset * 20.0
        let maxScroll = Float32(_data.size) * _rowHeight - size().height + _headerHeight
        if (_scrollOffset < 0.0) { _scrollOffset = 0.0 }
        if (_scrollOffset > maxScroll && maxScroll > 0.0) { _scrollOffset = maxScroll }
        refresh()
    }
    
    public override func tapped(): Unit {
        if (_disabled) {
            return
        }
        // 计算点击的行
        let localY = _mousePos.y - position().y
        if (_showHeader && localY < _headerHeight) {
            return
        }
        let rowY = if (_showHeader) { localY - _headerHeight + _scrollOffset } else { localY + _scrollOffset }
        let index = Int64(rowY / _rowHeight)
        if (index >= 0 && index < Int64(_data.size)) {
            setSelectedRow(index)
        }
    }
    
    private func notifySelected(): Unit {
        match (_onSelected) {
            case Some(handler) => handler(_selectedRow)
            case None => ()
        }
    }
    
    public override func createRenderer(): WidgetRenderer {
        return TableRenderer(this)
    }
    
    private var _mousePos: Position = Position()
    
    public func setMousePos(pos: Position): Unit {
        _mousePos = pos
    }
}

/**
 * 表格渲染器
 */
internal class TableRenderer <: WidgetRenderer {
    private var _table: Table
    
    public init(table: Table) {
        _table = table
    }
    
    public func minSize(): Size {
        var width: Float32 = 0.0
        for (col in _table.columns()) {
            width += col.width
        }
        let headerH: Float32 = if (_table.showHeader()) { 36.0 } else { 0.0 }
        let minHeight: Float32 = 100.0
        return Size(width, headerH + minHeight)
    }
    
    public func layout(size: Size): Unit {
        _table.resize(size)
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        let theme = _table.theme()
        let columns = _table.columns()
        let data = _table.data()
        
        // 绘制背景
        painter.fillRect(bounds, theme.inputBackgroundColor())
        
        var y = bounds.y
        
        // 绘制表头
        if (_table.showHeader()) {
            var x = bounds.x
            for (col in columns) {
                let headerRect = Rect(x, y, col.width, 36.0)
                painter.fillRect(headerRect, theme.disabledColor())
                painter.drawText(col.header, Position(x + 8.0, y + 8.0), theme.foregroundColor())
                x += col.width
            }
            y += 36.0
        }
        
        // 绘制数据行
        let selectedRow = _table.selectedRow()
        for (i in 0..(data.size)) {
            let row = data[i]
            var x = bounds.x
            let rowRect = Rect(bounds.x, y, bounds.width, _table.rowHeight())
            
            // 选中行高亮
            if (Int64(i) == selectedRow) {
                painter.fillRect(rowRect, theme.selectionColor())
            }
            
            // 绘制单元格
            for (j in 0..(columns.size)) {
                if (j < Int64(row.size)) {
                    let cell = row[j]
                    painter.drawText(cell, Position(x + 8.0, y + 8.0), theme.foregroundColor())
                }
                x += columns[j].width
            }
            
            y += _table.rowHeight()
        }
        
        // 绘制边框
        painter.strokeRect(bounds, theme.inputBorderColor(), 1.0)
    }
    
    public func refresh(): Unit {}
    public func destroy(): Unit {}
    public func objects(): ArrayList<CanvasObject> { return ArrayList<CanvasObject>() }
}

// ============================================================================
// 树形组件
// ============================================================================

/**
 * 树节点
 */
public class TreeNode {
    /**
     * 节点标签
     */
    public var label: String
    
    /**
     * 子节点
     */
    public var children: ArrayList<TreeNode>
    
    /**
     * 是否展开
     */
    public var expanded: Bool
    
    /**
     * 节点数据（可选）
     */
    public var data: ?String
    
    /**
     * 创建树节点
     */
    public init(label: String) {
        this.label = label
        this.children = ArrayList<TreeNode>()
        this.expanded = false
        this.data = None
    }
    
    /**
     * 添加子节点
     */
    public func addChild(child: TreeNode): Unit {
        children.add(child)
    }
    
    /**
     * 是否有子节点
     */
    public func hasChildren(): Bool {
        return !children.isEmpty()
    }
}

/**
 * 树形组件
 * 
 * 用于显示层级数据结构。
 * 
 * 示例用法：
 * ```
 * let root = TreeNode("根节点")
 * let child1 = TreeNode("子节点1")
 * let child2 = TreeNode("子节点2")
 * root.addChild(child1)
 * root.addChild(child2)
 * 
 * let tree = Tree(root)
 * ```
 */
public class Tree <: Widget & Scrollable {
    private var _root: ?TreeNode
    private var _selectedNode: ?TreeNode
    private var _onSelected: ?((TreeNode) -> Unit)
    private var _nodeHeight: Float32
    private var _indentWidth: Float32
    private var _scrollOffset: Float32
    
    /**
     * 创建树形组件
     */
    public init() {
        super()
        _root = None
        _selectedNode = None
        _onSelected = None
        _nodeHeight = 28.0
        _indentWidth = 20.0
        _scrollOffset = 0.0
    }
    
    /**
     * 创建带根节点的树
     */
    public init(root: TreeNode) {
        super()
        _root = Some(root)
        _selectedNode = None
        _onSelected = None
        _nodeHeight = 28.0
        _indentWidth = 20.0
        _scrollOffset = 0.0
    }
    
    /**
     * 设置根节点
     */
    public func setRoot(root: TreeNode): Unit {
        _root = Some(root)
        _selectedNode = None
        refresh()
    }
    
    /**
     * 获取根节点
     */
    public func root(): ?TreeNode {
        return _root
    }
    
    /**
     * 获取选中节点
     */
    public func selectedNode(): ?TreeNode {
        return _selectedNode
    }
    
    /**
     * 设置选中节点
     */
    public func setSelectedNode(node: TreeNode): Unit {
        _selectedNode = Some(node)
        refresh()
        notifySelected()
    }
    
    /**
     * 设置节点选中回调
     */
    public func setOnSelected(handler: (TreeNode) -> Unit): Unit {
        _onSelected = Some(handler)
    }
    
    /**
     * 展开所有节点
     */
    public func expandAll(): Unit {
        match (_root) {
            case Some(root) => expandNode(root)
            case None => ()
        }
        refresh()
    }
    
    /**
     * 折叠所有节点
     */
    public func collapseAll(): Unit {
        match (_root) {
            case Some(root) => collapseNode(root)
            case None => ()
        }
        refresh()
    }
    
    private func expandNode(node: TreeNode): Unit {
        node.expanded = true
        for (child in node.children) {
            expandNode(child)
        }
    }
    
    private func collapseNode(node: TreeNode): Unit {
        node.expanded = false
        for (child in node.children) {
            collapseNode(child)
        }
    }
    
    public func scrolled(xoffset: Float32, yoffset: Float32): Unit {
        _scrollOffset -= yoffset * 20.0
        if (_scrollOffset < 0.0) { _scrollOffset = 0.0 }
        refresh()
    }
    
    private func notifySelected(): Unit {
        match (_onSelected) {
            case Some(handler) =>
                match (_selectedNode) {
                    case Some(node) => handler(node)
                    case None => ()
                }
            case None => ()
        }
    }
    
    public override func createRenderer(): WidgetRenderer {
        return TreeRenderer(this)
    }
}

/**
 * 树形渲染器
 */
internal class TreeRenderer <: WidgetRenderer {
    private var _tree: Tree
    
    public init(tree: Tree) {
        _tree = tree
    }
    
    public func minSize(): Size {
        return Size(200.0, 150.0)
    }
    
    public func layout(size: Size): Unit {
        _tree.resize(size)
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        let theme = _tree.theme()
        
        // 绘制背景
        painter.fillRect(bounds, theme.inputBackgroundColor())
        
        // 绘制树节点
        match (_tree.root()) {
            case Some(root) =>
                var y = bounds.y + 4.0
                renderNode(painter, root, bounds.x + 4.0, y, 0, theme)
            case None => ()
        }
        
        // 绘制边框
        painter.strokeRect(bounds, theme.inputBorderColor(), 1.0)
    }
    
    private func renderNode(painter: Painter, node: TreeNode, x: Float32, startY: Float32, depth: Int64, theme: Theme): Unit {
        var y = startY
        let nodeHeight: Float32 = 28.0
        let indentWidth: Float32 = 20.0
        let nodeX = x + Float32(depth) * indentWidth
        
        // 绘制展开/折叠图标
        if (node.hasChildren()) {
            let icon = if (node.expanded) { "v" } else { ">" }
            painter.drawText(icon, Position(nodeX, y), theme.foregroundColor())
        }
        
        // 绘制节点标签
        painter.drawText(node.label, Position(nodeX + 16.0, y), theme.foregroundColor())
        
        y += nodeHeight
        
        // 递归绘制子节点
        if (node.expanded) {
            for (child in node.children) {
                renderNode(painter, child, x, y, depth + 1, theme)
            }
        }
    }
    
    public func refresh(): Unit {}
    public func destroy(): Unit {}
    public func objects(): ArrayList<CanvasObject> { return ArrayList<CanvasObject>() }
}

// ============================================================================
// 菜单组件
// ============================================================================

/**
 * 菜单项
 */
public class MenuAction {
    /**
     * 菜单项标签
     */
    public var label: String
    
    /**
     * 快捷键
     */
    public var shortcut: String
    
    /**
     * 是否禁用
     */
    public var disabled: Bool
    
    /**
     * 是否选中（用于复选菜单项）
     */
    public var checked: Bool
    
    /**
     * 点击回调
     */
    public var action: ?(() -> Unit)
    
    /**
     * 创建菜单项
     */
    public init(label: String, action: () -> Unit) {
        this.label = label
        this.shortcut = ""
        this.disabled = false
        this.checked = false
        this.action = Some(action)
    }
    
    /**
     * 创建带快捷键的菜单项
     */
    public init(label: String, shortcut: String, action: () -> Unit) {
        this.label = label
        this.shortcut = shortcut
        this.disabled = false
        this.checked = false
        this.action = Some(action)
    }
    
    /**
     * 触发菜单动作
     */
    public func trigger(): Unit {
        if (!disabled) {
            match (action) {
                case Some(a) => a()
                case None => ()
            }
        }
    }
}

/**
 * 菜单分隔符
 */
public class MenuSeparator {
    public init() {}
}

/**
 * 菜单
 */
public class Menu {
    private var _label: String
    private var _items: ArrayList<MenuAction>
    private var _submenus: ArrayList<Menu>
    
    /**
     * 创建菜单
     */
    public init(label: String) {
        _label = label
        _items = ArrayList<MenuAction>()
        _submenus = ArrayList<Menu>()
    }
    
    /**
     * 获取菜单标签
     */
    public func label(): String {
        return _label
    }
    
    /**
     * 添加菜单项
     */
    public func addAction(action: MenuAction): Unit {
        _items.add(action)
    }
    
    /**
     * 添加子菜单
     */
    public func addSubmenu(submenu: Menu): Unit {
        _submenus.add(submenu)
    }
    
    /**
     * 获取所有菜单项
     */
    public func items(): ArrayList<MenuAction> {
        return _items
    }
    
    /**
     * 获取所有子菜单
     */
    public func submenus(): ArrayList<Menu> {
        return _submenus
    }
}

/**
 * 右键上下文菜单
 */
public class ContextMenu {
    private var _items: ArrayList<MenuAction>
    private var _visible: Bool
    private var _position: Position
    
    /**
     * 创建上下文菜单
     */
    public init() {
        _items = ArrayList<MenuAction>()
        _visible = false
        _position = Position()
    }
    
    /**
     * 添加菜单项
     */
    public func addAction(action: MenuAction): Unit {
        _items.add(action)
    }
    
    /**
     * 获取所有菜单项
     */
    public func items(): ArrayList<MenuAction> {
        return _items
    }
    
    /**
     * 显示菜单
     */
    public func show(position: Position): Unit {
        _position = position
        _visible = true
    }
    
    /**
     * 隐藏菜单
     */
    public func hide(): Unit {
        _visible = false
    }
    
    /**
     * 是否可见
     */
    public func isVisible(): Bool {
        return _visible
    }
    
    /**
     * 获取位置
     */
    public func position(): Position {
        return _position
    }
}

// ============================================================================
// 便捷函数
// ============================================================================

/**
 * 创建表格
 */
public func table(columns: Array<TableColumn>): Table {
    let t = Table()
    t.setColumns(columns)
    return t
}

/**
 * 创建树
 */
public func tree(root: TreeNode): Tree {
    return Tree(root)
}

/**
 * 创建菜单
 */
public func menu(label: String, items: Array<MenuAction>): Menu {
    let m = Menu(label)
    for (item in items) {
        m.addAction(item)
    }
    return m
}

/**
 * 创建菜单动作
 */
public func menuAction(label: String, action: () -> Unit): MenuAction {
    return MenuAction(label, action)
}
