# 《众生之门》原型开发 - 项目分析报告

## 📋 项目概览

**基础模板**: Godot 4.2+ Top-Down Action RPG Template  
**改造目标**: 《众生之门》单机游戏原型  
**开发分支**: `dev/custom-prototype`  
**项目状态**: ✅ 就绪

---

## 🏗️ 核心架构分析

### 项目结构

```
scenes/
├── characters/
│   ├── Player.gd              ← 玩家系统
│   ├── Enemy.gd              ← 敌人系统（需改造）
│   ├── Npc.gd                ← NPC 对话系统
│   └── DespawnFx.gd          ← 死亡特效
├── items/
│   └── Item.tscn             ← 掉落物品
├── levels/
│   ├── Intro.tscn            ← 开场
│   ├── Menu.gd               ← 菜单
│   └── [关卡场景]
├── misc/
│   ├── Exit.gd               ← 场景转移
│   ├── Quest.gd              ← 任务系统
│   ├── Inventory.gd          ← 物品栏
│   ├── Healthbar.gd          ← 血条显示
│   ├── Stats.gd              ← 暂停菜单
│   ├── ItemSpawner.gd        ← 掉落生成
│   ├── StatusText.gd         ← 状态提示
│   └── Dialogs.gd            ← 对话系统
└── singletons/               ← 全局单例
    ├── Music.tscn            ← 音乐管理
    ├── Dialogs.gd            ← 对话管理
    ├── Inventory.gd          ← 物品栏管理
    ├── Quest.gd              ← 任务管理
    └── Globals.gd            ← 全局变量
```

---

## 🎮 系统详解

### 1. 玩家系统 (Player.gd)

#### 当前功能
- ✅ 8 方向移动（WASD 或摇杆）
- ✅ 翻滚躲避（Space）
- ✅ 基础攻击（Z 键）
- ✅ 血量系统（最多 3 HP）
- ✅ 对话交互（X 键）
- ✅ 状态机（IDLE、WALKING、ATTACK、ROLL、DIE、HURT）

#### 关键变量
```gdscript
@export var WALK_SPEED: int = 350      # 移动速度
@export var ROLL_SPEED: int = 1000     # 翻滚速度
@export var hitpoints: int = 3         # 血量
var facing: String = "down"            # 朝向
var state: int = STATE_IDLE            # 当前状态
```

#### 关键信号
```gdscript
signal health_changed(current_hp)      # 血量变化时触发
```

#### 改造建议
- 🔧 增加 MP/灵力系统
- 🔧 实现技能槽系统
- 🔧 添加属性系统（攻击、防御、速度等）
- 🔧 实现等级和经验系统

---

### 2. 敌人系统 (Enemy.gd) - **需大幅改造**

#### 当前功能
- ✅ 简单 AI（随机闲逛、随机攻击）
- ✅ 受击反应
- ✅ 死亡处理（生成粒子、掉落物品）
- ✅ 状态机（IDLE、WALKING、ATTACK、ROLL、DIE、HURT）

#### 改造要点：重命名为 Spirit/Creature

**从 Enemy.gd 改造为 Spirit.gd：**

```gdscript
extends CharacterBody2D
class_name Spirit

# 生灵类型系统
enum SpiritType { COMMON, ELITE, BOSS }

@export var spirit_type: SpiritType = SpiritType.COMMON
@export var spirit_name: String = "野生灵体"
@export var level: int = 1

# 属性系统
@export var base_hp: int = 20
@export var base_attack: int = 5
@export var base_defense: int = 2
@export var base_speed: int = 3

# 掉落系统
@export var soul_drop: int = 10        # 灵魂值
@export var loot_table: Dictionary = {}  # 掉落表

# AI 系统
@export var ai_type: String = "patrol"   # patrol, aggressive, peaceful
@export var detection_range: float = 200.0

# 特殊能力
var special_abilities: Array = []
```

#### 新增功能需求
1. **生灵分级系统**
   - 普通（白色）
   - 精英（蓝色）
   - 首领（金色）

2. **AI 增强**
   - 玩家检测范围
   - 追踪逻辑
   - 技能 CD 管理
   - 群体 AI

3. **战斗反馈**
   - 伤害数字显示
   - 暴击系统
   - 受击硬直

4. **掉落系统**
   - 灵魂值（主要奖励）
   - 装备掉落
   - 特殊物品

---

### 3. 对话与任务系统

#### NPC.gd 功能
- ✅ 接近时激活
- ✅ 按 X 键交互
- ✅ 顺序对话
- ✅ 任务整合

#### Quest.gd 功能
- ✅ 任务接受/完成/失败
- ✅ 物品检查
- ✅ 奖励发放

#### 改造建议
- 🔧 实现分支对话树
- 🔧 任务进度追踪
- 🔧 任务日志系统
- 🔧 故事线管理

---

### 4. 物品与物品栏系统

