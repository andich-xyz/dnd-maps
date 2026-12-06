@tool
class_name AnnotationRectangle2D
extends AnnotationPrimitive2D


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


static func get_icon() -> Texture2D:
	return preload("uid://diqndda05fagi")
