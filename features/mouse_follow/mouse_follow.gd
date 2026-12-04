class_name PingControl
extends Node2D


@export var ping_radius: float = 100.0
@export var ping_width: float = 10.0
@onready var annotations: Sprite2D = %Annotations


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ping"):
		ping()
		get_viewport().set_input_as_handled()
	
	if event is InputEventMouseButton:
		var mouse_button_event: InputEventMouseButton = event
		if mouse_button_event.pressed:
			annotations.position = get_viewport().get_canvas_transform().affine_inverse() * get_viewport_rect().position
	
	if event is InputEventMouseMotion:
		var mouse_motion_event: InputEventMouseMotion = event
		if mouse_motion_event.alt_pressed:
			pass


func ping() -> void:
	var ping_mark: PingMark = PingMark.new()
	ping_mark.position = get_world_mouse_position()
	ping_mark.ping_radius = ping_radius
	ping_mark.ping_width = ping_width
	add_sibling(ping_mark)


func get_world_mouse_position() -> Vector2:
	if not is_instance_valid(get_viewport()):
		return Vector2.ZERO
	return get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_mouse_position()
