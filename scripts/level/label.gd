extends Label
class_name WFWLabel # Word-for-Word Label


# 导出变量：可直接在编辑器修改，无需改代码
@export var full_text: String # 完整要显示的文字
@export var type_interval: float = 0.05  # 字符间隔时间（秒），越小越快

signal finish


# 标记是否要立即停止逐字，将所有文本立即显示
var is_show_immediately: bool = false

func _ready():
	pass

# 启动打字效果的函数（可手动调用）
func start_type_effect():
	text = ""  # 清空初始文字
	# 逐字显示文本
	for i in range(full_text.length()):
		if is_show_immediately:
			text = full_text
			finish.emit()
			is_show_immediately = false
			return
		text = full_text.substr(0, i + 1)  # 截取前i+1个字符
		await get_tree().create_timer(type_interval).timeout  # 延时（核心！）
	finish.emit()
func show_immediately():
	is_show_immediately = true
