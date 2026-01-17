/**
 * gui4cj - Canvas绘图对象
 * 
 * 本文件定义了可在Canvas上绘制的基本图形对象。
 */

package gui4cj

import std.collection.*

// ============================================================================
// 矩形对象
// ============================================================================

/**
 * 矩形绘图对象
 */
public class Rectangle <: BaseObject {
    private var _fillColor: Color
    private var _strokeColor: Color
    private var _strokeWidth: Float32
    private var _cornerRadius: Float32
    
    /**
     * 创建矩形
     */
    public init() {
        super()
        _fillColor = Colors.white
        _strokeColor = Colors.black
        _strokeWidth = 0.0
        _cornerRadius = 0.0
    }
    
    /**
     * 创建指定尺寸的矩形
     */
    public init(size: Size) {
        super()
        _size = size
        _fillColor = Colors.white
        _strokeColor = Colors.black
        _strokeWidth = 0.0
        _cornerRadius = 0.0
    }
    
    /**
     * 获取填充颜色
     */
    public func fillColor(): Color {
        return _fillColor
    }
    
    /**
     * 设置填充颜色
     */
    public func setFillColor(color: Color): Unit {
        _fillColor = color
        refresh()
    }
    
    /**
     * 获取边框颜色
     */
    public func strokeColor(): Color {
        return _strokeColor
    }
    
    /**
     * 设置边框颜色
     */
    public func setStrokeColor(color: Color): Unit {
        _strokeColor = color
        refresh()
    }
    
    /**
     * 获取边框宽度
     */
    public func strokeWidth(): Float32 {
        return _strokeWidth
    }
    
    /**
     * 设置边框宽度
     */
    public func setStrokeWidth(width: Float32): Unit {
        _strokeWidth = width
        refresh()
    }
    
    /**
     * 获取圆角半径
     */
    public func cornerRadius(): Float32 {
        return _cornerRadius
    }
    
    /**
     * 设置圆角半径
     */
    public func setCornerRadius(radius: Float32): Unit {
        _cornerRadius = radius
        refresh()
    }
    
    public override func render(painter: Painter, bounds: Rect): Unit {
        if (!_visible) {
            return
        }
        
        // 绘制填充
        if (_fillColor.a > 0.0) {
            if (_cornerRadius > 0.0) {
                painter.fillRoundedRect(bounds, _cornerRadius, _fillColor)
            } else {
                painter.fillRect(bounds, _fillColor)
            }
        }
        
        // 绘制边框
        if (_strokeWidth > 0.0) {
            painter.strokeRect(bounds, _strokeColor, _strokeWidth)
        }
    }
}

// ============================================================================
// 圆形对象
// ============================================================================

/**
 * 圆形绘图对象
 */
public class Circle <: BaseObject {
    private var _fillColor: Color
    private var _strokeColor: Color
    private var _strokeWidth: Float32
    private var _radius: Float32
    
    /**
     * 创建圆形
     */
    public init() {
        super()
        _fillColor = Colors.white
        _strokeColor = Colors.black
        _strokeWidth = 0.0
        _radius = 10.0
    }
    
    /**
     * 创建指定半径的圆形
     */
    public init(radius: Float32) {
        super()
        _fillColor = Colors.white
        _strokeColor = Colors.black
        _strokeWidth = 0.0
        _radius = radius
        _minSize = Size(radius * 2.0, radius * 2.0)
    }
    
    /**
     * 获取填充颜色
     */
    public func fillColor(): Color {
        return _fillColor
    }
    
    /**
     * 设置填充颜色
     */
    public func setFillColor(color: Color): Unit {
        _fillColor = color
        refresh()
    }
    
    /**
     * 获取边框颜色
     */
    public func strokeColor(): Color {
        return _strokeColor
    }
    
    /**
     * 设置边框颜色
     */
    public func setStrokeColor(color: Color): Unit {
        _strokeColor = color
        refresh()
    }
    
    /**
     * 获取边框宽度
     */
    public func strokeWidth(): Float32 {
        return _strokeWidth
    }
    
    /**
     * 设置边框宽度
     */
    public func setStrokeWidth(width: Float32): Unit {
        _strokeWidth = width
        refresh()
    }
    
    /**
     * 获取半径
     */
    public func radius(): Float32 {
        return _radius
    }
    
    /**
     * 设置半径
     */
    public func setRadius(radius: Float32): Unit {
        _radius = radius
        _minSize = Size(radius * 2.0, radius * 2.0)
        refresh()
    }
    
    public override func render(painter: Painter, bounds: Rect): Unit {
        if (!_visible) {
            return
        }
        
        let center = Position(bounds.x + bounds.width / 2.0, bounds.y + bounds.height / 2.0)
        let minDim = if (bounds.width < bounds.height) { bounds.width } else { bounds.height }
        let r = if (_radius > 0.0) { _radius } else { minDim / 2.0 }
        
        // 绘制填充
        if (_fillColor.a > 0.0) {
            painter.fillCircle(center, r, _fillColor)
        }
        
        // 绘制边框
        if (_strokeWidth > 0.0) {
            painter.strokeCircle(center, r, _strokeColor, _strokeWidth)
        }
    }
}

