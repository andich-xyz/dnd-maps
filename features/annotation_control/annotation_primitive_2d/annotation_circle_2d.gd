@tool
class_name AnnotationCircle2D
extends AnnotationPrimitive2D


func _draw() -> void:
	draw_circle(
		Vector2.ZERO,
		(shape_2d as CircleShape2D).radius,
		color,
		false,
		width,
		true if width > 0.0 else false
	)


static func get_icon() -> Texture2D:
	return preload("uid://ge16fxyyxguy")


func construct_shape_2d() -> Shape2D:
	return CircleShape2D.new()


func update_shape_2d() -> void:
	if not is_node_ready():
		await ready
	var circle_shape: CircleShape2D = shape_2d
	circle_shape.radius = position.distance_to(draw_control_position)
	
