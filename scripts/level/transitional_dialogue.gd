extends Node
class_name TransitionalDialogue
@onready var label: WFWLabel = $WFWLabel
var is_text_finished : bool = false
var page_index : int = 0

func _ready() -> void:
	if Autoload.transition_dialogue_text.size() == 0:
		printerr("对话为空，发生错误")
		label.full_text = "error"
	else:
		label.full_text = Autoload.transition_dialogue_text[0].text
	show_dialog()
	is_text_finished = false
	# 播放对话音乐
	AudioManager.play_music(AudioManager.music_rest_time)
	
func show_dialog():
	label.start_type_effect()
	
func turn_to_next_scene():
	get_tree().change_scene_to_file(Autoload.next_scene)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("left_click"):
		if is_text_finished:
			page_index += 1
			if page_index >= Autoload.transition_dialogue_text.size():
				turn_to_next_scene()
			else:
				label.full_text = Autoload.transition_dialogue_text[page_index].text
				is_text_finished = false
				show_dialog()
		else:
			label.show_immediately()
		
func _on_label_finish() -> void:
	is_text_finished = true
