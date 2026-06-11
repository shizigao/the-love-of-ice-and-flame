extends Node


@export var obstacle_layer = 3

func _ready() -> void:
	# 当角色改变道路时，障碍物要重新判断是否可被触碰
	Autoload.player_change_line.connect(_on_character_current_line_change)


func _on_character_current_line_change(player_role : int, current_line_index : int):
	# 获取obstacles组内的所有对象
	var all_obstacles = get_tree().get_nodes_in_group("obstacles")
	# 根据其line_index，设置其碰撞箱是否有效
	for obstacle in all_obstacles:
		if Autoload.character_current_line != obstacle.current_line:
			obstacle.get_node("CollisionShape2D").disabled = true
			obstacle.set_untouchable()
		else:
			obstacle.get_node("CollisionShape2D").disabled = false
			obstacle.set_touchable()
			
	# 获取items组内的所有对象
	var all_items = get_tree().get_nodes_in_group("items")
	# 根据其line_index，设置其碰撞箱是否有效
	for item in all_items:
		if Autoload.character_current_line != item.current_line:
			item.set_untouchable()
		else:
			item.set_touchable()

		

	
