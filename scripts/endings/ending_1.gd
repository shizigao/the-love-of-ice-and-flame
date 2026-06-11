extends Node2D
@onready var tips: Label = $CanvasLayer/TIPS
@onready var tips_2: Label = $CanvasLayer/TIPS2

func _ready() -> void:
	tips.visible = false
	if Autoload.ability_1_timestamps.size() >= 3:
		tips.visible = true
	else:
		tips.visible = false
	if Autoload.reality_stone_got < 5 && Autoload.level_progress >= 50:
		tips_2.visible = true
	else: 
		tips_2.visible = false
	


## 重头开始
func _on_button_pressed() -> void:
	get_tree().change_scene_to_file.call_deferred("res://scenes/level/start_menu.tscn")

## 本关重新开始
func _on_button_2_pressed() -> void:
	get_tree().change_scene_to_file.call_deferred(Autoload.next_scene)
