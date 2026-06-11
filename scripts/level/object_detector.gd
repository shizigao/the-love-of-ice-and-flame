extends Area2D
class_name ObjectDetector
# 该节点用于检测道路的生成点是否空闲
@export var is_ground = 0 # 0表示处于地面的检测器，1表示处于高空的检测器
@export var line_index = 0 #该检测器处于哪条道路


func _ready() -> void:
	# 设置检测器位置
	position = Vector2(Autoload.generator_x, Autoload.line_y_position[line_index])
	if is_ground == 0:
		position.y -= Autoload.ground_offset_y
	elif is_ground == 1:
		position.y -= Autoload.sky_offset_y
	 ## 物体检测器的mask，检测第8层（所有生成的物体无论是否可见都有第8层layer）
	collision_mask = (1 << 7)
	
## 每一帧判断一次是否有area2d
func _physics_process(delta: float) -> void:
	if has_overlapping_areas():
		if is_ground == 0:
			Autoload.line_ground_occupied[line_index] = true
		elif is_ground == 1:
			Autoload.line_sky_occupied[line_index] = true
	else:
		if is_ground == 0:
			Autoload.line_ground_occupied[line_index] = false
		elif is_ground == 1:
			Autoload.line_sky_occupied[line_index] = false
	
#func _on_body_entered(body: Node2D) -> void:
	##print("检测到body进入")
	#if is_ground == 0:
		#Autoload.line_ground_occupied[line_index] = true
	#elif is_ground == 1:
		#Autoload.line_sky_occupied[line_index] = true
#
#
#func _on_body_exited(body: Node2D) -> void:
	##print("检测到body离开")
	#if is_ground == 0:
		#Autoload.line_ground_occupied[line_index] = false
	#elif is_ground == 1:
		#Autoload.line_sky_occupied[line_index] = false


#func _on_area_entered(area: Area2D) -> void:
	##print("检测到area进入")
	#if is_ground == 0:
		#Autoload.line_ground_occupied[line_index] = true
	#elif is_ground == 1:
		#Autoload.line_sky_occupied[line_index] = true
#
#
#func _on_area_exited(area: Area2D) -> void:
	##print("检测到area离开")
	#if is_ground == 0:
		#Autoload.line_ground_occupied[line_index] = false
	#elif is_ground == 1:
		#Autoload.line_sky_occupied[line_index] = false
