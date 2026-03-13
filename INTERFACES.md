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
  - `active_skill_choice_started()`
  - `active_skill_choice_ended()`
  - `active_skill_option_selected(option_index)`
- 可调用公开方法：
  - `reset_run()`
  - `set_state(new_state)`
  - `register_kill()`
  - `notify_player_hp(current_hp, max_hp)`
  - `notify_visibility_debug(cone_length, hp_ratio)`
  - `begin_upgrade_choice()`
  - `select_upgrade_option(option_index)`
  - `end_upgrade_choice()`
  - `begin_active_skill_choice()`
  - `select_active_skill_option(option_index)`
  - `end_active_skill_choice()`
  - `is_choice_active()`
  - `get_elapsed_time_text()`

## Arena
- 对外信号/事件：无。
- 可调用公开方法：
  - `start_run()`
  - `restart_run()`
  - `enter_elite_wave(elite_scene)`
  - `exit_elite_wave()`
  - `get_enemy_count()`
- 输入预期：已配置 `player_scene`、`basic_enemy_scene`，并可选配置 `normal_enemy_configs` 作为普通怪资源池。
- 输出效果：生成玩家、按权重随机刷出普通敌人、重置本局，并在精英波中用现有敌人骨架生成精英占位。
- 依赖项：`GameFlow`、敌人场景与 `.tres` 敌人资源。

## WaveDirector
- 对外信号/事件：无，内部通过调用 `Arena` 切换波次。
- 可调用公开方法：无公共 API，主要由场景生命周期驱动。
- 输入预期：依赖 `GameFlow` 计时数据。
- 输出效果：按 5 分钟节奏请求进入精英波。
- 依赖项：`GameFlow`、`Arena`、`EliteCycleManager`。

## EliteCycleManager
- 对外信号/事件：无。
- 可调用公开方法：无公共 API，主要由 `WaveDirector` 驱动。
- 输入预期：收到进入精英波的时机，读取当前敌人数与 `Arena` 精英状态。
- 输出效果：在 `RUN_WAVE -> RUN_ELITE -> CYCLE_SETTLEMENT -> RUN_WAVE` 间切换。
- 依赖项：`GameFlow`、`Arena`。

## ProgressionManager
- 对外信号/事件：
  - `upgrade_offer_generated(options)`
  - `shooting_stats_changed(stats)`
  - `light_stats_changed(stats)`
  - `xp_changed(current_xp, threshold, current_level, pending_choices)`
- 公开方法：
  - `gain_xp(amount)`
  - `begin_debug_upgrade_choice()`
  - `get_current_shoot_interval(base_interval)`
  - `get_current_bullet_speed(base_speed)`
  - `get_bullet_damage_multiplier()`
  - `get_bullet_pierce_bonus()`
  - `get_front_cone_angle_deg()`
  - `get_front_cone_length_at_full_hp()`
  - `get_near_light_radius()`
  - `get_light_turn_speed_deg_per_second()`
  - `get_fearful_light_slow_ratio()`
  - `get_fearful_light_damage_per_second()`
  - `get_light_damage_tick_seconds()`
- 输入预期：基础敌人死亡时注入 XP；玩家和子弹提供基础数值。
- 输出效果：维护 XP/等级，按阈值触发三选一，应用射击/灯光升级，并向 HUD/升级面板广播当前成长状态。
- 依赖项：`GameFlow`、玩家/子弹/可见性/XP 资源。

## ActiveSkillManager
- 对外信号/事件：
  - `reward_offer_generated(options)`
  - `skill_state_changed(state)`
- 公开方法：
  - `begin_debug_reward_choice()`
  - `begin_elite_reward_choice()`
  - `try_cast_equipped_skill()`
  - `is_global_reveal_active()`
  - `get_head_label_text()`
  - `get_debug_text()`
  - `has_progression_skill(skill_id)`
  - `can_offer_progression_upgrade(upgrade_id)`
  - `get_progression_upgrade_stacks(upgrade_id)`
  - `apply_progression_upgrade(upgrade_id)`
  - `get_sky_eye_duration_seconds()`
  - `get_sky_eye_cooldown_seconds()`
