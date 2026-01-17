/**
 * gui4cj - 主题系统
 * 
 * 本文件定义了主题接口和默认主题实现。
 */

package gui4cj

// ============================================================================
// 主题变体
// ============================================================================

/**
 * 主题变体枚举
 */
public enum ThemeVariant {
    /**
     * 亮色主题
     */
    Light
    
    /**
     * 暗色主题
     */
    | Dark
    
    /**
     * 跟随系统
     */
    | System
}

// ============================================================================
// 主题接口
// ============================================================================

/**
 * 主题接口
 * 
 * 定义应用程序的视觉样式。
 */
public interface Theme {
    /**
     * 获取背景颜色
     */
    func backgroundColor(): Color
    
    /**
     * 获取前景颜色
     */
    func foregroundColor(): Color
    
    /**
     * 获取主色调
     */
    func primaryColor(): Color
    
    /**
     * 获取次要色调
     */
    func secondaryColor(): Color
    
    /**
     * 获取成功颜色
     */
    func successColor(): Color
    
    /**
     * 获取警告颜色
     */
    func warningColor(): Color
    
    /**
     * 获取错误颜色
     */
    func errorColor(): Color
    
    /**
     * 获取禁用颜色
     */
    func disabledColor(): Color
    
    /**
     * 获取按钮背景颜色
     */
    func buttonColor(): Color
    
    /**
     * 获取按钮悬停颜色
     */
    func buttonHoverColor(): Color
    
    /**
     * 获取按钮按下颜色
     */
    func buttonPressedColor(): Color
    
    /**
     * 获取输入框背景颜色
     */
    func inputBackgroundColor(): Color
    
    /**
     * 获取输入框边框颜色
     */
    func inputBorderColor(): Color
    
    /**
     * 获取滚动条颜色
     */
    func scrollBarColor(): Color
    
    /**
     * 获取分隔线颜色
     */
    func separatorColor(): Color
    
    /**
     * 获取阴影颜色
     */
    func shadowColor(): Color
    
    /**
     * 获取选中背景颜色
     */
    func selectionColor(): Color
    
    /**
     * 获取焦点颜色
     */
    func focusColor(): Color
    
    /**
     * 获取占位符文本颜色
     */
    func placeholderColor(): Color
    
    /**
     * 获取内边距
     */
    func padding(): Float32
    
    /**
     * 获取内部内边距（组件内部）
     */
    func innerPadding(): Float32
    
    /**
     * 获取图标内边距
     */
    func iconInlinePadding(): Float32
    
    /**
     * 获取行高
     */
    func lineHeight(): Float32
    
    /**
     * 获取滚动条宽度
     */
    func scrollBarSize(): Float32
    
    /**
     * 获取滚动条最小长度
     */
    func scrollBarMinLen(): Float32
    
    /**
     * 获取文本大小
     */
    func textSize(): Float32
    
    /**
     * 获取标题文本大小
     */
    func headingTextSize(): Float32
    
    /**
     * 获取副标题文本大小
     */
    func subHeadingTextSize(): Float32
    
    /**
     * 获取标题文本大小
     */
    func captionTextSize(): Float32
    
    /**
     * 获取圆角半径
     */
    func cornerRadius(): Float32
    
    /**
     * 获取选中圆角半径
     */
    func selectionRadius(): Float32
    
    /**
     * 获取边框宽度
     */
    func borderWidth(): Float32
    
    /**
     * 获取按钮图标大小
     */
    func buttonIconSize(): Float32
    
    /**
     * 获取图标大小
     */
    func iconSize(): Float32
}

// ============================================================================
// 默认主题
// ============================================================================

/**
 * 默认亮色主题
 */
public class DefaultTheme <: Theme {
    
    public init() {}
    
    public func backgroundColor(): Color {
        return Color.fromRGB(250, 250, 250)
    }
    
    public func foregroundColor(): Color {
        return Color.fromRGB(33, 33, 33)
    }
    
    public func primaryColor(): Color {
        return Color.fromRGB(33, 150, 243)
    }
    
    public func secondaryColor(): Color {
        return Color.fromRGB(156, 39, 176)
    }
    
    public func successColor(): Color {
        return Color.fromRGB(76, 175, 80)
    }
    
    public func warningColor(): Color {
        return Color.fromRGB(255, 152, 0)
    }
    
    public func errorColor(): Color {
        return Color.fromRGB(244, 67, 54)
    }
    
    public func disabledColor(): Color {
        return Color.fromRGB(189, 189, 189)
    }
    
    public func buttonColor(): Color {
        return Color.fromRGB(224, 224, 224)
    }
    
    public func buttonHoverColor(): Color {
        return Color.fromRGB(200, 200, 200)
    }
    
    public func buttonPressedColor(): Color {
        return Color.fromRGB(180, 180, 180)
    }
    
    public func inputBackgroundColor(): Color {
        return Colors.white
    }
    
    public func inputBorderColor(): Color {
        return Color.fromRGB(189, 189, 189)
    }
    
