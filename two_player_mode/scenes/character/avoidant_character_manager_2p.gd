extends AvoidantCharacterManager
class_name AvoidantCharacterManager2P

var time_start := Time.get_ticks_msec()
func _on_hp_loss_timer_timeout() -> void:
	# 随着时间推进，生命流逝速度越来越快（100秒时达到2倍，后续不变）
	var health_loss_rate : float= basic_health_loss_rate * (1 + min(float((Time.get_ticks_msec() - time_start)) / 100000.0, 1))
	# 冰封度越低，生命值损失速度越慢
	health_loss_rate *= (frozen_degree + max_frozen_degree * 0.2) / (max_frozen_degree * 1.2)
	print("回避型生命下降：" + str(health_loss_rate))
	character_health -= health_loss_rate
