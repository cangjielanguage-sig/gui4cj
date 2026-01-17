/**
 * 坦克大战游戏
 * 
 * 使用 gui4cj 库开发的经典坦克大战游戏示例。
 * 
 * 控制方式：
 * - W/↑: 向上移动
 * - S/↓: 向下移动
 * - A/←: 向左移动
 * - D/→: 向右移动
 * - Space: 发射子弹
 * - R: 重新开始游戏
 * - ESC: 退出游戏
 */

package tank_battle

import gui4cj.*
import std.collection.*
import std.random.*

// ============================================================================
// 游戏常量
// ============================================================================

/** 游戏窗口宽度 */
let WINDOW_WIDTH: Float32 = 800.0

/** 游戏窗口高度 */
let WINDOW_HEIGHT: Float32 = 600.0

/** 坦克宽度 */
let TANK_WIDTH: Float32 = 40.0

/** 坦克高度 */
let TANK_HEIGHT: Float32 = 40.0

/** 坦克移动速度 */
let TANK_SPEED: Float32 = 0.2

/** 子弹宽度 */
let BULLET_WIDTH: Float32 = 6.0

/** 子弹高度 */
let BULLET_HEIGHT: Float32 = 10.0

/** 子弹速度 */
let BULLET_SPEED: Float32 = 0.6

/** 敌人坦克数量 */
let ENEMY_COUNT: Int64 = 4

/** 敌人移动间隔 (帧数) */
let ENEMY_MOVE_INTERVAL: Int64 = 90

/** 射击冷却帧数 */
let SHOOT_COOLDOWN: Int64 = 600

/** 墙壁尺寸 */
let WALL_SIZE: Float32 = 40.0

// ============================================================================
// 方向枚举
// ============================================================================

/**
 * 移动方向
 */
public enum Direction {
    Up      // 上
    | Down  // 下
    | Left  // 左
    | Right // 右
}

// ============================================================================
// 墙壁类
// ============================================================================

/**
 * 墙壁/障碍物
 */
public class Wall {
    private var x: Float32
    private var y: Float32
    private var width: Float32
    private var height: Float32
    private var destructible: Bool  // 是否可摧毁
    private var alive: Bool
    
    /**
     * 创建墙壁
     */
    public init(x: Float32, y: Float32, width: Float32, height: Float32, destructible: Bool) {
        this.x = x
        this.y = y
        this.width = width
        this.height = height
        this.destructible = destructible
        this.alive = true
    }
    
    /**
     * 获取墙壁矩形
     */
    public func getRect(): Rect {
        return Rect(x, y, width, height)
    }
    
    /**
     * 摧毁墙壁
     */
    public func destroy(): Unit {
        if (destructible) {
            alive = false
        }
    }
    
    /**
     * 渲染墙壁
     */
    public func render(painter: Painter): Unit {
        if (!alive) {
            return
        }
        
        if (destructible) {
            // 可摧毁墙壁 - 砖红色
            painter.fillRect(Rect(x, y, width, height), Color(0.6, 0.3, 0.1, 1.0))
            // 砖块纹理效果
            let brickColor = Color(0.5, 0.25, 0.08, 1.0)
            painter.strokeRect(Rect(x, y, width, height), brickColor, 1.0)
            // 横线
            painter.fillRect(Rect(x, y + height / 2.0 - 1.0, width, 2.0), brickColor)
            // 竖线
            painter.fillRect(Rect(x + width / 2.0 - 1.0, y, 2.0, height), brickColor)
        } else {
            // 不可摧毁墙壁 - 铝合金色（银白色金属光泽）
            let aluminumBase = Color(0.75, 0.78, 0.82, 1.0)      // 铝合金底色
            let aluminumLight = Color(0.88, 0.90, 0.93, 1.0)     // 高光
            let aluminumDark = Color(0.55, 0.58, 0.62, 1.0)      // 阴影
            let aluminumEdge = Color(0.45, 0.48, 0.52, 1.0)      // 边缘
            
            // 主体
            painter.fillRect(Rect(x, y, width, height), aluminumBase)
            
            // 金属高光（顶部和左侧）
            painter.fillRect(Rect(x, y, width, 4.0), aluminumLight)
            painter.fillRect(Rect(x, y, 4.0, height), aluminumLight)
            
            // 金属阴影（底部和右侧）
            painter.fillRect(Rect(x, y + height - 4.0, width, 4.0), aluminumDark)
            painter.fillRect(Rect(x + width - 4.0, y, 4.0, height), aluminumDark)
            
            // 中央十字加强筋
            painter.fillRect(Rect(x + width / 2.0 - 2.0, y + 4.0, 4.0, height - 8.0), aluminumDark)
            painter.fillRect(Rect(x + 4.0, y + height / 2.0 - 2.0, width - 8.0, 4.0), aluminumDark)
            
            // 边框
            painter.strokeRect(Rect(x, y, width, height), aluminumEdge, 2.0)
        }
    }
    
    public func isAlive(): Bool { return alive }
    public func isDestructible(): Bool { return destructible }
}

// ============================================================================
// 坦克类
// ============================================================================

/**
 * 坦克基类
 */
public open class Tank {
    protected var x: Float32        // X 坐标
    protected var y: Float32        // Y 坐标
    protected var direction: Direction  // 朝向
    protected var alive: Bool       // 是否存活
    protected var color: Color      // 坦克颜色
    
    /**
     * 创建坦克
     * 
     * @param x 初始 X 坐标
     * @param y 初始 Y 坐标
     * @param color 坦克颜色
     */
    public init(x: Float32, y: Float32, color: Color) {
        this.x = x
        this.y = y
        this.direction = Direction.Up
        this.alive = true
        this.color = color
    }
    