    public func scrollBarColor(): Color {
        return Color.fromRGBA(0, 0, 0, 64)
    }
    
    public func separatorColor(): Color {
        return Color.fromRGB(224, 224, 224)
    }
    
    public func shadowColor(): Color {
        return Color.fromRGBA(0, 0, 0, 32)
    }
    
    public func selectionColor(): Color {
        return Color.fromRGBA(33, 150, 243, 64)
    }
    
    public func focusColor(): Color {
        return Color.fromRGB(33, 150, 243)
    }
    
    public func placeholderColor(): Color {
        return Color.fromRGB(158, 158, 158)
    }
    
    public func padding(): Float32 {
        return 8.0
    }
    
    public func innerPadding(): Float32 {
        return 4.0
    }
    
    public func iconInlinePadding(): Float32 {
        return 4.0
    }
    
    public func lineHeight(): Float32 {
        return 20.0
    }
    
    public func scrollBarSize(): Float32 {
        return 12.0
    }
    
    public func scrollBarMinLen(): Float32 {
        return 20.0
    }
    
    public func textSize(): Float32 {
        return 14.0
    }
    
    public func headingTextSize(): Float32 {
        return 24.0
    }
    
    public func subHeadingTextSize(): Float32 {
        return 18.0
    }
    
    public func captionTextSize(): Float32 {
        return 12.0
    }
    
    public func cornerRadius(): Float32 {
        return 4.0
    }
    
    public func selectionRadius(): Float32 {
        return 2.0
    }
    
    public func borderWidth(): Float32 {
        return 1.0
    }
    
    public func buttonIconSize(): Float32 {
        return 20.0
    }
    
    public func iconSize(): Float32 {
        return 24.0
    }
}

// ============================================================================
// 暗色主题
// ============================================================================

/**
 * 默认暗色主题
 */
public class DarkTheme <: Theme {
    
    public init() {}
    
    public func backgroundColor(): Color {
        return Color.fromRGB(33, 33, 33)
    }
    
    public func foregroundColor(): Color {
        return Color.fromRGB(250, 250, 250)
    }
    
    public func primaryColor(): Color {
        return Color.fromRGB(100, 181, 246)
    }
    
    public func secondaryColor(): Color {
        return Color.fromRGB(206, 147, 216)
    }
    
    public func successColor(): Color {
        return Color.fromRGB(129, 199, 132)
    }
    
    public func warningColor(): Color {
        return Color.fromRGB(255, 183, 77)
    }
    
    public func errorColor(): Color {
        return Color.fromRGB(229, 115, 115)
    }
    
    public func disabledColor(): Color {
        return Color.fromRGB(97, 97, 97)
    }
    
    public func buttonColor(): Color {
        return Color.fromRGB(66, 66, 66)
    }
    
    public func buttonHoverColor(): Color {
        return Color.fromRGB(80, 80, 80)
    }
    
    public func buttonPressedColor(): Color {
        return Color.fromRGB(55, 55, 55)
    }
    
    public func inputBackgroundColor(): Color {
        return Color.fromRGB(48, 48, 48)
    }
    
    public func inputBorderColor(): Color {
        return Color.fromRGB(97, 97, 97)
    }
    
    public func scrollBarColor(): Color {
        return Color.fromRGBA(255, 255, 255, 64)
    }
    
    public func separatorColor(): Color {
        return Color.fromRGB(66, 66, 66)
    }
    
    public func shadowColor(): Color {
        return Color.fromRGBA(0, 0, 0, 64)
    }
    
    public func selectionColor(): Color {
        return Color.fromRGBA(100, 181, 246, 64)
    }
    
    public func focusColor(): Color {
        return Color.fromRGB(100, 181, 246)
    }
    
    public func placeholderColor(): Color {
        return Color.fromRGB(117, 117, 117)
    }
    
    public func padding(): Float32 {
        return 8.0
    }
    
    public func innerPadding(): Float32 {
        return 4.0
    }
    
    public func iconInlinePadding(): Float32 {
        return 4.0
    }
    
    public func lineHeight(): Float32 {
        return 20.0
    }
    
    public func scrollBarSize(): Float32 {
        return 12.0
    }
    
    public func scrollBarMinLen(): Float32 {
        return 20.0
    }
    
    public func textSize(): Float32 {
        return 14.0
    }
    
    public func headingTextSize(): Float32 {
        return 24.0
    }
    
    public func subHeadingTextSize(): Float32 {
        return 18.0
    }
    
    public func captionTextSize(): Float32 {
        return 12.0
    }
    
    public func cornerRadius(): Float32 {
        return 4.0
    }
    
    public func selectionRadius(): Float32 {
        return 2.0
    }
    
    public func borderWidth(): Float32 {
        return 1.0
    }
    
    public func buttonIconSize(): Float32 {
        return 20.0
    }
    
    public func iconSize(): Float32 {
        return 24.0
    }
}

// ============================================================================
// 主题工具函数
// ============================================================================

/**
 * 获取当前主题
 */
public func currentTheme(): Theme {
    return DefaultTheme()
}
