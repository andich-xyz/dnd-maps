class_name MouseUnderlight
extends PointLight2D


var default_energy: float
var energy_tween: Tween


func _ready() -> void:
	default_energy = energy
	energy = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var mouse_motion_event: InputEventMouseMotion = event
		if mouse_motion_event.alt_pressed:
			position = get_world_mouse_position()
	if event.is_action(&"mouse_underlight_turn_on"):
		if event.is_pressed():
			turn_on()
			position = get_world_mouse_position()
		else:
			turn_off()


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


func get_world_mouse_position() -> Vector2:
	if not is_instance_valid(get_viewport()):
		return Vector2.ZERO
	return get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_mouse_position()
