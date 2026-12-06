@icon("res://assets/icons/input_event_mouse_button.res")
class_name MouseContext
extends HBoxContainer


var controls: Dictionary[StringName, Control]
var controller: Node2D


func _ready() -> void:
	z_index = 1000
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	hide()
	_setup_controller.call_deferred()


func _setup_controller() -> void:
	controller = Node2D.new()
	add_sibling(controller)
	reparent(controller)
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	position = Vector2(16.0, -32.0)


func _input(_event: InputEvent) -> void:
	if visible:
		controller.position = get_world_mouse_position()


func add_control(id: StringName, control: Control) -> void:
	remove_control(id)
	controls[id] = control
	add_child(control)
	size = Vector2.ZERO
	show()


func remove_control(id: StringName) -> void:
	if controls.has(id) and is_instance_valid(controls[id]):
		controls[id].queue_free()
	if not get_child_count() > 0:
		hide()


func get_world_mouse_position() -> Vector2:
	if not is_instance_valid(get_viewport()):
		return Vector2.ZERO
	return get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_mouse_position()
