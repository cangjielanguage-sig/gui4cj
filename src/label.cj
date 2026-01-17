/**
 * gui4cj - 标签组件
 * 
 * 本文件定义了标签组件，用于显示文本。
 */

package gui4cj

import std.collection.*

// ============================================================================
// 标签组件
// ============================================================================

/**
 * 标签组件
 * 
 * 用于显示静态文本内容。
 * 
 * 示例用法：
 * ```
 * let label = Label("Hello, World!")
 * label.setAlignment(TextAlign.Center)
 * ```
 */
public class Label <: Widget {
    private var _text: String
    private var _alignment: TextAlign
    private var _wrapping: TextWrapping
    private var _textStyle: TextStyle
    private var _truncation: TextTruncation
    
    /**
     * 创建空标签
     */
    public init() {
        super()
        _text = ""
        _alignment = TextAlign.Left
        _wrapping = TextWrapping.None
        _textStyle = TextStyle.Body
        _truncation = TextTruncation.None
    }
    
    /**
     * 创建带文本的标签
     * 
     * @param text 标签文本
     */
    public init(text: String) {
        super()
        _text = text
        _alignment = TextAlign.Left
        _wrapping = TextWrapping.None
        _textStyle = TextStyle.Body
        _truncation = TextTruncation.None
    }
    
    /**
     * 获取文本
     */
    public func text(): String {
        return _text
    }
    
    /**
     * 设置文本
     * 
     * @param text 新文本
     */
    public func setText(text: String): Unit {
        _text = text
        refresh()
    }
    
    /**
     * 获取对齐方式
     */
    public func alignment(): TextAlign {
        return _alignment
    }
    
    /**
     * 设置对齐方式
     * 
     * @param alignment 对齐方式
     */
    public func setAlignment(alignment: TextAlign): Unit {
        _alignment = alignment
        refresh()
    }
    
    /**
     * 获取换行模式
     */
    public func wrapping(): TextWrapping {
        return _wrapping
    }
    
    /**
     * 设置换行模式
     * 
     * @param wrapping 换行模式
     */
    public func setWrapping(wrapping: TextWrapping): Unit {
        _wrapping = wrapping
        refresh()
    }
    
    /**
     * 获取文本样式
     */
    public func textStyle(): TextStyle {
        return _textStyle
    }
    
    /**
     * 设置文本样式
     * 
     * @param style 文本样式
     */
    public func setTextStyle(style: TextStyle): Unit {
        _textStyle = style
        refresh()
    }
    
    /**
     * 获取截断模式
     */
    public func truncation(): TextTruncation {
        return _truncation
    }
    
    /**
     * 设置截断模式
     * 
     * @param truncation 截断模式
     */
    public func setTruncation(truncation: TextTruncation): Unit {
        _truncation = truncation
        refresh()
    }
    
    public override func createRenderer(): WidgetRenderer {
        return LabelRenderer(this)
    }
}

/**
 * 文本换行模式
 */
public enum TextWrapping {
    /**
     * 不换行
     */
    None
    
    /**
     * 按字符换行
     */
    | Break
    
    /**
     * 按单词换行
     */
    | Word
}

/**
 * 文本样式
 */
public enum TextStyle {
    /**
     * 正文
     */
    Body
    
    /**
     * 标题
     */
    | Heading
    
    /**
     * 副标题
     */
    | SubHeading
    
    /**
     * 说明文字
     */
    | Caption
}

/**
 * 文本截断模式
 */
public enum TextTruncation {
    /**
     * 不截断
     */
    None
    
    /**
     * 省略号
     */
    | Ellipsis
    
    /**
     * 裁剪
     */
    | Clip
}

/**
 * 标签渲染器
 */
internal class LabelRenderer <: WidgetRenderer {
    private var _label: Label
    
    public init(label: Label) {
        _label = label
    }
    
    public func minSize(): Size {
        let theme = _label.theme()
        let textSize = getTextSize()
        let painter = GLPainter()
        let measured = painter.measureText(_label.text())
        return Size(measured.width + theme.padding() * 2.0, measured.height + theme.padding() * 2.0)
    }
    
    public func layout(size: Size): Unit {
        _label.resize(size)
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        let theme = _label.theme()
        let text = _label.text()
        let color = if (_label.disabled()) { theme.disabledColor() } else { theme.foregroundColor() }
        
        // 计算文本位置
        let textSize = painter.measureText(text)
        var x = bounds.x + theme.padding()
        let y = bounds.y + (bounds.height - textSize.height) / 2.0
        
        // 根据对齐方式调整位置
        match (_label.alignment()) {
            case TextAlign.Left => ()
            case TextAlign.Center => 
                x = bounds.x + (bounds.width - textSize.width) / 2.0
            case TextAlign.Right =>
                x = bounds.x + bounds.width - textSize.width - theme.padding()
        }
        
        painter.drawText(text, Position(x, y), color)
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
    
    private func getTextSize(): Float32 {
        let theme = _label.theme()
        return match (_label.textStyle()) {
            case TextStyle.Body => theme.textSize()
            case TextStyle.Heading => theme.headingTextSize()
            case TextStyle.SubHeading => theme.subHeadingTextSize()
            case TextStyle.Caption => theme.captionTextSize()
        }
    }
}

// ============================================================================
// 便捷函数
// ============================================================================

/**
 * 创建标签
 * 
 * @param text 标签文本
 * @return 标签组件
 */
public func label(text: String): Label {
    return Label(text)
}

/**
 * 创建标题标签
 * 
 * @param text 标题文本
 * @return 标签组件
 */
public func heading(text: String): Label {
    let l = Label(text)
    l.setTextStyle(TextStyle.Heading)
    return l
}

/**
 * 创建副标题标签
 * 
 * @param text 副标题文本
 * @return 标签组件
 */
public func subHeading(text: String): Label {
    let l = Label(text)
    l.setTextStyle(TextStyle.SubHeading)
    return l
}

/**
 * 创建说明文字标签
 * 
 * @param text 说明文字
 * @return 标签组件
 */
public func caption(text: String): Label {
    let l = Label(text)
    l.setTextStyle(TextStyle.Caption)
    return l
}
