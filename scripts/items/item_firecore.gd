## 该物体是道具，焦虑型捡取后增加技能3的使用次数
extends AbstractItem

func item_effect(body: AbstractCharacter):
	Autoload.get_firecore.emit(1, self, body)
