# 编辑器调参指引（Phase 1）

## 目标
本项目当前已经改为“编辑器友好型”：核心参数通过 `.tres` 资源暴露，可在 Godot Inspector 直接调整并实时验证。

## 在哪里调
- 玩家参数：`res://data/player/player_config_default.tres`
- 基础敌人参数：`res://data/enemies/basic_enemy_config_default.tres`
- 子弹参数：`res://data/projectiles/bullet_config_default.tres`
- 刷怪参数：`res://data/waves/wave_config_default.tres`

## 场景挂载位置
- `Player.tscn` 的 `config`
- `BasicEnemy.tscn` 的 `config`
- `Bullet.tscn` 的 `config`
- `Arena.tscn` 的 `wave_config`

## 推荐调参顺序
1. 先调 `wave_config_default.tres`：控制刷怪频率和出生边距。
2. 再调 `player_config_default.tres`：控制移速、射速、生存容错。
3. 再调 `basic_enemy_config_default.tres`：控制追击压迫感。
4. 最后调 `bullet_config_default.tres`：控制击杀时间和反馈。

## 运行时验证
- 运行主场景 `Main.tscn`
- HUD 观察：状态、时间、HP、击杀
- 重开：按 `R`
