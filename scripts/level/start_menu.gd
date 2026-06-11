extends Node
@onready var _2p_game_button: Button = %"2pGameButton"
@onready var stroy_game_button: Button = %StroyGameButton
@onready var setting_button: Button = $SettingButton
@onready var exit_button: Button = $ExitButton


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	stroy_game_button.pressed.connect(get_into_story_game)
	_2p_game_button.pressed.connect(get_into_2p_game)
	exit_button.pressed.connect(exit_game)
	
	# 播放游戏开始界面音乐
	AudioManager.play_music(AudioManager.music_golden_rate)


# Called every frame. 'delta' is the elapsed time since the previous frame.



func get_into_story_game():
	# 播放音效
	AudioManager.play_SFX(AudioManager.sfx_button_click)
	Autoload.change_scene.emit()
	
func get_into_2p_game():
	# 播放音效
	AudioManager.play_SFX(AudioManager.sfx_button_click)
	get_tree().change_scene_to_file("res://scenes/tutorial/game_tutorial_2p.tscn")

# 切换到游戏场景1
func _on_texture_button_pressed() -> void:
	# 播放音效
	AudioManager.play_SFX(AudioManager.sfx_button_click)
	Autoload.change_scene.emit()
	
func exit_game():
	get_tree().quit()
