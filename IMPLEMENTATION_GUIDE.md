# 《众生之门》改造实施指南

## 🎯 目标概述

将基础的 Top-Down Action RPG 模板改造成具有以下特点的游戏原型：

1. **生灵系统** - 主要敌人类型
2. **属性系统** - 深度角色定制
3. **装备系统** - 装备强化和更新
4. **技能系统** - 特殊能力释放
5. **战斗系统** - 增强的伤害计算和反馈
6. **故事系统** - 分支对话和任务链

---

## 📝 第一步：创建基础数据系统

### 创建文件：`scripts/systems/DataTypes.gd`

```gdscript
# 所有数据类型定义
# 用 GDScript 类定义来创建类型安全的数据结构

class_name SpiritData

var id: String
var name: String
var level: int = 1
var experience: int = 0

# 基础属性
var max_hp: int = 20
var current_hp: int = 20
var mp: int = 0
var max_mp: int = 0

# 战斗属性
var base_attack: int = 5
var base_defense: int = 2
var base_speed: int = 3

# 掉落配置
var soul_drop: int = 10
var equipment_drops: Array = []

# 特征
var is_elite: bool = false
var is_boss: bool = false

func _init(p_id: String, p_name: String = "Unknown"):
    id = p_id
    name = p_name
    current_hp = max_hp
    max_mp = mp

func take_damage(amount: int) -> int:
    current_hp -= amount
    if current_hp < 0:
        current_hp = 0
    return current_hp

func is_alive() -> bool:
    return current_hp > 0
```

### 创建文件：`scripts/systems/EquipmentData.gd`

```gdscript
class_name EquipmentData

enum Type { WEAPON, ARMOR, ACCESSORY }

var id: String
var name: String
var type: Type
var level: int = 1
var rarity: int = 1  # 1-5

# 属性加成
var stat_bonus: Dictionary = {
    "attack": 0,
    "defense": 0,
    "hp": 0,
    "speed": 0
}

# 特殊效果
var special_effect: String = ""  # 如 "fire_damage", "poison"
var effect_value: float = 0.0

func _init(p_id: String, p_name: String = "Unknown", p_type: Type = Type.WEAPON):
    id = p_id
    name = p_name
    type = p_type

func get_total_attack_bonus() -> int:
    return stat_bonus.get("attack", 0)
```

### 创建文件：`scripts/systems/SkillData.gd`

```gdscript
class_name SkillData

enum Type { ATTACK, DEFENSE, UTILITY, HEAL }
enum TargetType { SINGLE, AOE, LINE, SELF }

var id: String
var name: String
var type: Type
var description: String

# 成本
var mp_cost: int = 0
var cooldown: float = 0.0
var current_cooldown: float = 0.0

# 效果
var damage: int = 0
var damage_multiplier: float = 1.0
var target_type: TargetType = TargetType.SINGLE
var range: float = 50.0
var aoe_radius: float = 0.0

# 特殊效果
var can_crit: bool = true
var crit_multiplier: float = 1.5

func _init(p_id: String, p_name: String = "Unknown", p_type: Type = Type.ATTACK):
    id = p_id
    name = p_name
    type = p_type

func is_on_cooldown() -> bool:
    return current_cooldown > 0.0

func reduce_cooldown(delta: float):
    current_cooldown = max(0.0, current_cooldown - delta)

func reset_cooldown():
    current_cooldown = cooldown
```

---

## 🛠️ 第二步：创建战斗系统

### 创建文件：`scripts/systems/BattleSystem.gd`

