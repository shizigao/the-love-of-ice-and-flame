extends Node
class_name AbstractCharacterManager

## ability2的场景资源（ability2为向前发射火球/冰锥，将触碰到的第一个障碍物摧毁，有次数和冷却时间，次数可过捡取道具获得）
@export var ability_2_scene : PackedScene
## 控制的角色
@export var character: AbstractCharacter
## 角色状态栏
@export var state_bar: AbstractCharacterStateBar
## 受伤变红持续时间（秒）
@export var hit_duration: float = 0.25

### 着色器
#@onready var hit_material: ShaderMaterial

## 用于实现生命值自动流失的计时器
@onready var hp_loss_timer: Timer = $HPLossTimer
## 用于实现能量值自动恢复的计时器
@onready var energy_recovery_timer: Timer = $EnergyRecoveryTimer
## 用于实现换道冷却时间的计时器
@onready var change_line_cooldown_timer: Timer = $ChangeLineCooldownTimer
## 用于实现技能冷却时间的计时器
@onready var ability_cooldown_timer: Timer = $AbilityCooldownTimer
## 用于实现技能2冷却时间的计时器
@onready var ability_2_cooldown_timer: Timer = $Ability2CooldownTimer
## 用于实现技能3冷却时间的计时器
@onready var ability_3_cooldown_timer: Timer = $Ability3CooldownTimer
## 用于实现无敌效果的计时器，开启时无敌
@onready var invincible_timer: Timer = $InvincibleTimer
## 音效管理器
@onready var character_manager_sfx_manager: CharacterManagerSFXManager = $CharacterManagerSFXManager
## 切换道路特效
@onready var cloud_particles: GPUParticles2D = $CloudParticles
@onready var cloud_particles_2: GPUParticles2D = $CloudParticles2


## 是否启用能力1
@export var enable_ability_1 : bool = true
## 是否启用能力2
@export var enable_ability_2 : bool = true
## 是否启用能力3
@export var enable_ability_3 : bool = true
## 最大生命值
@export var max_health: float = 150
## 最大能量
@export var max_energy: float = 100
## 角色开始的位置
@export var character_start_position: Vector2 = Vector2(50, Autoload.line1_y_position - 50)
## 生命值基础流失率
@export var basic_health_loss_rate : float = 5.0 
## 能量值基础恢复速率
@export var basic_energy_recovery_rate : float = 1.0
## 释放技能1所需能量
@export var ability_energy_requierd : float = 10.0
## 着色器（回血效果复用受伤效果）
@export var red_material: ShaderMaterial
@export var green_material: ShaderMaterial
## 角色无敌（测试用）
@export var invincible : bool = false


## 角色操控方式对应的字典 CONTROLDICTIONARY
const CD : Dictionary = {
	1: {
		"move_left" : "p1_move_left",
		"move_right" : "p1_move_right",
		"switch_line_up" : "p1_switch_line_up",
		"switch_line_down" : "p1_switch_line_down",
		"jump" : "p1_jump",
		"ability_1" : "p1_ability_1",
		"ability_2" : "p1_ability_2",
		"ability_3" : "p1_ability_3"
	},
	2: {
		"move_left" : "p2_move_left",
		"move_right" : "p2_move_right",
		"switch_line_up" : "p2_switch_line_up",
		"switch_line_down" : "p2_switch_line_down",
		"jump" : "p2_jump",
		"ability_1" : "p2_ability_1",
		"ability_2" : "p2_ability_2",
		"ability_3" : "p2_ability_3"
	}
}


## 当前角色的生命值，改变时自动判断角色是否死亡，并自动更新角色状态栏
var character_health : float:
	set(value):
		# 最大不能超过最大生命值
		character_health = min(value, max_health)
		# 判断角色是否死亡
		if character_health <= 0:
			if character is AnxiousCharacter:
				Autoload.ability_1_timestamps.clear()
			Autoload.character_died.emit(character)
		# 更新角色生命值
		state_bar.update_health(character_health)
			
## 当前角色的能量
var character_energy : float:
	set(value):
		character_energy = min(value,max_energy)
		# 更新角色能量条
		state_bar.update_energy(character_energy)
	
## 可释放技能2的次数
var ability_2_remains : int = 0: # 初始次数为0
	set(value):
		ability_2_remains = value
		state_bar.update_ability_2_text(value)
		
## 可释放技能3的次数
var ability_3_remains : int = 0:
	set(value):
		ability_3_remains = value
		state_bar.update_ability_3_text(value)
		
