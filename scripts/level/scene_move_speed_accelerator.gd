## 本类用于实现随着关卡进度提升，场景速度随之提升（注意切换场景时要将场景移动速度重置）
extends Node
## 最终加速的比率
@export var final_accelerate_rate: float = 1.5
## 当前的加速比率
var accelerate_rate: float = 1
## 上一时刻关卡的进度
var last_level_progress: float = 0

func _ready() -> void:
	Autoload.level_progress_changed.connect(accelerate_scene_speed)
	
## 切换场景时要将场景移动速度重置
func _exit_tree():
	Autoload.scene_move_speed = Autoload.scene_origin_move_speed
	
func accelerate_scene_speed():
	## 关卡进度达到70%时，速度达到最终值
	if Autoload.level_progress <= Autoload.level_progress_max * 0.7:
		accelerate_rate = (Autoload.level_progress / Autoload.level_progress_max * 0.7) * (final_accelerate_rate - 1) + 1
	else :
		accelerate_rate = final_accelerate_rate	
		
	var last_accelerate_rate
	## 关卡进度达到70%时，速度达到最终值
	if last_level_progress <= Autoload.level_progress_max * 0.7:
		last_accelerate_rate = (last_level_progress / Autoload.level_progress_max * 0.7) * (final_accelerate_rate - 1) + 1
	else :
		last_accelerate_rate = final_accelerate_rate	
		

		
		
	Autoload.scene_move_speed += Autoload.scene_origin_move_speed * (accelerate_rate - last_accelerate_rate)
	#print("level_speed = " + str(Autoload.scene_move_speed))
	last_level_progress = Autoload.level_progress
