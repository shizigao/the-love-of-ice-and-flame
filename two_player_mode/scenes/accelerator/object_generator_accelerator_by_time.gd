## 本节点用于实现generator随时间而加快物体生成速度，需挂在到对应的generator下
## 本节点的加速原理为：随着时间流逝，生成速度线性增加，到达一定值后保持不变
extends Node

## 每10秒生成物间隔的变化率
@export var interval_change_rate_per_10_second : float = 1
## 被挂载的生成器节点
var generator: ObjectGenerator
## 生成器最初生成物体的间隔
var origin_interval : float
## 初始时间
var time_start := Time.get_ticks_msec()
## 已经改变的生成频率
var interval_rate : float = 1


func _ready() -> void:
	generator = get_parent() as ObjectGenerator
	if generator == null :
		printerr("generator_accelerator没有配置父节点或父节点不是ObjectGenerator")
	
	origin_interval = generator.generate_interval

func _process(delta: float) -> void:
	if Time.get_ticks_msec() - time_start >= 10000:
		time_start += 10000
		interval_rate *= interval_change_rate_per_10_second
		generator.generate_interval = origin_interval * interval_rate
	
