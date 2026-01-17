/**
 * gui4cj - 数据绑定系统
 * 
 * 本文件定义了响应式数据绑定机制，
 * 允许UI组件自动响应数据变化。
 */

package gui4cj

import std.collection.*
import std.sync.*

// ============================================================================
// 数据绑定接口
// ============================================================================

/**
 * 数据变化监听器
 */
public type DataListener<T> = (T) -> Unit

/**
 * 可绑定数据接口
 */
public interface DataBinding<T> {
    /**
     * 获取当前值
     */
    func get(): T
    
    /**
     * 设置值
     */
    func set(value: T): Unit
    
    /**
     * 添加监听器
     */
    func addListener(listener: DataListener<T>): Unit
    
    /**
     * 移除监听器
     */
    func removeListener(listener: DataListener<T>): Unit
}

// ============================================================================
// 基础绑定实现
// ============================================================================

/**
 * 绑定字符串
 */
public class BindString <: DataBinding<String> {
    private var _value: String
    private var _listeners: ArrayList<DataListener<String>>
    
    /**
     * 创建绑定字符串
     */
    public init() {
        _value = ""
        _listeners = ArrayList<DataListener<String>>()
    }
    
    /**
     * 创建带初始值的绑定字符串
     */
    public init(value: String) {
        _value = value
        _listeners = ArrayList<DataListener<String>>()
    }
    
    public func get(): String {
        return _value
    }
    
    public func set(value: String): Unit {
        if (_value != value) {
            _value = value
            notifyListeners()
        }
    }
    
    public func addListener(listener: DataListener<String>): Unit {
        _listeners.add(listener)
    }
    
    public func removeListener(listener: DataListener<String>): Unit {
        // 简化实现：清除所有监听器
        // 完整实现需要比较函数引用
    }
    
    private func notifyListeners(): Unit {
        for (listener in _listeners) {
            listener(_value)
        }
    }
}

/**
 * 绑定整数
 */
public class BindInt <: DataBinding<Int64> {
    private var _value: Int64
    private var _listeners: ArrayList<DataListener<Int64>>
    
    /**
     * 创建绑定整数
     */
    public init() {
        _value = 0
        _listeners = ArrayList<DataListener<Int64>>()
    }
    
    /**
     * 创建带初始值的绑定整数
     */
    public init(value: Int64) {
        _value = value
        _listeners = ArrayList<DataListener<Int64>>()
    }
    
    public func get(): Int64 {
        return _value
    }
    
    public func set(value: Int64): Unit {
        if (_value != value) {
            _value = value
            notifyListeners()
        }
    }
    
    public func addListener(listener: DataListener<Int64>): Unit {
        _listeners.add(listener)
    }
    
    public func removeListener(listener: DataListener<Int64>): Unit {
        // 简化实现
    }
    
    private func notifyListeners(): Unit {
        for (listener in _listeners) {
            listener(_value)
        }
    }
    
    /**
     * 增加值
     */
    public func increment(): Unit {
        set(_value + 1)
    }
    
    /**
     * 减少值
     */
    public func decrement(): Unit {
        set(_value - 1)
    }
}

/**
 * 绑定浮点数
 */
public class BindFloat <: DataBinding<Float64> {
    private var _value: Float64
    private var _listeners: ArrayList<DataListener<Float64>>
    
    /**
     * 创建绑定浮点数
     */
    public init() {
        _value = 0.0
        _listeners = ArrayList<DataListener<Float64>>()
    }
    
    /**
     * 创建带初始值的绑定浮点数
     */
    public init(value: Float64) {
        _value = value
        _listeners = ArrayList<DataListener<Float64>>()
    }
    
    public func get(): Float64 {
        return _value
    }
    
    public func set(value: Float64): Unit {
        if (_value != value) {
            _value = value
            notifyListeners()
        }
    }
    
    public func addListener(listener: DataListener<Float64>): Unit {
        _listeners.add(listener)
    }
    
    public func removeListener(listener: DataListener<Float64>): Unit {
        // 简化实现
    }
    
    private func notifyListeners(): Unit {
        for (listener in _listeners) {
            listener(_value)
        }
    }
}

/**
 * 绑定布尔值
 */
public class BindBool <: DataBinding<Bool> {
    private var _value: Bool
    private var _listeners: ArrayList<DataListener<Bool>>
    
    /**
     * 创建绑定布尔值
     */
    public init() {
        _value = false
        _listeners = ArrayList<DataListener<Bool>>()
    }
    
    /**
     * 创建带初始值的绑定布尔值
     */
    public init(value: Bool) {
        _value = value
        _listeners = ArrayList<DataListener<Bool>>()
    }
    
    public func get(): Bool {
        return _value
    }
    
    public func set(value: Bool): Unit {
        if (_value != value) {
            _value = value
            notifyListeners()
        }
    }
    
    public func addListener(listener: DataListener<Bool>): Unit {
        _listeners.add(listener)
    }
    
    public func removeListener(listener: DataListener<Bool>): Unit {
        // 简化实现
    }
    
    private func notifyListeners(): Unit {
        for (listener in _listeners) {
            listener(_value)
        }
    }
    
    /**
     * 切换值
     */
    public func toggle(): Unit {
        set(!_value)
    }
}

// ============================================================================
// 列表绑定
// ============================================================================

/**
 * 列表变化类型
 */
public enum ListChangeType {
    /**
     * 添加项目
     */
    Added
    
    /**
     * 移除项目
     */
    | Removed
    
    /**
     * 更新项目
     */
    | Updated
    
    /**
     * 重置列表
     */
    | Reset
}

/**
 * 列表变化事件
 */
