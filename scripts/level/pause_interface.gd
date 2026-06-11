extends CanvasLayer
class_name PauseInterface
# 该节点将Process中的Mode设置为When Paused，只在暂停时处理交互逻辑
# Called when the node enters the scene tree for the first time.

@onready var restart_button: Button = $Control/RestartButton
@onready var return_button: Button = $Control/ReturnButton
@onready var continue_button: Button = $Control/ContinueButton
## 所处的场景的文件路径
@export var scene_path : String
func _ready() -> void:
	visible = false
	Autoload.game_paused.connect(show_scene)
	Autoload.game_continue.connect(continue_game)
	restart_button.pressed.connect(restart)
	return_button.pressed.connect(return_menu)
	continue_button.pressed.connect(func():
		Autoload.game_continue.emit()
		)
	
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	# 监听输入的暂停信号
	if Input.is_action_just_pressed("pause_game"):
		Autoload.game_paused.emit()

# 显示界面
func show_scene():
	visible = true
	# 停止播放音乐
	AudioManager.pause_play_current_music()
	if get_tree():
		get_tree().paused = true # 暂停游戏
	
func restart():
	if get_tree():
		get_tree().paused = false # 解除暂停
	get_tree().change_scene_to_file.call_deferred(scene_path)
func return_menu():
	if get_tree():
		get_tree().paused = false # 解除暂停
	get_tree().change_scene_to_file.call_deferred("res://scenes/level/start_menu.tscn")
func continue_game():
	if get_tree():
		get_tree().paused = false # 解除暂停
	visible = false
	AudioManager.continue_play_current_music()
