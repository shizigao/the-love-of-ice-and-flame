extends AbstractItem
class_name ItemHealthPotion
# 生命值回复量
@export var health_value = 40

func item_effect(body: AbstractCharacter):
	Autoload.get_health_potion.emit(health_value, self, body)
