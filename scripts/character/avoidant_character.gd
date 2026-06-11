extends AbstractCharacter
class_name AvoidantCharacter

@onready var ice_shield: AnimatedSprite2D = $IceShield
## AvoidantCharacter的layer层为2
var col_layer = (1 << 1)

func _ready() -> void:
	super._ready()
	collision_layer = col_layer
	# 初始护盾不可见
	ice_shield.visible = false
	