    /**
     * 移动坦克（简单版，无墙壁碰撞）
     * 
     * @param dir 移动方向
     */
    public func move(dir: Direction): Unit {
        this.direction = dir
        
        var newX = x
        var newY = y
        
        match (dir) {
            case Up => newY -= TANK_SPEED
            case Down => newY += TANK_SPEED
            case Left => newX -= TANK_SPEED
            case Right => newX += TANK_SPEED
        }
        
        // 边界检测
        if (newX >= 0.0 && newX <= WINDOW_WIDTH - TANK_WIDTH) {
            x = newX
        }
        if (newY >= 0.0 && newY <= WINDOW_HEIGHT - TANK_HEIGHT) {
            y = newY
        }
    }
    
    /**
     * 移动坦克（带墙壁碰撞检测）
     * 
     * @param dir 移动方向
     * @param walls 墙壁列表
     */
    public func moveWithWalls(dir: Direction, walls: ArrayList<Wall>): Unit {
        this.direction = dir
        
        var newX = x
        var newY = y
        
        match (dir) {
            case Up => newY -= TANK_SPEED
            case Down => newY += TANK_SPEED
            case Left => newX -= TANK_SPEED
            case Right => newX += TANK_SPEED
        }
        
        // 边界检测
        if (newX < 0.0 || newX > WINDOW_WIDTH - TANK_WIDTH) {
            return
        }
        if (newY < 0.0 || newY > WINDOW_HEIGHT - TANK_HEIGHT) {
            return
        }
        
        // 墙壁碰撞检测
        let newRect = Rect(newX, newY, TANK_WIDTH, TANK_HEIGHT)
        for (wall in walls) {
            if (!wall.isAlive()) {
                continue
            }
            let wallRect = wall.getRect()
            if (newRect.x < wallRect.x + wallRect.width &&
                newRect.x + newRect.width > wallRect.x &&
                newRect.y < wallRect.y + wallRect.height &&
                newRect.y + newRect.height > wallRect.y) {
                // 碰撞，不移动
                return
            }
        }
        
        // 无碰撞，执行移动
        x = newX
        y = newY
    }
    
    /**
     * 发射子弹
     * 
     * @return 新创建的子弹
     */
    public func shoot(): Bullet {
        var bulletX = x + TANK_WIDTH / 2.0 - BULLET_WIDTH / 2.0
        var bulletY = y + TANK_HEIGHT / 2.0 - BULLET_HEIGHT / 2.0
        
        // 根据方向调整子弹初始位置
        match (direction) {
            case Up => bulletY = y - BULLET_HEIGHT
            case Down => bulletY = y + TANK_HEIGHT
            case Left => bulletX = x - BULLET_WIDTH
            case Right => bulletX = x + TANK_WIDTH
        }
        
        return Bullet(bulletX, bulletY, direction, color)
    }
    
    /**
     * 销毁坦克
     */
    public func destroy(): Unit {
        alive = false
    }
    
    /**
     * 获取坦克矩形区域
     */
    public func getRect(): Rect {
        return Rect(x, y, TANK_WIDTH, TANK_HEIGHT)
    }
    
