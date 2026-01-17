/**
 * gui4cj - 输入框组件
 * 
 * 本文件定义了输入框组件，用于文本输入。
 */

package gui4cj

import std.collection.*

// ============================================================================
// 输入框组件
// ============================================================================

/**
 * 输入框组件
 * 
 * 用于单行或多行文本输入。
 * 
 * 示例用法：
 * ```
 * let entry = Entry()
 * entry.setPlaceholder("请输入用户名")
 * entry.setOnChanged { text =>
 *     println("输入内容: ${text}")
 * }
 * ```
 */
public class Entry <: Widget & TypedKey & TypedRune {
    private var _text: String
    private var _placeholder: String
    private var _multiLine: Bool
    private var _password: Bool
    private var _readOnly: Bool
    private var _onChanged: ?((String) -> Unit)
    private var _onSubmitted: ?((String) -> Unit)
    private var _validator: ?((String) -> ?String)
    private var _cursorPosition: Int64
    private var _selectionStart: Int64
    private var _selectionEnd: Int64
    
    /**
     * 创建输入框
     */
    public init() {
        super()
        _text = ""
        _placeholder = ""
        _multiLine = false
        _password = false
        _readOnly = false
        _onChanged = None
        _onSubmitted = None
        _validator = None
        _cursorPosition = 0
        _selectionStart = 0
        _selectionEnd = 0
    }
    
    /**
     * 创建带占位符的输入框
     * 
     * @param placeholder 占位符文本
     */
    public init(placeholder: String) {
        super()
        _text = ""
        _placeholder = placeholder
        _multiLine = false
        _password = false
        _readOnly = false
        _onChanged = None
        _onSubmitted = None
        _validator = None
        _cursorPosition = 0
        _selectionStart = 0
        _selectionEnd = 0
    }
    
    /**
     * 获取文本内容
     */
    public func text(): String {
        return _text
    }
    
    /**
     * 设置文本内容
     * 
     * @param text 新文本
     */
    public func setText(text: String): Unit {
        _text = text
        _cursorPosition = Int64(text.size)
        _selectionStart = _cursorPosition
        _selectionEnd = _cursorPosition
        refresh()
        notifyChanged()
    }
    
    /**
     * 获取占位符
     */
    public func placeholder(): String {
        return _placeholder
    }
    
    /**
     * 设置占位符
     * 
     * @param placeholder 占位符文本
     */
    public func setPlaceholder(placeholder: String): Unit {
        _placeholder = placeholder
        refresh()
    }
    
    /**
     * 是否多行模式
     */
    public func multiLine(): Bool {
        return _multiLine
    }
    
    /**
     * 设置多行模式
     * 
     * @param multiLine 是否多行
     */
    public func setMultiLine(multiLine: Bool): Unit {
        _multiLine = multiLine
        refresh()
    }
    
    /**
     * 是否密码模式
     */
    public func password(): Bool {
        return _password
    }
    
    /**
     * 设置密码模式
     * 
     * @param password 是否密码模式
     */
    public func setPassword(password: Bool): Unit {
        _password = password
        refresh()
    }
    
    /**
     * 是否只读
     */
    public func readOnly(): Bool {
        return _readOnly
    }
    
    /**
     * 设置只读
     * 
     * @param readOnly 是否只读
     */
    public func setReadOnly(readOnly: Bool): Unit {
        _readOnly = readOnly
        refresh()
    }
    
    /**
     * 设置内容变化回调
     * 
     * @param handler 变化回调
     */
    public func setOnChanged(handler: (String) -> Unit): Unit {
        _onChanged = Some(handler)
    }
    
    /**
     * 设置提交回调（按回车时触发）
     * 
     * @param handler 提交回调
     */
    public func setOnSubmitted(handler: (String) -> Unit): Unit {
        _onSubmitted = Some(handler)
    }
    
