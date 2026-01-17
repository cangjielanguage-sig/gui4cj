/**
 * gui4cj - 应用程序
 * 
 * 本文件定义了应用程序的核心类，
 * 是gui4cj应用的入口点。
 */

package gui4cj

import std.sync.*
import std.collection.*
import std.convert.*

// ============================================================================
// 应用程序接口
// ============================================================================

/**
 * 应用程序接口
 * 
 * 定义应用程序需要实现的方法。
 */
public interface Application {
    /**
     * 获取应用程序的唯一标识符
     */
    func uniqueID(): String
    
    /**
     * 获取应用程序图标
     */
    func icon(): ?Resource
    
    /**
     * 创建新窗口
     * 
     * @param title 窗口标题
     * @return 创建的窗口对象
     */
    func newWindow(title: String): Window
    
    /**
     * 打开URL
     * 
     * @param url 要打开的URL
     */
    func openURL(url: String): Unit
    
    /**
     * 发送通知
     * 
     * @param notification 通知内容
     */
    func sendNotification(notification: Notification): Unit
    
    /**
     * 运行应用程序
     * 
     * 这是一个阻塞调用，直到应用程序退出。
     */
    func run(): Unit
    
    /**
     * 退出应用程序
     */
    func quit(): Unit
    
    /**
     * 获取设置
     */
    func settings(): Settings
    
    /**
     * 获取首选项存储
     */
    func preferences(): Preferences
    
    /**
     * 获取剪贴板
     */
    func clipboard(): Clipboard
}

// ============================================================================
// 应用程序实现
// ============================================================================

/**
 * 应用程序实现
 * 
 * gui4cj应用程序的默认实现。
 */
public class App <: Application {
    private var _uniqueID: String
    private var _icon: ?Resource
    private var _driver: Driver
    private var _settings: Settings
    private var _preferences: Preferences
    private var _clipboard: Clipboard
    private var _windows: ArrayList<Window>
    private var _running: Bool
    private var _lifecycle: ?Lifecycle
    
    /**
     * 创建新应用程序
     */
    public init() {
        _uniqueID = "com.gui4cj.app"
        _icon = None
        _driver = GLDriver()
        _settings = AppSettings()
        _preferences = AppPreferences(_uniqueID)
        _clipboard = AppClipboard()
        _windows = ArrayList<Window>()
        _running = false
        _lifecycle = None
    }
    
    /**
     * 创建带ID的应用程序
     * 
     * @param uniqueID 应用程序唯一标识符
     */
    public init(uniqueID: String) {
        _uniqueID = uniqueID
        _icon = None
        _driver = GLDriver()
        _settings = AppSettings()
        _preferences = AppPreferences(uniqueID)
        _clipboard = AppClipboard()
        _windows = ArrayList<Window>()
        _running = false
        _lifecycle = None
    }
    
    /**
     * 获取应用程序唯一标识符
     */
    public func uniqueID(): String {
        return _uniqueID
    }
    
    /**
     * 获取应用程序图标
     */
    public func icon(): ?Resource {
        return _icon
    }
    
    /**
     * 设置应用程序图标
     * 
     * @param icon 图标资源
     */
    public func setIcon(icon: Resource): Unit {
        _icon = Some(icon)
    }
    
    /**
     * 创建新窗口
     * 
     * @param title 窗口标题
     * @return 创建的窗口对象
     */
    public func newWindow(title: String): Window {
        let window = AppWindow(this, title)
        _windows.add(window)
        return window
    }
    
    /**
     * 打开URL
     * 
     * @param url 要打开的URL
     */
    public func openURL(url: String): Unit {
        // TODO: 实现打开URL功能
    }
    
    /**
     * 发送通知
     * 
     * @param notification 通知内容
     */
    public func sendNotification(notification: Notification): Unit {
        // TODO: 实现系统通知功能
    }
    
    /**
     * 运行应用程序
     */
    public func run(): Unit {
        if (_running) {
            return
        }
        
        _running = true
        _driver.run(this)
    }
    
    /**
     * 退出应用程序
     */
    public func quit(): Unit {
        _running = false
        
        // 关闭所有窗口
        for (window in _windows) {
            window.close()
        }
        _windows.clear()
    }
    
