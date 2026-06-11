extends AbstractAbility
class_name AbilityFireball

func _process(delta: float) -> void:
	super._process(delta)
	# 若超出边界，则自动销毁
	if position.x >= Autoload.screen_width + 400:
		queue_free()