public struct ListChange<T> {
    /**
     * 变化类型
     */
    public var changeType: ListChangeType
    
    /**
     * 变化索引
     */
    public var index: Int64
    
    /**
     * 变化项目
     */
    public var item: ?T
    
    public init(changeType: ListChangeType, index: Int64, item: ?T) {
        this.changeType = changeType
        this.index = index
        this.item = item
    }
}

/**
 * 列表变化监听器
 */
public type ListListener<T> = (ListChange<T>) -> Unit

/**
 * 绑定列表
 */
public class BindList<T> {
    private var _items: ArrayList<T>
    private var _listeners: ArrayList<ListListener<T>>
    
    /**
     * 创建绑定列表
     */
    public init() {
        _items = ArrayList<T>()
        _listeners = ArrayList<ListListener<T>>()
    }
    
    /**
     * 创建带初始项目的绑定列表
     */
    public init(items: Array<T>) {
        _items = ArrayList<T>()
        for (item in items) {
            _items.add(item)
        }
        _listeners = ArrayList<ListListener<T>>()
    }
    
    /**
     * 获取项目数量
     */
    public func count(): Int64 {
        return Int64(_items.size)
    }
    
    /**
     * 是否为空
     */
    public func isEmpty(): Bool {
        return _items.isEmpty()
    }
    
    /**
     * 获取项目
     */
    public func get(index: Int64): T {
        return _items[index]
    }
    
    /**
     * 设置项目
     */
    public func set(index: Int64, value: T): Unit {
        _items[index] = value
        notifyListeners(ListChange<T>(ListChangeType.Updated, index, Some(value)))
    }
    
    /**
     * 添加项目
     */
    public func append(item: T): Unit {
        _items.add(item)
        notifyListeners(ListChange<T>(ListChangeType.Added, Int64(_items.size - 1), Some(item)))
    }
    
    /**
     * 插入项目（添加到末尾）
     */
    public func insert(index: Int64, item: T): Unit {
        // 简化实现：添加到末尾
        _items.add(item)
        notifyListeners(ListChange<T>(ListChangeType.Added, index, Some(item)))
    }
    
    /**
     * 移除项目
     */
    public func remove(index: Int64): Unit {
        let item = _items[index]
        _items.remove(index..(index + 1))
        notifyListeners(ListChange<T>(ListChangeType.Removed, index, Some(item)))
    }
    
    /**
     * 清空列表
     */
    public func clear(): Unit {
        _items.clear()
        let emptyItem: ?T = Option<T>.None
        notifyListeners(ListChange<T>(ListChangeType.Reset, -1, emptyItem))
    }
    
    /**
     * 获取所有项目
     */
    public func items(): ArrayList<T> {
        return _items
    }
    
    /**
     * 添加监听器
     */
    public func addListener(listener: ListListener<T>): Unit {
        _listeners.add(listener)
    }
    
    /**
     * 移除监听器
     */
    public func removeListener(listener: ListListener<T>): Unit {
        // 简化实现
    }
    
    private func notifyListeners(change: ListChange<T>): Unit {
        for (listener in _listeners) {
            listener(change)
        }
    }
}

// ============================================================================
// 组件绑定扩展
// ============================================================================

/**
 * 将Label绑定到字符串
 */
public func bindLabel(label: Label, binding: BindString): Unit {
    // 设置初始值
    label.setText(binding.get())
    
    // 添加监听器
    binding.addListener { value =>
        label.setText(value)
    }
}

/**
 * 将Entry绑定到字符串
 */
public func bindEntry(entry: Entry, binding: BindString): Unit {
    // 设置初始值
    entry.setText(binding.get())
    
    // 双向绑定
    entry.setOnChanged { value =>
        binding.set(value)
    }
    
    binding.addListener { value =>
        if (entry.text() != value) {
            entry.setText(value)
        }
    }
}

/**
 * 将Check绑定到布尔值
 */
public func bindCheck(check: Check, binding: BindBool): Unit {
    // 设置初始值
    check.setChecked(binding.get())
    
    // 双向绑定
    check.setOnChanged { value =>
        binding.set(value)
    }
    
    binding.addListener { value =>
        if (check.checked() != value) {
            check.setChecked(value)
        }
    }
}

/**
 * 将Slider绑定到浮点数
 */
public func bindSlider(slider: Slider, binding: BindFloat): Unit {
    // 设置初始值
    slider.setValue(binding.get())
    
    // 双向绑定
    slider.setOnChanged { value =>
        binding.set(value)
    }
    
    binding.addListener { value =>
        if (slider.value() != value) {
            slider.setValue(value)
        }
    }
}

/**
 * 将ProgressBar绑定到浮点数
 */
public func bindProgressBar(progress: ProgressBar, binding: BindFloat): Unit {
    // 设置初始值
    progress.setValue(binding.get())
    
    // 单向绑定
    binding.addListener { value =>
        progress.setValue(value)
    }
}

// ============================================================================
// 便捷函数
// ============================================================================

/**
 * 创建字符串绑定
 */
public func bindString(value: String): BindString {
    return BindString(value)
}

/**
 * 创建整数绑定
 */
public func bindInt(value: Int64): BindInt {
    return BindInt(value)
}

/**
 * 创建浮点数绑定
 */
public func bindFloat(value: Float64): BindFloat {
    return BindFloat(value)
}

/**
 * 创建布尔绑定
 */
public func bindBool(value: Bool): BindBool {
    return BindBool(value)
}

/**
 * 创建列表绑定
 */
public func bindList<T>(items: Array<T>): BindList<T> {
    return BindList<T>(items)
}
