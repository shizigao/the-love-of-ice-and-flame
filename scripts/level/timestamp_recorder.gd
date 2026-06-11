## 本类用于记录焦虑型使用技能1的时间戳，需挂在到场景树下
extends Node

var time : float = 0
func _ready() -> void:
	Autoload.ability_1_timestamps.clear() # 清空
	Autoload.anxious_character_use_ability_1.connect(record_timestamp)
	
func _process(delta: float) -> void:
	time += delta
	
func record_timestamp():
	Autoload.ability_1_timestamps.append(time)
