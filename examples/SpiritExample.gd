# 生灵使用示例
# 将此代码保存为 scenes/examples/SpiritExample.gd

extends Node

func _ready():
    # 创建一个普通生灵
    var common_spirit = create_common_spirit()
    print("普通生灵: ", common_spirit.name, " HP:", common_spirit.max_hp)
    
    # 创建一个精英生灵
    var elite_spirit = create_elite_spirit()
    print("精英生灵: ", elite_spirit.name, " HP:", elite_spirit.max_hp)
    
    # 创建一个首领生灵
    var boss_spirit = create_boss_spirit()
    print("首领生灵: ", boss_spirit.name, " HP:", boss_spirit.max_hp)
    
    # 测试伤害计算
    test_damage_calculation()

func create_common_spirit() -> SpiritData:
    var spirit = SpiritData.new("spirit_001", "野生灵体")
    spirit.level = 1
    spirit.max_hp = 20
    spirit.base_attack = 5
    spirit.base_defense = 2
    spirit.base_speed = 3
    spirit.soul_drop = 10
    return spirit

func create_elite_spirit() -> SpiritData:
    var spirit = SpiritData.new("spirit_002", "精英灵体")
    spirit.level = 3
    spirit.max_hp = 50
    spirit.base_attack = 12
    spirit.base_defense = 5
    spirit.base_speed = 5
    spirit.soul_drop = 30
    spirit.is_elite = true
    return spirit

func create_boss_spirit() -> SpiritData:
    var spirit = SpiritData.new("spirit_boss_001", "灵主")
    spirit.level = 10
    spirit.max_hp = 200
    spirit.base_attack = 30
    spirit.base_defense = 15
    spirit.base_speed = 8
    spirit.soul_drop = 200
    spirit.is_boss = true
    return spirit

func test_damage_calculation():
    var player_spirit = SpiritData.new("player", "主角")
    player_spirit.base_attack = 10
    player_spirit.base_speed = 5
    
    var enemy_spirit = create_common_spirit()
    
    var battle_system = BattleSystem.new()
    
    # 玩家攻击敌人 5 次
    for i in range(5):
        var damage_result = battle_system.calculate_damage(player_spirit, enemy_spirit)
        print("攻击 ", i + 1, ":")
        print("  基础伤害: ", damage_result.base_damage)
        print("  最终伤害: ", damage_result.final_damage)
        print("  暴击: ", damage_result.is_crit)
        print("  闪避: ", damage_result.is_dodge)
        print("  失手: ", damage_result.is_miss)
        
        # 应用伤害
        if not damage_result.is_dodge and not damage_result.is_miss:
            battle_system.apply_damage(enemy_spirit, damage_result.final_damage)
        
        print("  敌人剩余 HP: ", enemy_spirit.current_hp)
        
        if not enemy_spirit.is_alive():
            print("  敌人已被击败!")
            break
    
    # 计算奖励
    var exp_reward = battle_system.calculate_exp_reward(enemy_spirit, player_spirit.level)
    var soul_reward = battle_system.calculate_soul_reward(enemy_spirit)
    print("\n奖励:")
    print("  经验: ", exp_reward)
    print("  灵魂: ", soul_reward)
