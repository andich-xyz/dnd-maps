@tool
class_name AnnotationCircle2D
extends AnnotationPrimitive2D


func _draw() -> void:
	draw_circle(
		Vector2.ZERO,
		position.distance_to(draw_control_position),
		color,
		false,
		width,
		true if width > 0.0 else false
	)
