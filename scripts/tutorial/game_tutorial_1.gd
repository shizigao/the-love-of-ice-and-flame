extends Node2D

var max_page : int = 1
var now_page : int = 0
@export var tutorial_array : Array[TextureRect]
@export var next_scene_path : String

func _ready() -> void:
	max_page = tutorial_array.size()
	for tutorial in tutorial_array:
		tutorial.visible = false
	if max_page == 0:
		return
	tutorial_array[0].visible = true


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("left_click"):
		tutorial_array[now_page].visible = false
		now_page += 1
		if now_page == max_page:
			change_to_next_scene()
			return
		tutorial_array[now_page].visible = true
		
			
func change_to_next_scene():
	get_tree().change_scene_to_file(next_scene_path)
