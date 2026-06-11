## 本节点用于转换场景
extends Node

@export_multiline var next_scene_path : String
@export_multiline var next_scene_path_2 : String
@export_multiline var next_scene_path_3 : String
@export var dialogs : DialogGroup
@export var dialogs_2 : DialogGroup
@export var dialogs_3 : DialogGroup

func _ready() -> void:
	Autoload.change_scene.connect(change_scene)
	Autoload.change_scene_2.connect(change_scene_2)
	Autoload.change_scene_3.connect(change_scene_3)
	Autoload.change_to_ending_1.connect(change_to_ending_1)
	Autoload.change_to_ending_2.connect(change_to_ending_2)
	Autoload.change_to_ending_3.connect(change_to_ending_3)
	Autoload.change_to_ending_4.connect(change_to_ending_4)
	
func change_scene():
	Autoload.transition_dialogue_text = dialogs.dialog_group
	Autoload.next_scene = next_scene_path
	get_tree().change_scene_to_file.call_deferred("res://scenes/level/transitional_dialogue.tscn")
	
func change_scene_2():
	Autoload.transition_dialogue_text = dialogs_2.dialog_group
	Autoload.next_scene = next_scene_path_2
	get_tree().change_scene_to_file.call_deferred("res://scenes/level/transitional_dialogue.tscn")

func change_scene_3():
	Autoload.transition_dialogue_text = dialogs_3.dialog_group
	Autoload.next_scene = next_scene_path_3
	get_tree().change_scene_to_file.call_deferred("res://scenes/level/transitional_dialogue.tscn")

func change_to_ending_1():
	# 用于返回当前场景
	Autoload.next_scene = get_tree().current_scene.scene_file_path
	get_tree().change_scene_to_file.call_deferred("res://scenes/endings/ending_1.tscn")
func change_to_ending_2():
	# 用于返回当前场景
	Autoload.next_scene = get_tree().current_scene.scene_file_path
	get_tree().change_scene_to_file.call_deferred("res://scenes/endings/ending_2.tscn")
func change_to_ending_3():
	# 用于返回当前场景
	Autoload.next_scene = get_tree().current_scene.scene_file_path
	get_tree().change_scene_to_file.call_deferred("res://scenes/endings/ending_3.tscn")
func change_to_ending_4():
	# 用于返回当前场景
	Autoload.next_scene = get_tree().current_scene.scene_file_path
	get_tree().change_scene_to_file.call_deferred("res://scenes/endings/ending_4.tscn")