    /**
     * 渲染坦克
     * 
     * @param painter 绘制器
     */
    public func render(painter: Painter): Unit {
        if (!alive) {
            return
        }
        
        let trackWidth: Float32 = 10.0      // 履带宽度
        let trackGap: Float32 = 3.0         // 履带齿距
        let bodyInset: Float32 = 3.0        // 车身内缩
        let turretSize: Float32 = 18.0      // 炮塔大小
        let barrelWidth: Float32 = 6.0      // 炮管宽度
        let barrelLength: Float32 = 18.0    // 炮管长度
        
        // 履带颜色
        let trackBaseColor = Color(0.25, 0.25, 0.25, 1.0)  // 深灰色履带底
        let trackDetailColor = Color(0.15, 0.15, 0.15, 1.0)  // 履带齿
        
        // 车身颜色（主色调）
        let bodyColor = color
        let bodyDarkColor = Color(color.r * 0.7, color.g * 0.7, color.b * 0.7, 1.0)
        let bodyLightColor = Color(
            min(color.r * 1.3, 1.0), 
            min(color.g * 1.3, 1.0), 
            min(color.b * 1.3, 1.0), 
            1.0
        )
        
        // 炮塔颜色
        let turretColor = bodyDarkColor
        let barrelColor = Color(0.3, 0.3, 0.35, 1.0)
        
        // ========== 绘制履带 ==========
        // 左履带底板
        painter.fillRect(Rect(x, y, trackWidth, TANK_HEIGHT), trackBaseColor)
        // 右履带底板
        painter.fillRect(Rect(x + TANK_WIDTH - trackWidth, y, trackWidth, TANK_HEIGHT), trackBaseColor)
        
        // 履带齿纹（横线）
        var ty = y + 2.0
        while (ty < y + TANK_HEIGHT - 2.0) {
            // 左履带齿
            painter.fillRect(Rect(x + 1.0, ty, trackWidth - 2.0, 2.0), trackDetailColor)
            // 右履带齿
            painter.fillRect(Rect(x + TANK_WIDTH - trackWidth + 1.0, ty, trackWidth - 2.0, 2.0), trackDetailColor)
            ty += trackGap + 2.0
        }
        
        // 履带边框
        painter.strokeRect(Rect(x, y, trackWidth, TANK_HEIGHT), trackDetailColor, 1.0)
        painter.strokeRect(Rect(x + TANK_WIDTH - trackWidth, y, trackWidth, TANK_HEIGHT), trackDetailColor, 1.0)
        
        // ========== 绘制车身 ==========
        let bodyX = x + trackWidth + bodyInset
        let bodyY = y + bodyInset
        let bodyW = TANK_WIDTH - 2.0 * trackWidth - 2.0 * bodyInset
        let bodyH = TANK_HEIGHT - 2.0 * bodyInset
        
        // 车身主体
        painter.fillRect(Rect(bodyX, bodyY, bodyW, bodyH), bodyColor)
        
        // 车身高光（顶部）
        painter.fillRect(Rect(bodyX, bodyY, bodyW, 3.0), bodyLightColor)
        
        // 车身阴影（底部）
        painter.fillRect(Rect(bodyX, bodyY + bodyH - 3.0, bodyW, 3.0), bodyDarkColor)
        
        // 车身边框
        painter.strokeRect(Rect(bodyX, bodyY, bodyW, bodyH), bodyDarkColor, 1.0)
        
        // ========== 绘制炮塔（圆形用矩形近似） ==========
        let turretX = x + TANK_WIDTH / 2.0 - turretSize / 2.0
        let turretY = y + TANK_HEIGHT / 2.0 - turretSize / 2.0
        
        // 炮塔底座
        painter.fillRect(Rect(turretX - 2.0, turretY - 2.0, turretSize + 4.0, turretSize + 4.0), bodyDarkColor)
        // 炮塔主体
        painter.fillRect(Rect(turretX, turretY, turretSize, turretSize), turretColor)
        // 炮塔高光
        painter.fillRect(Rect(turretX + 2.0, turretY + 2.0, turretSize - 4.0, 4.0), bodyColor)
        
        // ========== 绘制炮管 ==========
        var barrelX: Float32 = 0.0
        var barrelY: Float32 = 0.0
        var bw: Float32 = barrelWidth
        var bh: Float32 = barrelLength
        
        match (direction) {
            case Up =>
                barrelX = x + TANK_WIDTH / 2.0 - barrelWidth / 2.0
                barrelY = y - barrelLength + 5.0
            case Down =>
                barrelX = x + TANK_WIDTH / 2.0 - barrelWidth / 2.0
                barrelY = y + TANK_HEIGHT - 5.0
            case Left =>
                barrelX = x - barrelLength + 5.0
                barrelY = y + TANK_HEIGHT / 2.0 - barrelWidth / 2.0
                bw = barrelLength
                bh = barrelWidth
            case Right =>
                barrelX = x + TANK_WIDTH - 5.0
                barrelY = y + TANK_HEIGHT / 2.0 - barrelWidth / 2.0
                bw = barrelLength
                bh = barrelWidth
        }
        
        // 炮管主体
        painter.fillRect(Rect(barrelX, barrelY, bw, bh), barrelColor)
        // 炮管高光
        match (direction) {
            case Up | Down =>
                painter.fillRect(Rect(barrelX + 1.0, barrelY, 2.0, bh), Color(0.45, 0.45, 0.5, 1.0))
            case Left | Right =>
                painter.fillRect(Rect(barrelX, barrelY + 1.0, bw, 2.0), Color(0.45, 0.45, 0.5, 1.0))
        }
        // 炮管边框
        painter.strokeRect(Rect(barrelX, barrelY, bw, bh), Color(0.2, 0.2, 0.25, 1.0), 1.0)
        
        // 炮口（炮管末端深色）
        match (direction) {
            case Up =>
                painter.fillRect(Rect(barrelX, barrelY, bw, 3.0), Color(0.1, 0.1, 0.1, 1.0))
            case Down =>
                painter.fillRect(Rect(barrelX, barrelY + bh - 3.0, bw, 3.0), Color(0.1, 0.1, 0.1, 1.0))
            case Left =>
                painter.fillRect(Rect(barrelX, barrelY, 3.0, bh), Color(0.1, 0.1, 0.1, 1.0))
            case Right =>
                painter.fillRect(Rect(barrelX + bw - 3.0, barrelY, 3.0, bh), Color(0.1, 0.1, 0.1, 1.0))
        }
    }
    
    public func isAlive(): Bool { return alive }
    public func getX(): Float32 { return x }
    public func getY(): Float32 { return y }
    public func getDirection(): Direction { return direction }
}

// ============================================================================
// 玩家坦克
// ============================================================================

/**
 * 玩家坦克
 */
public class PlayerTank <: Tank {
    public init(x: Float32, y: Float32) {
        super(x, y, Colors.green)
    }
}

// ============================================================================
// 敌人坦克
// ============================================================================

/**
 * 敌人坦克 (AI 控制)
 */
public class EnemyTank <: Tank {
    private var moveCounter: Int64 = 0
    private var shootCounter: Int64 = 0
    private var random: Random
    
    public init(x: Float32, y: Float32) {
        super(x, y, Colors.red)
        random = Random()
    }
    
