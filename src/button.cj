/**
 * gui4cj - 按钮组件
 * 
 * 本文件定义了按钮组件。
 */

package gui4cj

import std.collection.*

// ============================================================================
// 按钮组件
// ============================================================================

/**
 * 按钮组件
 * 
 * 可点击的按钮，支持文本和图标。
 * 
 * 示例用法：
 * ```
 * let btn = Button("Click Me") {
 *     println("Button clicked!")
 * }
 * ```
 */
public class Button <: Widget {
    private var _text: String
    private var _icon: ?Resource
    private var _onTapped: ?(() -> Unit)
    private var _importance: ButtonImportance
    private var _iconPlacement: IconPlacement
    private var _pressed: Bool
    
    /**
     * 创建空按钮
     */
    public init() {
        super()
        _text = ""
        _icon = None
        _onTapped = None
        _importance = ButtonImportance.Medium
        _iconPlacement = IconPlacement.Leading
        _pressed = false
    }
    
    /**
     * 创建文本按钮
     * 
     * @param text 按钮文本
     */
    public init(text: String) {
        super()
        _text = text
        _icon = None
        _onTapped = None
        _importance = ButtonImportance.Medium
        _iconPlacement = IconPlacement.Leading
        _pressed = false
    }
    
    /**
     * 创建带点击事件的按钮
     * 
     * @param text 按钮文本
     * @param onTapped 点击回调
     */
    public init(text: String, onTapped: () -> Unit) {
        super()
        _text = text
        _icon = None
        _onTapped = Some(onTapped)
        _importance = ButtonImportance.Medium
        _iconPlacement = IconPlacement.Leading
        _pressed = false
    }
    
    /**
     * 创建图标按钮
     * 
     * @param icon 图标资源
     * @param onTapped 点击回调
     */
    public init(icon: Resource, onTapped: () -> Unit) {
        super()
        _text = ""
        _icon = Some(icon)
        _onTapped = Some(onTapped)
        _importance = ButtonImportance.Medium
        _iconPlacement = IconPlacement.Leading
        _pressed = false
    }
    
    /**
     * 获取按钮文本
     */
    public func text(): String {
        return _text
    }
    
    /**
     * 设置按钮文本
     * 
     * @param text 新文本
     */
    public func setText(text: String): Unit {
        _text = text
        refresh()
    }
    
    /**
     * 获取图标
     */
    public func icon(): ?Resource {
        return _icon
    }
    
    /**
     * 设置图标
     * 
     * @param icon 图标资源
     */
    public func setIcon(icon: Resource): Unit {
        _icon = Some(icon)
        refresh()
    }
    
    /**
     * 设置点击回调
     * 
     * @param handler 点击回调函数
     */
    public func setOnTapped(handler: () -> Unit): Unit {
        _onTapped = Some(handler)
    }
    
    /**
     * 获取重要性级别
     */
    public func importance(): ButtonImportance {
        return _importance
    }
    
    /**
     * 设置重要性级别
     * 
     * @param importance 重要性级别
     */
    public func setImportance(importance: ButtonImportance): Unit {
        _importance = importance
        refresh()
    }
    
    /**
     * 获取图标位置
     */
    public func iconPlacement(): IconPlacement {
        return _iconPlacement
    }
    
    /**
     * 设置图标位置
     * 
     * @param placement 图标位置
     */
    public func setIconPlacement(placement: IconPlacement): Unit {
        _iconPlacement = placement
        refresh()
    }
    
    /**
     * 是否按下状态
     */
    public func pressed(): Bool {
        return _pressed
    }
    
    public override func tapped(): Unit {
        if (_disabled) {
            return
        }
        
        match (_onTapped) {
            case Some(handler) => handler()
            case None => ()
        }
    }
    
    public override func createRenderer(): WidgetRenderer {
        return ButtonRenderer(this)
    }
}

/**
 * 按钮重要性级别
 */
public enum ButtonImportance {
    /**
     * 低重要性（文本按钮）
     */
    Low
    
    /**
     * 中等重要性（默认）
     */
    | Medium
    
    /**
     * 高重要性（强调按钮）
     */
    | High
    
    /**
     * 危险操作
     */
    | Danger
}

/**
 * 图标位置
 */
public enum IconPlacement {
    /**
     * 图标在前
     */
    Leading
    
    /**
     * 图标在后
     */
    | Trailing
}

/**
 * 按钮渲染器
 */
internal class ButtonRenderer <: WidgetRenderer {
    private var _button: Button
    
    public init(button: Button) {
        _button = button
    }
    
