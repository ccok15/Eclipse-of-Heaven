# ARCHITECTURE

## 项目概览
这是《绝对黑暗》Demo 的 Godot 4 工程骨架版本，目标是先验证基础战斗闭环，再逐步叠加可见性、周期、碎片组合与成长系统。

## 目录地图与职责
- `scenes/main/`：主入口场景。
- `scenes/arena/`：竞技场与刷怪容器。
- `scenes/player/`：玩家节点。
- `scenes/enemies/`：敌人节点。
- `scenes/projectiles/`：子弹节点。
- `scenes/ui/`：HUD、黑幕与后续面板。
- `scripts/core/`：全局流程和共享逻辑。
- `scripts/*`：按领域划分逻辑脚本。
- `data/`：后续配置化参数与规则资源。

## 核心玩法流程
开局 -> 玩家移动/射击 -> 刷怪与击杀 -> 玩家死亡后按 R 重开。

## 关键场景职责
- `Main.tscn`：组合 Arena、DarknessOverlay 与 DebugHUD。
- `Main.tscn`：组合 Arena、DarknessOverlay、LevelUpOverlay 与 DebugHUD。
- `Arena.tscn`：玩家生成与敌人定时生成。
- `Player.tscn`：输入、移动、瞄准、射击、受伤。
- `BasicEnemy.tscn`：基础敌人通用骨架，现承载 P1 四种普通怪的占位表现与六状态行为。
- `Bullet.tscn`：弹速飞行与命中伤害。
- `DebugHUD.tscn`：运行时调试信息展示。
- `DarknessOverlay.tscn`：全屏黑幕、手电扇形与近身弱光圈渲染。
- `LevelUpOverlay.tscn`：升级三选一占位面板与慢放期间交互入口。

## 关键脚本职责
- `scripts/core/game_flow.gd`：全局状态机、计时与击杀统计。
- `scripts/arena/arena.gd`：对局启动、重开、按权重刷出多种普通敌人。
- `scripts/arena/wave_director.gd`：按时间触发精英波请求（5分钟）。
- `scripts/arena/elite_cycle_manager.gd`：精英波状态切换与周期结算过渡。
- `scripts/player/player.gd`：玩家主控制逻辑。
- `scripts/enemies/basic_enemy.gd`：基础敌人六状态行为、占位外观、血量点显示与群体特性处理。
- `scripts/projectiles/bullet.gd`：子弹逻辑。
- `scripts/ui/debug_hud.gd`：调试HUD绑定 GameFlow 信号。
- `scripts/ui/darkness_overlay.gd`：根据玩家位置、鼠标瞄准朝向、血量实时驱动黑幕 Shader。
- `scripts/ui/level_up_overlay.gd`：监听升级开始/结束信号，显示三选一面板并提交选择。

## 全局单例/Autoload
- `GameFlow`：全局流程状态和运行数据。

## 数据流与存档流
- 当前阶段只有运行时内存数据（HP、击杀、计时），尚未接入存档。

## 调试系统与发布开关
- 当前使用 `DebugHUD` 显示状态、时间、HP、击杀和重开提示。
- 后续将加统一开关以区分开发版与发布版调试显示。
