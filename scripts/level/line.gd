extends StaticBody2D

@export var line_index = 0 # 需手动设置道路的index

func _ready() -> void:
	Autoload.player_change_line.connect(_on_character_current_line_change.unbind(2))
	position.y = Autoload.line_y_position[line_index]
	position.x = get_viewport_rect().size[0]

	
func _on_character_current_line_change():
	# 如果角色不在这条道上，则关闭该道路的碰撞箱，否则开启
	if Autoload.player_current_line[0] != line_index:
		collision_layer = 0
	else :
		collision_layer = (1 << 3) # 设置Layer为第4层
		
		
