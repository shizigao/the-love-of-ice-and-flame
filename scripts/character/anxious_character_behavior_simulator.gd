extends Node
class_name AnxiousCharacterBehaviorSimulator

## 用于自动恢复能量的计时器
@onready var energy_timer: Timer = $EnergyTimer

## 记录目前的时间
var time : float = 0
## 记录目前将要判断的时间戳
var timestamp_index : int = 0

## 能量
var anxious_energy : float = 0:
	set(value):
		anxious_energy = value
		# 不自动释放技能，技能释放时机由时间戳决定
		#use_ability()
		
## 能量自动恢复速率
var energy_recovery_rate : float = 1.0
## 释放“热情”技能所需的能量
var ability_energy_required : float = 30.0


func _ready() -> void:
	energy_timer.wait_time = 1.0 # 每秒恢复一次
	energy_timer.start()
	
	# 连接信号
	# 回避型释放技能1后，焦虑型应获得能量
	Autoload.anxious_character_use_ability_1.connect(get_energy)
	
func _process(delta: float) -> void:
	time += delta
	if timestamp_index >= Autoload.ability_1_timestamps.size():
		## 若没有可判断时间戳，则直接返回
		return
	else:
		## 若有可判断时间戳，则判断时间
		if time >= Autoload.ability_1_timestamps[timestamp_index]:
			use_ability()
			timestamp_index += 1 

## energy_timer
func _on_energy_timer_timeout() -> void:
	# 恢复能量
	anxious_energy += energy_recovery_rate

func use_ability():
	# 发送信号
	Autoload.anxious_character_simulator_use_ability_1.emit()
	# 发出技能音效
	

func get_energy():
	# 获得10点能量
	anxious_energy += 10
