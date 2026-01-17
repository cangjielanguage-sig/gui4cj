/**
 * gui4cj - 窗口
 * 
 * 本文件定义了窗口接口和实现。
 */

package gui4cj

import std.sync.*
import std.collection.*

// ============================================================================
// 全局窗口注册表 (用于 C 回调查找窗口实例)
// ============================================================================

/**
 * 全局当前活动窗口 (简化实现，支持单窗口)
 */
internal var g_currentWindow: ?AppWindow = None

// ============================================================================
// 窗口接口
// ============================================================================

/**
 * 窗口接口
 * 
 * 定义窗口的基本操作。
 */
public interface Window {
    /**
     * 获取窗口标题
     */
    func title(): String
    
    /**
     * 设置窗口标题
     * 
     * @param title 新标题
     */
    func setTitle(title: String): Unit
    
    /**
     * 获取窗口内容
     */
    func content(): ?CanvasObject
    
    /**
     * 设置窗口内容
     * 
     * @param content 窗口内容组件
     */
    func setContent(content: CanvasObject): Unit
    
    /**
     * 获取窗口画布
     */
    func canvas(): Canvas
    
    /**
     * 显示窗口
     */
    func show(): Unit
    
    /**
     * 隐藏窗口
     */
    func hide(): Unit
    
    /**
     * 关闭窗口
     */
    func close(): Unit
    
    /**
     * 请求焦点
     */
    func requestFocus(): Unit
    
    /**
     * 调整窗口大小
     * 
     * @param size 新尺寸
     */
    func resize(size: Size): Unit
    
    /**
     * 设置窗口位置
     * 
     * @param position 新位置
     */
    func setPosition(position: Position): Unit
    
    /**
     * 居中显示窗口
     */
    func centerOnScreen(): Unit
    
    /**
     * 设置窗口是否固定尺寸
     * 
     * @param fixed 是否固定尺寸
     */
    func setFixedSize(fixed: Bool): Unit
    
    /**
     * 设置窗口是否全屏
     * 
     * @param fullscreen 是否全屏
     */
    func setFullScreen(fullscreen: Bool): Unit
    
    /**
     * 获取窗口是否全屏
     */
    func isFullScreen(): Bool
    
    /**
     * 设置关闭拦截器
     * 
     * @param interceptor 关闭拦截器，返回true表示允许关闭
     */
    func setCloseIntercept(interceptor: () -> Bool): Unit
    
    /**
     * 设置窗口主菜单
     * 
     * @param menu 主菜单
     */
    func setMainMenu(menu: MainMenu): Unit
    
    /**
     * 获取窗口主菜单
     */
    func mainMenu(): ?MainMenu
    
    /**
     * 设置窗口是否置顶
     * 
     * @param padded 是否置顶
     */
    func setPadded(padded: Bool): Unit
    
    /**
     * 设置窗口图标
     * 
     * @param icon 图标资源
     */
    func setIcon(icon: Resource): Unit
    
    /**
     * 设置键盘事件处理器
     * 
     * @param handler 键盘处理函数
     */
    func setOnKeyEvent(handler: (KeyCode, Bool) -> Unit): Unit
    
    /**
     * 查询按键是否按下
     * 
     * @param key 键码
     * @return 是否按下
     */
    func isKeyPressed(key: KeyCode): Bool
}

// ============================================================================
// 窗口实现
// ============================================================================

/**
 * 应用程序窗口实现
 */
internal class AppWindow <: Window {
    private var _app: App
    private var _title: String
    private var _content: ?CanvasObject
    private var _canvas: AppCanvas
    private var _nativeWindow: NativeWindow
    private var _visible: Bool
    private var _fullscreen: Bool
    private var _fixedSize: Bool
    private var _closeIntercept: ?(() -> Bool)
    private var _mainMenu: ?MainMenu
    private var _padded: Bool
    private var _icon: ?Resource
    private var _size: Size
    private var _position: Position
    private var _keyHandler: ?((KeyCode, Bool) -> Unit)
    private var _keyState: HashMap<Int32, Bool>
    
