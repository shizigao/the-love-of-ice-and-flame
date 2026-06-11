extends AbstractObstacle
class_name ObstacleIcePick
func _ready() -> void:
	# 子类的自定义化数值
	speed_offset = -400
	delay_progress = -3
	damage = 30
	super._ready()
	
