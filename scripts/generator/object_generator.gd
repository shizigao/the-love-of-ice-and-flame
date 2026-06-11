## 该类是用于生成物体的类，可作为基类
extends Node
class_name ObjectGenerator


## 生成物体所用的计时器，每隔固定时间生成一次
@onready var generate_timer: Timer = $GenerateTimer

@export_range(1, 2) var player_role : int = 1 
# 物体场景
@export var object_scene: PackedScene
@export var generate_interval: float = 1.0               # 生成间隔（秒）
## 将物体加入哪个分组
@export var group : String = "objects"
## 是否在地面上,0表示在地面上，1表示在空中
@export var is_ground = 0 
## 是否启用该生成器
@export var activate: bool = true
## 在生成物体前是否要发出警告notice
@export var show_notice: bool = false
## 发出警告的位置（0表示右方，1表示左方）
@export var notice_position : int = 0

## 生成的位置
@export var spawn_positions: Array[Vector2] = [        # 三个固定生成位置（全局坐标）
	Vector2(Autoload.generator_x, Autoload.line1_y_position),   # position_1
	Vector2(Autoload.generator_x, Autoload.line2_y_position),   # position_2
	Vector2(Autoload.generator_x, Autoload.line3_y_position)    # position_3
]  # ← 在编辑器里可以直接修改这三个坐标


## 地面和空中生成位置的偏移量
var ground_offset_y = Autoload.ground_offset_y
var sky_offset_y = Autoload.sky_offset_y

## 上一次生成位置的行数
var last_line = randi() % 3 # 初始时随机设置0-2中的一个值

var player_current_line : int = 0

func _ready() -> void:
	randomize()  # 确保随机数每次运行都不一样
	
	# 判断是否启用（主要用于调试）
	if !activate:
		return
	
	# 配置定时器
	generate_timer.one_shot = true          # 单次触发
	generate_timer.timeout.connect(_on_timeout)
	generate_timer.start(generate_interval)  
	
	if object_scene == null:
		push_error("objectGenerator：请先在编辑器中设置 object_scene！")
		return
	
	# 设置生成位置
	if is_ground == 0:
		for i in range(3):
			spawn_positions[i][1] -= ground_offset_y
	else:
		for i in range(3):
			spawn_positions[i][1] -= sky_offset_y
			
	

# 定时器触发时生成障碍物
func _on_timeout() -> void:
	if object_scene == null:
		push_error("objectGenerator：请先在编辑器中设置 object_scene！")
		return
	# 随机等待一小段时间，实现交错生成
	var t = randf_range(-0.5, 0.5) # 随机生成-0.5至0.5中的小数
	if get_tree():
		await get_tree().create_timer(t).timeout
	else:
		return

	
	# 随机选择三个位置之一
	var random_idx = randi() % spawn_positions.size()
	# 统计尝试次数，如果尝试很多次，则不生成，直接返回
	var attempt_count = 0 
	# 要首先确定待生成的位置没有被占用，且生成的道路编号和上一次不同
	if is_ground == 0:
		while Autoload.line_ground_occupied[random_idx] == true || random_idx == last_line:
			random_idx = randi() % spawn_positions.size()
			attempt_count += 1
			if attempt_count >= 50:
				printerr("生成物过多，请减少生成物")
				# 等待0.25秒后再进行检测
				await get_tree().create_timer(0.25).timeout
	if is_ground == 1:
		while Autoload.line_sky_occupied[random_idx] == true || random_idx == last_line:
			random_idx = randi() % spawn_positions.size()
			attempt_count += 1
			if attempt_count >= 50:
				printerr("生成物过多，请减少生成物")
				# 等待0.25秒后再进行检测
				await get_tree().create_timer(0.25).timeout

	#if is_ground == 0:
		#Autoload.line_ground_occupied[random_idx] = true
	#elif is_ground == 1:
		#Autoload.line_sky_occupied[random_idx] = true
	
	# 如果要提前发出警告，则在生成前0.5秒发出警告
	if show_notice:
		if notice_position == 0:
			# 右方生成警告
			Autoload.show_notice.emit(player_role, random_idx, 1.0)
		elif notice_position == 1:
			# 左方生成警告
			Autoload.show_notice.emit(player_role, random_idx + 3, 1.0)
		await get_tree().create_timer(0.5).timeout
	
	last_line = random_idx
	# 实例化物体
	var object = object_scene.instantiate()
	object.current_line = random_idx
	object.global_position = spawn_positions[random_idx]
	object.origin_position = spawn_positions[random_idx]
	object.player_role = player_role
	# 把物体加入场景树（添加到生成器下，global_position 会让它出现在正确世界位置）
	object.add_to_group(group)
	add_child(object)
	# 继续开启计时器
	generate_timer.start(generate_interval)
	# 判断物体与当前玩家是否在同一条线上，若在，则设置为可触碰。若不在，则设置为不可触碰

	if Autoload.player_current_line[player_role - 1] != object.current_line:
		object.set_untouchable()
	else:
		object.set_touchable()
		
