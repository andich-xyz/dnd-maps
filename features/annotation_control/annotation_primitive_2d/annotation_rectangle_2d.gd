@tool
class_name AnnotationRectangle2D
extends AnnotationPrimitive2D


@export var filled: bool = false:
	set = set_filled


func _draw() -> void:
	var rect: Rect2 = Rect2()
	rect.end = draw_control_position - position
	draw_rect(
		rect,
		color,
		false,
		width,
		true if width > 0.0 else false
	)
	if filled:
		draw_rect(
			rect,
			Color(color, 0.1),
			true,
			-1.0,
			true
		)


func set_filled(_filled: bool) -> void:
	filled = _filled
	queue_redraw()


static func get_icon() -> Texture2D:
	return preload("uid://diqndda05fagi")


func construct_shape_2d() -> Shape2D:
	return RectangleShape2D.new()


func update_shape_2d() -> void:
	if not is_node_ready():
		await ready
	var rectangle_shape_2d: RectangleShape2D = shape_2d
	var size: Vector2 = draw_control_position - position
	rectangle_shape_2d.size = size.abs()
	area_2d.position = size / 2.0
	if size.x < 0.0:
		name_label.position.x = size.x


func _build_controls(control: Control) -> Control:
	var filled_button: CheckBox = CheckBox.new()
	filled_button.text = TranslationServer.translate("FILLED")
	filled_button.toggled.connect(_on_filled_button_toggled)
	filled_button.tree_exiting.connect(_on_filled_button_tree_exiting.bind(filled, filled_button))
	control.add_child(filled_button)
	control.move_child(filled_button, control.get_child_count() - 2)
	return control


func _on_filled_button_toggled(toggled_on: bool) -> void:
	filled = toggled_on


func _on_filled_button_tree_exiting(previous_filled: bool, filled_button: CheckBox) -> void:
	if not previous_filled == filled_button.button_pressed:
		undo_redo.create_action("Set fill for %s" % self)
		undo_redo.add_do_property(self, &"filled", filled_button.button_pressed)
		undo_redo.add_undo_property(self, &"filled", previous_filled)
		undo_redo.commit_action()
