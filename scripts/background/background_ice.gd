extends Parallax2D

func _ready() -> void:
	autoscroll.x = Autoload.scene_move_speed
	Autoload.scene_move_speed_changed.connect(_on_scene_move_speed_changed)
	
func _on_scene_move_speed_changed():
	autoscroll.x = Autoload.scene_move_speed