// ============================================================================
// 线条对象
// ============================================================================

/**
 * 线条绘图对象
 */
public class Line <: BaseObject {
    private var _start: Position
    private var _end: Position
    private var _strokeColor: Color
    private var _strokeWidth: Float32
    
    /**
     * 创建线条
     */
    public init() {
        super()
        _start = Position()
        _end = Position()
        _strokeColor = Colors.black
        _strokeWidth = 1.0
    }
    
    /**
     * 创建指定端点的线条
     */
    public init(start: Position, end: Position) {
        super()
        _start = start
        _end = end
        _strokeColor = Colors.black
        _strokeWidth = 1.0
    }
    
    /**
     * 获取起点
     */
    public func start(): Position {
        return _start
    }
    
    /**
     * 设置起点
     */
    public func setStart(start: Position): Unit {
        _start = start
        refresh()
    }
    
    /**
     * 获取终点
     */
    public func end(): Position {
        return _end
    }
    
    /**
     * 设置终点
     */
    public func setEnd(end: Position): Unit {
        _end = end
        refresh()
    }
    
    /**
     * 获取线条颜色
     */
    public func strokeColor(): Color {
        return _strokeColor
    }
    
    /**
     * 设置线条颜色
     */
    public func setStrokeColor(color: Color): Unit {
        _strokeColor = color
        refresh()
    }
    
    /**
     * 获取线条宽度
     */
    public func strokeWidth(): Float32 {
        return _strokeWidth
    }
    
    /**
     * 设置线条宽度
     */
    public func setStrokeWidth(width: Float32): Unit {
        _strokeWidth = width
        refresh()
    }
    
    public override func render(painter: Painter, bounds: Rect): Unit {
        if (!_visible) {
            return
        }
        
        let actualStart = Position(bounds.x + _start.x, bounds.y + _start.y)
        let actualEnd = Position(bounds.x + _end.x, bounds.y + _end.y)
        
        painter.drawLine(actualStart, actualEnd, _strokeColor, _strokeWidth)
    }
}

// ============================================================================
// 文本对象
// ============================================================================

/**
 * 文本绘图对象
 */
public class Text <: BaseObject {
    private var _text: String
    private var _color: Color
    private var _alignment: TextAlign
    
    /**
     * 创建文本对象
     */
    public init() {
        super()
        _text = ""
        _color = Colors.black
        _alignment = TextAlign.Left
    }
    
