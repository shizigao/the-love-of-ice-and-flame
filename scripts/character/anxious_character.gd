extends AbstractCharacter
class_name AnxiousCharacter

## AnxiousCharacter的layer层为1
var col_layer = (1 << 0)

func _ready() -> void:
	super._ready()
	collision_layer = col_layer
