@tool @icon("res://assets/icons/grid_container.res")
class_name Grid
extends Node2D


@export_custom(PROPERTY_HINT_NONE, "suffix:px") var cell_size: float = 32:
	set = set_cell_size
@export var map_size: Vector2i = Vector2i(16, 16):
	set = set_map_size
@export var color: Color = Color.BLACK:
	set = set_color
@export var line_width: float = -1:
	set = set_line_width


func _ready() -> void:
	if not Engine.is_editor_hint():
		add_to_group(&"grid")


func index_to_addres(index: int) -> Vector2i:
	return Vector2i(
		index % map_size.x,
		int(float(index) / map_size.x)
	)


func addres_to_index(addres: Vector2i) -> int:
	return (
		addres.x
		+ addres.y * map_size.x
	)


func is_valid_addres(addres: Vector2i) -> bool:
	return addres.x >= 0 \
	and addres.x < map_size.x \
	and addres. y >= 0 \
	and addres.y < map_size.y


func _draw() -> void:
	for map_x: int in range(map_size.x + 1):
		draw_line(
			Vector2(map_x, 0.0) * cell_size,
			Vector2(map_x, map_size.y) * cell_size,
			color,
			line_width,
			false
			
		)
	for map_y: int in range(map_size.y + 1):
		draw_line(
			Vector2(0.0, map_y) * cell_size,
			Vector2(map_size.x, map_y) * cell_size,
			color,
			line_width,
			false
		)


func set_cell_size(_cell_size: float) -> void:
	cell_size = _cell_size
	queue_redraw()


func set_map_size(_map_size: Vector2i) -> void:
	map_size = _map_size
	queue_redraw()


func set_line_width(_line_width: float) -> void:
	line_width = _line_width
	queue_redraw()


func set_color(_color: Color) -> void:
	color = _color
	queue_redraw()


func position_to_addres_2d(_position: Vector2, _cell_size: float = cell_size) -> Vector2i:
	return GridUtilities.position_to_addres_2d(_position, _cell_size)


func addres_to_position_2d(_addres: Vector2i, _cell_size: float = cell_size) -> Vector2:
	return GridUtilities.addres_to_position_2d(_addres, _cell_size)



func position_to_addres_3d(_position: Vector3, _cell_size: float = cell_size) -> Vector2i:
	return GridUtilities.position_to_addres_3d(_position, _cell_size)


func addres_to_position_3d(_addres: Vector2, _cell_size: float = cell_size) -> Vector3:
	return GridUtilities.addres_to_position_3d(_addres, _cell_size)