    /**
     * 创建窗口
     */
    public init(app: App, title: String) {
        _app = app
        _title = title
        _content = None
        _canvas = AppCanvas()
        _nativeWindow = unsafe { CPointer<Unit>() }
        _visible = false
        _fullscreen = false
        _fixedSize = false
        _closeIntercept = None
        _mainMenu = None
        _padded = true
        _icon = None
        _size = Size(800.0, 600.0)
        _position = Position(100.0, 100.0)
        _keyHandler = None
        _keyState = HashMap<Int32, Bool>()
        _canvas.setWindow(this)
    }
    
    public func title(): String {
        return _title
    }
    
    public func setTitle(title: String): Unit {
        _title = title
        if (!_nativeWindow.isNull()) {
            unsafe {
                gui4cj_window_set_title(_nativeWindow, toCString(title))
            }
        }
    }
    
    public func content(): ?CanvasObject {
        return _content
    }
    
    public func setContent(content: CanvasObject): Unit {
        _content = Some(content)
        _canvas.setContent(content)
        if (_visible) {
            _canvas.refresh()
        }
    }
    
    public func canvas(): Canvas {
        return _canvas
    }
    
    public func show(): Unit {
        if (_visible) {
            return
        }
        
        // 确保原生库已初始化
        let initSuccess = unsafe { gui4cj_init() }
        if (!initSuccess) {
            println("ERROR: Failed to initialize gui4cj native library!")
            return
        }
        
        // 在创建窗口前设置 resizable hint
        if (_fixedSize) {
            unsafe {
                gui4cj_window_hint_resizable(false)
            }
        }
        
        // 创建原生窗口
        let titleCStr = toCString(_title)
        
        _nativeWindow = unsafe {
            gui4cj_window_create(Int32(_size.width), Int32(_size.height), titleCStr)
        }
        
        if (_nativeWindow.isNull()) {
            println("ERROR: Failed to create native window!")
            // 尝试获取错误信息
            let errorPtr = unsafe { gui4cj_get_error() }
            if (!errorPtr.isNull()) {
                let errorMsg = fromCString(errorPtr)
                println("Native error: " + errorMsg)
            }
            return
        }
        
        // 设置回调
        setupCallbacks()
        
        // 注册为当前窗口
        g_currentWindow = Some(this)
        
        // 如果是固定大小，设置窗口大小限制（min == max）
        if (_fixedSize) {
            let w = Int32(_size.width)
            let h = Int32(_size.height)
            unsafe {
                gui4cj_window_set_size_limits(_nativeWindow, w, h, w, h)
            }
        }
        
        // 显示窗口
        unsafe {
            gui4cj_window_show(_nativeWindow)
        }
        
        _visible = true
        
        // 初始渲染
        _canvas.refresh()
    }
    
    public func hide(): Unit {
        if (!_visible) {
            return
        }
        
        unsafe {
            gui4cj_window_hide(_nativeWindow)
        }
    }
    
    public func close(): Unit {
        if (!_visible) {
            return
        }
        
        // 检查关闭拦截器
        match (_closeIntercept) {
            case Some(intercept) =>
                if (!intercept()) {
                    return
                }
            case None => ()
        }
        
        _visible = false
        
        if (!_nativeWindow.isNull()) {
            unsafe {
                gui4cj_window_destroy(_nativeWindow)
            }
            _nativeWindow = unsafe { CPointer<Unit>() }
        }
        
        _app.removeWindow(this)
    }
    
    public func requestFocus(): Unit {
        // TODO: 实现请求焦点
    }
    
    public func resize(size: Size): Unit {
        _size = size
        if (!_nativeWindow.isNull()) {
            unsafe {
                gui4cj_window_set_size(_nativeWindow, Int32(size.width), Int32(size.height))
            }
        }
    }
    
    public func setPosition(position: Position): Unit {
        _position = position
        if (!_nativeWindow.isNull()) {
            unsafe {
                gui4cj_window_set_pos(_nativeWindow, Int32(position.x), Int32(position.y))
            }
        }
    }
    
    public func centerOnScreen(): Unit {
        var screenWidth: Int32 = 0
        var screenHeight: Int32 = 0
        unsafe {
            gui4cj_get_primary_monitor_size(inout screenWidth, inout screenHeight)
        }
        
        let x = (Float32(screenWidth) - _size.width) / 2.0
        let y = (Float32(screenHeight) - _size.height) / 2.0
        setPosition(Position(x, y))
    }
    
