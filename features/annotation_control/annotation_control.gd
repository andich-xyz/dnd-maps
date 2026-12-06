@icon("res://assets/icons/paint.res")
class_name AnnotationControl
extends Node2D


signal shape_changed(new_shape: GDScript)
signal started_drawing(annotation_primitive_2d: AnnotationPrimitive2D)
signal finished_drawing(annotation_primitive_2d: AnnotationPrimitive2D)
signal aborted_drawing
signal request_mouse_icon(icon: Texture2D)
@export var color: Color = Color.WHITE:
	set = set_color
@export var width: float = -1:
	set = set_width
@export var grid: Grid
var shape: GDScript
var annotation_primitive_2d: AnnotationPrimitive2D
var draw_position: Vector2:
	set = set_draw_position
var drawing: bool = false
var undo_redo: UndoRedo = UndoRedo.new()
var popup_panel: PopupPanel


func _ready() -> void:
	z_index = 1000
	if not grid:
		_get_grid.call_deferred()
	popup_panel = PopupPanel.new()
	popup_panel.size.x = 200
	popup_panel.popup_hide.connect(_on_popup_hide)
	
	var v_box_container: VBoxContainer = VBoxContainer.new()
	v_box_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	v_box_container.child_exiting_tree.connect(_on_popup_panel_v_box_container_child_exiting_tree)
	
	var h_box_container: HBoxContainer = HBoxContainer.new()
	h_box_container.name = "group_controls"
	v_box_container.add_child(h_box_container)
	
	var clear_all_button: Button = Button.new()
	clear_all_button.text = TranslationServer.translate("DELETE_ALL")
	clear_all_button.icon = preload("uid://b0gj3qub1bcbp")
	clear_all_button.pressed.connect(clear)
	h_box_container.add_child(clear_all_button)
	
	popup_panel.add_child(v_box_container)
	get_tree().root.add_child.call_deferred(popup_panel)


func _unhandled_input(event: InputEvent) -> void:
	if not drawing:
		if event.is_action_pressed(&"draw_line"):
			set_active_shape(AnnotationLine2D)
		elif event.is_action_pressed(&"draw_circle"):
			set_active_shape(AnnotationCircle2D)
		elif event.is_action_pressed(&"draw_rectangle"):
			set_active_shape(AnnotationRectangle2D)
		elif event.is_action_pressed(&"ui_cancel") and shape:
			abort_drawing()
	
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
			draw_position = get_world_mouse_position()
			if grid and Input.is_key_pressed(KEY_CTRL):
				draw_position = draw_position.snapped(Vector2(grid.cell_size, grid.cell_size))
	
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


func set_active_shape(new_shape: GDScript) -> void:
	if shape == new_shape:
		abort_drawing()
	else:
		shape = new_shape
	shape_changed.emit(shape)
	var icon: Texture2D
	if shape:
		icon = shape.get_icon()
	request_mouse_icon.emit(icon)


func set_draw_position(_draw_position:  Vector2) -> void:
	draw_position = _draw_position
	queue_redraw()


func set_color(_color: Color) -> void:
	color = _color


func set_width(_width: float) -> void:
	width = _width


func start_drawing(shape_position: Vector2) -> void:
	if not shape:
		return
	drawing = true
	
	annotation_primitive_2d = shape.new()
	annotation_primitive_2d.position = shape_position
	annotation_primitive_2d.draw_control_position = shape_position
	annotation_primitive_2d.color = color
	annotation_primitive_2d.width = width
	annotation_primitive_2d.undo_redo = undo_redo
	
	undo_redo.create_action("Add shape: %s" % annotation_primitive_2d)
	undo_redo.add_do_method(add_child.bind(annotation_primitive_2d))
	undo_redo.add_do_reference(annotation_primitive_2d)
	undo_redo.add_undo_method(remove_child.bind(annotation_primitive_2d))
	undo_redo.commit_action()
	started_drawing.emit(annotation_primitive_2d)


func handle_drawing() -> void:
	annotation_primitive_2d.draw_control_position = draw_position


func end_drawing(shape_draw_position: Vector2) -> void:
	if not shape:
		return
	drawing = false
	annotation_primitive_2d.clicked.connect(_on_annotation_primitive_2d_clicked, CONNECT_APPEND_SOURCE_OBJECT)
	annotation_primitive_2d.draw_control_position = shape_draw_position
	finished_drawing.emit(annotation_primitive_2d)
	annotation_primitive_2d = shape.new()


func abort_drawing() -> void:
	shape = null
	request_mouse_icon.emit(null)
	queue_redraw()
	
	if drawing:
		drawing = false
		undo_redo.undo()
	
	aborted_drawing.emit()


func get_world_mouse_position() -> Vector2:
	if not is_instance_valid(get_viewport()):
		return Vector2.ZERO
	return get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_mouse_position()


func clear() -> void:
	undo_redo.create_action("Clear annotations")
	for child: Node in get_children():
		undo_redo.add_do_method(remove_child.bind(child))
		undo_redo.add_undo_reference(child)
		undo_redo.add_undo_method(add_child.bind(child))
	undo_redo.commit_action()
	clear_popup_panel()


func _on_annotation_primitive_2d_clicked(clicked_primitive: AnnotationPrimitive2D) -> void:
	abort_drawing()
	popup_panel.position = get_viewport().get_mouse_position()
	var v_box_container: VBoxContainer = popup_panel.get_child(0)
	
	popup_panel.size = Vector2.ZERO
	
	var h_separator: HSeparator
	if popup_panel.visible:
		h_separator = HSeparator.new()
		v_box_container.add_child(h_separator)
	
	var control: Control = clicked_primitive.build_controls(Vector2(0.0, 32.0))
	v_box_container.add_child(control)
	clicked_primitive.tree_exiting.connect(control.queue_free)
	if h_separator:
		control.tree_exiting.connect(h_separator.queue_free)
	control.tree_exited.connect(func() -> void:
		if not popup_panel.get_child(0).get_child_count() > 1:
			popup_panel.hide()
	)
	popup_panel.show()


func _on_popup_hide() -> void:
	var color_picker_visible: bool
	for child: Node in get_tree().get_nodes_in_group(&"annotation_color_picker_button"):
		if child is ColorPickerButton:
			var color_picker_button: ColorPickerButton = child
			if color_picker_button.get_popup().visible:
				color_picker_visible = true
				break
	
	if color_picker_visible:
		popup_panel.show.call_deferred()
		return
	
	clear_popup_panel()


func clear_popup_panel() -> void:
	for child: Node in popup_panel.get_child(0).get_children():
		if child is HBoxContainer and child.name == "group_controls":
			continue
		child.queue_free()
	popup_panel.hide()


func _on_color_picker_button_color_changed(picker_color: Color, annotataion_pimitive: AnnotationPrimitive2D) -> void:
	annotataion_pimitive.color = picker_color


func _on_width_spin_box_value_changed(value: float, annotation_primitive: AnnotationPrimitive2D) -> void:
	if value <= 0:
		annotation_primitive.width = -1.0
		return
	annotation_primitive.width = value


func _on_name_line_edit_text_changed(text: String, annotation_primitive: AnnotationPrimitive2D) -> void:
	annotation_primitive.annotation_name = text


func _on_popup_panel_v_box_container_child_exiting_tree(child: Node) -> void:
	if child.get_parent().get_child_count() == 1:
		popup_panel.hide()


func _get_grid() -> void:
	grid = get_tree().get_first_node_in_group(&"grid")