```gdscript
extends Node

class_name BattleSystem

# 暴击相关
const BASE_CRIT_CHANCE: float = 0.05  # 5% 基础暴击率
const BASE_CRIT_MULTIPLIER: float = 1.5

# 命中相关
const BASE_HIT_CHANCE: float = 0.95  # 95% 基础命中率

# 闪避相关
const BASE_DODGE_CHANCE: float = 0.05  # 5% 基础闪避率

var attacker_stats: Dictionary = {}
var defender_stats: Dictionary = {}

# 伤害结果数据
class DamageResult:
    var base_damage: int
    var final_damage: int
    var is_crit: bool
    var is_dodge: bool
    var is_miss: bool
    var damage_type: String  # "physical", "magical"

# 计算伤害
func calculate_damage(attacker: SpiritData, defender: SpiritData, skill: SkillData = null) -> DamageResult:
    var result = DamageResult.new()
    
    # 基础伤害 = 攻击力 + 技能伤害
    result.base_damage = attacker.base_attack
    if skill:
        result.base_damage += skill.damage
        result.base_damage = int(result.base_damage * skill.damage_multiplier)
    
    # 防御减伤
    var defense_reduction = float(defender.base_defense) / (float(defender.base_defense) + 10.0)
    result.final_damage = int(float(result.base_damage) * (1.0 - defense_reduction))
    
    # 闪避判定
    if randf() < BASE_DODGE_CHANCE:
        result.is_dodge = true
        result.final_damage = 0
        return result
    
    # 命中判定
    if randf() > BASE_HIT_CHANCE:
        result.is_miss = true
        result.final_damage = 0
        return result
    
    # 暴击判定
    if skill and skill.can_crit:
        var crit_chance = BASE_CRIT_CHANCE + float(attacker.base_speed) * 0.01
        if randf() < crit_chance:
            result.is_crit = true
            result.final_damage = int(float(result.final_damage) * BASE_CRIT_MULTIPLIER)
    
    return result

# 应用伤害
func apply_damage(target: SpiritData, damage: int) -> int:
    target.take_damage(damage)
    return target.current_hp

# 计算经验奖励
func calculate_exp_reward(defeated_spirit: SpiritData, player_level: int) -> int:
    var base_exp = 50  # 基础经验
    var level_multiplier = float(defeated_spirit.level) / float(player_level)
    var exp_reward = int(float(base_exp) * level_multiplier)
    
    if defeated_spirit.is_elite:
        exp_reward = int(float(exp_reward) * 1.5)
    if defeated_spirit.is_boss:
        exp_reward = int(float(exp_reward) * 3.0)
    
    return exp_reward

# 计算灵魂奖励
func calculate_soul_reward(defeated_spirit: SpiritData) -> int:
    var soul = defeated_spirit.soul_drop
    if defeated_spirit.is_elite:
        soul = int(soul * 2.0)
    if defeated_spirit.is_boss:
        soul = int(soul * 5.0)
    return soul
```

---

## 🎮 第三步：改造 Enemy.gd 为 Spirit.gd

### 创建文件：`scenes/characters/Spirit.gd`

```gdscript
extends CharacterBody2D

class_name Spirit

var data: SpiritData
var battle_system: BattleSystem

# 物理
var linear_vel = Vector2()
@export var facing = "down"

# 动画
var anim = ""
var new_anim = ""

# 状态机
enum { STATE_IDLE, STATE_WALKING, STATE_ATTACK, STATE_HURT, STATE_DIE }
var state = STATE_IDLE

# AI
@export var ai_type: String = "patrol"  # patrol, aggressive, peaceful
@export var detection_range: float = 200.0
@export var patrol_range: float = 100.0

var patrol_target: Vector2 = Vector2.ZERO
var player_in_range: bool = false
var player: Player = null

func _ready():
    battle_system = BattleSystem.new()
    
    # 获取玩家引用
    var player_group = get_tree().get_nodes_in_group("player")
    if not player_group.is_empty():
        player = player_group.pop_front()
    
    # 生成巡逻点
    patrol_target = global_position + Vector2(
        randf_range(-patrol_range, patrol_range),
        randf_range(-patrol_range, patrol_range)
    )

func _physics_process(delta):
    match state:
        STATE_IDLE:
            new_anim = "idle_" + facing
            if randf() < 0.01:  # 1% 概率开始巡逻
                state = STATE_WALKING
        
        STATE_WALKING:
            _handle_walking(delta)
        
        STATE_ATTACK:
            new_anim = "slash_" + facing
        
        STATE_HURT:
            new_anim = "hurt"
        
        STATE_DIE:
            new_anim = "die"
    
    # 检测玩家
    if player:
        var distance_to_player = global_position.distance_to(player.global_position)
        player_in_range = distance_to_player < detection_range
        
        if player_in_range and ai_type == "aggressive":
            _chase_player()
    
    # 更新动画
    if new_anim != anim:
        anim = new_anim
        if has_node("anims"):
            $anims.play(anim)

func _handle_walking(delta):
    # 向巡逻点移动
    var direction = (patrol_target - global_position).normalized()
    linear_vel = direction * data.base_speed * 50
    
    set_velocity(linear_vel)
    move_and_slide()
    linear_vel = velocity
    
    # 更新朝向
    _update_facing(direction)
    
    # 到达巡逻点
    if global_position.distance_to(patrol_target) < 20:
        patrol_target = global_position + Vector2(
            randf_range(-patrol_range, patrol_range),
            randf_range(-patrol_range, patrol_range)
        )
        state = STATE_IDLE
    
    if linear_vel.length() > 5:
        new_anim = "walk_" + facing

func _chase_player():
    if not player:
        return
    
    var direction = (player.global_position - global_position).normalized()
    linear_vel = direction * data.base_speed * 80
    
    set_velocity(linear_vel)
    move_and_slide()
    linear_vel = velocity
    
    _update_facing(direction)
    
    if linear_vel.length() > 5:
        new_anim = "walk_" + facing
    
    # 如果玩家离开范围
    if global_position.distance_to(player.global_position) > detection_range * 1.5:
        player_in_range = false
        state = STATE_IDLE

func _update_facing(direction: Vector2):
    if abs(direction.x) > abs(direction.y):
        facing = "right" if direction.x > 0 else "left"
    else:
        facing = "down" if direction.y > 0 else "up"

func take_damage(damage: int):
    data.take_damage(damage)
    state = STATE_HURT
    
    # 显示伤害数字（可选）
    _show_damage_number(damage)
    
    if not data.is_alive():
        die()

func _show_damage_number(damage: int):
    # TODO: 创建浮动文字显示伤害
    pass

func die():
    state = STATE_DIE
    # 生成掉落物品
    _spawn_drops()
    # 给玩家奖励
    _give_rewards()
    # 延迟后移除
    await get_tree().create_timer(0.5).timeout
    queue_free()

func _spawn_drops():
    # TODO: 根据掉落表生成物品
    pass

func _give_rewards():
    if player:
        # TODO: 给玩家经验和灵魂
        pass

func _on_hurtbox_area_entered(area):
    if state != STATE_DIE and area.name == "player_sword":
        take_damage(5)
```

