extends AbstractObstacle
class_name ObstacleFireball

func _ready() -> void:
	# 火球的自定义化数值
	speed_offset = -400
	delay_progress = -3
	damage = 30
	super._ready()