#### 当前功能
- ✅ 物品掉落
- ✅ 物品拾取
- ✅ 物品栏存储

#### 改造建议
- 🔧 装备系统
- 🔧 消耗品（药剂）
- 🔧 任务物品
- 🔧 装备强化

---

### 5. 全局管理系统

#### Globals.gd
- 游戏进度保存
- 当前关卡
- 生成点管理

#### Inventory.gd
- 物品存储和查询
- 物品变化信号

#### Quest.gd (singleton)
- 任务状态管理
- 任务完成度追踪

#### Dialogs.gd
- 对话显示
- 对话排队

#### Music.gd
- 背景音乐管理

---

## 🛠️ 改造路线图

### Phase 1: 基础完善（第 1-2 周）

**优先级**: 🔴 必须

- [ ] 重构 Enemy.gd → Spirit.gd
  - [ ] 添加属性系统
  - [ ] 改进 AI 逻辑
  - [ ] 实现生灵分级

- [ ] 扩展 Player.gd
  - [ ] 添加 MP/灵力系统
  - [ ] 技能槽（4 个技能）
  - [ ] 基础属性显示

- [ ] 创建战斗数据系统
  - [ ] 伤害计算
  - [ ] 暴击系统
  - [ ] 防御计算

### Phase 2: 系统深化（第 3-4 周）

**优先级**: 🟡 重要

- [ ] 实现装备系统
  - [ ] 装备数据结构
  - [ ] 装备穿戴
  - [ ] 属性加成

- [ ] 等级和经验系统
  - [ ] 经验获取
  - [ ] 升级机制
  - [ ] 属性成长

- [ ] 技能系统
  - [ ] 技能数据库
  - [ ] 技能冷却
  - [ ] 技能效果显示

### Phase 3: 内容制作（第 5+ 周）

**优先级**: 🟢 后续

- [ ] 世界构建
- [ ] NPC 和故事
- [ ] 敌人配置表
- [ ] UI 美化

---

## 📊 关键数据结构设计

### Spirit 数据结构

```gdscript
class_name SpiritData

# 基础信息
var id: String
var name: String
var level: int
var experience: int

# 属性
var stats: Dictionary = {
    "hp": 20,
    "mp": 0,
    "attack": 5,
    "defense": 2,
    "speed": 3,
    "luck": 1
}

# 掉落
var drops: Dictionary = {
    "soul": 10,
    "items": []  # [{"item_id": "sword_01", "rate": 0.1}]
}

# 技能
var abilities: Array = []

# 状态
var is_elite: bool = false
var is_boss: bool = false
```

### 装备数据结构

```gdscript
class_name Equipment

var id: String
var name: String
var type: String  # "weapon", "armor", "accessory"
var level: int

# 属性加成
var stat_bonus: Dictionary = {
    "attack": 0,
    "defense": 0,
    "hp": 0
}

# 特殊效果
var special_effect: String = ""
var effect_value: float = 0.0
```

### 技能数据结构

```gdscript
class_name Skill

var id: String
var name: String
var type: String  # "attack", "defense", "utility"
var description: String

# 成本
var mp_cost: int
var cooldown: float

# 效果
var damage_multiplier: float = 1.0
var range: float = 0.0
var aoe_radius: float = 0.0
```

---

## 🎯 开发检查清单

### 项目设置
- [ ] Fork 完成
- [ ] 本地 Clone
- [ ] Godot 4.2+ 打开
- [ ] 项目可正常运行

### 代码改造
- [ ] Enemy.gd 重构为 Spirit.gd
- [ ] 创建数据系统
- [ ] 创建战斗计算系统
- [ ] 创建 UI 管理系统

### 功能测试
- [ ] 玩家移动测试
- [ ] 敌人生成测试
- [ ] 战斗系统测试
- [ ] 物品系统测试

---

## 📚 参考资源

### 项目文件
- 原项目: https://github.com/noidexe/top-down-action-rpg-template
- 你的 Fork: https://github.com/sensen-2006/top-down-action-rpg-template
- 开发分支: https://github.com/sensen-2006/top-down-action-rpg-template/tree/dev/custom-prototype

### Godot 4 文档
- 官方文档: https://docs.godotengine.org/
- GDScript 指南: https://docs.godotengine.org/zh_CN/stable/getting_started/scripting/gdscript/index.html
- 状态机: https://docs.godotengine.org/en/stable/tutorials/3d/using_3d_characters/index.html

---

## 🚀 下一步行动

1. **查看示例代码**
   - 查看本仓库中的 `examples/` 文件夹
   - 研究数据结构实现

2. **开始第一阶段**
   - 创建 `Spirit.gd` 脚本
   - 创建 `BattleSystem.gd`
   - 创建 `EquipmentSystem.gd`

3. **测试改造**
   - 在 Godot 编辑器中测试
   - 创建测试场景

---

**最后更新**: 2026-04-28  
**开发者**: sensen-2006  
**项目状态**: 🟢 活跃开发
