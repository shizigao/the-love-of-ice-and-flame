extends CanvasLayer

# 该节点将Process中的Mode设置为When Paused，只在暂停时处理交互逻辑
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false
	Autoload.character_died.connect(show_scene)
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED


# 角色死亡进入结局（结局1或结局4）
func _on_button_pressed() -> void:
	if get_tree():
		get_tree().paused = false # 解除暂停
		if Autoload.reality_stone_got >= 5:
			# 若收集现石大于等于5，则进入结局4
			Autoload.reality_stone_got = 0
			Autoload.change_to_ending_4.emit()
		else:
			Autoload.change_to_ending_1.emit()
	
# 显示界面
func show_scene(character: AbstractCharacter):
	visible = true
	# 播放失败音效，使用play_SFX_always，这样暂停时也可播放音效
	AudioManager.play_SFX_always(AudioManager.sfx_lose_game)
	# 停止播放音乐
	AudioManager.stop_play_current_music()
	
	if get_tree():
		get_tree().paused = true # 暂停游戏
		
	
