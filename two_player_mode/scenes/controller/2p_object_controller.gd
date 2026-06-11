extends Node
class_name ObjectController2P

@export_range(1, 2) var player_role : int = 1
@export var obstacle_group_name : String = "obstacles"
@export var item_group_name : String = "items"

func _ready() -> void:
	# 当角色改变道路时，物体要重新判断是否可被触碰
	Autoload.player_change_line.connect(_on_character_current_line_change)
	# 当焦虑型释放技能3时，会触发清屏
	Autoload.anxious_character_use_ability_3.connect(clear_all_obstacles)

## 角色改变道路时，要根据角色的道路改变物体是否可被触碰
func _on_character_current_line_change(context_player_role : int, current_line_index : int):
	if context_player_role != player_role:
		return
	# 获取obstacles组内的所有对象
	var tree = get_tree()
	if tree == null :
		return
	var all_obstacles = tree.get_nodes_in_group(obstacle_group_name)
	# 根据其line_index，设置其碰撞箱是否有效
	for obstacle in all_obstacles:
		if current_line_index != obstacle.current_line:
			obstacle.get_node("CollisionShape2D").disabled = true
			obstacle.set_untouchable()
		else:
			obstacle.get_node("CollisionShape2D").disabled = false
			obstacle.set_touchable()
			
	# 获取items组内的所有对象
	var all_items = tree.get_nodes_in_group(item_group_name)
	# 根据其line_index，设置其碰撞箱是否有效
	for item in all_items:
		if current_line_index != item.current_line:
			item.set_untouchable()
		else:
			item.set_touchable()

func clear_all_obstacles():
	# 获取obstacles组内的所有对象
	var tree = get_tree()
	if tree == null:
		return
	var all_obstacles = tree.get_nodes_in_group(obstacle_group_name)
	# 将所有obstacle删除
	for obstacle in all_obstacles:
		obstacle.queue_free()
	
