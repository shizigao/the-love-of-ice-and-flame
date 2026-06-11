extends Node2D

func _ready() -> void:
	pass
	


## 重头开始
func _on_button_pressed() -> void:
	get_tree().change_scene_to_file.call_deferred("res://scenes/level/start_menu.tscn")

## 本关重新开始
func _on_button_2_pressed() -> void:
	get_tree().change_scene_to_file.call_deferred(Autoload.next_scene)
