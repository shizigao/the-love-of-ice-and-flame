extends AbstractCharacterManager
class_name AnxiousCharacterManager

@onready var explode_particles: GPUParticles2D = $explodeParticles

## 释放“热情”技能后关卡进度的改变值
var level_progress_change_by_ability_1 : float = 5.0
## 释放“热情”技能后生命值回复量
var health_recovery_by_ability : float = 40.0
## “热情”技能的持续时间
var ability_duration : float = 2.0
## “热情”技能的冲刺速度比例
var ability_speed_up_rate : float = 2.0
## 已经获得的现石数量
var reality_stone_get : int = 0:
	set(value):
		reality_stone_get = value
		state_bar.update_reality_stone_text(value)
## 获取现石的最大数量
var reality_stone_get_max : int = 5

var anxious_state_bar : AnxiousCharacterStateBar


func _ready() -> void:
	if state_bar is not AnxiousCharacterStateBar:
		printerr("anxious_character_manager传入的state_bar类型有误")
		return
	anxious_state_bar = state_bar
	ability_1_cooldown_time = 4.0
	ability_2_cooldown_time = 1.0
	ability_3_cooldown_time = 5.0
	# 绑定冷却mask的冷却时间
	anxious_state_bar.cooldown_mask_1.set_cooldown_time(ability_1_cooldown_time)
	anxious_state_bar.cooldown_mask_2.set_cooldown_time(ability_2_cooldown_time)
	anxious_state_bar.cooldown_mask_3.set_cooldown_time(ability_3_cooldown_time)
	super._ready()
	
	Autoload.reality_stone_got = 0
	# 绑定信号
	Autoload.get_fireball_in_bottle.connect(character_get_fireball_in_bottle)
	Autoload.get_reality_stone.connect(character_get_reality_stone)
	Autoload.get_firecore.connect(character_get_firecore)
	# 死亡后记得清除时间戳
	Autoload.character_died.connect(func():
		Autoload.ability_1_timestamps.clear()
		print("清除时间戳")
	)
	
	
	reality_stone_get = 0

func _on_obstacle_hit_character(damage: float, source_node: Node2D, target_node: AbstractCharacter):
	if target_node != character:
		return
	else:
		if super._on_obstacle_hit_character(damage, source_node, target_node):
			character_manager_sfx_manager.play_sfx_anxious_get_hurt()
		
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
	# 距离越近（关卡进度越高），生命值损失速度越小
	var health_loss_rate = basic_health_loss_rate * (1 + (float)(Autoload.level_progress_max - Autoload.level_progress) / Autoload.level_progress_max)
	character_health -= health_loss_rate
	
func _on_energy_recovery_timer_timeout() -> void:
	character_energy += basic_energy_recovery_rate
	

		
func use_ability_1():
	# 判断是否启用能力1
	if !enable_ability_1:
		return
	# 先判断技能是否冷却结束
	if not ability_cooldown_timer.is_stopped():
		character_manager_sfx_manager.play_sfx_can_not_use_ability()
		return
	# 再判断焦虑值是否足够释放技能
	if character_energy < ability_energy_requierd:
		character_manager_sfx_manager.play_sfx_can_not_use_ability()
		return
		
	# 开启技能冷却计时器计时
	ability_cooldown_timer.start()
	anxious_state_bar.start_cooldown_mask_1()
	# 技能效果（关卡进度增加，角色生命值回复，角色无敌一段时间，场景加速一段时间）
	Autoload.level_progress += level_progress_change_by_ability_1
	character_health += health_recovery_by_ability
	invincible_timer.start(ability_duration) # 无敌数秒
	# 持续时间内场景加速
	var speed_up_value = Autoload.scene_move_speed * (1 - ability_speed_up_rate)
	Autoload.scene_move_speed *= ability_speed_up_rate
	# 播放冲刺动画
	character.sprint_sprite.visible = true
	character.sprint_sprite.play("sprint")
	# 播放冲刺音效
	character_manager_sfx_manager.play_sfx_anxious_ability_1()
	# 时间结束后自动重置场景速度
	var tree = get_tree()
	# 防止切换场景时场景树变为null
	if tree == null:
		return
	tree.create_timer(ability_duration).timeout.connect(func():
		Autoload.scene_move_speed += speed_up_value
		character.sprint_sprite.visible = false
		)
	# 释放技能后减去消耗的能量
	character_energy -= ability_energy_requierd
	# 全局广播
	Autoload.anxious_character_use_ability_1.emit()
	
func use_ability_3():
	# 判断是否启用能力3
	if !enable_ability_3:
		return
	if (not ability_3_cooldown_timer.is_stopped()) || ability_3_remains <= 0:
		character_manager_sfx_manager.play_sfx_can_not_use_ability()
		return
	# 开启技能冷却计时器计时
	ability_3_cooldown_timer.start()
	anxious_state_bar.start_cooldown_mask_3()
	# 全局广播
	Autoload.anxious_character_use_ability_3.emit()
	# 减少技能3次数
	ability_3_remains -= 1
	# 播放音效
	character_manager_sfx_manager.play_sfx_anxious_ability_3()
	# 播放粒子特效（在正中心播放）
	explode_particles.emitting = true
	explode_particles.position = Vector2(Autoload.screen_width / 2, Autoload.screen_height / 2)
	explode_particles.restart()

func use_ability_2():
	if super.use_ability_2():
		# 确保技能2使用才播放音效
		character_manager_sfx_manager.play_sfx_anxious_ability_2()
		# 开启技能冷却mask
		anxious_state_bar.cooldown_mask_2.start_cooldown()
	
	
func character_get_fireball_in_bottle(value:int, source_node: Node2D, target_node: AbstractCharacter):
	if target_node != character:
		return
	# 根据value增加技能使用次数
	ability_2_remains += value
	# 播放音效
	character_manager_sfx_manager.play_sfx_get_fireball_in_bottle()
	
func character_get_reality_stone(source_node: Node2D, target_node: AbstractCharacter):
	if target_node != character || reality_stone_get >= reality_stone_get_max:
		return
	# 热情回复速度减慢
	basic_energy_recovery_rate *= 0.8
	# 生命值下降速度减慢
	basic_health_loss_rate *= 0.8
	# 生命值下降
	character_health -= 20
	# 移动速度暂时降低4秒
	character_speed_change(0.5, 4.0, character, character)
	# 计数值+1
	reality_stone_get += 1
	# 播放音效
	character_manager_sfx_manager.play_sfx_get_reality_stone()

func character_get_firecore(value:int, source_node: Node2D, target_node: AbstractCharacter):
	if target_node != character:
		return
	# 增加技能3的使用次数
	ability_3_remains += 1
	# 播放音效
	character_manager_sfx_manager.play_sfx_get_firecore()
