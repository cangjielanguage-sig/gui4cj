/**
 * gui4cj - 复选框和单选框组件
 * 
 * 本文件定义了复选框和单选框组件。
 */

package gui4cj

import std.collection.*

// ============================================================================
// 复选框组件
// ============================================================================

/**
 * 复选框组件
 * 
 * 用于选择单个布尔值。
 * 
 * 示例用法：
 * ```
 * let check = Check("记住密码") { checked =>
 *     println("选中状态: ${checked}")
 * }
 * ```
 */
public class Check <: Widget {
    private var _text: String
    private var _checked: Bool
    private var _onChanged: ?((Bool) -> Unit)
    
    /**
     * 创建复选框
     */
    public init() {
        super()
        _text = ""
        _checked = false
        _onChanged = None
    }
    
    /**
     * 创建带文本的复选框
     * 
     * @param text 复选框文本
     */
    public init(text: String) {
        super()
        _text = text
        _checked = false
        _onChanged = None
    }
    
    /**
     * 创建带回调的复选框
     * 
     * @param text 复选框文本
     * @param onChanged 状态变化回调
     */
    public init(text: String, onChanged: (Bool) -> Unit) {
        super()
        _text = text
        _checked = false
        _onChanged = Some(onChanged)
    }
    
    /**
     * 获取文本
     */
    public func text(): String {
        return _text
    }
    
    /**
     * 设置文本
     */
    public func setText(text: String): Unit {
        _text = text
        refresh()
    }
    
    /**
     * 获取选中状态
     */
    public func checked(): Bool {
        return _checked
    }
    
    /**
     * 设置选中状态
     */
    public func setChecked(checked: Bool): Unit {
        if (_checked != checked) {
            _checked = checked
            refresh()
            notifyChanged()
        }
    }
    
    /**
     * 切换选中状态
     */
    public func toggle(): Unit {
        setChecked(!_checked)
    }
    
    /**
     * 设置状态变化回调
     */
    public func setOnChanged(handler: (Bool) -> Unit): Unit {
        _onChanged = Some(handler)
    }
    
    public override func tapped(): Unit {
        if (_disabled) {
            return
        }
        toggle()
    }
    
    private func notifyChanged(): Unit {
        match (_onChanged) {
            case Some(handler) => handler(_checked)
            case None => ()
        }
    }
    
    public override func createRenderer(): WidgetRenderer {
        return CheckRenderer(this)
    }
}

/**
 * 复选框渲染器
 */
internal class CheckRenderer <: WidgetRenderer {
    private var _check: Check
    
    public init(check: Check) {
        _check = check
    }
    
    public func minSize(): Size {
        let theme = _check.theme()
        let padding = theme.padding()
        let checkSize = theme.iconSize()
        let painter = GLPainter()
        
        var width = checkSize + padding
        let text = _check.text()
        if (text.size > 0) {
            width += painter.measureText(text).width + padding
        }
        
        return Size(width, checkSize + padding)
    }
    
    public func layout(size: Size): Unit {
        _check.resize(size)
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        let theme = _check.theme()
        let padding = theme.padding()
        let checkSize: Float32 = 18.0
        let cornerRadius: Float32 = 2.0
        
        // 计算复选框位置
        let checkX = bounds.x + padding / 2.0
        let checkY = bounds.y + (bounds.height - checkSize) / 2.0
        let checkRect = Rect(checkX, checkY, checkSize, checkSize)
        
        // 绘制复选框背景
        let bgColor = if (_check.checked()) {
            if (_check.disabled()) { theme.disabledColor() } else { theme.primaryColor() }
        } else {
            theme.inputBackgroundColor()
        }
        painter.fillRoundedRect(checkRect, cornerRadius, bgColor)
        
        // 绘制边框
        let borderColor = if (_check.checked()) {
            bgColor
        } else if (_check.hovered()) {
            theme.primaryColor()
        } else {
            theme.inputBorderColor()
        }
        painter.strokeRect(checkRect, borderColor, theme.borderWidth())
        
        // 如果选中，绘制勾号
        if (_check.checked()) {
            let checkmarkColor = Colors.white
            // 简化的勾号：两条线
            let cx = checkX + checkSize / 2.0
            let cy = checkY + checkSize / 2.0
            painter.drawLine(
                Position(checkX + 4.0, cy),
                Position(cx - 1.0, checkY + checkSize - 5.0),
                checkmarkColor,
                2.0
            )
            painter.drawLine(
                Position(cx - 1.0, checkY + checkSize - 5.0),
                Position(checkX + checkSize - 4.0, checkY + 5.0),
                checkmarkColor,
                2.0
            )
        }
        
        // 绘制文本
        let text = _check.text()
        if (text.size > 0) {
            let textX = checkX + checkSize + padding
            let textSize = painter.measureText(text)
            let textY = bounds.y + (bounds.height - textSize.height) / 2.0
            let textColor = if (_check.disabled()) { theme.disabledColor() } else { theme.foregroundColor() }
            painter.drawText(text, Position(textX, textY), textColor)
        }
    }
    
