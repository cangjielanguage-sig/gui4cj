/**
 * gui4cj - 核心类型定义
 * 
 * 本文件定义了gui4cj库中使用的基本类型，
 * 包括颜色、位置、尺寸、矩形等。
 */

package gui4cj

import std.math.*

// ============================================================================
// 位置类型
// ============================================================================

/**
 * 二维位置
 * 
 * 表示屏幕上的一个点，使用浮点坐标。
 */
public struct Position {
    /**
     * X坐标
     */
    public var x: Float32
    
    /**
     * Y坐标
     */
    public var y: Float32
    
    /**
     * 创建一个零位置
     */
    public init() {
        x = 0.0
        y = 0.0
    }
    
    /**
     * 创建指定坐标的位置
     * 
     * @param x X坐标
     * @param y Y坐标
     */
    public init(x: Float32, y: Float32) {
        this.x = x
        this.y = y
    }
    
    /**
     * 位置相加
     */
    public func add(other: Position): Position {
        return Position(x + other.x, y + other.y)
    }
    
    /**
     * 位置相减
     */
    public func subtract(other: Position): Position {
        return Position(x - other.x, y - other.y)
    }
    
    /**
     * 计算到另一点的距离
     */
    public func distanceTo(other: Position): Float32 {
        let dx = other.x - x
        let dy = other.y - y
        return Float32(sqrt(Float64(dx * dx + dy * dy)))
    }
}

// ============================================================================
// 尺寸类型
// ============================================================================

/**
 * 二维尺寸
 * 
 * 表示宽度和高度。
 */
public struct Size {
    /**
     * 宽度
     */
    public var width: Float32
    
    /**
     * 高度
     */
    public var height: Float32
    
    /**
     * 创建零尺寸
     */
    public init() {
        width = 0.0
        height = 0.0
    }
    
    /**
     * 创建指定尺寸
     * 
     * @param width 宽度
     * @param height 高度
     */
    public init(width: Float32, height: Float32) {
        this.width = width
        this.height = height
    }
    
    /**
     * 判断是否为零尺寸
     */
    public func isZero(): Bool {
        return width <= 0.0 || height <= 0.0
    }
    
    /**
     * 取两个尺寸的最大值
     */
    public func max(other: Size): Size {
        let newWidth = if (width > other.width) { width } else { other.width }
        let newHeight = if (height > other.height) { height } else { other.height }
        return Size(newWidth, newHeight)
    }
    
    /**
     * 取两个尺寸的最小值
     */
    public func min(other: Size): Size {
        let newWidth = if (width < other.width) { width } else { other.width }
        let newHeight = if (height < other.height) { height } else { other.height }
        return Size(newWidth, newHeight)
    }
    
    /**
     * 添加内边距
     */
    public func addPadding(padding: Float32): Size {
        return Size(width + padding * 2.0, height + padding * 2.0)
    }
    
    /**
     * 减去内边距
     */
    public func subtractPadding(padding: Float32): Size {
        let zero: Float32 = 0.0
        let newWidth = if (width > padding * 2.0) { width - padding * 2.0 } else { zero }
        let newHeight = if (height > padding * 2.0) { height - padding * 2.0 } else { zero }
        return Size(newWidth, newHeight)
    }
}

// ============================================================================
// 矩形类型
// ============================================================================

/**
 * 矩形区域
 * 
 * 由位置和尺寸组成的矩形区域。
 */
public struct Rect {
    /**
     * 矩形位置（左上角）
     */
    public var position: Position
    
    /**
     * 矩形尺寸
     */
    public var size: Size
    
    /**
     * 创建空矩形
     */
    public init() {
        position = Position()
        size = Size()
    }
    
    /**
     * 从位置和尺寸创建矩形
     * 
     * @param position 左上角位置
     * @param size 尺寸
     */
    public init(position: Position, size: Size) {
        this.position = position
        this.size = size
    }
    
    /**
     * 从坐标和尺寸创建矩形
     * 
     * @param x X坐标
     * @param y Y坐标
     * @param width 宽度
     * @param height 高度
     */
    public init(x: Float32, y: Float32, width: Float32, height: Float32) {
        this.position = Position(x, y)
        this.size = Size(width, height)
    }
    
    /**
     * 获取X坐标
     */
    public prop x: Float32 {
        get() { position.x }
    }
    
    /**
     * 获取Y坐标
     */
    public prop y: Float32 {
        get() { position.y }
    }
    
    /**
     * 获取宽度
     */
    public prop width: Float32 {
        get() { size.width }
    }
    
    /**
     * 获取高度
     */
    public prop height: Float32 {
        get() { size.height }
    }
    
