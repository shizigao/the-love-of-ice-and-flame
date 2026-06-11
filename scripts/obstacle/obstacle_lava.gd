extends AbstractObstacle
class_name ObstacleLava

func _ready() -> void:

	# 熔岩向右移动，故速度偏移值为正
	speed_offset = 4000
	damage = 40
	delay_progress = -5
	super._ready()