    /**
     * 设置验证器
     * 
     * @param validator 验证函数，返回错误消息或None
     */
    public func setValidator(validator: (String) -> ?String): Unit {
        _validator = Some(validator)
    }
    
    /**
     * 验证输入
     * 
     * @return 错误消息或None
     */
    public func validate(): ?String {
        match (_validator) {
            case Some(v) => return v(_text)
            case None => return None
        }
    }
    
    /**
     * 获取光标位置
     */
    public func cursorPosition(): Int64 {
        return _cursorPosition
    }
    
    /**
     * 设置光标位置
     */
    public func setCursorPosition(pos: Int64): Unit {
        _cursorPosition = if (pos < 0) { 0 } else if (pos > Int64(_text.size)) { Int64(_text.size) } else { pos }
        _selectionStart = _cursorPosition
        _selectionEnd = _cursorPosition
        refresh()
    }
    
    /**
     * 选择全部
     */
    public func selectAll(): Unit {
        _selectionStart = 0
        _selectionEnd = Int64(_text.size)
        _cursorPosition = _selectionEnd
        refresh()
    }
    
    /**
     * 清除选择
     */
    public func clearSelection(): Unit {
        _selectionStart = _cursorPosition
        _selectionEnd = _cursorPosition
        refresh()
    }
    
    // ========== TypedKey接口实现 ==========
    
    public func keyDown(key: KeyCode): Unit {
        if (_readOnly) {
            return
        }
        
        let code = key.code()
        
        // 处理特殊按键
        if (code == Keys.Backspace.code()) {
            if (_cursorPosition > 0 && _text.size > 0) {
                // 简化实现：删除最后一个字符
                _text = substringBefore(_text, _cursorPosition - 1) + substringAfter(_text, _cursorPosition)
                _cursorPosition -= 1
                _selectionStart = _cursorPosition
                _selectionEnd = _cursorPosition
                refresh()
                notifyChanged()
            }
        } else if (code == Keys.Delete.code()) {
            if (_cursorPosition < Int64(_text.size)) {
                _text = substringBefore(_text, _cursorPosition) + substringAfter(_text, _cursorPosition + 1)
                refresh()
                notifyChanged()
            }
        } else if (code == Keys.Left.code()) {
            if (_cursorPosition > 0) {
                _cursorPosition -= 1
                _selectionStart = _cursorPosition
                _selectionEnd = _cursorPosition
                refresh()
            }
        } else if (code == Keys.Right.code()) {
            if (_cursorPosition < Int64(_text.size)) {
                _cursorPosition += 1
                _selectionStart = _cursorPosition
                _selectionEnd = _cursorPosition
                refresh()
            }
        } else if (code == Keys.Home.code()) {
            _cursorPosition = 0
            _selectionStart = _cursorPosition
            _selectionEnd = _cursorPosition
            refresh()
        } else if (code == Keys.End.code()) {
            _cursorPosition = Int64(_text.size)
            _selectionStart = _cursorPosition
            _selectionEnd = _cursorPosition
            refresh()
        } else if (code == Keys.Enter.code()) {
            if (_multiLine) {
                insertRune(Rune(10))  // '\n'
            } else {
                match (_onSubmitted) {
                    case Some(handler) => handler(_text)
                    case None => ()
                }
            }
        }
    }
    
    // 辅助函数：获取字符串的前部分
    private func substringBefore(s: String, end: Int64): String {
        var result = ""
        var i: Int64 = 0
        for (c in s) {
            if (i >= end) {
                break
            }
            result += c.toString()
            i += 1
        }
        return result
    }
    
    // 辅助函数：获取字符串的后部分
    private func substringAfter(s: String, start: Int64): String {
        var result = ""
        var i: Int64 = 0
        for (c in s) {
            if (i >= start) {
                result += c.toString()
            }
            i += 1
        }
        return result
    }
    
    public func keyUp(key: KeyCode): Unit {
        // 默认实现：什么都不做
    }
    
    // ========== TypedRune接口实现 ==========
    