    /**
     * AI 更新逻辑（朝基地方向进攻）
     * 
     * @param walls 墙壁列表
     * @param allEnemies 所有敌人坦克（用于碰撞检测）
     * @param playerTank 玩家坦克（用于碰撞检测）
     * @return 如果需要射击返回子弹，否则返回 None
     */
    public func update(walls: ArrayList<Wall>, allEnemies: ArrayList<EnemyTank>, playerTank: Tank): ?Bullet {
        if (!alive) {
            return None
        }
        
        moveCounter += 1
        shootCounter += 1
        
        // 基地位置（屏幕底部中央）
        let baseX = WINDOW_WIDTH / 2.0
        let baseY = WINDOW_HEIGHT - 50.0
        
        // 智能移动：70% 朝基地方向，30% 随机
        if (moveCounter >= ENEMY_MOVE_INTERVAL) {
            moveCounter = 0
            
            var randVal = random.nextInt64()
            if (randVal < 0) { randVal = -randVal }
            
            var newDir: Direction
            if (randVal % 10 < 7) {
                // 朝基地方向移动
                let dx = baseX - x
                let dy = baseY - y
                
                // 优先纵向移动（向下进攻）
                if (dy > 50.0) {
                    newDir = Direction.Down
                } else if (dx > 50.0) {
                    newDir = Direction.Right
                } else if (dx < -50.0) {
                    newDir = Direction.Left
                } else {
                    newDir = Direction.Down
                }
            } else {
                // 随机移动（增加不可预测性）
                var r = random.nextInt64()
                if (r < 0) { r = -r }
                newDir = match (r % 4) {
                    case 0 => Direction.Up
                    case 1 => Direction.Down
                    case 2 => Direction.Left
                    case _ => Direction.Right
                }
            }
            moveWithCollision(newDir, walls, allEnemies, playerTank)
        } else {
            // 继续当前方向移动
            moveWithCollision(direction, walls, allEnemies, playerTank)
        }
        
        // 射击（使用统一的射击冷却）
        if (shootCounter >= SHOOT_COOLDOWN) {
            shootCounter = 0
            var r = random.nextInt64()
            if (r < 0) { r = -r }
            // 朝下时更容易射击
            let shootChance = match (direction) {
                case Down => 2  // 50% 概率
                case _ => 3     // 33% 概率
            }
            if (r % shootChance == 0) {
                return Some(shoot())
            }
        }
        
        return None
    }
    
    /**
     * 带完整碰撞检测的移动
     */
    private func moveWithCollision(dir: Direction, walls: ArrayList<Wall>, 
                                   allEnemies: ArrayList<EnemyTank>, playerTank: Tank): Unit {
        this.direction = dir
        
        var newX = x
        var newY = y
        
        match (dir) {
            case Up => newY -= TANK_SPEED
            case Down => newY += TANK_SPEED
            case Left => newX -= TANK_SPEED
            case Right => newX += TANK_SPEED
        }
        
        // 边界检测
        if (newX < 0.0 || newX > WINDOW_WIDTH - TANK_WIDTH) {
            return
        }
        if (newY < 0.0 || newY > WINDOW_HEIGHT - TANK_HEIGHT) {
            return
        }
        
        let newRect = Rect(newX, newY, TANK_WIDTH, TANK_HEIGHT)
        
        // 墙壁碰撞检测
        for (wall in walls) {
            if (!wall.isAlive()) {
                continue
            }
            let wallRect = wall.getRect()
            if (rectsOverlap(newRect, wallRect)) {
                return
            }
        }
        
        // 与其他敌人坦克碰撞检测
        for (other in allEnemies) {
            if (!other.isAlive()) {
                continue
            }
            // 跳过自己
            if (other.getX() == x && other.getY() == y) {
                continue
            }
            let otherRect = other.getRect()
            if (rectsOverlap(newRect, otherRect)) {
                return
            }
        }
        
        // 与玩家坦克碰撞检测
        if (playerTank.isAlive()) {
            let playerRect = playerTank.getRect()
            if (rectsOverlap(newRect, playerRect)) {
                return
            }
        }
        
        // 无碰撞，执行移动
        x = newX
        y = newY
    }
    
    /**
     * 判断两个矩形是否重叠
     */
    private func rectsOverlap(a: Rect, b: Rect): Bool {
        return a.x < b.x + b.width &&
               a.x + a.width > b.x &&
               a.y < b.y + b.height &&
               a.y + a.height > b.y
    }
}

// ============================================================================
// 子弹类
// ============================================================================

/**
 * 子弹
 */
public class Bullet {
    private var x: Float32
    private var y: Float32
    private var direction: Direction
    private var active: Bool
    private var color: Color
    
    public init(x: Float32, y: Float32, direction: Direction, color: Color) {
        this.x = x
        this.y = y
        this.direction = direction
        this.active = true
        this.color = color
    }
    
    /**
     * 更新子弹位置
     */
    public func update(): Unit {
        if (!active) {
            return
        }
        
        match (direction) {
            case Up => y -= BULLET_SPEED
            case Down => y += BULLET_SPEED
            case Left => x -= BULLET_SPEED
            case Right => x += BULLET_SPEED
        }
        
        // 边界检测
        if (x < 0.0 || x > WINDOW_WIDTH || y < 0.0 || y > WINDOW_HEIGHT) {
            active = false
        }
    }
    
    /**
     * 渲染子弹
     */
    public func render(painter: Painter): Unit {
        if (!active) {
            return
        }
        
        painter.fillRect(Rect(x, y, BULLET_WIDTH, BULLET_HEIGHT), color)
    }
    
    /**
     * 获取子弹矩形区域
     */
    public func getRect(): Rect {
        return Rect(x, y, BULLET_WIDTH, BULLET_HEIGHT)
    }
    
    /**
     * 销毁子弹
     */
    public func destroy(): Unit {
        active = false
    }
    
    public func isActive(): Bool { return active }
    public func getColor(): Color { return color }
}

// ============================================================================
// 游戏状态
// ============================================================================

/**
 * 游戏状态枚举
 */
public enum GameState {
    Playing     // 游戏中
    | Victory   // 胜利
    | GameOver  // 失败
}

// ============================================================================
// 游戏主类
// ============================================================================

/**
 * 坦克大战游戏
 */
public class TankBattleGame <: CanvasObject {
    private var player: PlayerTank
    private var enemies: ArrayList<EnemyTank>
    private var playerBullets: ArrayList<Bullet>
    private var enemyBullets: ArrayList<Bullet>
    private var walls: ArrayList<Wall>
    private var gameState: GameState
    private var _size: Size
    private var _position: Position
    private var _visible: Bool
    public var score: Int64
    
    // 基地区域（cangjie 文字所在位置）
    private var baseRect: Rect
    private var baseDestroyed: Bool = false
    
