# ARCHITECTURE

## 项目概览
这是《绝对黑暗》Demo 的 Godot 4 工程骨架版本，当前目标是先验证基础战斗闭环、黑暗压迫感、XP 升级循环、灯光成长系统、主动技能链路，以及 P1 普通怪池的基础差异。

## 目录地图与职责
- `scenes/main/`：主入口场景。
- `scenes/arena/`：竞技场、刷怪容器与周期节点。
- `scenes/player/`：玩家节点。
- `scenes/enemies/`：敌人节点。
- `scenes/projectiles/`：子弹节点。
- `scenes/ui/`：HUD、黑幕、升级面板与主动技能奖励面板。
- `scripts/core/`：全局流程、成长、主动技能与灯光运行时。
- `scripts/*`：按领域划分逻辑脚本。
- `data/`：玩家、敌人、子弹、可见性、主动技能、XP 曲线等参数资源。
- `planning_document/`：策划侧可直接维护的表格和文档。
- `output/spreadsheet/`：导出的数值表。

## 核心玩法流程
开局 -> 玩家移动/射击 -> 刷怪与击杀 -> 获得 XP -> 达阈值自动进入极慢时停三选一 -> 射击/灯光升级即时生效 -> 精英占位死亡后触发主动技能三选一 -> 学会主动技能并用 `Space` 释放 -> 玩家死亡后按 `R` 重开。

## 关键场景职责
- `Main.tscn`：组合 `Arena`、`DarknessOverlay`、`LevelUpOverlay`、`ActiveSkillOverlay` 与 `DebugHUD`。
- `Arena.tscn`：玩家生成、普通敌人按权重刷出、精英波进入/退出与精英占位调优。
- `Player.tscn`：输入、移动、枪械瞄准、射击、受伤，以及头顶主动技能冷却文本。
- `BasicEnemy.tscn`：基础敌人通用骨架，现承载 P1 四种普通怪的占位外观、中文名、血量点与六状态行为。
- `Bullet.tscn`：弹速飞行、命中伤害与穿透判定。
- `DebugHUD.tscn`：运行时调试信息展示，含经验条与灯光参数。
- `DarknessOverlay.tscn`：全屏黑幕、主灯与近身弱光圈渲染。
- `LevelUpOverlay.tscn`：升级三选一面板与慢放期间交互入口。
- `ActiveSkillOverlay.tscn`：主动技能奖励三选一面板。

## 关键脚本职责
- `scripts/core/game_flow.gd`：全局状态机、计时与击杀统计。
- `scripts/core/progression_manager.gd`：管理 XP、等级、升级池抽取、升级应用与射击/灯光参数计算。
- `scripts/core/active_skill_manager.gd`：管理主动技能奖励三选一、当前装备技能、独立冷却、天眼效果与其升级分支。
- `scripts/core/light_runtime.gd`：维护主灯追鼠标的独立转向，并提供主灯与近身弱光圈的受光采样接口。
- `scripts/data/active_skill_config.gd`：定义主动技能资源（技能名、描述、基础持续时间、冷却和升级上限）。
- `scripts/data/progression_config.gd`：定义升级阈值资源。
- `scripts/data/visibility_config.gd`：定义主灯、近身圈与受光效果基础值。
- `scripts/data/enemy_config.gd`：定义敌人身份、显示、节奏、群体特性、XP 回报与受光倾向。
- `scripts/arena/arena.gd`：对局启动、重开、普通怪加权刷出与精英占位调优。
- `scripts/arena/wave_director.gd`：按时间触发精英波请求（5分钟）。
- `scripts/arena/elite_cycle_manager.gd`：精英波状态切换与周期结算过渡。
- `scripts/player/player.gd`：玩家主控制逻辑；枪械始终瞬时跟随鼠标。
- `scripts/enemies/basic_enemy.gd`：基础敌人六状态行为、名字/血量点显示、群体特性、XP 奖励、受光减速/光伤与精英奖励触发。
- `scripts/projectiles/bullet.gd`：子弹逻辑与射击升级修正。
- `scripts/ui/debug_hud.gd`：调试 HUD，显示状态、经验条、当前灯光、射击参数与主动技能状态。
- `scripts/ui/darkness_overlay.gd`：根据 `LightRuntime` 输出驱动黑幕 Shader；当天眼生效时临时隐藏黑幕。
- `scripts/ui/level_up_overlay.gd`：监听升级开始/结束信号，显示三选一面板并提交选择。
- `scripts/ui/active_skill_overlay.gd`：监听主动技能奖励开始/结束信号，显示主动技能三选一并提交选择。

## 全局单例/Autoload
- `GameFlow`：全局流程状态和运行数据。
- `ProgressionManager`：XP、升级池、升级选择结果与射击/灯光运行时修正。
- `ActiveSkillManager`：主动技能奖励、当前技能状态、冷却、天眼效果与分支升级。
- `LightRuntime`：灯光运行时状态、主灯转向与敌人受光采样。

## 数据流与存档流
- 当前阶段只有运行时内存数据（HP、击杀、XP、等级、灯光升级、主动技能状态、计时），尚未接入存档。

## 调试系统与发布开关
- 当前使用 `DebugHUD` 显示状态、时间、经验条、HP、当前前灯长度、灯光构建参数、射击参数、主动技能状态和调试按键提示。
- 当前调试按键：`R` 重开，`L` 强制弹出一轮升级选择，`K` 模拟精英奖励三选一。
- 后续将加统一开关以区分开发版与发布版调试显示。