    /**
     * 获取右边界
     */
    public prop right: Float32 {
        get() { position.x + size.width }
    }
    
    /**
     * 获取下边界
     */
    public prop bottom: Float32 {
        get() { position.y + size.height }
    }
    
    /**
     * 获取中心点
     */
    public prop center: Position {
        get() { Position(position.x + size.width / 2.0, position.y + size.height / 2.0) }
    }
    
    /**
     * 判断点是否在矩形内
     * 
     * @param point 要检查的点
     * @return 如果点在矩形内返回true
     */
    public func contains(point: Position): Bool {
        return point.x >= position.x && point.x < right &&
               point.y >= position.y && point.y < bottom
    }
    
    /**
     * 判断另一个矩形是否与本矩形相交
     * 
     * @param other 另一个矩形
     * @return 如果相交返回true
     */
    public func intersects(other: Rect): Bool {
        return position.x < other.right && right > other.position.x &&
               position.y < other.bottom && bottom > other.position.y
    }
    
    /**
     * 计算两个矩形的交集
     * 
     * @param other 另一个矩形
     * @return 交集矩形，如果不相交则返回空矩形
     */
    public func intersection(other: Rect): Rect {
        if (!intersects(other)) {
            return Rect()
        }
        
        let x1 = if (position.x > other.position.x) { position.x } else { other.position.x }
        let y1 = if (position.y > other.position.y) { position.y } else { other.position.y }
        let x2 = if (right < other.right) { right } else { other.right }
        let y2 = if (bottom < other.bottom) { bottom } else { other.bottom }
        
        return Rect(x1, y1, x2 - x1, y2 - y1)
    }
    
    /**
     * 向内收缩矩形
     * 
     * @param amount 收缩量
     * @return 收缩后的矩形
     */
    public func inset(amount: Float32): Rect {
        return Rect(
            position.x + amount,
            position.y + amount,
            if (size.width > amount * 2.0) { size.width - amount * 2.0 } else { 0.0 },
            if (size.height > amount * 2.0) { size.height - amount * 2.0 } else { 0.0 }
        )
    }
}

// ============================================================================
// 颜色类型
// ============================================================================

/**
 * RGBA颜色
 * 
 * 使用浮点数表示的RGBA颜色，每个分量范围为0.0-1.0。
 */
public struct Color {
    /**
     * 红色分量 (0.0-1.0)
     */
    public var r: Float32
    
    /**
     * 绿色分量 (0.0-1.0)
     */
    public var g: Float32
    
    /**
     * 蓝色分量 (0.0-1.0)
     */
    public var b: Float32
    
    /**
     * 透明度分量 (0.0-1.0)
     */
    public var a: Float32
    
    /**
     * 创建黑色不透明颜色
     */
    public init() {
        r = 0.0
        g = 0.0
        b = 0.0
        a = 1.0
    }
    
    /**
     * 创建指定RGB颜色（不透明）
     * 
     * @param r 红色分量 (0.0-1.0)
     * @param g 绿色分量 (0.0-1.0)
     * @param b 蓝色分量 (0.0-1.0)
     */
    public init(r: Float32, g: Float32, b: Float32) {
        this.r = r
        this.g = g
        this.b = b
        this.a = 1.0
    }
    
    /**
     * 创建指定RGBA颜色
     * 
     * @param r 红色分量 (0.0-1.0)
     * @param g 绿色分量 (0.0-1.0)
     * @param b 蓝色分量 (0.0-1.0)
     * @param a 透明度分量 (0.0-1.0)
     */
    public init(r: Float32, g: Float32, b: Float32, a: Float32) {
        this.r = r
        this.g = g
        this.b = b
        this.a = a
    }
    
    /**
     * 从整数RGB值创建颜色（0-255）
     * 
     * @param r 红色分量 (0-255)
     * @param g 绿色分量 (0-255)
     * @param b 蓝色分量 (0-255)
     */
    public static func fromRGB(r: UInt8, g: UInt8, b: UInt8): Color {
        return Color(
            Float32(r) / 255.0,
            Float32(g) / 255.0,
            Float32(b) / 255.0
        )
    }
    
    /**
     * 从整数RGBA值创建颜色（0-255）
     * 
     * @param r 红色分量 (0-255)
     * @param g 绿色分量 (0-255)
     * @param b 蓝色分量 (0-255)
     * @param a 透明度分量 (0-255)
     */
    public static func fromRGBA(r: UInt8, g: UInt8, b: UInt8, a: UInt8): Color {
        return Color(
            Float32(r) / 255.0,
            Float32(g) / 255.0,
            Float32(b) / 255.0,
            Float32(a) / 255.0
        )
    }
    
