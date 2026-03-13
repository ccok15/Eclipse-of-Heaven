# DEVLOG

## 2026-03-02
- 变更摘要：初始化 Godot 4 Demo 工程骨架，新增主入口、Arena、Player、BasicEnemy、Bullet、DebugHUD 以及 GameFlow 全局状态脚本。
- 玩家可见影响：现在可直接运行基础战斗占位版本（移动、射击、刷怪、击杀计数、死亡重开）。
- 回滚提示：删除新增的 `project.godot`、`scenes/`、`scripts/` 与 `data/` 目录即可回到文档-only 状态。
- 变更摘要：补强为编辑器友好型调参结构，新增 `Resource + .tres` 参数资源（玩家、敌人、子弹、波次）并接入场景。
- 玩家可见影响：无需改脚本即可在 Inspector 调整核心战斗参数。
- 回滚提示：移除 `scripts/data/` 与 `data/*/*.tres`，并删除场景上的 `config/wave_config` 绑定即可恢复硬编码版。
- 变更摘要：玩家与敌人改为可重叠接触模型（无物理顶撞），接触后按间隔扣血；玩家受击后 0.5 秒无敌并闪烁。
- 玩家可见影响：敌人贴身时不会推挤玩家，但会稳定造成接触伤害；受击后有明显闪烁反馈。
- 回滚提示：恢复 `Player.tscn/BasicEnemy.tscn/Bullet.tscn` 的碰撞层设置，并移除 `player.gd` 中的闪烁逻辑。
- 变更摘要：新增项目管理文档 `PROJECT_MANAGEMENT.md`，用于持续记录已完成项、下一步计划与会话日志。
- 玩家可见影响：项目推进路径更清晰，每轮协作后都能快速对齐进度。
- 回滚提示：删除 `PROJECT_MANAGEMENT.md` 即可移除该管理层。
- 变更摘要：完成 Phase 2 首版可见性系统（黑幕 + 手电扇形 + 近身弱光圈 + 低血量照射缩短），并按需求放慢前期节奏。
- 玩家可见影响：视野显著收窄且受血量影响，前期敌人推进和玩家射击节奏更慢，单发可击杀基础敌人。
- 回滚提示：移除 `DarknessOverlay` 相关场景/脚本/Shader/配置，并恢复 `data/player`、`data/enemies`、`data/waves` 默认参数。
- 变更摘要：HUD 新增光照调试字段（照射距离、HP系数），并接入 Phase 3 周期骨架（WaveDirector + EliteCycleManager）。
- 玩家可见影响：可在 HUD 直观看到光照参数变化；对局达到 5 分钟会自动进入精英波并在清场后回到普通波。
- 回滚提示：移除 `scripts/arena/wave_director.gd`、`scripts/arena/elite_cycle_manager.gd` 及 Arena 场景对应节点，并回退 `GameFlow/DebugHUD` 新增信号字段。
- 变更摘要：新增升级选择慢放机制（UPGRADE_SELECT 状态 + LevelUpOverlay 占位面板），触发时战斗极慢化且玩家无伤。
- 玩家可见影响：按 `L` 可触发三选一占位面板；世界进入“几乎停止”的慢放感，期间不会被怪物伤害。
- 回滚提示：移除 `scenes/ui/LevelUpOverlay.tscn` 与 `scripts/ui/level_up_overlay.gd`，并回退 `GameFlow/Main/Player/DebugHUD` 对升级慢放状态的改动。
- 变更摘要：升级弹窗改为渐进过渡（遮罩淡入 + 面板缩放淡入 + 渐出），并新增未来美术贴图占位接口。
- 玩家可见影响：三选一不再瞬间跳出，视觉更平滑；后续可直接挂 `future_panel_art_texture` 替换占位外观。
- 回滚提示：回退 `level_up_overlay.gd` 的 Tween 逻辑，并删除 `LevelUpOverlay.tscn` 的 `ArtSlot` 节点。

## 2026-03-07
- 变更摘要：新增第一种普通敌人独立设计文档，明确状态机、参数建议值、调参副作用、验证标准与实现映射。
- 玩家可见影响：本次仅文档设计，不改变当前游戏运行时行为；后续实现将按统一规格推进，减少返工。
- 回滚提示：删除 `ENEMY_TYPE_01_BASIC.md` 并移除 `ENEMY_DESIGN.md` 的“当前实现基线”章节即可回退。

## 2026-03-09
- 变更摘要：新增 `ProgressionManager` 射击升级正式运行时链路，`L` 调试触发的三选一会显示真实升级项并立刻改变射速、弹速、伤害与穿透。
- 玩家可见影响：升级不再只是占位文案，选择后能立刻感到射击手感变化。
- 回滚提示：移除 `scripts/core/progression_manager.gd` Autoload，并回退 `Player/Bullet/LevelUpOverlay/DebugHUD/Main` 对成长系统的接入。
- 变更摘要：新增 `ProgressionConfig` 与 `data/progression/`，接入击杀经验、真实经验条与达阈值自动升级触发。
- 玩家可见影响：击杀小怪后会积累经验，HUD 有可见经验条，经验满时会自动进入极慢时停三选一。
- 回滚提示：删除 `scripts/data/progression_config.gd` 与 `data/progression/`，并回退 `BasicEnemy/ProgressionManager/DebugHUD` 的 XP 逻辑。
- 变更摘要：`BasicEnemy` 按敌人01规格接入六状态行为，新增前摇、后摇、受击硬直与侦测/脱战参数资源化。
- 玩家可见影响：普通敌人不再是单纯贴脸追击；现在会先追击、再前摇攻击，受击时有明显停顿反馈，整体更可读。
- 回滚提示：回退 `scripts/enemies/basic_enemy.gd`、`scripts/data/enemy_config.gd`、`data/enemies/basic_enemy_config_default.tres` 以及接口文档对应条目。

