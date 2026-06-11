## 回避型拾取该道具后，增加技能3的使用次数
extends AbstractItem
class_name ItemIcecore

func item_effect(body: AbstractCharacter):
	Autoload.get_icecore.emit(1, self, body)