    public func refresh(): Unit {}
    
    public func destroy(): Unit {}
    
    public func objects(): ArrayList<CanvasObject> {
        return ArrayList<CanvasObject>()
    }
}

// ============================================================================
// 单选框组件
// ============================================================================

/**
 * 单选框组组件
 * 
 * 用于在一组选项中选择一个。
 * 
 * 示例用法：
 * ```
 * let radio = RadioGroup(["选项1", "选项2", "选项3"]) { selected =>
 *     println("选中: ${selected}")
 * }
 * ```
 */
public class RadioGroup <: Widget {
    private var _options: ArrayList<String>
    private var _selected: Int64
    private var _onChanged: ?((String) -> Unit)
    private var _horizontal: Bool
    
    /**
     * 创建单选框组
     */
    public init() {
        super()
        _options = ArrayList<String>()
        _selected = -1
        _onChanged = None
        _horizontal = false
    }
    
    /**
     * 创建带选项的单选框组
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
        _onChanged = None
        _horizontal = false
    }
    
    /**
     * 创建带回调的单选框组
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
        _onChanged = Some(onChanged)
        _horizontal = false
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
     * 是否水平排列
     */
    public func horizontal(): Bool {
        return _horizontal
    }
    
    /**
     * 设置是否水平排列
     */
    public func setHorizontal(horizontal: Bool): Unit {
        _horizontal = horizontal
        refresh()
    }
    
    /**
     * 设置选择变化回调
     */
    public func setOnChanged(handler: (String) -> Unit): Unit {
        _onChanged = Some(handler)
    }
    
    /**
     * 选择指定索引
     */
    internal func select(index: Int64): Unit {
        if (_disabled) {
            return
        }
        setSelectedIndex(index)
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
        return RadioGroupRenderer(this)
    }
}

/**
 * 单选框组渲染器
 */
internal class RadioGroupRenderer <: WidgetRenderer {
    private var _group: RadioGroup
    
    public init(group: RadioGroup) {
        _group = group
    }
    
    public func minSize(): Size {
        let theme = _group.theme()
        let padding = theme.padding()
        let radioSize: Float32 = 18.0
        let options = _group.options()
        let painter = GLPainter()
        
        var width: Float32 = 0.0
        var height: Float32 = 0.0
        
        for (opt in options) {
            let textSize = painter.measureText(opt)
            let itemWidth = radioSize + padding + textSize.width
            let itemHeight = radioSize + padding
            
            if (_group.horizontal()) {
                width += itemWidth + padding
                height = if (itemHeight > height) { itemHeight } else { height }
            } else {
                width = if (itemWidth > width) { itemWidth } else { width }
                height += itemHeight
            }
        }
        
        return Size(width + padding, height + padding)
    }
    
    public func layout(size: Size): Unit {
        _group.resize(size)
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        let theme = _group.theme()
        let padding = theme.padding()
        let radioSize: Float32 = 18.0
        let options = _group.options()
        
        var x = bounds.x + padding / 2.0
        var y = bounds.y + padding / 2.0
        
        for (i in 0..(options.size)) {
            let opt = options[i]
            let isSelected = Int64(i) == _group.selectedIndex()
            
            // 绘制单选按钮圆圈
            let circleX = x + radioSize / 2.0
            let circleY = y + radioSize / 2.0
            
            // 外圈
            let borderColor = if (isSelected) { theme.primaryColor() } else { theme.inputBorderColor() }
            painter.strokeCircle(Position(circleX, circleY), radioSize / 2.0, borderColor, theme.borderWidth())
            
            // 如果选中，绘制内圈
            if (isSelected) {
                painter.fillCircle(Position(circleX, circleY), radioSize / 2.0 - 4.0, theme.primaryColor())
            }
            
            // 绘制文本
            let textX = x + radioSize + padding / 2.0
            let textSize = painter.measureText(opt)
            let textY = y + (radioSize - textSize.height) / 2.0
            let textColor = if (_group.disabled()) { theme.disabledColor() } else { theme.foregroundColor() }
            painter.drawText(opt, Position(textX, textY), textColor)
            
            // 更新位置
            if (_group.horizontal()) {
                x += radioSize + padding + textSize.width + padding
            } else {
                y += radioSize + padding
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
// 便捷函数
// ============================================================================

/**
 * 创建复选框
 * 
 * @param text 文本
 * @param onChanged 状态变化回调
 * @return 复选框组件
 */
public func check(text: String, onChanged: (Bool) -> Unit): Check {
    return Check(text, onChanged)
}

/**
 * 创建单选框组
 * 
 * @param options 选项列表
 * @param onChanged 选择变化回调
 * @return 单选框组组件
 */
public func radioGroup(options: Array<String>, onChanged: (String) -> Unit): RadioGroup {
    return RadioGroup(options, onChanged)
}
