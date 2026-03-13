# DEVLOG

## 2026-03-02
- 变更摘要：初始化 Godot 4 Demo 工程骨架，新增主入口、Arena、Player、BasicEnemy、Bullet、DebugHUD 以及 GameFlow 全局状态脚本。
- 玩家可见影响：现在可直接运行基础战斗占位版本（移动、射击、刷怪、击杀计数、死亡重开）。
- 回滚提示：删除新增的 `project.godot`、`scenes/`、`scripts/` 与 `data/` 目录即可回到文档-only状态。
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
- 变更摘要：`BasicEnemy` 按敌人01规格接入六状态行为，新增前摇、后摇、受击硬直与侦测/脱战参数资源化。
- 玩家可见影响：普通敌人不再是单纯贴脸追击；现在会先追击、再前摇攻击，受击时有明显停顿反馈，整体更可读。
- 回滚提示：回退 `scripts/enemies/basic_enemy.gd`、`scripts/data/enemy_config.gd`、`data/enemies/basic_enemy_config_default.tres` 以及接口文档对应条目。
- 变更摘要：调整普通敌人出生行为为“多数直扑玩家、少数保留徘徊性格”，新增 `direct_chase_spawn_chance` 参数。
- 玩家可见影响：开局整体压迫更符合肉鸽节奏，但仍会混入少量徘徊个体，避免敌人全都同质化。
- 回滚提示：回退 `scripts/enemies/basic_enemy.gd`、`scripts/data/enemy_config.gd`、`data/enemies/basic_enemy_config_default.tres` 与敌人设计文档相关段落。
- 变更摘要：实现 P1 四种普通怪（追猎体、扰光犬、钝壳虫、群袭鼠），接入不同几何外形、颜色、中文名称、血量点与加权刷怪。
- 玩家可见影响：现在刷出的普通怪不再只有一种红色方块；你能直接在场上分辨怪物类型，并看到各自剩余血量点。群袭鼠还会因同类抱团而变快。
- 回滚提示：回退 `scenes/enemies/BasicEnemy.tscn`、`scripts/enemies/basic_enemy.gd`、`scripts/arena/arena.gd`、`scripts/data/enemy_config.gd` 和新增的 `data/enemies/p1_*.tres`。
