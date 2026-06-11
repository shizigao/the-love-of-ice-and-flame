## 回避型拾取该道具后，触发一系列效果
extends AbstractItem
class_name ItemHeartfire

# 波动的幅度（上下移动的最大距离，单位：像素）
@export var amplitude: float = 20.0
# 波动的频率（每秒波动多少次）
@export var frequency: float = 0.5 
# 记录累计的时间
var time_passed: float = 0.0

func item_effect(body: AbstractCharacter):
	Autoload.get_heartfire.emit(self, body)
	

func _physics_process(delta: float) -> void:
	# 累加每一帧的时间 (delta是上一帧花费的时间，约等于1/60秒)
	time_passed += delta
	
	# 核心数学公式：初始位置 + 幅度 * sin(时间 * 频率 * 2π)
	# TAU 在GDScript中代表 2π (约等于 6.283)
	
	global_position.y = origin_position.y + amplitude * sin(time_passed * frequency * TAU)