    /**
     * 获取驱动（内部使用）
     */
    internal func driver(): Driver {
        return _driver
    }
    
    /**
     * 获取设置
     */
    public func settings(): Settings {
        return _settings
    }
    
    /**
     * 获取首选项存储
     */
    public func preferences(): Preferences {
        return _preferences
    }
    
    /**
     * 获取剪贴板
     */
    public func clipboard(): Clipboard {
        return _clipboard
    }
    
    /**
     * 设置生命周期处理器
     * 
     * @param lifecycle 生命周期处理器
     */
    public func setLifecycle(lifecycle: Lifecycle): Unit {
        _lifecycle = Some(lifecycle)
    }
    
    /**
     * 获取生命周期处理器
     */
    public func lifecycle(): ?Lifecycle {
        return _lifecycle
    }
    
    /**
     * 获取所有窗口
     */
    internal func windows(): ArrayList<Window> {
        return _windows
    }
    
    /**
     * 移除窗口
     */
    internal func removeWindow(window: Window): Unit {
        for (i in 0..(_windows.size)) {
            // 使用引用比较
            let w = _windows[i]
            if (w is AppWindow && window is AppWindow) {
                _windows.remove(i..(i + 1))
                break
            }
        }
        
        // 如果没有窗口了，退出应用
        if (_windows.isEmpty()) {
            quit()
        }
    }
}

// ============================================================================
// 通知
// ============================================================================

/**
 * 系统通知
 */
public class Notification {
    /**
     * 通知标题
     */
    public var title: String
    
    /**
     * 通知内容
     */
    public var content: String
    
    /**
     * 创建通知
     * 
     * @param title 标题
     * @param content 内容
     */
    public init(title: String, content: String) {
        this.title = title
        this.content = content
    }
}

// ============================================================================
// 生命周期
// ============================================================================

/**
 * 应用程序生命周期接口
 */
public interface Lifecycle {
    /**
     * 应用程序启动
     */
    func onStart(): Unit
    
    /**
     * 应用程序停止
     */
    func onStop(): Unit
    
    /**
     * 应用程序进入前台
     */
    func onForeground(): Unit
    
    /**
     * 应用程序进入后台
     */
    func onBackground(): Unit
}

// ============================================================================
// 设置
// ============================================================================

/**
 * 应用程序设置接口
 */
public interface Settings {
    /**
     * 获取主题变体
     */
    func themeVariant(): ThemeVariant
    
    /**
     * 设置主题变体
     */
    func setThemeVariant(variant: ThemeVariant): Unit
    
    /**
     * 获取缩放因子
     */
    func scale(): Float32
    
    /**
     * 设置缩放因子
     */
    func setScale(scale: Float32): Unit
    
    /**
     * 获取主题
     */
    func theme(): Theme
    
    /**
     * 设置主题
     */
    func setTheme(theme: Theme): Unit
}

/**
 * 默认设置实现
 */
internal class AppSettings <: Settings {
    private var _themeVariant: ThemeVariant
    private var _scale: Float32
    private var _theme: Theme
    
    public init() {
        _themeVariant = ThemeVariant.Light
        _scale = 1.0
        _theme = DefaultTheme()
    }
    
    public func themeVariant(): ThemeVariant {
        return _themeVariant
    }
    
    public func setThemeVariant(variant: ThemeVariant): Unit {
        _themeVariant = variant
    }
    
    public func scale(): Float32 {
        return _scale
    }
    
    public func setScale(scale: Float32): Unit {
        _scale = scale
    }
    
    public func theme(): Theme {
        return _theme
    }
    
    public func setTheme(theme: Theme): Unit {
        _theme = theme
    }
}

// ============================================================================
// 首选项
// ============================================================================

/**
 * 首选项存储接口
 */
public interface Preferences {
    /**
     * 获取字符串值
     */
    func getString(key: String): ?String
    
    /**
     * 设置字符串值
     */
    func setString(key: String, value: String): Unit
    
    /**
     * 获取整数值
     */
    func getInt(key: String): ?Int64
    