    // 按键状态
    private var keyUp: Bool = false
    private var keyDown: Bool = false
    private var keyLeft: Bool = false
    private var keyRight: Bool = false
    private var keyShoot: Bool = false
    private var shootCooldown: Int64 = 0
    private var hasShot: Bool = false  // 标记本次按键是否已发射
    
    /**
     * 创建游戏
     */
    public init() {
        _size = Size(WINDOW_WIDTH, WINDOW_HEIGHT)
        _position = Position(0.0, 0.0)
        _visible = true
        
        // ========== 基地布局 ==========
        // cangjie 文字区域：120 x 40（3个墙宽）
        // cangjie 紧贴窗口底部
        // 围墙在 cangjie 上方和左右
        // 玩家在围墙顶部上方出生
        
        let baseWidth: Float32 = 120.0   // 3 个 WALL_SIZE
        let baseHeight: Float32 = 40.0   // 1 个 WALL_SIZE
        
        // 基地（cangjie）位置：屏幕底部中央，紧贴窗口底部
        let baseX = WINDOW_WIDTH / 2.0 - baseWidth / 2.0
        let baseY = WINDOW_HEIGHT - baseHeight  // 紧贴底部
        
        baseRect = Rect(baseX, baseY, baseWidth, baseHeight)
        baseDestroyed = false
        
        // 围墙顶部 Y = 基地顶部 - 一个墙块
        let wallTopY = baseY - WALL_SIZE
        
        // 玩家出生在围墙顶部上方（确保不重叠）
        let playerSpawnY = wallTopY - TANK_HEIGHT - 5.0
        player = PlayerTank(WINDOW_WIDTH / 2.0 - TANK_WIDTH / 2.0, playerSpawnY)
        
        enemies = ArrayList<EnemyTank>()
        playerBullets = ArrayList<Bullet>()
        enemyBullets = ArrayList<Bullet>()
        walls = ArrayList<Wall>()
        gameState = GameState.Playing
        score = 0
        
        // 初始化墙壁（包括基地围墙）
        initWalls()
        // 初始化敌人坦克
        initEnemies()
    }
    
    // 随机数生成器
    private var mapRandom: Random = Random()
    
    /**
     * 初始化墙壁布局（生成连续墙段，最多25个墙块）
     */
    private func initWalls(): Unit {
        walls.clear()
        
        // 先添加基地围墙
        addBaseWalls()
        
        // 生成随机墙段（形成连续的墙）
        generateRandomWallSegments()
    }
    
    /**
     * 添加基地围墙（cangjie 上方和左右有围墙，下方无围墙）
     * 
     * cangjie 区域：120 x 40（3个墙宽 x 1个墙高）
     * 
     * 布局示意：
     *          [玩家]                  <- 玩家出生位置（围墙上方）
     *     [墙][墙][墙][墙][墙]         <- 顶部围墙（完整 5 块）
     *     [墙]  [cangjie]  [墙]        <- 左右围墙 + cangjie
     *                                  <- 底部无围墙
     */
    private func addBaseWalls(): Unit {
        let bx = baseRect.x
        let by = baseRect.y
        let bw = baseRect.width   // 120
        
        // ===== 左侧围墙（1块高，紧贴 cangjie 左边）=====
        walls.add(Wall(bx - WALL_SIZE, by, WALL_SIZE, WALL_SIZE, true))
        
        // ===== 右侧围墙（1块高，紧贴 cangjie 右边）=====
        walls.add(Wall(bx + bw, by, WALL_SIZE, WALL_SIZE, true))
        
        // ===== 顶部围墙（完整一行 5 块）=====
        walls.add(Wall(bx - WALL_SIZE, by - WALL_SIZE, WALL_SIZE, WALL_SIZE, true))       // 左上角
        walls.add(Wall(bx, by - WALL_SIZE, WALL_SIZE, WALL_SIZE, true))                   // cangjie 上方左
        walls.add(Wall(bx + WALL_SIZE, by - WALL_SIZE, WALL_SIZE, WALL_SIZE, true))       // cangjie 上方中
        walls.add(Wall(bx + WALL_SIZE * 2.0, by - WALL_SIZE, WALL_SIZE, WALL_SIZE, true)) // cangjie 上方右
        walls.add(Wall(bx + bw, by - WALL_SIZE, WALL_SIZE, WALL_SIZE, true))              // 右上角
    }
    
    /**
     * 生成随机墙段（连续的墙，避免重叠）
     */
    private func generateRandomWallSegments(): Unit {
        // 随机墙段数量
        let numSegments: Int64 = 4
        // 每段最大长度
        let maxSegmentLength: Int64 = 3
        
        // 敌人出生区域
        let enemySpawnY: Float32 = 50.0
        let enemySpacing = WINDOW_WIDTH / Float32(ENEMY_COUNT + 1)
        
        // 玩家/基地禁区（更大范围）
        let playerZoneY = WINDOW_HEIGHT - 150.0
        
        for (_ in 0..numSegments) {
            // 随机选择墙段起点（使用网格对齐）
            let gridX = 2 + absRandom() % 12
            let gridY = 3 + absRandom() % 6
            var startX = Float32(gridX) * 60.0
            var startY = Float32(gridY) * 60.0
            
            // 随机方向：0=横向，1=纵向
            let horizontal = absRandom() % 2 == 0
            
            // 随机长度
            let length = 2 + absRandom() % maxSegmentLength
            
            // 随机是否为钢铁墙
            let isSteel = absRandom() % 5 == 0
            
            // 生成墙段
            for (i in 0..length) {
                var wx = startX
                var wy = startY
                
                if (horizontal) {
                    wx = startX + Float32(i) * WALL_SIZE
                } else {
                    wy = startY + Float32(i) * WALL_SIZE
                }
                
                // 边界检查
                if (wx < 50.0 || wx > WINDOW_WIDTH - 90.0) {
                    continue
                }
                if (wy < 100.0 || wy > playerZoneY) {
                    continue
                }
                
                // 检查是否与敌人出生点重叠
                var tooCloseToEnemy = false
                for (e in 0..ENEMY_COUNT) {
                    let ex = enemySpacing * Float32(e + 1) - TANK_WIDTH / 2.0
                    if (wx > ex - 60.0 && wx < ex + 60.0 && wy < 120.0) {
                        tooCloseToEnemy = true
                        break
                    }
                }
                if (tooCloseToEnemy) {
                    continue
                }
                
                // 检查是否与已有墙壁重叠
                if (!isWallOverlap(wx, wy)) {
                    walls.add(Wall(wx, wy, WALL_SIZE, WALL_SIZE, !isSteel))
                }
            }
        }
        
        // 添加一些战略位置的钢铁墙
        addStrategicWalls()
    }
    