    /**
     * 从十六进制值创建颜色
     * 
     * @param hex 十六进制颜色值 (例如 0xFF5500)
     */
    public static func fromHex(hex: UInt32): Color {
        let r = UInt8((hex >> 16) & 0xFF)
        let g = UInt8((hex >> 8) & 0xFF)
        let b = UInt8(hex & 0xFF)
        return fromRGB(r, g, b)
    }
    
    /**
     * 设置透明度
     * 
     * @param alpha 新的透明度值 (0.0-1.0)
     * @return 新颜色
     */
    public func withAlpha(alpha: Float32): Color {
        return Color(r, g, b, alpha)
    }
    
    /**
     * 转换为NativeColor供FFI使用
     */
    internal func toNative(): NativeColor {
        return NativeColor(r, g, b, a)
    }
}

// ============================================================================
// 预定义颜色常量
// ============================================================================

/**
 * 预定义颜色常量
 */
public class Colors {
    /** 透明色 */
    public static let transparent = Color(0.0, 0.0, 0.0, 0.0)
    
    /** 黑色 */
    public static let black = Color(0.0, 0.0, 0.0)
    
    /** 白色 */
    public static let white = Color(1.0, 1.0, 1.0)
    
    /** 红色 */
    public static let red = Color(1.0, 0.0, 0.0)
    
    /** 绿色 */
    public static let green = Color(0.0, 1.0, 0.0)
    
    /** 蓝色 */
    public static let blue = Color(0.0, 0.0, 1.0)
    
    /** 黄色 */
    public static let yellow = Color(1.0, 1.0, 0.0)
    
    /** 青色 */
    public static let cyan = Color(0.0, 1.0, 1.0)
    
    /** 品红色 */
    public static let magenta = Color(1.0, 0.0, 1.0)
    
    /** 灰色 */
    public static let gray = Color(0.5, 0.5, 0.5)
    
    /** 浅灰色 */
    public static let lightGray = Color(0.75, 0.75, 0.75)
    
    /** 深灰色 */
    public static let darkGray = Color(0.25, 0.25, 0.25)
    
    /** 橙色 */
    public static let orange = Color(1.0, 0.65, 0.0)
    
    /** 粉色 */
    public static let pink = Color(1.0, 0.75, 0.8)
    
    /** 紫色 */
    public static let purple = Color(0.5, 0.0, 0.5)
    
    /** 棕色 */
    public static let brown = Color(0.6, 0.3, 0.0)
}

// ============================================================================
// 边距类型
// ============================================================================

/**
 * 边距/内边距
 * 
 * 定义四个方向的间距。
 */
public struct Insets {
    /**
     * 上边距
     */
    public var top: Float32
    
    /**
     * 右边距
     */
    public var right: Float32
    
    /**
     * 下边距
     */
    public var bottom: Float32
    
    /**
     * 左边距
     */
    public var left: Float32
    
    /**
     * 创建零边距
     */
    public init() {
        top = 0.0
        right = 0.0
        bottom = 0.0
        left = 0.0
    }
    
    /**
     * 创建统一边距
     * 
     * @param all 所有方向的边距值
     */
    public init(all: Float32) {
        top = all
        right = all
        bottom = all
        left = all
    }
    
    /**
     * 创建水平和垂直边距
     * 
     * @param horizontal 水平方向边距
     * @param vertical 垂直方向边距
     */
    public init(horizontal: Float32, vertical: Float32) {
        top = vertical
        right = horizontal
        bottom = vertical
        left = horizontal
    }
    
    /**
     * 创建指定四个方向的边距
     * 
     * @param top 上边距
     * @param right 右边距
     * @param bottom 下边距
     * @param left 左边距
     */
    public init(top: Float32, right: Float32, bottom: Float32, left: Float32) {
        this.top = top
        this.right = right
        this.bottom = bottom
        this.left = left
    }
    
    /**
     * 获取水平边距总和
     */
    public prop horizontal: Float32 {
        get() { left + right }
    }
    
    /**
     * 获取垂直边距总和
     */
    public prop vertical: Float32 {
        get() { top + bottom }
    }
}

// ============================================================================
// 文本对齐
// ============================================================================

/**
 * 水平文本对齐方式
 */
public enum TextAlign {
    /**
     * 左对齐
     */
    Left
    
    /**
     * 居中对齐
     */
    | Center
    
    /**
     * 右对齐
     */
    | Right
}

/**
 * 垂直文本对齐方式
 */
public enum TextVAlign {
    /**
     * 顶部对齐
     */
    Top
    
    /**
     * 居中对齐
     */
    | Middle
    
    /**
     * 底部对齐
     */
    | Bottom
}