var current_line # 当前角色处于哪条道
var line1_y_position = Autoload.line1_y_position - 70 #角色在第一条道的y坐标
var line2_y_position = Autoload.line2_y_position - 70 #角色在第二条道的y坐标
var line3_y_position = Autoload.line3_y_position - 70 #角色在第三条道的y坐标
## 角色的原始速度
var character_origin_speed;

## 换道冷却时间
var change_line_cooldown_time : float = 0.5
## 技能冷却时间（子类可自行实现）
var ability_1_cooldown_time : float = 3
var ability_2_cooldown_time : float = 1
var ability_3_cooldown_time : float = 5
# 内部变量：当前受伤强度
var current_hit: float = 0.0
# 角色的操控方式
var player_role : int = 1

func _ready() -> void:
	character_health = max_health
	current_line = 0
	Autoload.player_current_line[player_role - 1] = current_line
	ability_2_remains = 0
	ability_3_remains = 0
	# 初始化角色状态栏
	if state_bar == null:
		printerr("character_manager未配置state_bar")
		return
	else:
		# 手动对状态栏初始化
		state_bar.set_health_bar(0, max_health)
		state_bar.set_energy_bar(0, max_energy)
		
	if character == null:
		printerr("character_manager未配置character")
		return
		
	# 角色无敌（测试用）
	if invincible:
		max_health = 1000000
		character_health = max_health
		
	# 初始化角色位置
	character.position = character_start_position
	# 记录角色最初的速度
	character_origin_speed = character.speed
	# 初始化角色操控方式
	player_role = character.player_role
	#初始化计时器
	hp_loss_timer.wait_time = 1.0 #每秒流失一次生命值
	hp_loss_timer.start() # 开始计时
	energy_recovery_timer.wait_time = 1.0 # 每秒恢复一次能量
	energy_recovery_timer.start()
	change_line_cooldown_timer.wait_time = change_line_cooldown_time # 换道冷却时间为0.5秒
	change_line_cooldown_timer.one_shot = true # 注意一定要设置单次计时
	ability_cooldown_timer.wait_time = ability_1_cooldown_time # 技能1冷却时间为3秒
	ability_cooldown_timer.one_shot = true # 注意一定要设置单次计时
	ability_2_cooldown_timer.wait_time = ability_2_cooldown_time # 技能2冷却时间为1秒
	ability_2_cooldown_timer.one_shot = true # 注意一定要设置单次计时
	ability_3_cooldown_timer.wait_time = ability_3_cooldown_time # 技能3冷却时间为5秒
	ability_3_cooldown_timer.one_shot = true # 注意一定要设置单次计时
	invincible_timer.one_shot = true # 注意一定要设置单次计时
	
		
	# 连接信号
	Autoload.obstacle_hit_player.connect(_on_obstacle_hit_character)
	Autoload.get_health_potion.connect(character_health_up)
	Autoload.character_speed_change.connect(character_speed_change)
	
	## 获取着色器
	#if hit_material == null:
		#hit_material = character.animated_sprite_2d.material as ShaderMaterial
	#if hit_material == null:
		#print("error")
	

# 处理键盘输入

func _process(delta: float) -> void:
	# 输入控制
	if Input.is_action_just_pressed(CD[player_role]["switch_line_down"]) || Input.is_action_just_pressed(CD[player_role]["switch_line_up"]):
		change_line()
	if Input.is_action_just_pressed(CD[player_role]["ability_2"]):
		use_ability_2()
	if Input.is_action_just_pressed(CD[player_role]["ability_1"]):
		use_ability_1()
	if Input.is_action_just_pressed(CD[player_role]["ability_3"]):
		use_ability_3()
	 # 平滑衰减红色强度（核心：从1渐变到0）
	 # 核心修复1：只有当前有受伤效果时，才执行衰减
	if current_hit > 0.0:
		# 核心修复2：正确的平滑衰减（替代原错误lerp）
		current_hit -= delta / hit_duration
		# 强制下限为0，防止负数
		current_hit = max(current_hit, 0.0)
		# 更新着色器参数
		character.animated_sprite_2d.material.set_shader_parameter("hit_intensity", current_hit)

