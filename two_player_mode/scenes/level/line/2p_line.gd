extends StaticBody2D

@export var line_index = 0 # 需手动设置道路的index
@export_range(1, 2) var player_role : int = 1

func _ready() -> void:
	Autoload.player_change_line.connect(_on_character_current_line_change)
	position.y = Autoload.line_y_position[line_index]
	position.x = get_viewport_rect().size[0]

	
func _on_character_current_line_change(context_player_role : int, current_line_index : int):
	if context_player_role != player_role:
		return
	# 如果角色不在这条道上，则关闭该道路的碰撞箱，否则开启
	if current_line_index != line_index:
		collision_layer = 0
	else :
		collision_layer = (1 << 3) # 设置Layer为第4层
		
		
