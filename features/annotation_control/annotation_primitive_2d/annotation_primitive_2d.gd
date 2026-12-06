@abstract @tool
class_name AnnotationPrimitive2D
extends Node2D


@export var draw_control_position: Vector2:
	set = set_draw_control_position
@export var color: Color = Color.WHITE:
	set = set_color
@export var width: float = -1:
	set = set_width


@abstract func _draw() -> void


static func get_icon() -> Texture2D:
	return


func set_draw_control_position(_draw_control_position:  Vector2) -> void:
	draw_control_position = _draw_control_position
	queue_redraw()


func set_color(_color: Color) -> void:
	color = _color
	queue_redraw()


func set_width(_width: float) -> void:
	width = _width
	queue_redraw()
