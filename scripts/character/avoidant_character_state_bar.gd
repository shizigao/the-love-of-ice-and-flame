extends AbstractCharacterStateBar
class_name AvoidantCharacterStateBar
@export var enable_frozen_bar : bool = true
# 冰封值显示条
@onready var frozen_bar : FrozenBarUI = $FrozenBarUI
@onready var frozen_bar_position : Vector2 = Vector2(610, 180)

@onready var cooldown_mask_1: CooldownMask = $CooldownMasks/CooldownMask1
@onready var cooldown_mask_2: CooldownMask = $CooldownMasks/CooldownMask2
@onready var cooldown_mask_3: CooldownMask = $CooldownMasks/CooldownMask3



func _ready() -> void:
	super._ready()
	# 微调图标位置
	ability_2_icon.position.y += 20
	ability_2_icon.position.x += 20
	frozen_bar.position = frozen_bar_position
	if !enable_frozen_bar:
		frozen_bar.visible = false

## 初始化frozen_bar，由拥有它的character_manager进行初始化
func set_frozen_bar(min_value: float, max_value: float):
	if frozen_bar == null:
		printerr("frozen_bar未加载，可能是场景中节点加载顺序有问题，
		尝试将本节点放在场景树的前面,或将本段代码设计为frozen_bar == null则手动加载frozen_bar")
	frozen_bar.min_value = min_value
	frozen_bar.max_value = max_value
	frozen_bar.value = max_value
	
## 更新frozen_bar显示的值
func update_frozen_bar(frozen_degree: float):
	frozen_bar.value = frozen_degree
	
	
func set_cooldown_mask_1(time: float):
	cooldown_mask_1.set_cooldown_time(time)	

func set_cooldown_mask_2(time: float):
	cooldown_mask_2.set_cooldown_time(time)
	
func set_cooldown_mask_3(time: float):
	cooldown_mask_3.set_cooldown_time(time)
	
func start_cooldown_mask_1():
	cooldown_mask_1.start_cooldown()
	
func start_cooldown_mask_2():
	cooldown_mask_2.start_cooldown()
	
func start_cooldown_mask_3():
	cooldown_mask_3.start_cooldown()
	
func is_mask_1_cooling_down() -> bool:
	return cooldown_mask_1.is_cooling_down()
	
func is_mask_2_cooling_down() -> bool:
	return cooldown_mask_2.is_cooling_down()
	
func is_mask_3_cooling_down() -> bool:
	return cooldown_mask_3.is_cooling_down()