## 角色受到伤害
## 子类需重写该方法，在前面加上判断target_node是否属于该类型
func _on_obstacle_hit_character(damage: float, source_node: Node2D, target_node: AbstractCharacter) -> bool:
	if damage == null || damage <= 0 ||  not invincible_timer.is_stopped():
		return false
	# 处理角色受伤
	character_health = max(0, character_health - damage)
	# 关卡进度改变
	Autoload.level_progress += source_node.delay_progress
	# 角色颜色变红
	# 播放受伤音效
	character_manager_sfx_manager.play_sfx_character_get_hurt()
	# 角色触发受伤着色器（变红）
	character.animated_sprite_2d.material = red_material
	current_hit = 1.0  
		
	return true
		
## 角色拾取生命瓶，回复生命值
## 子类需重写该方法，在前面加上判断target_node是否属于该类型
func character_health_up(health_value: float, source_node: Node2D, target_node: AbstractCharacter):
	# 恢复生命，不超过最大生命
	character_health = min(character_health + health_value, max_health)
	# 播放音效
	character_manager_sfx_manager.play_sfx_get_health_potion()
	# 角色触发回血着色器（变绿）
	character.animated_sprite_2d.material = green_material
	current_hit = 1.0  

## 更新角色状态栏
func update_state_bar() -> void:
	# 更新血量
	state_bar.update_health(character_health)
	# 更新能量
	state_bar.update_energy(character_energy)
	# 
	
## 角色改变速度
## 子类需重写该方法，在前面加上判断target_node是否属于该类型
## rate为改变比例，time为改变时间
func character_speed_change(rate: float, time: float, source_node: Node2D, target_node: AbstractCharacter):
	character.speed *= rate
	# 创建临时计时器，时间结束自动恢复原速度
	var tree = get_tree()
	if tree == null:
		return
	tree.create_timer(time).timeout.connect(func():
		character.speed /= rate
	)
	# 播放音效
	character_manager_sfx_manager.play_sfx_character_speed_down()
	
## 处理生命值随时间流失，子类必须实现
func _on_hp_loss_timer_timeout() -> void:
	pass

## 能量自动恢复，子类必须实现
func _on_energy_recovery_timer_timeout() -> void:
	pass

## 角色改变道路
func change_line():
	# 检查切换道路计时器是否结束（冷却时间）
	if not change_line_cooldown_timer.is_stopped():
		# 播放wrong音效
		character_manager_sfx_manager.play_sfx_can_not_use_ability()
		return
	# 检查上下键是否被按下，若按下，则切换道路
	var have_changed = 0
	if Input.is_action_just_pressed(CD[player_role]["switch_line_up"]):
		current_line -= 1
		if current_line == -1:
			current_line = 2
		have_changed = 1
	elif Input.is_action_just_pressed(CD[player_role]["switch_line_down"]):
		current_line += 1
		if current_line == 3:
			current_line = 0
		have_changed = 1
	if have_changed == 1:
		# 播放烟雾特效
		cloud_particles.emitting = true
		cloud_particles.position = character.position
		cloud_particles.restart()
		# 冷却计时开启
		change_line_cooldown_timer.start()
		Autoload.player_current_line[player_role - 1] = current_line
		Autoload.player_change_line.emit(player_role, current_line)
		if current_line == 0:
			character.position.y = line1_y_position
		elif current_line == 1:
			character.position.y = line2_y_position
		elif current_line == 2:
			character.position.y = line3_y_position
		else:
			printerr("角色不在任何一条道上，发生错误")
		# 播放音效
		character_manager_sfx_manager.play_sfx_change_line()
		# 播放烟雾特效
		cloud_particles_2.emitting = true
		cloud_particles_2.position = character.position
		cloud_particles_2.restart()

func use_ability_1():
	pass
## 使用角色2技能
func use_ability_2() -> bool:
	# 检查是否启用能力2
	if !enable_ability_2:
		return false
	# 检查技能2计时器是否结束（冷却时间），以及技能2是否有使用次数
	if (not ability_2_cooldown_timer.is_stopped()) || ability_2_remains <= 0:
		character_manager_sfx_manager.play_sfx_can_not_use_ability()
		return false
	# 减少一次使用次数
	ability_2_remains -= 1
	# 开启冷却计时器
	ability_2_cooldown_timer.start()
	# 实例化场景并加入场景树
	var ability_2 = ability_2_scene.instantiate()
	ability_2.position = character.position
	add_child(ability_2)
	return true
func use_ability_3():
	pass

func send_current_line(context_player_role : int):
	if context_player_role == player_role:
		Autoload.get_current_line.emit(player_role, current_line)
