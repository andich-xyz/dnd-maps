class_name MouseUnderlight
extends PointLight2D


signal request_mouse_icon(icon: Texture2D)
const ACTIVE_ICON: Texture2D = preload("uid://c8msb7nmsgagi")
var active: bool
var default_energy: float
var energy_tween: Tween


func _ready() -> void:
	default_energy = energy
	energy = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"activate_mouse_underlight"):
		if not active:
			turn_on()
			position = get_world_mouse_position()
			active = true
		else:
			turn_off()
			active = false
	elif event.is_action_pressed(&"ui_cancel"):
		turn_off()
		active = false
	
	if not active:
		return
	
	if event is InputEventMouseMotion:
		position = get_world_mouse_position()


func turn_on() -> void:
	if energy_tween:
		energy_tween.kill()
	energy_tween = get_tree().create_tween()
	
	var _energy_tweener: PropertyTweener = energy_tween.tween_property(
		self,
		^"energy",
		default_energy,
		0.15
	).from_current()
	request_mouse_icon.emit(ACTIVE_ICON)


func turn_off() -> void:
	if energy_tween:
		energy_tween.kill()
	energy_tween = get_tree().create_tween()
	
	var _energy_tweener: PropertyTweener = energy_tween.tween_property(
		self,
		^"energy",
		0.0,
		0.4
	).from_current()
	request_mouse_icon.emit(null)


func get_world_mouse_position() -> Vector2:
	if not is_instance_valid(get_viewport()):
		return Vector2.ZERO
	return get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_mouse_position()