## 2026-03-12
- 变更摘要：新增 `LightRuntime`，将枪瞄准与灯光转向拆开，主灯改为独立追鼠标；近身弱光圈与主灯共享同样的减速与光照伤害判定。
- 玩家可见影响：枪仍会瞬时跟随鼠标，但灯会带有明显追赶感；贴近玩家的怪也会吃到与主灯一致的减速和 DOT。
- 回滚提示：移除 `scripts/core/light_runtime.gd` Autoload，并回退 `Player/DarknessOverlay/Shader` 的灯光方向改动。
- 变更摘要：灯光升级并入同一个三选一池，当前包含主灯宽度、主灯长度、畏光怪减速、光照伤害、转向速度和近身补灯 6 项升级；已移除“背光”升级项。
- 玩家可见影响：玩家现在可以把灯从“信息工具”一路堆成“控场 + 补刀甚至主输出”的成长路线，而且成长重点更集中。
- 回滚提示：回退 `scripts/core/progression_manager.gd` 的灯光升级定义与 `VisibilityConfig` 新增字段。
- 变更摘要：基础敌人新增 `light_affinity`，当前基础怪默认是 `fearful`，支持受光减速与周期性光照伤害。
- 玩家可见影响：被灯照住的普通怪会更慢，也会在后期灯伤成型后持续掉血。
- 回滚提示：回退 `scripts/data/enemy_config.gd`、`scripts/enemies/basic_enemy.gd` 与 `data/enemies/basic_enemy_config_default.tres` 的受光逻辑。
- 变更摘要：输出升级数值 Excel 到 `output/spreadsheet/demo_upgrade_balance_v1.xlsx`，仅包含已实现项。
- 玩家可见影响：项目现在有可直接维护的升级数值基表，后续调参更容易统一。
- 回滚提示：删除 `output/spreadsheet/demo_upgrade_balance_v1.xlsx` 即可移除本次表格交付。
- 变更摘要：在 `planning_document/` 新增《升级系统策划（当前实现版）》文档，汇总当前全部已实现升级、基础规则和抽取逻辑。
- 玩家可见影响：后续可直接在项目内维护升级策划，不必反复从代码里倒推当前规则。
- 回滚提示：删除 `planning_document/升级系统策划_当前实现版.docx` 即可移除本次文档交付。
- 变更摘要：调整普通敌人出生行为为“多数直扑玩家、少数保留徘徊性格”，新增 `direct_chase_spawn_chance` 参数。
- 玩家可见影响：开局整体压迫更符合肉鸽节奏，但仍会混入少量徘徊个体，避免敌人全都同质化。
- 回滚提示：回退 `scripts/enemies/basic_enemy.gd`、`scripts/data/enemy_config.gd`、`data/enemies/basic_enemy_config_default.tres` 与敌人设计文档相关段落。
- 变更摘要：实现 P1 四种普通怪（追猎体、扰光犬、钝壳虫、群袭鼠），接入不同几何外形、颜色、中文名称、血量点与加权刷怪。
- 玩家可见影响：现在刷出的普通怪不再只有一种红色方块；你能直接在场上分辨怪物类型，并看到各自剩余血量点。群袭鼠还会因同类抱团而变快。
- 回滚提示：回退 `scenes/enemies/BasicEnemy.tscn`、`scripts/enemies/basic_enemy.gd`、`scripts/arena/arena.gd`、`scripts/data/enemy_config.gd` 和新增的 `data/enemies/p1_*.tres`。

## 2026-03-13
- 变更摘要：Demo 正式移除记忆碎片链路，主动技能改回“精英击败奖励三选一”；新增 `ActiveSkillManager`、`ActiveSkillOverlay`、主动技能资源和 `K` 调试入口。
- 玩家可见影响：现在无需等待正式精英分支完成，也可以通过占位精英死亡或 `K` 键直接测试主动技能选择流程。
- 回滚提示：移除 `scripts/core/active_skill_manager.gd`、`scenes/ui/ActiveSkillOverlay.tscn`、`scripts/ui/active_skill_overlay.gd`、`data/active_skills/`，并回退 `GameFlow/Main/Player/BasicEnemy/DebugHUD` 对主动技能的接入。
- 变更摘要：首个主动技能“天眼”接入，支持空格释放、全图显形 1 秒、10 秒独立冷却，以及头顶倒计时/`READY` 文本展示。
- 玩家可见影响：学会天眼后可临时看见全图，黑幕会完整消失；冷却期间会在玩家头顶看到倒计时。
- 回滚提示：回退 `ActiveSkillManager` 的天眼逻辑，并移除 `DarknessOverlay` 对全图显形状态的判断。
- 变更摘要：天眼的两条升级分支已并入普通三选一池，只有在学会天眼后才会出现；另外两个主动技能当前保留为“可选择但无效果”的占位项。
- 玩家可见影响：击败精英后不只会得到一个按钮，后续普通升级中也能继续强化天眼；占位技能可选但不会产生效果。
- 回滚提示：回退 `scripts/core/progression_manager.gd` 中的 `sky_eye_duration/sky_eye_cooldown` 定义，并移除主动技能占位资源。