    public func minSize(): Size {
        let theme = _button.theme()
        let padding = theme.padding()
        let painter = GLPainter()
        
        var width = padding * 2.0
        var height = theme.lineHeight() + padding * 2.0
        
        // 添加文本宽度
        let text = _button.text()
        if (text.size > 0) {
            let textSize = painter.measureText(text)
            width += textSize.width
        }
        
        // 添加图标宽度
        match (_button.icon()) {
            case Some(_) =>
                width += theme.buttonIconSize()
                if (text.size > 0) {
                    width += theme.iconInlinePadding()
                }
            case None => ()
        }
        
        return Size(width, height)
    }
    
    public func layout(size: Size): Unit {
        _button.resize(size)
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        let theme = _button.theme()
        let padding = theme.padding()
        let cornerRadius = theme.cornerRadius()
        
        // 确定背景颜色
        let bgColor = getBackgroundColor()
        let textColor = getTextColor()
        
        // 绘制背景
        painter.fillRoundedRect(bounds, cornerRadius, bgColor)
        
        // 如果是高重要性，添加边框
        let isHigh = match (_button.importance()) {
            case ButtonImportance.High => true
            case _ => false
        }
        if (isHigh) {
            painter.strokeRect(bounds, theme.primaryColor(), theme.borderWidth())
        }
        
        // 绘制文本
        let text = _button.text()
        if (text.size > 0) {
            let textSize = painter.measureText(text)
            let x = bounds.x + (bounds.width - textSize.width) / 2.0
            let y = bounds.y + (bounds.height - textSize.height) / 2.0
            painter.drawText(text, Position(x, y), textColor)
        }
    }
    
    public func refresh(): Unit {
        // 触发重绘
    }
    
    public func destroy(): Unit {
        // 什么都不做
    }
    
    public func objects(): ArrayList<CanvasObject> {
        return ArrayList<CanvasObject>()
    }
    
    private func getBackgroundColor(): Color {
        let theme = _button.theme()
        
        if (_button.disabled()) {
            return theme.disabledColor()
        }
        
        match (_button.importance()) {
            case ButtonImportance.Low =>
                if (_button.hovered()) {
                    return theme.buttonHoverColor().withAlpha(0.3)
                }
                return Colors.transparent
                
            case ButtonImportance.Medium =>
                if (_button.pressed() || _button.hovered()) {
                    return theme.buttonHoverColor()
                }
                return theme.buttonColor()
                
            case ButtonImportance.High =>
                if (_button.pressed() || _button.hovered()) {
                    return theme.primaryColor().withAlpha(0.8)
                }
                return theme.primaryColor()
                
            case ButtonImportance.Danger =>
                if (_button.pressed() || _button.hovered()) {
                    return theme.errorColor().withAlpha(0.8)
                }
                return theme.errorColor()
        }
    }
    
    private func getTextColor(): Color {
        let theme = _button.theme()
        
        if (_button.disabled()) {
            return theme.disabledColor()
        }
        
        match (_button.importance()) {
            case ButtonImportance.Low => return theme.primaryColor()
            case ButtonImportance.Medium => return theme.foregroundColor()
            case ButtonImportance.High => return Colors.white
            case ButtonImportance.Danger => return Colors.white
        }
    }
}

// ============================================================================
// 便捷函数
// ============================================================================

/**
 * 创建文本按钮
 * 
 * @param text 按钮文本
 * @param onTapped 点击回调
 * @return 按钮组件
 */
public func button(text: String, onTapped: () -> Unit): Button {
    return Button(text, onTapped)
}

/**
 * 创建主按钮
 * 
 * @param text 按钮文本
 * @param onTapped 点击回调
 * @return 按钮组件
 */
public func primaryButton(text: String, onTapped: () -> Unit): Button {
    let btn = Button(text, onTapped)
    btn.setImportance(ButtonImportance.High)
    return btn
}

/**
 * 创建危险按钮
 * 
 * @param text 按钮文本
 * @param onTapped 点击回调
 * @return 按钮组件
 */
public func dangerButton(text: String, onTapped: () -> Unit): Button {
    let btn = Button(text, onTapped)
    btn.setImportance(ButtonImportance.Danger)
    return btn
}

/**
 * 创建文本样式按钮
 * 
 * @param text 按钮文本
 * @param onTapped 点击回调
 * @return 按钮组件
 */
public func textButton(text: String, onTapped: () -> Unit): Button {
    let btn = Button(text, onTapped)
    btn.setImportance(ButtonImportance.Low)
    return btn
}
