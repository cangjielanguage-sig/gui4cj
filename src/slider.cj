/**
 * gui4cj - 滑块组件
 * 
 * 本文件定义了滑块组件。
 */

package gui4cj

import std.collection.*

// ============================================================================
// 滑块组件
// ============================================================================

/**
 * 滑块组件
 * 
 * 用于在指定范围内选择数值。
 * 
 * 示例用法：
 * ```
 * let slider = Slider(0.0, 100.0) { value =>
 *     println("当前值: ${value}")
 * }
 * slider.setValue(50.0)
 * ```
 */
public class Slider <: Widget & Draggable {
    private var _value: Float64
    private var _min: Float64
    private var _max: Float64
    private var _step: Float64
    private var _onChanged: ?((Float64) -> Unit)
    private var _dragging: Bool
    private var _orientation: Orientation
    
    /**
     * 创建滑块
     */
    public init() {
        super()
        _value = 0.0
        _min = 0.0
        _max = 100.0
        _step = 1.0
        _onChanged = None
        _dragging = false
        _orientation = Orientation.Horizontal
    }
    
    /**
     * 创建指定范围的滑块
     * 
     * @param min 最小值
     * @param max 最大值
     */
    public init(min: Float64, max: Float64) {
        super()
        _value = min
        _min = min
        _max = max
        _step = 1.0
        _onChanged = None
        _dragging = false
        _orientation = Orientation.Horizontal
    }
    
    /**
     * 创建带回调的滑块
     * 
     * @param min 最小值
     * @param max 最大值
     * @param onChanged 值变化回调
     */
    public init(min: Float64, max: Float64, onChanged: (Float64) -> Unit) {
        super()
        _value = min
        _min = min
        _max = max
        _step = 1.0
        _onChanged = Some(onChanged)
        _dragging = false
        _orientation = Orientation.Horizontal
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
        var newValue = value
        
        // 限制范围
        if (newValue < _min) {
            newValue = _min
        }
        if (newValue > _max) {
            newValue = _max
        }
        
        // 应用步进
        if (_step > 0.0) {
            newValue = _min + Float64(Int64((newValue - _min) / _step)) * _step
        }
        
        if (_value != newValue) {
            _value = newValue
            refresh()
            notifyChanged()
        }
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
        if (_value < _min) {
            setValue(_min)
        }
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
        if (_value > _max) {
            setValue(_max)
        }
        refresh()
    }
    
    /**
     * 获取步进值
     */
    public func step(): Float64 {
        return _step
    }
    
    /**
     * 设置步进值
     */
    public func setStep(step: Float64): Unit {
        _step = step
        setValue(_value)  // 重新应用步进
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
    
    /**
     * 设置值变化回调
     */
    public func setOnChanged(handler: (Float64) -> Unit): Unit {
        _onChanged = Some(handler)
    }
    
    /**
     * 获取值的百分比（0.0-1.0）
     */
    public func percentage(): Float64 {
        if (_max == _min) {
            return 0.0
        }
        return (_value - _min) / (_max - _min)
    }
    
    /**
     * 从百分比设置值
     */
    public func setFromPercentage(pct: Float64): Unit {
        setValue(_min + pct * (_max - _min))
    }
    
    // ========== Draggable接口实现 ==========
    
    public func dragStart(): Unit {
        _dragging = true
    }
    
    public func dragged(pos: Position): Unit {
        if (!_dragging || _disabled) {
            return
        }
        
        let size = this.size()
        var pct: Float64
        
        match (_orientation) {
            case Orientation.Horizontal =>
                pct = Float64(pos.x - _position.x) / Float64(size.width)
            case Orientation.Vertical =>
                pct = 1.0 - Float64(pos.y - _position.y) / Float64(size.height)
        }
        
        // 限制范围
        if (pct < 0.0) { pct = 0.0 }
        if (pct > 1.0) { pct = 1.0 }
        
        setFromPercentage(pct)
    }
    
    public func dragEnd(): Unit {
        _dragging = false
    }
    
    public override func tapped(): Unit {
        // 点击时直接设置值
        // 需要鼠标位置，暂时不实现
    }
    
    private func notifyChanged(): Unit {
        match (_onChanged) {
            case Some(handler) => handler(_value)
            case None => ()
        }
    }
    
    public override func createRenderer(): WidgetRenderer {
        return SliderRenderer(this)
    }
}

/**
 * 方向枚举
 */
public enum Orientation {
    /**
     * 水平
     */
    Horizontal
    
    /**
     * 垂直
     */
    | Vertical
}

/**
 * 滑块渲染器
 */
internal class SliderRenderer <: WidgetRenderer {
    private var _slider: Slider
    
    public init(slider: Slider) {
        _slider = slider
    }
    