    public func setFixedSize(fixed: Bool): Unit {
        _fixedSize = fixed
        // 调用 native 层设置窗口不可调整大小
        if (!_nativeWindow.isNull()) {
            unsafe { gui4cj_window_set_resizable(_nativeWindow, !fixed) }
        }
    }
    
    public func setFullScreen(fullscreen: Bool): Unit {
        _fullscreen = fullscreen
        if (!_nativeWindow.isNull()) {
            unsafe {
                gui4cj_window_set_fullscreen(_nativeWindow, fullscreen)
            }
        }
    }
    
    public func isFullScreen(): Bool {
        return _fullscreen
    }
    
    public func setCloseIntercept(interceptor: () -> Bool): Unit {
        _closeIntercept = Some(interceptor)
    }
    
    public func setMainMenu(menu: MainMenu): Unit {
        _mainMenu = Some(menu)
    }
    
    public func mainMenu(): ?MainMenu {
        return _mainMenu
    }
    
    public func setPadded(padded: Bool): Unit {
        _padded = padded
    }
    
    public func setIcon(icon: Resource): Unit {
        _icon = Some(icon)
    }
    
    /**
     * 获取原生窗口句柄
     */
    internal func nativeWindow(): NativeWindow {
        return _nativeWindow
    }
    
    /**
     * 获取当前尺寸
     */
    internal func size(): Size {
        return _size
    }
    
    /**
     * 设置回调
     */
    private func setupCallbacks(): Unit {
        // 鼠标移动回调
        let mouseCb: MouseCallbackFunc = { window, x, y =>
            // 处理鼠标移动
        }
        
        // 鼠标按钮回调
        let mouseButtonCb: MouseButtonCallbackFunc = { window, button, action, mods =>
            // 处理鼠标按钮
        }
        
        // 滚轮回调
        let scrollCb: ScrollCallbackFunc = { window, xoffset, yoffset =>
            // 处理滚轮
        }
        
        // 键盘回调
        let keyCb: KeyCallbackFunc = { window, key, scancode, action, mods =>
            match (g_currentWindow) {
                case Some(w) => w.handleKey(key, scancode, action, mods)
                case None => ()
            }
        }
        
        // 字符输入回调
        let charCb: CharCallbackFunc = { window, codepoint =>
            // 处理字符输入
        }
        
        // 窗口大小回调
        let resizeCb: ResizeCallbackFunc = { window, width, height =>
            // 处理窗口大小改变
        }
        
        // 窗口关闭回调
        let closeCb: CloseCallbackFunc = { window =>
            // 处理窗口关闭
        }
        
        unsafe {
            gui4cj_set_mouse_callback(_nativeWindow, mouseCb)
            gui4cj_set_mouse_button_callback(_nativeWindow, mouseButtonCb)
            gui4cj_set_scroll_callback(_nativeWindow, scrollCb)
            gui4cj_set_key_callback(_nativeWindow, keyCb)
            gui4cj_set_char_callback(_nativeWindow, charCb)
            gui4cj_set_resize_callback(_nativeWindow, resizeCb)
            gui4cj_set_close_callback(_nativeWindow, closeCb)
        }
    }
    
    /**
     * 处理鼠标移动
     */
    internal func handleMouseMove(x: Float64, y: Float64): Unit {
        _canvas.handleMouseMove(Position(Float32(x), Float32(y)))
    }
    
    /**
     * 处理鼠标按钮
     */
    internal func handleMouseButton(button: Int32, action: Int32, mods: Int32): Unit {
        let mouseButton = match (button) {
            case 0 => MouseButton.Left
            case 1 => MouseButton.Right
            case 2 => MouseButton.Middle
            case _ => MouseButton.Left
        }
        
        let pressed = action == 1
        _canvas.handleMouseButton(mouseButton, pressed, mods)
    }
    
    /**
     * 处理滚轮
     */
    internal func handleScroll(xoffset: Float64, yoffset: Float64): Unit {
        _canvas.handleScroll(Float32(xoffset), Float32(yoffset))
    }
    
