extends AbstractCharacterManager
class_name AvoidantCharacterManager
@onready var frozen_screen: TextureRect = $FrozenScreen
@onready var flame_sea: TextureRect = $FlameSea


## 释放“回避”技能（技能1）后关卡进度的改变值
var level_progress_change_by_ability_1 : float = -3.0
## 释放“回避”技能后生命值回复量
var health_recovery_by_ability_1 : float = 60.0
## “回避”技能的持续时间
var ability_1_duration : float = 4.0
## 技能3的持续时间
const ability_3_duration : float = 3.0 # 注意减速情况下，计时器也会减速
## 冰封度
var frozen_degree : float:
	set(value):
		frozen_degree = max(value, 0)
		frozen_degree = min(frozen_degree, max_frozen_degree)
		# 更新状态栏
		state_bar.update_frozen_bar(frozen_degree)
		# 更新全局参数
		Autoload.frozen_degree = frozen_degree
## 最大冰封度
var max_frozen_degree : float = 100
## 使用技能1提高的冰封度
var frozen_degree_changed_by_ability_1 : float = 40
## 拾取心火降低的冰封度
var frozen_degree_changed_by_heartfire : float = -20

var avoidant_state_bar : AvoidantCharacterStateBar


func _ready() -> void:
	avoidant_state_bar = state_bar
	# 设置技能冷却时间
	ability_1_cooldown_time = 4.0
	ability_2_cooldown_time = 1.0
	ability_3_cooldown_time = 6.0
	avoidant_state_bar.set_cooldown_mask_1(ability_1_cooldown_time)
	avoidant_state_bar.set_cooldown_mask_2(ability_2_cooldown_time)
	avoidant_state_bar.set_cooldown_mask_3(ability_3_cooldown_time)
	
	frozen_degree = max_frozen_degree
	Autoload.frozen_degree = max_frozen_degree
	super._ready()
	# 对状态栏进行初始化
	state_bar.set_frozen_bar(0, max_frozen_degree)
	
	frozen_screen.visible = false
	flame_sea.visible = false
	# 防止技能3的减速效果持续存在
	Engine.time_scale = 1
	Autoload.get_ice_pick_in_bottle.connect(character_get_ice_pick_in_bottle)
	Autoload.get_icecore.connect(character_get_icecore)
	Autoload.get_heartfire.connect(character_get_heartfire)
	Autoload.anxious_character_simulator_use_ability_1.connect(_on_anxious_character_simulator_use_ability_1)
	if player_role == 2:
		Autoload.anxious_character_use_ability_1.connect(_on_player1_use_ability_1)

func _on_obstacle_hit_character(damage: float, source_node: Node2D, target_node: AbstractCharacter):
	if target_node != character:
		return
	else:
		if super._on_obstacle_hit_character(damage, source_node, target_node):
			character_manager_sfx_manager.play_sfx_avoidant_get_hurt()
		
func character_health_up(health_value: float, source_node: Node2D, target_node: AbstractCharacter):
	if target_node != character:
		return
	else:
		super.character_health_up(health_value, source_node, target_node)

func character_speed_change(rate: float, time: float, source_node: Node2D, target_node: AbstractCharacter):
	if target_node != character:
		return
	else:
		super.character_speed_change(rate, time, source_node, target_node)
	
func _on_hp_loss_timer_timeout() -> void:
	# 距离越近（关卡进度越高），生命值损失速度越快
	var health_loss_rate = basic_health_loss_rate * (2 - (float)(Autoload.level_progress_max - Autoload.level_progress) / Autoload.level_progress_max)
	# 冰封度越低，生命值损失速度越慢
	health_loss_rate *= (frozen_degree + max_frozen_degree * 0.2) / (max_frozen_degree * 1.2)
	character_health -= health_loss_rate
	
func _on_energy_recovery_timer_timeout() -> void:
	var energy_recovery_rate = basic_energy_recovery_rate * (frozen_degree + max_frozen_degree * 0.2) / (max_frozen_degree * 1.2)
	character_energy += energy_recovery_rate
	

		
func use_ability_1():
	# 判断能力1是否开启
	if !enable_ability_1:
		return
	# 先判断技能是否冷却结束
	if not ability_cooldown_timer.is_stopped():
		character_manager_sfx_manager.play_sfx_can_not_use_ability()
		return
	# 再判断能量是否足够释放技能
	if character_energy < ability_energy_requierd:
		character_manager_sfx_manager.play_sfx_can_not_use_ability()
		return
		
	# 开启技能冷却计时器计时
	ability_cooldown_timer.start()
	avoidant_state_bar.start_cooldown_mask_1()
	# 技能效果（关卡进度减少，角色生命值回复，角色无敌一段时间，期间播放护盾动画）
	Autoload.level_progress += level_progress_change_by_ability_1
	character_health += health_recovery_by_ability_1
	invincible_timer.start(ability_1_duration) # 无敌数秒
	# 播放护盾动画
	character.ice_shield.visible = true
	character.ice_shield.play("default")
	# 时间结束后结束护盾动画
	var tree = get_tree()
	if tree == null:
		return
	tree.create_timer(ability_1_duration).timeout.connect(func():
		character.ice_shield.visible = false
		)
	# 释放技能后减去消耗的能量
	character_energy -= ability_energy_requierd
	# 冰封度提高
	frozen_degree += frozen_degree_changed_by_ability_1
	# 全局广播
	Autoload.avoidant_character_use_ability_1.emit()
	# 播放音效
	character_manager_sfx_manager.play_sfx_avoidant_ability_1()
