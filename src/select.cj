/**
 * gui4cj - 下拉选择框组件
 * 
 * 本文件定义了下拉选择框组件。
 */

package gui4cj

import std.collection.*

// ============================================================================
// 下拉选择框组件
// ============================================================================

/**
 * 下拉选择框组件
 * 
 * 用于从下拉列表中选择一个选项。
 * 
 * 示例用法：
 * ```
 * let sel = Select(["选项1", "选项2", "选项3"]) { selected =>
 *     println("选中: ${selected}")
 * }
 * ```
 */
public class Select <: Widget {
    private var _options: ArrayList<String>
    private var _selected: Int64
    private var _placeholder: String
    private var _onChanged: ?((String) -> Unit)
    private var _expanded: Bool
    
    /**
     * 创建下拉选择框
     */
    public init() {
        super()
        _options = ArrayList<String>()
        _selected = -1
        _placeholder = "请选择..."
        _onChanged = None
        _expanded = false
    }
    
    /**
     * 创建带选项的下拉选择框
     * 
     * @param options 选项列表
     */
    public init(options: Array<String>) {
        super()
        _options = ArrayList<String>()
        for (opt in options) {
            _options.add(opt)
        }
        _selected = -1
        _placeholder = "请选择..."
        _onChanged = None
        _expanded = false
    }
    
    /**
     * 创建带回调的下拉选择框
     * 
     * @param options 选项列表
     * @param onChanged 选择变化回调
     */
    public init(options: Array<String>, onChanged: (String) -> Unit) {
        super()
        _options = ArrayList<String>()
        for (opt in options) {
            _options.add(opt)
        }
        _selected = -1
        _placeholder = "请选择..."
        _onChanged = Some(onChanged)
        _expanded = false
    }
    
    /**
     * 获取选项列表
     */
    public func options(): ArrayList<String> {
        return _options
    }
    
    /**
     * 设置选项列表
     */
    public func setOptions(options: Array<String>): Unit {
        _options.clear()
        for (opt in options) {
            _options.add(opt)
        }
        _selected = -1
        refresh()
    }
    
    /**
     * 添加选项
     */
    public func appendOption(option: String): Unit {
        _options.add(option)
        refresh()
    }
    
    /**
     * 获取占位符
     */
    public func placeholder(): String {
        return _placeholder
    }
    
    /**
     * 设置占位符
     */
    public func setPlaceholder(placeholder: String): Unit {
        _placeholder = placeholder
        refresh()
    }
    
    /**
     * 获取选中索引
     */
    public func selectedIndex(): Int64 {
        return _selected
    }
    
    /**
     * 设置选中索引
     */
    public func setSelectedIndex(index: Int64): Unit {
        if (index >= -1 && index < Int64(_options.size)) {
            _selected = index
            refresh()
            notifyChanged()
        }
    }
    
    /**
     * 获取选中的值
     */
    public func selected(): ?String {
        if (_selected >= 0 && _selected < Int64(_options.size)) {
            return Some(_options[_selected])
        }
        return None
    }
    
    /**
     * 设置选中的值
     */
    public func setSelected(value: String): Unit {
        for (i in 0..(_options.size)) {
            if (_options[i] == value) {
                setSelectedIndex(Int64(i))
                return
            }
        }
    }
    
    /**
     * 是否展开
     */
    public func expanded(): Bool {
        return _expanded
    }
    
    /**
     * 设置是否展开
     */
    public func setExpanded(expanded: Bool): Unit {
        _expanded = expanded
        refresh()
    }
    
    /**
     * 切换展开状态
     */
    public func toggleExpanded(): Unit {
        setExpanded(!_expanded)
    }
    
    /**
     * 设置选择变化回调
     */
    public func setOnChanged(handler: (String) -> Unit): Unit {
        _onChanged = Some(handler)
    }
    
    public override func tapped(): Unit {
        if (_disabled) {
            return
        }
        toggleExpanded()
    }
    
    private func notifyChanged(): Unit {
        match (_onChanged) {
            case Some(handler) =>
                match (selected()) {
                    case Some(value) => handler(value)
                    case None => ()
                }
            case None => ()
        }
    }
    
    public override func createRenderer(): WidgetRenderer {
        return SelectRenderer(this)
    }
}

/**
 * 下拉选择框渲染器
 */
internal class SelectRenderer <: WidgetRenderer {
    private var _select: Select
    
    public init(select: Select) {
        _select = select
    }
    
