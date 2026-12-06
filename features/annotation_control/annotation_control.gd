@icon("res://assets/icons/paint.res")
class_name AnnotationControl
extends Node2D


@export var color: Color = Color.WHITE
@export var width: float = -1
@export var grid: Grid
var shape: GDScript
var annotation_primitive_2d: AnnotationPrimitive2D
var draw_position: Vector2:
	set = set_draw_position
var action_indicator: Sprite2D
var drawing: bool = false
var undo_redo: UndoRedo = UndoRedo.new()


func _ready() -> void:
	action_indicator = Sprite2D.new()
	action_indicator.offset = Vector2(16.0, -16.0)
	add_child(action_indicator)
	action_indicator.hide()


func _unhandled_input(event: InputEvent) -> void:
	if not drawing:
		if event.is_action_pressed(&"draw_line"):
			shape = AnnotationLine2D
			action_indicator.texture = shape.get_icon()
			action_indicator.visible = true
		elif event.is_action_pressed(&"draw_circle"):
			shape = AnnotationCircle2D
			action_indicator.texture = shape.get_icon()
			action_indicator.visible = true
		elif event.is_action_pressed(&"draw_rectangle"):
			shape = AnnotationRectangle2D
			action_indicator.texture = shape.get_icon()
			action_indicator.visible = true
		elif event.is_action_pressed(&"ui_cancel") and shape:
			shape = null
			action_indicator.texture = null
			action_indicator.visible = false
			queue_redraw()
	
	if shape:
		draw_position = get_world_mouse_position()
		if grid and Input.is_key_pressed(KEY_CTRL):
			draw_position = draw_position.snapped(Vector2(grid.cell_size, grid.cell_size))
	
	if event is InputEventMouseButton:
		var mouse_button_event: InputEventMouseButton = event
		if mouse_button_event.button_index == MOUSE_BUTTON_LEFT:
			if mouse_button_event.pressed:
				start_drawing(draw_position)
			else:
				end_drawing(draw_position)
	
	
	if event is InputEventMouseMotion:
		if drawing and is_instance_valid(annotation_primitive_2d):
			handle_drawing()
		if shape:
			action_indicator.position = get_world_mouse_position()
	
	if not drawing:
		return
	if event.is_action_pressed(&"ui_cancel") and drawing:
		abort_drawing()
	if event.is_action_pressed(&"ui_undo"):
		undo_redo.undo()
	if event.is_action_pressed(&"ui_redo"):
		undo_redo.redo()


func _draw() -> void:
	if not shape:
		return
	draw_circle(
		draw_position,
		5.0,
		color,
		true,
		-1,
		true
	)


func set_draw_position(_draw_position:  Vector2) -> void:
	draw_position = _draw_position
	queue_redraw()


func start_drawing(shape_position: Vector2) -> void:
	if not shape:
		return
	drawing = true
	
	annotation_primitive_2d = shape.new()
	annotation_primitive_2d.position = shape_position
	annotation_primitive_2d.draw_control_position = shape_position
	annotation_primitive_2d.color = color
	annotation_primitive_2d.width = width
	
	undo_redo.create_action("Add shape: %s" % annotation_primitive_2d)
	undo_redo.add_do_method(add_child.bind(annotation_primitive_2d))
	undo_redo.add_do_reference(annotation_primitive_2d)
	undo_redo.add_undo_method(remove_child.bind(annotation_primitive_2d))
	undo_redo.commit_action()


func handle_drawing() -> void:
	annotation_primitive_2d.draw_control_position = draw_position


func end_drawing(shape_draw_position: Vector2) -> void:
	if not shape:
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