func use_ability_2():
	if super.use_ability_2():
		# 确保技能2使用才播放音效
		character_manager_sfx_manager.play_sfx_avoidant_ability_2()
		# 播放冷却mask
		avoidant_state_bar.start_cooldown_mask_2()
func use_ability_3():
	# 判断能力3是否开启
	if !enable_ability_3:
		return
	if (not ability_3_cooldown_timer.is_stopped()) || ability_3_remains <= 0:
		character_manager_sfx_manager.play_sfx_can_not_use_ability()
		return
	# 开启技能冷却计时器计时
	ability_3_cooldown_timer.start()
	avoidant_state_bar.start_cooldown_mask_3()
	# 技能3效果，一段时间内游戏速度降低
	Engine.time_scale = 0.5
	if get_tree():
		get_tree().create_timer(ability_3_duration).timeout.connect(func():
			Engine.time_scale = 1
			# 停止播放音效
			character_manager_sfx_manager.stop_sfx_avoidant_ability_3()
			)
	else:
		return
	# 减少技能3次数
	ability_3_remains -= 1
	# 播放音效
	character_manager_sfx_manager.play_sfx_avoidant_ability_3()
	# 播放技能特效
	show_frozen_screen(ability_3_duration)
	# 发送信号
	Autoload.avoidant_character_use_ability_3.emit()
	
func character_get_ice_pick_in_bottle(value:int, source_node: Node2D, target_node: AbstractCharacter):
	if target_node != character:
		return
	# 根据value增加技能使用次数
	ability_2_remains += value
	# 播放音效
	character_manager_sfx_manager.play_sfx_get_ice_pick_in_bottle()
	
func character_get_heartfire(source_node: Node2D, target_node: AbstractCharacter):
	if target_node != character :
		return

	# 移动速度暂时降低4秒
	character_speed_change(0.5, 4.0, character, character)
	# 融化度降低
	frozen_degree += frozen_degree_changed_by_heartfire
	# 若冰封值不为0，则收到一定伤害。若为0，则生命值回复
	if frozen_degree != 0:
		character_health -= 20
	else :
		character_health += 40
	# 播放音效
	character_manager_sfx_manager.play_sfx_get_heartfire()

func character_get_icecore(value:int, source_node: Node2D, target_node: AbstractCharacter):
	if target_node != character:
		return
	# 增加技能3的使用次数
	ability_3_remains += 1
	# 播放音效
	character_manager_sfx_manager.play_sfx_get_icecore()
	
## 焦虑型使用技能后执行的函数
func _on_anxious_character_simulator_use_ability_1():
	# 关卡进度提升
	Autoload.level_progress += 5
	# 生命值下降
	character_health -= 50
	# 减速一段时间
	character_speed_change(0.5, 3.0, character, character)
	# 播放音效
	AudioManager.play_SFX(AudioManager.sfx_fireball)
	# 播放动画
	show_flame_sea(2.0)

## 显示frozen_screen动画（time为显示的时间）
func show_frozen_screen(time: float):
	if time <= 0:
		return
	frozen_screen.visible = true
	# 平滑过渡
	var tween = create_tween()
	frozen_screen.modulate.a = 1
	tween.tween_property(frozen_screen, "modulate:a", 0, time)
	var tree : SceneTree = get_tree()
	if tree:
		tree.create_timer(time).timeout.connect(func():
			frozen_screen.visible = false
		)
		
func show_flame_sea(time: float):
	if time <= 0:
		return
	flame_sea.visible = true
	# 平滑过渡
	var tween = create_tween()
	flame_sea.modulate.a = 1
	tween.tween_property(flame_sea, "modulate:a", 0, time)
	var tree : SceneTree = get_tree()
	if tree:
		tree.create_timer(time).timeout.connect(func():
			flame_sea.visible = false
		)

func _on_player1_use_ability_1():
	# 生命值下降
	character_health -= 50
	# 减速一段时间
	character_speed_change(0.5, 3.0, character, character)
	# 播放音效
	AudioManager.play_SFX(AudioManager.sfx_fireball)
	# 播放动画
	show_flame_sea(2.0)
