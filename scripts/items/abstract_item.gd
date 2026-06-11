extends Area2D
class_name AbstractItem
# 常量
const _collision_layer = (1 << 4) # Layer在第五层
# 变量
var speed = Autoload.scene_move_speed
var speed_offset = 0

var current_line  # 目前物品在哪条道路上
var player_role : int = 1
# 物体原始的位置
var origin_position : Vector2

func _ready() -> void:
	# 判断否加入组items
	if not is_in_group("items"):
		printerr("未将" + str(name) + "加入组items")
	speed += speed_offset
	Autoload.scene_move_speed_changed.connect(change_move_speed)


func _process(delta: float) -> void:
	# 持续向左移动
	var velocity_x = speed * delta
	position.x += velocity_x
	# 如果出界则自动消失
	if position.x < -500 || position.x > 3500:
		queue_free()


func _on_body_entered(body: AbstractCharacter) -> void:
	# 与在当前道路上的角色相遇
	if body is AbstractCharacter && Autoload.player_current_line[player_role - 1] == current_line:
		# 触发对应道具效果
		item_effect(body) 
	set_untouchable()
	queue_free()
		
func set_untouchable():
	collision_layer = (1 << 7) # 8专门用于ObjectDetector检测
	collision_mask = 0 # 由于物品基于mask检测玩家，故要改变mask
	set_transparent(0.4)
	
func set_touchable():
	collision_layer = _collision_layer | (1 << 7)
	collision_mask = (1 << 0) | (1 << 1) # 0，1两层是两个玩家的layer层
	set_transparent(1)
	
func set_transparent(value: float):
	# 设置不透明度
	self.modulate.a = value
	
## 道具效果，子类必须实现
func item_effect(body: AbstractCharacter):
	pass

## 改变障碍物速度（基于场景速度）
func change_move_speed():
	speed = Autoload.scene_move_speed + speed_offset