    /**
     * 处理键盘
     * action: 0=RELEASE, 1=PRESS, 2=REPEAT
     */
    internal func handleKey(key: Int32, scancode: Int32, action: Int32, mods: Int32): Unit {
        // PRESS(1) 或 REPEAT(2) 都视为按下状态
        let pressed = action == 1 || action == 2
        
        // 只在 PRESS 和 RELEASE 时更新状态，REPEAT 保持原状态
        if (action == 1) {
            _keyState[key] = true
        } else if (action == 0) {
            _keyState[key] = false
        }
        
        _canvas.handleKey(KeyCode(key), pressed, mods)
        
        // 调用用户设置的键盘处理器
        match (_keyHandler) {
            case Some(handler) => handler(KeyCode(key), pressed)
            case None => ()
        }
    }
    
    /**
     * 设置键盘事件处理器
     * 
     * @param handler 键盘处理函数，参数为(键码, 是否按下)
     */
    public func setOnKeyEvent(handler: (KeyCode, Bool) -> Unit): Unit {
        _keyHandler = Some(handler)
    }
    
    /**
     * 查询按键是否按下
     * 
     * @param key 键码
     * @return 是否按下
     */
    public func isKeyPressed(key: KeyCode): Bool {
        return _keyState.get(key.code()) ?? false
    }
    
    /**
     * 处理字符输入
     */
    internal func handleChar(codepoint: UInt32): Unit {
        _canvas.handleChar(codepoint)
    }
    
    /**
     * 处理窗口大小改变
     */
    internal func handleResize(width: Int32, height: Int32): Unit {
        _size = Size(Float32(width), Float32(height))
        _canvas.resize(_size)
    }
}

// ============================================================================
// 主菜单
// ============================================================================

/**
 * 主菜单
 */
public class MainMenu {
    private var _items: ArrayList<MenuItem>
    
    /**
     * 创建主菜单
     */
    public init() {
        _items = ArrayList<MenuItem>()
    }
    
    /**
     * 添加菜单项
     * 
     * @param item 菜单项
     */
    public func append(item: MenuItem): Unit {
        _items.add(item)
    }
    
    /**
     * 获取所有菜单项
     */
    public func items(): ArrayList<MenuItem> {
        return _items
    }
}

/**
 * 菜单项
 */
public class MenuItem {
    private var _label: String
    private var _action: ?(() -> Unit)
    private var _disabled: Bool
    private var _checked: Bool
    private var _submenu: ?MainMenu
    private var _shortcut: ?Shortcut
    
    /**
     * 创建菜单项
     * 
     * @param label 标签
     */
    public init(label: String) {
        _label = label
        _action = None
        _disabled = false
        _checked = false
        _submenu = None
        _shortcut = None
    }
    
    /**
     * 创建带动作的菜单项
     * 
     * @param label 标签
     * @param action 点击动作
     */
    public init(label: String, action: () -> Unit) {
        _label = label
        _action = Some(action)
        _disabled = false
        _checked = false
        _submenu = None
        _shortcut = None
    }
    
    /**
     * 获取标签
     */
    public func label(): String {
        return _label
    }
    
    /**
     * 设置动作
     */
    public func setAction(action: () -> Unit): Unit {
        _action = Some(action)
    }
    
    /**
     * 触发动作
     */
    public func trigger(): Unit {
        match (_action) {
            case Some(action) => action()
            case None => ()
        }
    }
    
    /**
     * 设置是否禁用
     */
    public func setDisabled(disabled: Bool): Unit {
        _disabled = disabled
    }
    
    /**
     * 获取是否禁用
     */
    public func isDisabled(): Bool {
        return _disabled
    }
    
    /**
     * 设置是否选中
     */
    public func setChecked(checked: Bool): Unit {
        _checked = checked
    }
    
    /**
     * 获取是否选中
     */
    public func isChecked(): Bool {
        return _checked
    }
    
    /**
     * 设置子菜单
     */
    public func setSubmenu(submenu: MainMenu): Unit {
        _submenu = Some(submenu)
    }
    
    /**
     * 获取子菜单
     */
    public func submenu(): ?MainMenu {
        return _submenu
    }
    
    /**
     * 设置快捷键
     */
    public func setShortcut(shortcut: Shortcut): Unit {
        _shortcut = Some(shortcut)
    }
    
    /**
     * 获取快捷键
     */
    public func shortcut(): ?Shortcut {
        return _shortcut
    }
}

