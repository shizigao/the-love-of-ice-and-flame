extends Area2D
class_name AbstractAbility

var speed = Autoload.scene_move_speed
var speed_offset = 2400


func _ready() -> void:
	# 设置碰撞层为6层
	collision_layer = (1 << 5)
	speed += speed_offset
	
	Autoload.scene_move_speed_changed.connect(change_move_speed)

	
func _process(delta: float) -> void:
	# 持续向右移动
	var velocity_x = speed * delta
	position.x += velocity_x
	# 如果出界则自动消失
	if position.x < -500 || position.x > 3500:
		queue_free()

## 改变障碍物速度（基于场景速度）
func change_move_speed():
	speed = Autoload.scene_move_speed + speed_offset