---

## 📊 第四步：扩展 Player 系统

### 修改文件：`scenes/Player/Player.gd` (部分扩展)

```gdscript
# 添加到 Player.gd 中

# 属性系统
var level: int = 1
var experience: int = 0
var experience_to_level: int = 100

# 灵力系统
var max_mp: int = 50
var current_mp: int = 50

# 装备系统
var equipped_weapon: EquipmentData = null
var equipped_armor: EquipmentData = null
var equipped_accessories: Array = []  # 可以装备多个饰品

# 技能系统
var skills: Array = []
var skill_slots: Array = [null, null, null, null]  # 4 个技能槽

# 信号
signal level_up(new_level)
signal mp_changed(current_mp, max_mp)
signal equipment_changed(slot, equipment)

# 装备武器
func equip_weapon(equipment: EquipmentData):
    if equipment.type != EquipmentData.Type.WEAPON:
        return false
    equipped_weapon = equipment
    equipment_changed.emit("weapon", equipment)
    return true

# 装备防具
func equip_armor(equipment: EquipmentData):
    if equipment.type != EquipmentData.Type.ARMOR:
        return false
    equipped_armor = equipment
    equipment_changed.emit("armor", equipment)
    return true

# 获得经验
func gain_experience(amount: int):
    experience += amount
    if experience >= experience_to_level:
        level_up()

func level_up():
    level += 1
    experience = 0
    experience_to_level = int(experience_to_level * 1.1)  # 每级所需经验增加 10%
    hitpoints += 5  # 每级增加 5 HP
    health_changed.emit(hitpoints)
    level_up.emit(level)

# 消耗 MP
func consume_mp(amount: int) -> bool:
    if current_mp >= amount:
        current_mp -= amount
        mp_changed.emit(current_mp, max_mp)
        return true
    return false

# 恢复 MP
func restore_mp(amount: int):
    current_mp = min(max_mp, current_mp + amount)
    mp_changed.emit(current_mp, max_mp)
```

---

## 🎯 测试清单

### 数据系统测试
- [ ] SpiritData 可正常创建和更新
- [ ] 伤害计算系统工作正常
- [ ] 经验和灵魂计算正确

### Spirit 测试
- [ ] Spirit 可在场景中正常实例化
- [ ] AI 巡逻逻辑工作
- [ ] 玩家检测逻辑工作
- [ ] 受击和死亡效果正常

### Player 扩展测试
- [ ] 装备系统工作
- [ ] MP 系统工作
- [ ] 经验和升级系统工作

---

## 📚 参考链接

- Godot 4 GDScript 文档: https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/basics.html
- 类和类型: https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/classes.html
