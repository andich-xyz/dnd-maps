class_name AnnotationControl
extends Node2D


@export var color: Color = Color.WHITE
@export var width: float = -1
var shape: GDScript
var annotation_primitive_2d: AnnotationPrimitive2D
var drawing: bool = false
var undo_redo: UndoRedo = UndoRedo.new()


func _unhandled_input(event: InputEvent) -> void:
	if not drawing:
		if event.is_action_pressed(&"draw_line"):
			shape = AnnotationLine2D
		elif event.is_action_pressed(&"draw_circle"):
			shape = AnnotationCircle2D
		elif event.is_action_pressed(&"draw_rectangle"):
			shape = AnnotationRectangle2D
		elif event.is_action_pressed(&"ui_cancel") and is_instance_valid(shape):
			shape = null
	
	if event is InputEventMouseButton:
		var mouse_button_event: InputEventMouseButton = event
		if mouse_button_event.button_index == MOUSE_BUTTON_LEFT:
			var mouse_position: Vector2 = get_world_mouse_position()
			if mouse_button_event.pressed:
				start_drawing(mouse_position)
			else:
				end_drawing(mouse_position)
	
	if event is InputEventMouseMotion:
		if drawing and is_instance_valid(annotation_primitive_2d):
			annotation_primitive_2d.draw_control_position = get_world_mouse_position()
	
	if event.is_action_pressed(&"ui_cancel") and drawing:
		abort_drawing()
	if event.is_action_pressed(&"ui_undo"):
		undo_redo.undo()
	if event.is_action_pressed(&"ui_redo"):
		undo_redo.redo()


func start_drawing(shape_position: Vector2) -> void:
	if not is_instance_valid(shape):
		return
	annotation_primitive_2d = shape.new()
	annotation_primitive_2d.position = shape_position
	annotation_primitive_2d.draw_control_position = shape_position
	annotation_primitive_2d.color = color
	annotation_primitive_2d.width = width
	drawing = true
	undo_redo.create_action("Add shape: %s" % annotation_primitive_2d)
	undo_redo.add_do_method(add_child.bind(annotation_primitive_2d))
	undo_redo.add_do_reference(annotation_primitive_2d)
	undo_redo.add_undo_method(remove_child.bind(annotation_primitive_2d))
	undo_redo.commit_action()


func end_drawing(shape_draw_position: Vector2) -> void:
	if not is_instance_valid(shape):
		return
	drawing = false
	annotation_primitive_2d.draw_control_position = shape_draw_position
	annotation_primitive_2d = shape.new()


func abort_drawing() -> void:
	drawing = false
	undo_redo.undo()


func get_world_mouse_position() -> Vector2:
	if not is_instance_valid(get_viewport()):
		return Vector2.ZERO
	return get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_mouse_position()
