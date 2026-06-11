extends Node
class_name LevelManagerForScene4

@onready var notice_1: TextureRect = $Notice1
@onready var notice_2: TextureRect = $Notice2
@onready var notice_3: TextureRect = $Notice3
@onready var notice_4: TextureRect = $Notice4
@onready var notice_5: TextureRect = $Notice5
@onready var notice_6: TextureRect = $Notice6

@onready var progress_bar: ProgressBar = $ProgressBar
@onready var timer: Timer = $Timer


@export var level_progress_max = Autoload.level_progress_max
@export var timer_interval : float = 1.0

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
	Autoload.level_progress_changed.connect(_on_progress_changed)
	Autoload.show_notice.connect(show_notice)
	# 设置计时器
	timer.wait_time = timer_interval
	timer.start()
	# 设置关卡进度条
	progress_bar.min_value = 0
	progress_bar.max_value = level_progress_max
	# 设置autoload中的值
	Autoload.level_progress = 0
	
	# 设置六个notice图标的位置（初始不可见），并初始化位置
	for i in range(6):
		notices[i].visible = false
		notices[i].position = notice_position[i]
	
	

func _on_timer_timeout() -> void:
	Autoload.level_progress += 1
	
	
#func _on_obstacle_hit_player(damage: int, source_node: Node2D, target_node: Node2D):
	## 玩家碰到障碍物，则关卡进度减少
	#if "delay_progress" not in source_node:
		#printerr("障碍物节点没有delay_progress属性")
		#return
	#Autoload.level_progress -= source_node.delay_progress
	

## 关卡进度改变
func _on_progress_changed() -> void:
	# 更新进度条
	progress_bar.value = Autoload.level_progress
	# 判断是否达到100%，若达到，则关卡胜利，并发出全局信号
	if Autoload.level_progress >= level_progress_max:
		if Autoload.frozen_degree <= 0:
			Autoload.change_to_ending_3.emit()
		elif Autoload.frozen_degree > 0:
			Autoload.change_to_ending_2.emit()
			
		

	
func show_notice(role : int, index: int, time: float):
	# 在time时间内显示notice
	notices[index].visible = true
	get_tree().create_timer(time).timeout.connect(func():
		notices[index].visible = false
		)
