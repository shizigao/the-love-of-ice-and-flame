extends Node
class_name LevelManager2P

@onready var notice_1: TextureRect = $Notice1
@onready var notice_2: TextureRect = $Notice2
@onready var notice_3: TextureRect = $Notice3
@onready var notice_4: TextureRect = $Notice4
@onready var notice_5: TextureRect = $Notice5
@onready var notice_6: TextureRect = $Notice6
@onready var explode_particles: GPUParticles2D = $explodeParticles
@onready var frozen_screen: TextureRect = $FrozenScreen

@onready var timer: Timer = $Timer
@onready var score_label: Label = $ScoreLabel
@export var timer_interval : float = 1.0
@export_range(1, 2) var player_role : int = 1

const SCORE_GET_PER_SECOND : int = 100

var tmp: Timer
var notices : Array[TextureRect]


var notice_position : Array[Vector2] = [
	Vector2(2300, Autoload.line1_y_position - Autoload.sky_offset_y),
	Vector2(2300, Autoload.line2_y_position - Autoload.sky_offset_y),
	Vector2(2300, Autoload.line3_y_position - Autoload.sky_offset_y),
	Vector2(0, Autoload.line1_y_position - Autoload.sky_offset_y),
	Vector2(0, Autoload.line2_y_position - Autoload.sky_offset_y),
	Vector2(0, Autoload.line3_y_position - Autoload.sky_offset_y)
]


func _ready() -> void:
	Autoload.score_2p = 0
	set_init() 

 ##测试道路占用情况
	#tmp = Timer.new()
	#add_child(tmp)
	#tmp.wait_time = 1.0
	#tmp.one_shot = false
	#tmp.timeout.connect(f1)
	#tmp.start()
	#
#func f1():
	#print("----------")
	#print(Autoload.line_ground_occupied)
	#print(Autoload.line_sky_occupied)
	#print("----------")

func set_init():
	notices = [notice_1, notice_2, notice_3, notice_4, notice_5, notice_6]
	# 连接autoload中的信号
	Autoload.show_notice.connect(show_notice)
	Autoload.score_changed.connect(update_score_label)
	Autoload.anxious_character_use_ability_3.connect(func():
		# 播放粒子特效（在正中心播放）
		explode_particles.emitting = true
		explode_particles.position = Vector2(Autoload.screen_width / 2, Autoload.screen_height / 2)
		explode_particles.restart()
		)
	Autoload.avoidant_character_use_ability_3.connect(show_frozen_screen.bind(AvoidantCharacterManager.ability_3_duration))
	# 设置计时器
	timer.wait_time = timer_interval
	timer.start()
	
	# 设置六个notice图标的位置（初始不可见），并初始化位置
	for i in range(6):
		notices[i].visible = false
		notices[i].position = notice_position[i]
	
	

func _on_timer_timeout() -> void:
	# 只由一个level_manager负责增加分数
	if player_role == 1:
		Autoload.score_2p += 100
	
	
#func _on_obstacle_hit_player(damage: int, source_node: Node2D, target_node: Node2D):
	## 玩家碰到障碍物，则关卡进度减少
	#if "delay_progress" not in source_node:
		#printerr("障碍物节点没有delay_progress属性")
		#return
	#Autoload.level_progress -= source_node.delay_progress
	


	
func show_notice(context_player_role : int, index: int, time: float):
	if context_player_role != player_role:
		return
	# 在time时间内显示notice
	notices[index].visible = true
	get_tree().create_timer(time).timeout.connect(func():
		notices[index].visible = false
		)

func update_score_label():
	score_label.text = "分数：" + str(Autoload.score_2p)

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