/**
 * 创建分隔符菜单项
 */
public func menuSeparator(): MenuItem {
    return MenuItem("-")
}

// ============================================================================
// 快捷键
// ============================================================================

/**
 * 快捷键
 */
public class Shortcut {
    private var _key: KeyCode
    private var _modifiers: Int32
    
    /**
     * 创建快捷键
     * 
     * @param key 按键
     * @param modifiers 修饰键
     */
    public init(key: KeyCode, modifiers: Int32) {
        _key = key
        _modifiers = modifiers
    }
    
    /**
     * 获取按键
     */
    public func key(): KeyCode {
        return _key
    }
    
    /**
     * 获取修饰键
     */
    public func modifiers(): Int32 {
        return _modifiers
    }
}

/**
 * 修饰键常量
 */
public class Modifiers {
    public static let None: Int32 = 0
    public static let Shift: Int32 = 1
    public static let Control: Int32 = 2
    public static let Alt: Int32 = 4
    public static let Super: Int32 = 8
}

// ============================================================================
// 键码
// ============================================================================

/**
 * 键码定义
 */
public struct KeyCode {
    private var _code: Int32
    
    public init(code: Int32) {
        _code = code
    }
    
    public func code(): Int32 {
        return _code
    }
}

/**
 * 常用键码常量
 */
public class Keys {
    // 字母键
    public static let A = KeyCode(65)
    public static let B = KeyCode(66)
    public static let C = KeyCode(67)
    public static let D = KeyCode(68)
    public static let E = KeyCode(69)
    public static let F = KeyCode(70)
    public static let G = KeyCode(71)
    public static let H = KeyCode(72)
    public static let I = KeyCode(73)
    public static let J = KeyCode(74)
    public static let K = KeyCode(75)
    public static let L = KeyCode(76)
    public static let M = KeyCode(77)
    public static let N = KeyCode(78)
    public static let O = KeyCode(79)
    public static let P = KeyCode(80)
    public static let Q = KeyCode(81)
    public static let R = KeyCode(82)
    public static let S = KeyCode(83)
    public static let T = KeyCode(84)
    public static let U = KeyCode(85)
    public static let V = KeyCode(86)
    public static let W = KeyCode(87)
    public static let X = KeyCode(88)
    public static let Y = KeyCode(89)
    public static let Z = KeyCode(90)
    
    // 数字键
    public static let Num0 = KeyCode(48)
    public static let Num1 = KeyCode(49)
    public static let Num2 = KeyCode(50)
    public static let Num3 = KeyCode(51)
    public static let Num4 = KeyCode(52)
    public static let Num5 = KeyCode(53)
    public static let Num6 = KeyCode(54)
    public static let Num7 = KeyCode(55)
    public static let Num8 = KeyCode(56)
    public static let Num9 = KeyCode(57)
    
    // 功能键
    public static let F1 = KeyCode(290)
    public static let F2 = KeyCode(291)
    public static let F3 = KeyCode(292)
    public static let F4 = KeyCode(293)
    public static let F5 = KeyCode(294)
    public static let F6 = KeyCode(295)
    public static let F7 = KeyCode(296)
    public static let F8 = KeyCode(297)
    public static let F9 = KeyCode(298)
    public static let F10 = KeyCode(299)
    public static let F11 = KeyCode(300)
    public static let F12 = KeyCode(301)
    
    // 特殊键
    public static let Escape = KeyCode(256)
    public static let Enter = KeyCode(257)
    public static let Tab = KeyCode(258)
    public static let Backspace = KeyCode(259)
    public static let Insert = KeyCode(260)
    public static let Delete = KeyCode(261)
    public static let Right = KeyCode(262)
    public static let Left = KeyCode(263)
    public static let Down = KeyCode(264)
    public static let Up = KeyCode(265)
    public static let PageUp = KeyCode(266)
    public static let PageDown = KeyCode(267)
    public static let Home = KeyCode(268)
    public static let End = KeyCode(269)
    public static let Space = KeyCode(32)
}

// ============================================================================
// 鼠标按钮
// ============================================================================

/**
 * 鼠标按钮
 */
public enum MouseButton {
    Left
    | Right
    | Middle
}
