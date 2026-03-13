# INTERFACES

## GameFlow
- 对外信号/事件：
  - `state_changed(new_state)`
  - `player_hp_changed(current_hp, max_hp)`
  - `kill_count_changed(total_kills)`
  - `run_reset()`
  - `visibility_debug_changed(cone_length, hp_ratio)`
  - `upgrade_choice_started()`
  - `upgrade_choice_ended()`
  - `upgrade_option_selected(option_index)`
- 可调用公开方法：
  - `reset_run()`
  - `set_state(new_state)`
  - `register_kill()`
  - `notify_player_hp(current_hp, max_hp)`
  - `notify_visibility_debug(cone_length, hp_ratio)`
  - `begin_upgrade_choice()`
  - `select_upgrade_option(option_index)`
  - `end_upgrade_choice()`
  - `get_elapsed_time_text()`
- 输入预期：整型状态值、HP 数值。
- 输出效果：广播流程状态和调试数据。
- 依赖项：无。

## Arena
- 对外信号/事件：无。
- 可调用公开方法：
  - `start_run()`
  - `restart_run()`
  - `enter_elite_wave(elite_scene)`
  - `exit_elite_wave()`
  - `get_enemy_count()`
- 输入预期：已配置 `player_scene`、`basic_enemy_scene`，并可选配置 `normal_enemy_configs` 作为普通怪资源池。
- 输出效果：生成玩家、按权重随机刷出普通敌人、重置本局。
- 依赖项：`GameFlow`。

## WaveDirector
- 对外信号/事件：
  - `elite_requested(cycle_index)`
- 可调用公开方法：
  - `unlock_after_elite()`
  - `reset_director()`
- 输入预期：`GameFlow.elapsed_seconds` 与当前流程状态。
- 输出效果：在普通波状态下按 5 分钟间隔请求精英波。
- 依赖项：`GameFlow`。

## EliteCycleManager
- 对外信号/事件：无。
- 可调用公开方法：无（由 `WaveDirector` 信号驱动）。
- 输入预期：`elite_requested` 信号、`Arena` 的敌人数和进出精英接口。
- 输出效果：控制 `RUN_ELITE -> CYCLE_SETTLEMENT -> RUN_WAVE` 的周期状态流。
- 依赖项：`GameFlow`，`WaveDirector`，`Arena`。

## Player
- 对外信号/事件：无。
- 可调用公开方法：
  - `take_damage(value)`
- 输入预期：正整数伤害值。
- 输出效果：扣血、死亡状态切换、更新 GameFlow HP。
- 依赖项：`GameFlow`，`bullet_scene`。

## BasicEnemy
- 对外信号/事件：无。
- 可调用公开方法：
  - `take_damage(value)`
  - `get_debug_state_name()`
  - `get_enemy_code()`
  - `get_display_name()`
- 输入预期：正整数伤害值，以及 `EnemyConfig` 中定义的外观/行为参数。
- 输出效果：在 `IDLE/CHASE/WINDUP/ATTACK/RECOVER/STUN` 间切换；显示中文名和血量点；扣血、进入受击硬直、死亡并上报击杀。
- 依赖项：玩家分组 `player`，`GameFlow`。

## Bullet
- 对外信号/事件：依赖 `body_entered`。
- 可调用公开方法：
  - `setup(direction, speed)`
- 输入预期：归一化方向与速度。
- 输出效果：直线飞行，命中敌人后造成伤害并销毁。
- 依赖项：敌人分组 `enemy`。

## DebugHUD
- 对外信号/事件：无。
- 可调用公开方法：无。
- 输入预期：GameFlow 信号。
- 输出效果：显示状态、时间、HP、击杀信息。
- 依赖项：`GameFlow`。

## LevelUpOverlay
- 对外信号/事件：无（调用 `GameFlow.select_upgrade_option`）。
- 可调用公开方法：无（由 `GameFlow` 信号驱动）。
- 输入预期：`upgrade_choice_started/ended` 信号、按钮输入、数字键输入。
- 输出效果：显示三选一占位面板并提交玩家选择；支持 ESC 取消返回；包含渐进过渡与未来面板贴图占位接口。
- 依赖项：`GameFlow`。

## DarknessOverlay
- 对外信号/事件：无。
- 可调用公开方法：无。
- 输入预期：玩家节点位置与鼠标瞄准朝向、GameFlow 的 HP 变化信号、Visibility 配置资源。
- 输出效果：绘制黑幕、近身弱光圈与手电扇形，并根据血量缩短照射距离。
- 依赖项：`GameFlow`，`res://shaders/ui/darkness_overlay.gdshader`，`VisibilityConfig`。