    public func minSize(): Size {
        let theme = _slider.theme()
        
        match (_slider.orientation()) {
            case Orientation.Horizontal =>
                return Size(100.0, 24.0)
            case Orientation.Vertical =>
                return Size(24.0, 100.0)
        }
    }
    
    public func layout(size: Size): Unit {
        _slider.resize(size)
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        let theme = _slider.theme()
        let pct = Float32(_slider.percentage())
        
        match (_slider.orientation()) {
            case Orientation.Horizontal =>
                renderHorizontal(painter, bounds, pct)
            case Orientation.Vertical =>
                renderVertical(painter, bounds, pct)
        }
    }
    
    private func renderHorizontal(painter: Painter, bounds: Rect, pct: Float32): Unit {
        let theme = _slider.theme()
        let trackHeight: Float32 = 4.0
        let thumbSize: Float32 = 16.0
        
        // 轨道位置
        let trackY = bounds.y + (bounds.height - trackHeight) / 2.0
        let trackWidth = bounds.width - thumbSize
        
        // 绘制轨道背景
        let trackRect = Rect(
            bounds.x + thumbSize / 2.0,
            trackY,
            trackWidth,
            trackHeight
        )
        painter.fillRoundedRect(trackRect, trackHeight / 2.0, theme.inputBorderColor())
        
        // 绘制已填充部分
        let filledWidth = trackWidth * pct
        let filledRect = Rect(
            bounds.x + thumbSize / 2.0,
            trackY,
            filledWidth,
            trackHeight
        )
        let fillColor = if (_slider.disabled()) { theme.disabledColor() } else { theme.primaryColor() }
        painter.fillRoundedRect(filledRect, trackHeight / 2.0, fillColor)
        
        // 绘制滑块
        let thumbX = bounds.x + thumbSize / 2.0 + trackWidth * pct - thumbSize / 2.0
        let thumbY = bounds.y + (bounds.height - thumbSize) / 2.0
        let thumbColor = if (_slider.disabled()) { theme.disabledColor() } else { theme.primaryColor() }
        painter.fillCircle(Position(thumbX + thumbSize / 2.0, thumbY + thumbSize / 2.0), thumbSize / 2.0, thumbColor)
        
        // 如果悬停，绘制外圈
        if (_slider.hovered() && !_slider.disabled()) {
            painter.strokeCircle(
                Position(thumbX + thumbSize / 2.0, thumbY + thumbSize / 2.0),
                thumbSize / 2.0 + 2.0,
                thumbColor.withAlpha(0.3),
                4.0
            )
        }
    }
    
    private func renderVertical(painter: Painter, bounds: Rect, pct: Float32): Unit {
        let theme = _slider.theme()
        let trackWidth: Float32 = 4.0
        let thumbSize: Float32 = 16.0
        
        // 轨道位置
        let trackX = bounds.x + (bounds.width - trackWidth) / 2.0
        let trackHeight = bounds.height - thumbSize
        
        // 绘制轨道背景
        let trackRect = Rect(
            trackX,
            bounds.y + thumbSize / 2.0,
            trackWidth,
            trackHeight
        )
        painter.fillRoundedRect(trackRect, trackWidth / 2.0, theme.inputBorderColor())
        
        // 绘制已填充部分（从下往上）
        let filledHeight = trackHeight * pct
        let filledRect = Rect(
            trackX,
            bounds.y + thumbSize / 2.0 + trackHeight - filledHeight,
            trackWidth,
            filledHeight
        )
        let fillColor = if (_slider.disabled()) { theme.disabledColor() } else { theme.primaryColor() }
        painter.fillRoundedRect(filledRect, trackWidth / 2.0, fillColor)
        
        // 绘制滑块
        let thumbX = bounds.x + (bounds.width - thumbSize) / 2.0
        let thumbY = bounds.y + thumbSize / 2.0 + trackHeight * (1.0 - pct) - thumbSize / 2.0
        let thumbColor = if (_slider.disabled()) { theme.disabledColor() } else { theme.primaryColor() }
        painter.fillCircle(Position(thumbX + thumbSize / 2.0, thumbY + thumbSize / 2.0), thumbSize / 2.0, thumbColor)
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
 * 创建滑块
 * 
 * @param min 最小值
 * @param max 最大值
 * @param onChanged 值变化回调
 * @return 滑块组件
 */
public func slider(min: Float64, max: Float64, onChanged: (Float64) -> Unit): Slider {
    return Slider(min, max, onChanged)
}

/**
 * 创建百分比滑块
 * 
 * @param onChanged 值变化回调
 * @return 滑块组件（范围0-100）
 */
public func percentSlider(onChanged: (Float64) -> Unit): Slider {
    return Slider(0.0, 100.0, onChanged)
}