    /**
     * 检查指定位置是否与已有墙壁重叠
     */
    private func isWallOverlap(wx: Float32, wy: Float32): Bool {
        for (wall in walls) {
            let wallRect = wall.getRect()
            // 检查是否重叠（包含一点间隙）
            if (wx < wallRect.x + wallRect.width + 5.0 &&
                wx + WALL_SIZE > wallRect.x - 5.0 &&
                wy < wallRect.y + wallRect.height + 5.0 &&
                wy + WALL_SIZE > wallRect.y - 5.0) {
                return true
            }
        }
        return false
    }
    
    /**
     * 获取绝对值随机数
     */
    private func absRandom(): Int64 {
        var r = mapRandom.nextInt64()
        if (r < 0) {
            r = -r
        }
        return r
    }
    
    /**
     * 添加战略位置的固定墙壁（带重叠检测）
     */
    private func addStrategicWalls(): Unit {
        let centerX = WINDOW_WIDTH / 2.0
        
        // 中央区域钢铁掩体
        tryAddWall(centerX - WALL_SIZE / 2.0, 250.0, false)
        tryAddWall(centerX - WALL_SIZE / 2.0, 290.0, false)
        
        // 左侧掩体墙段
        tryAddWall(150.0, 280.0, true)
        tryAddWall(190.0, 280.0, true)
        tryAddWall(150.0, 320.0, true)
        
        // 右侧掩体墙段
        tryAddWall(570.0, 280.0, true)
        tryAddWall(610.0, 280.0, true)
        tryAddWall(610.0, 320.0, true)
    }
    
    /**
     * 尝试添加墙壁（如果不重叠）
     */
    private func tryAddWall(x: Float32, y: Float32, destructible: Bool): Unit {
        if (!isWallOverlap(x, y)) {
            walls.add(Wall(x, y, WALL_SIZE, WALL_SIZE, destructible))
        }
    }
    
    /**
     * 初始化敌人坦克（分散在不同位置）
     */
    private func initEnemies(): Unit {
        enemies.clear()
        
        // 在地图上方不同位置生成敌人
        let positionsX: Array<Float32> = [100.0, 300.0, 500.0, 700.0]
        let positionY: Float32 = 30.0
        
        for (i in 0..ENEMY_COUNT) {
            if (i < Int64(positionsX.size)) {
                let ex = positionsX[i]
                enemies.add(EnemyTank(ex, positionY))
            }
        }
    }
    
    /**
     * 重新开始游戏
     */
    public func restart(): Unit {
        // 重置基地
        baseDestroyed = false
        
        // 玩家出生在围墙顶部正上方（与 init 一致）
        // 围墙顶部 Y = baseRect.y - WALL_SIZE
        let wallTopY = baseRect.y - WALL_SIZE
        let playerSpawnY = wallTopY - TANK_HEIGHT - 5.0
        player = PlayerTank(WINDOW_WIDTH / 2.0 - TANK_WIDTH / 2.0, playerSpawnY)
        playerBullets.clear()
        enemyBullets.clear()
        initWalls()
        initEnemies()
        gameState = GameState.Playing
        score = 0
    }
    
    /**
     * 处理键盘输入
     */
    public func handleKeyEvent(key: KeyCode, pressed: Bool): Unit {
        let code = key.code()
        
        // WASD 或方向键控制移动
        if (code == Keys.W.code() || code == Keys.Up.code()) {
            keyUp = pressed
        } else if (code == Keys.S.code() || code == Keys.Down.code()) {
            keyDown = pressed
        } else if (code == Keys.A.code() || code == Keys.Left.code()) {
            keyLeft = pressed
        } else if (code == Keys.D.code() || code == Keys.Right.code()) {
            keyRight = pressed
        } else if (code == Keys.Space.code()) {
            keyShoot = pressed
            // 按键释放时重置发射标记
            if (!pressed) {
                hasShot = false
            }
        } else if (code == Keys.R.code() && pressed) {
            restart()
        }
    }
    
