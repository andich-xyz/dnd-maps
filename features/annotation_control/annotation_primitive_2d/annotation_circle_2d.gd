@tool
class_name AnnotationCircle2D
extends AnnotationPrimitive2D


@export var filled: bool = false:
	set = set_filled


func _draw() -> void:
	draw_circle(
		Vector2.ZERO,
		(shape_2d as CircleShape2D).radius,
		color,
		false,
		width,
		true if width > 0.0 else false
	)
	if filled:
		draw_circle(
			Vector2.ZERO,
			(shape_2d as CircleShape2D).radius,
			Color(color, 0.1),
			true,
			-1.0,
			true
		)


func set_filled(_filled: bool) -> void:
	filled = _filled
	queue_redraw()


static func get_icon() -> Texture2D:
	return preload("uid://ge16fxyyxguy")


func construct_shape_2d() -> Shape2D:
	return CircleShape2D.new()


func update_shape_2d() -> void:
	if not is_node_ready():
		await ready
	var circle_shape: CircleShape2D = shape_2d
	circle_shape.radius = position.distance_to(draw_control_position)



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
