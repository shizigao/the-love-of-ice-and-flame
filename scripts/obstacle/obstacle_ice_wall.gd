extends AbstractObstacle
class_name ObstacleIceWall
func _ready() -> void:
	super._ready()
	damage = 40
	delay_progress = -5
