class_name CooldownMask
extends TextureProgressBar

@export var cooldown_time: float = 5.0
@export var mask_size_ratio : float = 0.5
@export var mask_color: Color = Color(0.5, 0.5, 0.5, 0.65)

const DEFAULT_CIRCLE_TEXTURE: Texture2D = preload("res://assets/pictures/UI/white_circle.png")

var _cooldown_left: float = 0.0
var _is_cooling_down: bool = false


func _ready() -> void:
	texture_progress = DEFAULT_CIRCLE_TEXTURE
	min_value = 0.0
	max_value = 100.0
	value = 60.0
	
	set_mask_size(mask_size_ratio)

	fill_mode = TextureProgressBar.FILL_CLOCKWISE
	radial_initial_angle = 270.0
	radial_fill_degrees = 360.0
	z_index = 2

	# 半透明灰色遮罩
	tint_progress = mask_color

	visible = false
	set_process(false)


func _process(delta: float) -> void:
	if not _is_cooling_down:
		return

	_cooldown_left -= delta

	if _cooldown_left <= 0.0:
		_finish_cooldown()
		return

	_update_mask()


func set_cooldown_time(time: float) -> void:
	cooldown_time = max(time, 0.0)

func set_mask_size(scale_ratio : float) -> void:
	scale = Vector2(scale_ratio, scale_ratio)

func start_cooldown(time: float = -1.0) -> void:
	if time > 0.0:
		set_cooldown_time(time)

	if cooldown_time <= 0.0:
		_finish_cooldown()
		return

	_cooldown_left = cooldown_time
	_is_cooling_down = true

	visible = true
	set_process(true)

	value = 100.0


func is_cooling_down() -> bool:
	return _is_cooling_down


func get_cooldown_left() -> float:
	return _cooldown_left


func stop_cooldown() -> void:
	_finish_cooldown()


func _update_mask() -> void:
	var ratio := _cooldown_left / cooldown_time
	value = ratio * 100.0


func _finish_cooldown() -> void:
	_cooldown_left = 0.0
	_is_cooling_down = false

	value = 0.0
	visible = false
	set_process(false)
