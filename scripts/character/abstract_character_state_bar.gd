## 该类是用于显示角色状态的类，不拥有具体数值，仅用于展示CharacterManager传来的数值

extends CanvasLayer
class_name AbstractCharacterStateBar

@onready var health_bar: HealthBarUI = $HealthBarUI
@onready var energy_bar: EnergyBarUI = $EnergyBarUI
@onready var ability_2_icon: TextureRect = $Ability2Icon
@onready var ability_2_label: Label = $Ability2Label
@onready var ability_3_icon: TextureRect = $Ability3Icon
@onready var ability_3_label: Label = $Ability3Label
## 是否启用技能1
@export var enable_ability_1 : bool = true
## 是否启用技能2
@export var enable_ability_2 : bool = true
## 是否启用技能3
@export var enable_ability_3 : bool = true
@export var health_bar_position = Vector2(0, 40)
@export var energy_bar_position = Vector2(0, 180)
@export var ability_2_icon_position = Vector2(0, 250)
@export var ability_2_label_position = Vector2(60, 310)
@export var ability_3_icon_position = Vector2(100, 250)
@export var ability_3_label_position = Vector2(190, 310)


func _ready() -> void:
	# 设置各组件的位置
	health_bar.position = health_bar_position
	energy_bar.position = energy_bar_position
	ability_2_icon.position = ability_2_icon_position
	ability_2_label.position = ability_2_label_position
	ability_3_icon.position = ability_3_icon_position
	ability_3_label.position = ability_3_label_position
	
	ability_2_label.text = "0"
	ability_3_label.text = "0"
	# 判断是否启用能力
	if !enable_ability_1:
		energy_bar.visible = false
	if !enable_ability_2:
		ability_2_icon.visible = false
		ability_2_label.visible = false
	if !enable_ability_3:
		ability_3_icon.visible = false
		ability_3_label.visible = false
	
## 初始化health_bar，由拥有它的character_manager进行初始化
func set_health_bar(min_value: int, max_value: int) -> void:
	if health_bar == null:
		printerr("health_bar未加载，可能是场景中节点加载顺序有问题，
		尝试将本节点放在场景树的前面,或将本段代码设计为health_bar == null则手动加载health_bar")
	health_bar.min_value = min_value
	health_bar.max_value = max_value
	health_bar.value = max_value
	
## 初始化energy_bar，由拥有它的character_manager进行初始化
func set_energy_bar(min_value: int = 0, max_value: int = 100) -> void:
	if energy_bar == null:
		printerr("energy_bar未加载，可能是场景中节点加载顺序有问题，
		尝试将本节点放在场景树的前面,或将本段代码设计为energy_bar == null则手动加载energy_bar")
	energy_bar.min_value = min_value
	energy_bar.max_value = max_value
	energy_bar.value = min_value
	
func update_health(health: float) -> void:
	health_bar.value = health
	
func update_energy(energy: float) -> void:
	energy_bar.value = energy
	
func update_ability_2_text(value: int) -> void:
	ability_2_label.text = str(value)
	
func update_ability_3_text(value: int) -> void:
	ability_3_label.text = str(value)
