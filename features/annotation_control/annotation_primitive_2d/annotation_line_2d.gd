@tool
class_name AnnotationLine2D
extends AnnotationPrimitive2D


const COLLISION_SIZE: float = 20.0


func _draw() -> void:
	draw_line(
		Vector2.ZERO,
		draw_control_position - position,
		color,
		width,
		true if width > 0.0 else false
	)


static func get_icon() -> Texture2D:
	return preload("uid://rymg6xemed65")


func construct_shape_2d() -> Shape2D:
	return RectangleShape2D.new()


func update_shape_2d() -> void:
	if not is_node_ready():
		await ready
	var rectangle_shape_2d: RectangleShape2D = shape_2d
	rectangle_shape_2d.size = Vector2(
		(draw_control_position - position).length(),
		COLLISION_SIZE
	)
	area_2d.look_at(draw_control_position)
	var collision_shape_2d: CollisionShape2D = area_2d.get_child(0)
	collision_shape_2d.position.x = rectangle_shape_2d.size.x / 2.0