- 输入预期：`GameFlow` 的主动技能奖励开始/选择信号、精英占位死亡事件、玩家空格输入。
- 输出效果：管理主动技能三选一、当前装备技能、天眼全图显形效果、独立冷却、头顶倒计时文本，以及天眼升级分支是否可进入普通三选一。
- 依赖项：`GameFlow`、主动技能 `.tres` 资源、`DarknessOverlay`、`Player`、`ProgressionManager`。

## LightRuntime
- 对外信号/事件：无。
- 公开方法：
  - `has_active_player()`
  - `get_player_position()`
  - `get_current_light_angle()`
  - `get_front_dir()`
  - `get_current_front_length()`
  - `get_current_front_angle_deg()`
  - `get_near_light_radius()`
  - `get_light_damage_tick_seconds()`
  - `sample_light_at_point(world_pos)`
- 输入预期：从玩家读取枪瞄准方向，从 `ProgressionManager` 读取当前灯构建，从 `GameFlow` 读取 HP。
- 输出效果：维护主灯独立转向，并为 Shader 和敌人受光逻辑提供统一采样结果；近身弱光圈与主灯共享同样的减速和光伤计算。
- 依赖项：`GameFlow`、`ProgressionManager`、玩家分组 `player`。

## Player
- 公开方法：
  - `take_damage(value)`
  - `get_weapon_aim_angle()`
- 输入预期：正整数伤害值、鼠标瞄准方向、空格主动技能输入。
- 输出效果：扣血、死亡状态切换、更新 `GameFlow` HP；枪械始终瞬时跟随鼠标，并在头顶显示主动技能冷却倒计时或 `READY`。
- 依赖项：`GameFlow`、`ProgressionManager`、`ActiveSkillManager`、`bullet_scene`。

## BasicEnemy
- 公开方法：
  - `take_damage(value)`
  - `get_debug_state_name()`
  - `get_enemy_code()`
  - `get_display_name()`
- 输入预期：正整数伤害值，以及 `EnemyConfig` 中定义的外观/行为/XP/受光参数。
- 输出效果：在 `IDLE/CHASE/WINDUP/ATTACK/RECOVER/STUN` 间切换；显示中文名和血量点；死亡时上报击杀与 XP；若作为精英占位死亡则触发主动技能奖励；若 `light_affinity == fearful`，则吃统一的受光减速与光照 DOT。
- 依赖项：玩家分组 `player`、`GameFlow`、`ProgressionManager`、`ActiveSkillManager`、`LightRuntime`。

## Bullet
- 公开方法：
  - `setup(direction, speed)`
- 输入预期：归一化方向与速度。
- 输出效果：直线飞行，命中敌人后造成伤害；若拥有穿透升级则可继续飞行。
- 依赖项：敌人分组 `enemy`、`ProgressionManager`。

## DebugHUD
- 输入预期：`GameFlow`、`ProgressionManager` 与 `ActiveSkillManager` 的经验、射击、灯光、主动技能、状态调试信号。
- 输出效果：显示状态、时间、经验条、HP、前灯当前长度、灯光构建参数、射击参数、主动技能状态与调试按键提示。
- 依赖项：`GameFlow`、`ProgressionManager`、`ActiveSkillManager`。

## LevelUpOverlay
- 输入预期：`upgrade_choice_started/ended` 信号、`ProgressionManager.upgrade_offer_generated` 信号、按钮输入、数字键输入。
- 输出效果：显示带真实升级项的三选一面板并提交选择；包含渐进过渡与未来面板贴图占位接口。
- 依赖项：`GameFlow`、`ProgressionManager`。

## ActiveSkillOverlay
- 输入预期：`active_skill_choice_started/ended` 信号、`ActiveSkillManager.reward_offer_generated` 信号、按钮输入、数字键输入。
- 输出效果：显示精英奖励的主动技能三选一；当前固定为 1 个已实现技能加 2 个可选占位技能。
- 依赖项：`GameFlow`、`ActiveSkillManager`。

## DarknessOverlay
- 输入预期：`LightRuntime` 的主灯方向与范围、可见性配置资源。
- 输出效果：绘制黑幕、近身弱光圈与前灯，并显示低血量时缩短的前灯长度；若天眼生效则临时隐藏整层黑幕。
- 依赖项：`GameFlow`、`LightRuntime`、`ActiveSkillManager`、`res://shaders/ui/darkness_overlay.gdshader`。