    public func minSize(): Size {
        let theme = _select.theme()
        let padding = theme.padding()
        let lineHeight = theme.lineHeight()
        let painter = GLPainter()
        
        var maxWidth: Float32 = 100.0
        for (opt in _select.options()) {
            let textSize = painter.measureText(opt)
            if (textSize.width > maxWidth) {
                maxWidth = textSize.width
            }
        }
        
        // 添加下拉箭头空间
        let arrowWidth: Float32 = 20.0
        
        return Size(maxWidth + padding * 2.0 + arrowWidth, lineHeight + padding * 2.0)
    }
    
    public func layout(size: Size): Unit {
        _select.resize(size)
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        let theme = _select.theme()
        let padding = theme.padding()
        let cornerRadius = theme.cornerRadius()
        
        // 绘制背景
        let bgColor = if (_select.hovered()) { theme.buttonHoverColor() } else { theme.inputBackgroundColor() }
        painter.fillRoundedRect(bounds, cornerRadius, bgColor)
        
        // 绘制边框
        let borderColor = if (_select.focused()) { theme.focusColor() } else { theme.inputBorderColor() }
        painter.strokeRect(bounds, borderColor, theme.borderWidth())
        
        // 绘制选中文本或占位符
        let displayText = match (_select.selected()) {
            case Some(value) => value
            case None => _select.placeholder()
        }
        let textColor = match (_select.selected()) {
            case Some(_) => if (_select.disabled()) { theme.disabledColor() } else { theme.foregroundColor() }
            case None => theme.placeholderColor()
        }
        
        let textX = bounds.x + padding
        let textSize = painter.measureText(displayText)
        let textY = bounds.y + (bounds.height - textSize.height) / 2.0
        painter.drawText(displayText, Position(textX, textY), textColor)
        
        // 绘制下拉箭头
        let arrowSize: Float32 = 8.0
        let arrowX = bounds.x + bounds.width - padding - arrowSize
        let arrowY = bounds.y + bounds.height / 2.0
        
        // 简单的向下箭头
        let arrowColor = theme.foregroundColor()
        painter.drawLine(
            Position(arrowX, arrowY - arrowSize / 2.0),
            Position(arrowX + arrowSize / 2.0, arrowY + arrowSize / 2.0),
            arrowColor,
            2.0
        )
        painter.drawLine(
            Position(arrowX + arrowSize / 2.0, arrowY + arrowSize / 2.0),
            Position(arrowX + arrowSize, arrowY - arrowSize / 2.0),
            arrowColor,
            2.0
        )
        
        // 如果展开，绘制下拉列表
        if (_select.expanded()) {
            renderDropdown(painter, bounds)
        }
    }
    
    private func renderDropdown(painter: Painter, bounds: Rect): Unit {
        let theme = _select.theme()
        let padding = theme.padding()
        let lineHeight = theme.lineHeight()
        let options = _select.options()
        
        // 计算下拉列表区域
        let dropdownHeight = Float32(options.size) * (lineHeight + padding) + padding
        let dropdownRect = Rect(
            bounds.x,
            bounds.y + bounds.height + 2.0,
            bounds.width,
            dropdownHeight
        )
        
        // 绘制下拉列表背景
        painter.fillRoundedRect(dropdownRect, theme.cornerRadius(), theme.inputBackgroundColor())
        painter.strokeRect(dropdownRect, theme.inputBorderColor(), theme.borderWidth())
        
        // 绘制选项
        var y = dropdownRect.y + padding / 2.0
        for (i in 0..(options.size)) {
            let opt = options[i]
            let isSelected = Int64(i) == _select.selectedIndex()
            
            // 如果选中，绘制高亮背景
            if (isSelected) {
                let itemRect = Rect(
                    dropdownRect.x + 2.0,
                    y,
                    dropdownRect.width - 4.0,
                    lineHeight + padding
                )
                painter.fillRect(itemRect, theme.selectionColor())
            }
            
            // 绘制文本
            let textX = dropdownRect.x + padding
            let textSize = painter.measureText(opt)
            let textY = y + (lineHeight + padding - textSize.height) / 2.0
            painter.drawText(opt, Position(textX, textY), theme.foregroundColor())
            
            y += lineHeight + padding
        }
    }
    
    public func refresh(): Unit {}
    
    public func destroy(): Unit {}
    
    public func objects(): ArrayList<CanvasObject> {
        return ArrayList<CanvasObject>()
    }
}

// ============================================================================
// 便捷函数
// ============================================================================

/**
 * 创建下拉选择框
 * 
 * @param options 选项列表
 * @param onChanged 选择变化回调
 * @return 下拉选择框组件
 */
public func select(options: Array<String>, onChanged: (String) -> Unit): Select {
    return Select(options, onChanged)
}
