## 回避型拾取该道具后，增加技能2的使用次数
extends AbstractItem
class_name ItemIcePickInBottle

func item_effect(body: AbstractCharacter):
	Autoload.get_ice_pick_in_bottle.emit(1, self, body)
