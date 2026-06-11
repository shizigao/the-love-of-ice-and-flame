extends CanvasLayer
class_name GameOverUI2P
# 该节点将Process中的Mode设置为When Paused，只在暂停时处理交互逻辑
# Called when the node enters the scene tree for the first time.

@onready var restart_button: Button = $RestartButton
@onready var return_button: Button = $ReturnButton
@onready var score_label: Label = $ScoreLabel


func _ready() -> void:
	visible = false
	Autoload.character_died.connect(show_scene)
	restart_button.pressed.connect(restart)
	return_button.pressed.connect(return_menu)
	
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED


	
# 显示界面
func show_scene(character: AbstractCharacter):
	visible = true
	score_label.text = "最终得分：" + str(Autoload.score_2p)
	# 播放失败音效，使用play_SFX_always，这样暂停时也可播放音效
	AudioManager.play_SFX_always(AudioManager.sfx_lose_game)
	# 停止播放音乐
	AudioManager.stop_play_current_music()
	if get_tree():
		get_tree().paused = true # 暂停游戏
	
func restart():
	print("restart")
	if get_tree():
		get_tree().paused = false # 解除暂停
	get_tree().change_scene_to_file.call_deferred("res://two_player_mode/scenes/level/main.tscn")
func return_menu():
	print("return")
	if get_tree():
		get_tree().paused = false # 解除暂停
	get_tree().change_scene_to_file.call_deferred("res://scenes/level/start_menu.tscn")
