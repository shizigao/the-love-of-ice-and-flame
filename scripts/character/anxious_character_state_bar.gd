extends AbstractCharacterStateBar
class_name AnxiousCharacterStateBar

@onready var reality_stone_icon: TextureRect = $RealityStoneIcon
@onready var reality_stone_label: Label = $RealityStoneLabel
@onready var cooldown_mask_1: CooldownMask = $CooldownMasks/CooldownMask1
@onready var cooldown_mask_2: CooldownMask = $CooldownMasks/CooldownMask2
@onready var cooldown_mask_3: CooldownMask = $CooldownMasks/CooldownMask3


@export var enable_reality_stone : bool = true
@export var reality_stone_icon_position = Vector2(240, 250)
@export var reality_stone_label_position = Vector2(320, 310)

func _ready() -> void:
	super._ready()
	## 微调图标位置
	ability_2_icon.position.y += 10
	reality_stone_icon.position = reality_stone_icon_position
	reality_stone_label.position = reality_stone_label_position
	reality_stone_label.text = "0"
	
	if !enable_reality_stone:
		reality_stone_icon.visible = false
		reality_stone_label.visible = false
	

func update_reality_stone_text(value: int):
	reality_stone_label.text = str(value)
	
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
