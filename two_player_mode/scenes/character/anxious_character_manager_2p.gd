extends AnxiousCharacterManager
class_name AnxiousCharacterManager2P

var time_start := Time.get_ticks_msec()
func _on_hp_loss_timer_timeout() -> void:
	# 随着时间推进，生命流逝速度越来越慢（100秒时达到0.5倍，后续不变）
	var health_loss_rate: float = basic_health_loss_rate * (2 - min(float((Time.get_ticks_msec() - time_start)) / 100000.0, 1 ))
	print("焦虑型生命下降：" + str(health_loss_rate))
	character_health -= health_loss_rate
