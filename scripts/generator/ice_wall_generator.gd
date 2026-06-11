## 本节点专门用于实现回避型使用技能1后，在焦虑型场景中生成三堵冰墙
extends ObjectGenerator
class_name IceWallGenerator


func _ready() -> void:
	# 该生成器永远不可能自动生成冰墙
	generate_interval = 9999
	super._ready()
	Autoload.generate_ice_wall.connect(generate_ice_wall)
	if player_role == 1:
		Autoload.avoidant_character_use_ability_1.connect(_on_player2_use_ability_1)

func generate_ice_wall():
	if object_scene == null:
		printerr("objectGenerator：请先在编辑器中设置 object_scene！")
		return
	# 发出警告
	if show_notice:
		Autoload.show_notice.emit(player_role, 0, 1.0)
		Autoload.show_notice.emit(player_role, 1, 1.0)
		Autoload.show_notice.emit(player_role, 2, 1.0)
		await get_tree().create_timer(0.5).timeout
		
	# 实例化物体（不用检测是否和其他物体发生冲突）
	var object_1 = object_scene.instantiate()
	var object_2 = object_scene.instantiate()
	var object_3 = object_scene.instantiate()
	var objects : Array[ObstacleIceWall] = [object_1, object_2, object_3]
	for i in range(3):
		# 初始化位置
		objects[i].position = spawn_positions[i]
		# 设置其道路值
		objects[i].current_line = i
		objects[i].add_to_group(group)
		#加入场景树
		add_child(objects[i])
		# 判断物体与当前玩家是否在同一条线上，若在，则设置为可触碰。若不在，则设置为不可触碰
		if Autoload.player_current_line[player_role - 1] != objects[i].current_line:
			objects[i].set_untouchable()
		else:
			objects[i].set_touchable()
	
func _on_player2_use_ability_1():
	generate_ice_wall()
	await get_tree().create_timer(0.2).timeout
	generate_ice_wall()
