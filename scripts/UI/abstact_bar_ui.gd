extends Node2D
class_name AbstractBarUI

@onready var red: TextureProgressBar = $Red
@onready var green: TextureProgressBar = $Green

var value : float = 0:
	set(new_value):
		# 确保新的值不会低于最小值或高于最高值
		new_value = min(new_value, max_value)
		new_value = max(0, new_value)
		health_changed(value, new_value)
		value = new_value

var min_value : int = 0:
	set(value):
		min_value = value
		green.min_value = value
		red.min_value = value
var max_value : int = 150:
	set(value):
		max_value = value
		green.max_value = max_value
		red.max_value = max_value

func _ready() -> void:
	red.value = min_value
	green.value = max_value

func _process(delta: float) -> void:
	# 实现缓慢过渡
	if red.value > value:
		red.value -= max_value * 0.3 * delta
	else:
		red.value = value

func health_changed(last_value: float, new_value: float):
	green.value = new_value

		
