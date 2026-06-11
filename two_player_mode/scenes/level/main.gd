extends Node2D

## 两个窗口场景
var anxious_scene: PackedScene
var avoidant_scene : PackedScene

func _ready() -> void:
	
	# 隐藏默认的主窗口（可选，只保留两个自定义窗口）
	get_tree().root.hide()