    /**
     * 创建指定文本的对象
     */
    public init(text: String) {
        super()
        _text = text
        _color = Colors.black
        _alignment = TextAlign.Left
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
     * 获取颜色
     */
    public func color(): Color {
        return _color
    }
    
    /**
     * 设置颜色
     */
    public func setColor(color: Color): Unit {
        _color = color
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
     */
    public func setAlignment(alignment: TextAlign): Unit {
        _alignment = alignment
        refresh()
    }
    
    public override func render(painter: Painter, bounds: Rect): Unit {
        if (!_visible || _text.isEmpty()) {
            return
        }
        
        let textSize = painter.measureText(_text)
        var x = bounds.x
        let y = bounds.y + (bounds.height - textSize.height) / 2.0
        
        match (_alignment) {
            case TextAlign.Left => ()
            case TextAlign.Center => x = bounds.x + (bounds.width - textSize.width) / 2.0
            case TextAlign.Right => x = bounds.x + bounds.width - textSize.width
        }
        
        painter.drawText(_text, Position(x, y), _color)
    }
    
    public override func minSize(): Size {
        let painter = GLPainter()
        return painter.measureText(_text)
    }
}

// ============================================================================
// 图片对象
// ============================================================================

/**
 * 图片绘图对象
 */
public class Image <: BaseObject {
    private var _texture: ?Texture
    private var _resource: ?Resource
    private var _fillMode: ImageFillMode
    private var _tint: Color
    
    /**
     * 创建图片对象
     */
    public init() {
        super()
        _texture = None
        _resource = None
        _fillMode = ImageFillMode.Contain
        _tint = Colors.white
    }
    
    /**
     * 从文件创建图片对象
     */
    public init(path: String) {
        super()
        _texture = Some(Texture(path))
        _resource = None
        _fillMode = ImageFillMode.Contain
        _tint = Colors.white
        
        match (_texture) {
            case Some(tex) =>
                _minSize = tex.size()
            case None => ()
        }
    }
    
    /**
     * 从资源创建图片对象
     */
    public init(resource: Resource) {
        super()
        _texture = None
        _resource = Some(resource)
        _fillMode = ImageFillMode.Contain
        _tint = Colors.white
    }
    
    /**
     * 获取填充模式
     */
    public func fillMode(): ImageFillMode {
        return _fillMode
    }
    
    /**
     * 设置填充模式
     */
    public func setFillMode(mode: ImageFillMode): Unit {
        _fillMode = mode
        refresh()
    }
    
    /**
     * 获取色调
     */
    public func tint(): Color {
        return _tint
    }
    
    /**
     * 设置色调
     */
    public func setTint(color: Color): Unit {
        _tint = color
        refresh()
    }
    
    public override func render(painter: Painter, bounds: Rect): Unit {
        if (!_visible) {
            return
        }
        
        match (_texture) {
            case Some(tex) =>
                // 根据填充模式计算实际绘制区域
                let drawRect = match (_fillMode) {
                    case ImageFillMode.Contain =>
                        calculateContainRect(tex.size(), bounds)
                    case ImageFillMode.Cover =>
                        calculateCoverRect(tex.size(), bounds)
                    case ImageFillMode.Stretch =>
                        bounds
                    case ImageFillMode.Original =>
                        Rect(bounds.x, bounds.y, Float32(tex.width()), Float32(tex.height()))
                }
                
                painter.drawTextureTinted(tex, drawRect, _tint)
            case None => ()
        }
    }
    
    private func calculateContainRect(texSize: Size, bounds: Rect): Rect {
        let scaleX = bounds.width / texSize.width
        let scaleY = bounds.height / texSize.height
        let scale = if (scaleX < scaleY) { scaleX } else { scaleY }
        
        let width = texSize.width * scale
        let height = texSize.height * scale
        let x = bounds.x + (bounds.width - width) / 2.0
        let y = bounds.y + (bounds.height - height) / 2.0
        
        return Rect(x, y, width, height)
    }
    
    private func calculateCoverRect(texSize: Size, bounds: Rect): Rect {
        let scaleX = bounds.width / texSize.width
        let scaleY = bounds.height / texSize.height
        let scale = if (scaleX > scaleY) { scaleX } else { scaleY }
        
        let width = texSize.width * scale
        let height = texSize.height * scale
        let x = bounds.x + (bounds.width - width) / 2.0
        let y = bounds.y + (bounds.height - height) / 2.0
        
        return Rect(x, y, width, height)
    }
}

/**
 * 图片填充模式
 */
public enum ImageFillMode {
    /**
     * 包含：保持比例，完整显示图片
     */
    Contain
    
    /**
     * 覆盖：保持比例，填满区域
     */
    | Cover
    
    /**
     * 拉伸：拉伸填满区域
     */
    | Stretch
    
    /**
     * 原始：保持原始尺寸
     */
    | Original
}

// ============================================================================
// 渐变对象
// ============================================================================

/**
 * 线性渐变
 */
public class LinearGradient <: BaseObject {
    private var _startColor: Color
    private var _endColor: Color
    private var _angle: Float32
    
    /**
     * 创建线性渐变
     */
    public init(startColor: Color, endColor: Color) {
        super()
        _startColor = startColor
        _endColor = endColor
        _angle = 0.0
    }
    
    /**
     * 创建带角度的线性渐变
     */
    public init(startColor: Color, endColor: Color, angle: Float32) {
        super()
        _startColor = startColor
        _endColor = endColor
        _angle = angle
    }
    
    /**
     * 获取起始颜色
     */
    public func startColor(): Color {
        return _startColor
    }
    
    /**
     * 设置起始颜色
     */
    public func setStartColor(color: Color): Unit {
        _startColor = color
        refresh()
    }
    
    /**
     * 获取结束颜色
     */
    public func endColor(): Color {
        return _endColor
    }
    
    /**
     * 设置结束颜色
     */
    public func setEndColor(color: Color): Unit {
        _endColor = color
        refresh()
    }
    
    /**
     * 获取角度
     */
    public func angle(): Float32 {
        return _angle
    }
    
    /**
     * 设置角度
     */
    public func setAngle(angle: Float32): Unit {
        _angle = angle
        refresh()
    }
    
    public override func render(painter: Painter, bounds: Rect): Unit {
        if (!_visible) {
            return
        }
        
        // 简化实现：只绘制起始颜色
        // 完整实现需要着色器支持
        painter.fillRect(bounds, _startColor)
    }
}

// ============================================================================
// 便捷函数
// ============================================================================

/**
 * 创建矩形
 */
public func rectangle(size: Size, color: Color): Rectangle {
    let r = Rectangle(size)
    r.setFillColor(color)
    return r
}

/**
 * 创建圆形
 */
public func circle(radius: Float32, color: Color): Circle {
    let c = Circle(radius)
    c.setFillColor(color)
    return c
}

/**
 * 创建线条
 */
public func line(start: Position, end: Position, color: Color): Line {
    let l = Line(start, end)
    l.setStrokeColor(color)
    return l
}

/**
 * 创建文本
 */
public func text(content: String, color: Color): Text {
    let t = Text(content)
    t.setColor(color)
    return t
}

/**
 * 创建图片
 */
public func image(path: String): Image {
    return Image(path)
}