    public func typedRune(r: Rune): Unit {
        if (_readOnly) {
            return
        }
        
        insertRune(r)
    }
    
    private func insertRune(r: Rune): Unit {
        let before = substringBefore(_text, _cursorPosition)
        let after = substringAfter(_text, _cursorPosition)
        _text = before + r.toString() + after
        _cursorPosition += 1
        _selectionStart = _cursorPosition
        _selectionEnd = _cursorPosition
        refresh()
        notifyChanged()
    }
    
    private func notifyChanged(): Unit {
        match (_onChanged) {
            case Some(handler) => handler(_text)
            case None => ()
        }
    }
    
    public override func createRenderer(): WidgetRenderer {
        return EntryRenderer(this)
    }
}

/**
 * 输入框渲染器
 */
internal class EntryRenderer <: WidgetRenderer {
    private var _entry: Entry
    
    public init(entry: Entry) {
        _entry = entry
    }
    
    public func minSize(): Size {
        let theme = _entry.theme()
        let padding = theme.padding()
        let lineHeight = theme.lineHeight()
        
        var height = lineHeight + padding * 2.0
        if (_entry.multiLine()) {
            height = lineHeight * 3.0 + padding * 2.0
        }
        
        return Size(200.0, height)
    }
    
    public func layout(size: Size): Unit {
        _entry.resize(size)
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        let theme = _entry.theme()
        let padding = theme.padding()
        let cornerRadius = theme.cornerRadius()
        
        // 绘制背景
        painter.fillRoundedRect(bounds, cornerRadius, theme.inputBackgroundColor())
        
        // 绘制边框
        let borderColor = if (_entry.focused()) { theme.focusColor() } else { theme.inputBorderColor() }
        painter.strokeRect(bounds, borderColor, theme.borderWidth())
        
        // 绘制文本或占位符
        let text = _entry.text()
        let displayText = if (_entry.password()) {
            // 用星号替换每个字符
            var masked = ""
            for (_ in 0..text.size) {
                masked += "*"
            }
            masked
        } else {
            text
        }
        
        let textColor = if (text.isEmpty()) {
            theme.placeholderColor()
        } else if (_entry.disabled()) {
            theme.disabledColor()
        } else {
            theme.foregroundColor()
        }
        
        let displayStr = if (text.isEmpty()) { _entry.placeholder() } else { displayText }
        
        let x = bounds.x + padding
        let y = bounds.y + padding
        
        painter.drawText(displayStr, Position(x, y), textColor)
        
        // 如果有焦点，绘制光标
        if (_entry.focused() && !_entry.readOnly()) {
            let cursorPos = _entry.cursorPosition()
            // 简化实现：光标位置基于字符数估算
            let charWidth: Float32 = 8.0
            let cursorX = x + Float32(cursorPos) * charWidth
            let cursorY = y
            let cursorHeight = theme.lineHeight()
            
            painter.drawLine(
                Position(cursorX, cursorY),
                Position(cursorX, cursorY + cursorHeight),
                theme.foregroundColor(),
                1.0
            )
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
}

// ============================================================================
// 便捷函数
// ============================================================================

/**
 * 创建输入框
 * 
 * @return 输入框组件
 */
public func entry(): Entry {
    return Entry()
}

/**
 * 创建带占位符的输入框
 * 
 * @param placeholder 占位符
 * @return 输入框组件
 */
public func entryWithPlaceholder(placeholder: String): Entry {
    return Entry(placeholder)
}

/**
 * 创建密码输入框
 * 
 * @return 密码输入框组件
 */
public func passwordEntry(): Entry {
    let e = Entry()
    e.setPassword(true)
    e.setPlaceholder("密码")
    return e
}

/**
 * 创建多行输入框
 * 
 * @return 多行输入框组件
 */
public func multiLineEntry(): Entry {
    let e = Entry()
    e.setMultiLine(true)
    return e
}
