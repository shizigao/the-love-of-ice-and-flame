## 这是抽象角色类
class_name AbstractCharacter extends CharacterBody2D
## 角色的操控方式
@export_range(1, 2) var player_role : int = 1

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
## 冲刺动画
@onready var sprint_sprite: AnimatedSprite2D = $SprintSprite
## 跑步音效播放器
@onready var running_sfx_player: AudioStreamPlayer = $RunningSFXPlayer

@onready var speed = 600.0 # 初始速度800
@onready var JUMP_VELOCITY = -1800.0
@onready var gravity_rate = 7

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


## 初始碰撞层
var col_mask = (1 << 0) | (1 << 1) | (1 << 2) | (1 << 3) | (1 << 4) | (1 << 5) | (1 << 6) 
## 用于判断角色是否正处于奔跑状态
var is_running : bool = false:
	set(value):
		is_running = value
		play_running_sfx(value)
var is_on_the_floor: bool = true:
	set(value):
		is_on_the_floor = value
		play_land_sfx(value)


func _ready() -> void:
	animated_sprite_2d.play("run")
	# 初始化碰撞层
	collision_mask = col_mask
	# 将冲刺动画设置为不可见
	sprint_sprite.visible = false


func _physics_process(delta: float) -> void:
	# 判断是否刚落地
	if is_on_floor() && !is_on_the_floor:
		is_on_the_floor = true
	if not is_on_floor():
		velocity += get_gravity() * delta * gravity_rate
		if is_on_the_floor:
			is_on_the_floor = false

	# 处理跳跃
	if Input.is_action_just_pressed(CD[player_role]["jump"]) and is_on_floor():
		# 跳跃
		velocity.y = JUMP_VELOCITY
		# 播放跳起音效
		AudioManager.play_SFX(AudioManager.sfx_land, -15)

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis(CD[player_role]["move_left"], CD[player_role]["move_right"])
	if direction:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
	# 判断角色是否在跑动状态
	if velocity.x != 0:
		if !is_running:
			is_running = true
	else:
		if is_running:
			is_running = false
			
	#判断应该播放哪个动画
	is_to_play_animation_run()
	is_to_play_animation_jump_up()
	is_to_play_animation_jump_down()
	
	

	var pre_position : Vector2 = position
	move_and_slide()
	# 判断是否位置越界
	if position.x < 0 || position.x > Autoload.screen_width || position.y < 0 || position.y > Autoload.screen_height:
		position = pre_position

## 根据传入的value值判断是播放跑步音效还是停止播放
func play_running_sfx(value: bool):
	if value:
		AudioManager.play_SFX_by_self(AudioManager.sfx_running, running_sfx_player)
	else:
		running_sfx_player.stop()
		
## 根据传入的value值判断是否播放落地音效
func play_land_sfx(value: bool):
	if value:
		AudioManager.play_SFX(AudioManager.sfx_land, - 15)
		
func is_to_play_animation_run():
	if is_on_the_floor:
		animated_sprite_2d.play("run")
		
func is_to_play_animation_jump_up():
	if not is_on_the_floor && velocity.y < 0:
		animated_sprite_2d.play("jump_up")
		
func is_to_play_animation_jump_down():
	if not is_on_the_floor && velocity.y > 0:
		animated_sprite_2d.play("jump_down")
