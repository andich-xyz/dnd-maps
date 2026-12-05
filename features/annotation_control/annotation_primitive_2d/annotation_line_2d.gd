@tool
class_name AnnotationLine2D
extends AnnotationPrimitive2D


func _draw() -> void:
	draw_line(
		Vector2.ZERO,
		draw_control_position - position,
		color,
		width,
		true if width > 0.0 else false
	)