    /**
     * 更新游戏状态
     */
    public func update(): Unit {
        match (gameState) {
            case Playing => ()
            case _ => return
        }
        
        // 处理玩家移动（带墙壁碰撞检测）
        if (keyUp) {
            player.moveWithWalls(Direction.Up, walls)
        } else if (keyDown) {
            player.moveWithWalls(Direction.Down, walls)
        } else if (keyLeft) {
            player.moveWithWalls(Direction.Left, walls)
        } else if (keyRight) {
            player.moveWithWalls(Direction.Right, walls)
        }
        
        // 处理玩家射击（只用冷却时间控制发射频率）
        if (shootCooldown > 0) {
            shootCooldown -= 1
        }
        // 按下射击键且冷却完成时发射
        if (keyShoot && shootCooldown == 0) {
            playerBullets.add(player.shoot())
            shootCooldown = SHOOT_COOLDOWN  // 设置冷却
        }
        
        // 更新玩家子弹
        for (bullet in playerBullets) {
            bullet.update()
        }
        
        // 更新敌人坦克（传入敌人列表和玩家用于碰撞检测）
        for (enemy in enemies) {
            match (enemy.update(walls, enemies, player)) {
                case Some(bullet) => enemyBullets.add(bullet)
                case None => ()
            }
        }
        
        // 更新敌人子弹
        for (bullet in enemyBullets) {
            bullet.update()
        }
        
        // 碰撞检测
        checkCollisions()
        
        // 清理已销毁的对象
        cleanupDestroyedObjects()
        
        // 检查游戏结束条件
        checkGameEnd()
    }
    
    /**
     * 碰撞检测
     */
    private func checkCollisions(): Unit {
        let playerRect = player.getRect()
        
        // 玩家子弹 vs 敌人
        for (bullet in playerBullets) {
            if (!bullet.isActive()) {
                continue
            }
            let bulletRect = bullet.getRect()
            
            for (enemy in enemies) {
                if (!enemy.isAlive()) {
                    continue
                }
                let enemyRect = enemy.getRect()
                
                if (rectsIntersect(bulletRect, enemyRect)) {
                    bullet.destroy()
                    enemy.destroy()
                    score += 100
                    break
                }
            }
        }
        
        // 敌人子弹 vs 玩家
        for (bullet in enemyBullets) {
            if (!bullet.isActive()) {
                continue
            }
            let bulletRect = bullet.getRect()
            
            if (rectsIntersect(bulletRect, playerRect)) {
                bullet.destroy()
                player.destroy()
                break
            }
        }
        
        // 所有子弹 vs 墙壁
        for (bullet in playerBullets) {
            if (!bullet.isActive()) {
                continue
            }
            let bulletRect = bullet.getRect()
            
            for (wall in walls) {
                if (!wall.isAlive()) {
                    continue
                }
                if (rectsIntersect(bulletRect, wall.getRect())) {
                    bullet.destroy()
                    wall.destroy()  // 可摧毁的墙会被摧毁
                    if (wall.isDestructible()) {
                        score += 10
                    }
                    break
                }
            }
        }
        
        for (bullet in enemyBullets) {
            if (!bullet.isActive()) {
                continue
            }
            let bulletRect = bullet.getRect()
            
            // 检查是否击中基地
            if (!baseDestroyed && rectsIntersect(bulletRect, baseRect)) {
                bullet.destroy()
                baseDestroyed = true
                // 基地被摧毁，游戏失败
                continue
            }
            
            for (wall in walls) {
                if (!wall.isAlive()) {
                    continue
                }
                if (rectsIntersect(bulletRect, wall.getRect())) {
                    bullet.destroy()
                    wall.destroy()
                    break
                }
            }
        }
    }
    
    /**
     * 判断两个矩形是否相交
     */
    private func rectsIntersect(a: Rect, b: Rect): Bool {
        return a.x < b.x + b.width &&
               a.x + a.width > b.x &&
               a.y < b.y + b.height &&
               a.y + a.height > b.y
    }
    
    /**
     * 清理已销毁的对象
     */
    private func cleanupDestroyedObjects(): Unit {
        // 清理无效玩家子弹
        var newPlayerBullets = ArrayList<Bullet>()
        for (bullet in playerBullets) {
            if (bullet.isActive()) {
                newPlayerBullets.add(bullet)
            }
        }
        playerBullets = newPlayerBullets
        
        // 清理无效敌人子弹
        var newEnemyBullets = ArrayList<Bullet>()
        for (bullet in enemyBullets) {
            if (bullet.isActive()) {
                newEnemyBullets.add(bullet)
            }
        }
        enemyBullets = newEnemyBullets
    }
    
    /**
     * 检查游戏结束条件
     */
    private func checkGameEnd(): Unit {
        // 玩家死亡 -> 游戏失败
        if (!player.isAlive()) {
            gameState = GameState.GameOver
            return
        }
        
        // 基地被摧毁 -> 游戏失败
        if (baseDestroyed) {
            gameState = GameState.GameOver
            return
        }
        
        // 所有敌人被消灭 -> 胜利
        var allDead = true
        for (enemy in enemies) {
            if (enemy.isAlive()) {
                allDead = false
                break
            }
        }
        
        if (allDead) {
            gameState = GameState.Victory
        }
    }
    
    // ========== CanvasObject 接口实现 ==========
    
    public func size(): Size { return _size }
    
    public func resize(size: Size): Unit { 
        _size = size 
    }
    
    public func position(): Position { return _position }
    
    public func move(pos: Position): Unit { 
        _position = pos 
    }
    
    public func minSize(): Size { return _size }
    
    public func visible(): Bool { return _visible }
    
    public func setVisible(visible: Bool): Unit { _visible = visible }
    
    public func show(): Unit { _visible = true }
    
    public func hide(): Unit { _visible = false }
    
    public func refresh(): Unit {}
    
    public func objects(): ArrayList<CanvasObject> {
        return ArrayList<CanvasObject>()
    }
    
    public func render(painter: Painter, bounds: Rect): Unit {
        // 更新游戏逻辑
        update()
        
        // 绘制背景
        painter.fillRect(bounds, Color(0.1, 0.1, 0.15, 1.0))
        
        // 绘制游戏边框
        painter.strokeRect(Rect(2.0, 2.0, bounds.width - 4.0, bounds.height - 4.0), Colors.gray, 2.0)
        
        // 绘制基地
        renderBase(painter)
        
        // 绘制墙壁
        for (wall in walls) {
            wall.render(painter)
        }
        
        // 绘制玩家坦克
        player.render(painter)
        
        // 绘制敌人坦克
        for (enemy in enemies) {
            enemy.render(painter)
        }
        
        // 绘制玩家子弹
        for (bullet in playerBullets) {
            bullet.render(painter)
        }
        
        // 绘制敌人子弹
        for (bullet in enemyBullets) {
            bullet.render(painter)
        }
        
        // 绘制 UI
        renderUI(painter, bounds)
    }
    
