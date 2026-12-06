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
