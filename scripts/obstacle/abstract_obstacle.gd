extends StaticBody2D
class_name AbstractObstacle

@onready var area_2d: Area2D = $Area2D


# 常量
const _collision_layer = (1 << 2) # Layer在第三层
# 变量
## 障碍物移动速度，默认和场景速度一致
var speed = Autoload.scene_move_speed
## 玩家碰到该障碍物后，损失的关卡进度，默认为2
var delay_progress = -2
## 玩家碰到该障碍物后，损失的生命值，默认为20
var damage = 20
## 该障碍物相对于场景速度来说的速度偏移量，默认为0（注意要加速为负号，减速为正号）
var speed_offset = 0
## 目前障碍物在哪条道路上
var current_line

var player_role = 1
# 物体原始的位置
var origin_position : Vector2

# _ready需放在子类_ready的最下方
func _ready() -> void:
	# 判断是否将该障碍物加入分组
	if not is_in_group("obstacles"):
		printerr("未将" + str(name) + "加入组obstacles")
	# 连接信号量
	Autoload.scene_move_speed_changed.connect(change_move_speed)
	speed += speed_offset
	
	
	collision_mask = 0
	area_2d.collision_layer = (1 << 7) # area_2d的layer为8，专门用于object_detector检测

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# 持续向左移动
	var velocity_x = speed * delta
	position.x += velocity_x
	# 如果出界则自动消失
	if position.x < -500 || position.x > 3500:
		queue_free()
	


func _on_area_2d_body_entered(body: Node2D) -> void:
	# 与玩家相撞
	if body is AbstractCharacter && Autoload.player_current_line[player_role - 1] == current_line:
		collided_by_side(body)

		
func _on_area_2d_area_entered(body: Area2D) -> void:
	# 与技能产生的物体相撞
	if body is AbstractAbility:
		collided_by_ability(body)

	
# 角色撞上边缘
func collided_by_side(body: AbstractCharacter) -> void:
	# 造成伤害
	Autoload.obstacle_hit_player.emit(damage, self, body)
	# 使角色减速
	Autoload.character_speed_change.emit(0.5, 2.0, self, body)
	# 障碍物消失（删除节点）
	set_untouchable()
	queue_free()

## 将障碍物设置为不可碰（且透明度下降）
func set_untouchable():
	collision_layer = (1 << 7) # 8层专门用于ObjectDetector检测
	area_2d.collision_mask = (1 << 5) # 检测第5层的ability
	set_transparent(0.4)
## 将障碍物设置为可碰（且透明度正常）
func set_touchable():
	collision_layer = _collision_layer | (1 << 7)
	area_2d.collision_mask = (1 << 0) | (1 << 1) | (1 << 5) # 检测第1,2层的character和第5层的ability
	set_transparent(1)
	
func set_transparent(value: float):
	# 设置不透明度
	self.modulate.a = value
	
## 改变障碍物速度（基于场景速度）
func change_move_speed():
	speed = Autoload.scene_move_speed + speed_offset
	
## 与ability物体相撞
func collided_by_ability(body: AbstractAbility):
	if body is AbilityFireball :
		# 双方都销毁
		body.queue_free()
		queue_free()
	if body is AbilityIcePick:
		# 障碍物销毁，冰锥不销毁
		queue_free()