    /**
     * 绘制基地（cangjie）
     */
    private func renderBase(painter: Painter): Unit {
        let bx = baseRect.x
        let by = baseRect.y
        let bw = baseRect.width
        let bh = baseRect.height
        
        if (baseDestroyed) {
            // 基地被摧毁 - 显示废墟
            painter.fillRect(baseRect, Color(0.3, 0.1, 0.1, 1.0))
            painter.strokeRect(baseRect, Color(0.5, 0.2, 0.2, 1.0), 2.0)
            
            // 显示被摧毁的文字
            let textSize = painter.measureText("DESTROYED")
            let textX = bx + (bw - textSize.width) / 2.0
            let textY = by + (bh - textSize.height) / 2.0 + 5.0
            painter.drawText("DESTROYED", Position(textX, textY), Color(0.8, 0.3, 0.3, 1.0))
        } else {
            // 基地完好 - 显示 cangjie
            // 背景
            painter.fillRect(baseRect, Color(0.15, 0.25, 0.15, 1.0))
            
            // 边框
            painter.strokeRect(baseRect, Color(0.3, 0.6, 0.3, 1.0), 2.0)
            
            // cangjie 文字
            let textSize = painter.measureText("cangjie")
            let textX = bx + (bw - textSize.width) / 2.0
            let textY = by + (bh - textSize.height) / 2.0 + 5.0
            painter.drawText("cangjie", Position(textX, textY), Color(0.4, 0.9, 0.4, 1.0))
        }
    }
    
    /**
     * 绘制 UI 元素
     */
    private func renderUI(painter: Painter, bounds: Rect): Unit {
        // 分数显示（左上角）
        let scoreText = "得分: " + score.toString()
        painter.drawText(scoreText, Position(10.0, 10.0), Colors.white)
        
        // 操作提示（右上角）
        let hint1 = "WASD/方向键: 移动"
        let hint2 = "空格: 发射"
        let hint3 = "R: 重新开始"
        let hint4 = "ESC: 退出"
        painter.drawText(hint1, Position(bounds.width - 150.0, 10.0), Color(0.7, 0.7, 0.7, 1.0))
        painter.drawText(hint2, Position(bounds.width - 150.0, 30.0), Color(0.7, 0.7, 0.7, 1.0))
        painter.drawText(hint3, Position(bounds.width - 150.0, 50.0), Color(0.7, 0.7, 0.7, 1.0))
        painter.drawText(hint4, Position(bounds.width - 150.0, 70.0), Color(0.7, 0.7, 0.7, 1.0))
        
        // 游戏状态提示
        match (gameState) {
            case Victory =>
                let victoryText = "胜利！按 R 重新开始"
                let textSize = painter.measureText(victoryText)
                let textX = (bounds.width - textSize.width) / 2.0
                let textY = bounds.height / 2.0
                
                // 背景框
                painter.fillRect(Rect(textX - 20.0, textY - 30.0, textSize.width + 40.0, 60.0), 
                                Color(0.0, 0.5, 0.0, 0.8))
                painter.drawText(victoryText, Position(textX, textY), Colors.white)
                
            case GameOver =>
                let gameOverText = "游戏结束！按 R 重新开始"
                let textSize = painter.measureText(gameOverText)
                let textX = (bounds.width - textSize.width) / 2.0
                let textY = bounds.height / 2.0
                
                // 背景框
                painter.fillRect(Rect(textX - 20.0, textY - 30.0, textSize.width + 40.0, 60.0), 
                                Color(0.5, 0.0, 0.0, 0.8))
                painter.drawText(gameOverText, Position(textX, textY), Colors.white)
                
            case Playing =>
                () // 操作提示已在右上角显示
        }
        
        // 敌人剩余数量（左上角，分数下方）
        var aliveCount: Int64 = 0
        for (enemy in enemies) {
            if (enemy.isAlive()) {
                aliveCount += 1
            }
        }
        let enemyText = "敌人: " + aliveCount.toString()
        painter.drawText(enemyText, Position(10.0, 30.0), Colors.red)
    }
}

// ============================================================================
// 主函数
// ============================================================================

main(): Int64 {
    println("=== Tank Battle Game ===")
    println("Controls:")
    println("  WASD or Arrow Keys: Move tank")
    println("  Space: Fire")
    println("  R: Restart game")
    println("  ESC: Exit")
    println("")
    
    // 创建应用
    let app = App()
    
    // 创建游戏窗口
    let window = app.newWindow("Tank Battle - gui4cj Demo")
    window.resize(Size(WINDOW_WIDTH, WINDOW_HEIGHT))
    
    // 固定窗口大小（禁止调整）
    window.setFixedSize(true)
    
    // 创建游戏实例
    let game = TankBattleGame()
    
    // 设置键盘事件处理
    window.setOnKeyEvent { key, pressed =>
        // ESC 退出
        if (key.code() == Keys.Escape.code() && pressed) {
            window.close()
            return
        }
        
        // 传递给游戏处理
        game.handleKeyEvent(key, pressed)
    }
    
    // 设置游戏为窗口内容
    window.setContent(game)
    
    // 显示窗口并运行
    window.show()
    app.run()
    
    println("Game ended. Final score: " + game.score.toString())
    return 0
}
