## 焦虑型捡取该道具后，增加技能2使用次数
extends AbstractItem


func item_effect(body: AbstractCharacter):
	Autoload.get_fireball_in_bottle.emit(1, self, body)