    /**
     * 设置整数值
     */
    func setInt(key: String, value: Int64): Unit
    
    /**
     * 获取浮点值
     */
    func getFloat(key: String): ?Float64
    
    /**
     * 设置浮点值
     */
    func setFloat(key: String, value: Float64): Unit
    
    /**
     * 获取布尔值
     */
    func getBool(key: String): ?Bool
    
    /**
     * 设置布尔值
     */
    func setBool(key: String, value: Bool): Unit
    
    /**
     * 移除值
     */
    func remove(key: String): Unit
}

/**
 * 默认首选项实现
 */
internal class AppPreferences <: Preferences {
    private var _appID: String
    private var _data: HashMap<String, String>
    
    public init(appID: String) {
        _appID = appID
        _data = HashMap<String, String>()
    }
    
    public func getString(key: String): ?String {
        return _data.get(key)
    }
    
    public func setString(key: String, value: String): Unit {
        _data[key] = value
    }
    
    public func getInt(key: String): ?Int64 {
        match (_data.get(key)) {
            case Some(v) => 
                try {
                    return Some(Int64.parse(v))
                } catch (_: Exception) {
                    return None
                }
            case None => return None
        }
    }
    
    public func setInt(key: String, value: Int64): Unit {
        _data[key] = value.toString()
    }
    
    public func getFloat(key: String): ?Float64 {
        match (_data.get(key)) {
            case Some(v) => 
                try {
                    return Some(Float64.parse(v))
                } catch (_: Exception) {
                    return None
                }
            case None => return None
        }
    }
    
    public func setFloat(key: String, value: Float64): Unit {
        _data[key] = value.toString()
    }
    
    public func getBool(key: String): ?Bool {
        match (_data.get(key)) {
            case Some(v) => return Some(v == "true")
            case None => return None
        }
    }
    
    public func setBool(key: String, value: Bool): Unit {
        _data[key] = if (value) { "true" } else { "false" }
    }
    
    public func remove(key: String): Unit {
        _data.remove(key)
    }
}

// ============================================================================
// 剪贴板
// ============================================================================

/**
 * 剪贴板接口
 */
public interface Clipboard {
    /**
     * 获取剪贴板内容
     */
    func content(): String
    
    /**
     * 设置剪贴板内容
     */
    func setContent(content: String): Unit
}

/**
 * 默认剪贴板实现
 */
internal class AppClipboard <: Clipboard {
    private var _content: String
    
    public init() {
        _content = ""
    }
    
    public func content(): String {
        return _content
    }
    
    public func setContent(content: String): Unit {
        _content = content
    }
}

// ============================================================================
// 资源
// ============================================================================

/**
 * 资源接口
 */
public interface Resource {
    /**
     * 获取资源名称
     */
    func name(): String
    
    /**
     * 获取资源内容
     */
    func content(): Array<UInt8>
}

/**
 * 静态资源
 */
public class StaticResource <: Resource {
    private var _name: String
    private var _content: Array<UInt8>
    
    /**
     * 创建静态资源
     * 
     * @param name 资源名称
     * @param content 资源内容
     */
    public init(name: String, content: Array<UInt8>) {
        _name = name
        _content = content
    }
    
    public func name(): String {
        return _name
    }
    
    public func content(): Array<UInt8> {
        return _content
    }
}

// ============================================================================
// 快捷函数
// ============================================================================

/**
 * 创建并运行应用程序
 * 
 * @param title 主窗口标题
 * @param content 主窗口内容
 */
public func runApp(title: String, content: CanvasObject): Unit {
    let app = App()
    let window = app.newWindow(title)
    window.setContent(content)
    window.show()
    app.run()
}

/**
 * 创建并运行应用程序（带窗口配置）
 * 
 * @param title 主窗口标题
 * @param width 窗口宽度
 * @param height 窗口高度
 * @param content 主窗口内容
 */
public func runAppWithSize(title: String, width: Int32, height: Int32, content: CanvasObject): Unit {
    let app = App()
    let window = app.newWindow(title)
    window.resize(Size(Float32(width), Float32(height)))
    window.setContent(content)
    window.show()
    app.run()
}
