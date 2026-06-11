extends Node
class_name AvoidantCharacterBehaviorSimulator

## 用于自动恢复能量的计时器
@onready var energy_timer: Timer = $EnergyTimer


## 回避值（回避型的能量）
var avoidant_energy : float = 0:
	set(value):
		avoidant_energy = value
		use_ability()
		
## 能量自动恢复速率
var energy_recovery_rate : float = 1.0
## 释放“冷漠”技能（生成冰墙）所需的能量
var ability_energy_required : float = 30.0


func _ready() -> void:
	energy_timer.wait_time = 1.0 # 每秒恢复一次
	energy_timer.start()
	
	# 连接信号
	# 焦虑型释放技能1后，回避型应获得能量
	Autoload.anxious_character_use_ability_1.connect(get_energy)
	

## energy_timer
func _on_energy_timer_timeout() -> void:
	# 恢复能量
	avoidant_energy += energy_recovery_rate

func use_ability():
	# 先判断能量否足够
	if avoidant_energy < ability_energy_required:
		return
	
	# 发出信号，生成冰墙
	Autoload.generate_ice_wall.emit()
	Autoload.avoidant_character_simulator_use_ability_1.emit()
	# 减少对应的能量
	avoidant_energy -= ability_energy_required
	# 发出技能音效
	AudioManager.play_SFX(AudioManager.sfx_ice_magic)

# 
func get_energy():
	# 获得15点能量
	avoidant_energy += 15
