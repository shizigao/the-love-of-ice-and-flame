## 本节点用于实现generator随关卡进度增加而加快物体生成速度，需挂在到对应的generator下
## 本节点的加速原理为：随着关卡进度提升，生成速度线性增加，到达一定值后保持不变
extends Node
## 最终生成间隔要达到的比率（可在外部调整）（比率限制为正数）
@export var final_interval_rate : float = 0.5
## 被挂载的生成器节点
var generator: ObjectGenerator
## 改变生成间隔的比率
var interval_rate: float = 1.0
## 生成器最初生成物体的间隔
var origin_interval : float

func _ready() -> void:
	generator = get_parent()
	if generator == null :
		printerr("generator_accelerator没有配置父节点或父节点不是ObjectGenerator")
	
	origin_interval = generator.generate_interval
	Autoload.level_progress_changed.connect(change_generator_interval)

## 改变生成器生成物体的间隔
func change_generator_interval():
	## 关卡进度达到70%时，生成速度达到最终值
	if Autoload.level_progress <= Autoload.level_progress_max * 0.7:
		interval_rate = (Autoload.level_progress / Autoload.level_progress_max * 0.7) * (final_interval_rate - 1) + 1
	else :
		interval_rate = final_interval_rate	
	generator.generate_interval = origin_interval * interval_rate 
