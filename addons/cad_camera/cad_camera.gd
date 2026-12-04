@tool
@icon("video_camera.svg")
class_name CADCamera
extends Node2D
## CAD-like camera that manipulates the [member Viewport.canvas_transform] of [member viewport].


const SCALE_STEP: Vector2 = Vector2(1.1, 1.1)
signal zoom_changed ## Emitted when viewport transform is scaled.
@export var viewport: Viewport


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if not viewport:
		viewport = get_viewport()
	zoom_changed.connect(_on_zoom_changed)
	viewport.canvas_transform.origin = -position + get_viewport_rect().size / 2


func _input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	# pan
	if event is InputEventMouseMotion:
		var mouse_motion_event: InputEventMouseMotion = event
		if mouse_motion_event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			viewport.canvas_transform = viewport.canvas_transform.translated(mouse_motion_event.relative)
	# zoom
	if event is InputEventMouseButton and event.is_pressed():
		var mouse_button_event: InputEventMouseButton = event
		if mouse_button_event.button_index != MOUSE_BUTTON_WHEEL_DOWN and mouse_button_event.button_index != MOUSE_BUTTON_WHEEL_UP:
			return
		viewport.canvas_transform = viewport.canvas_transform.translated(-viewport.get_mouse_position())
		if mouse_button_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			viewport.canvas_transform = viewport.canvas_transform.scaled(Vector2.ONE / SCALE_STEP)
		elif mouse_button_event.button_index == MOUSE_BUTTON_WHEEL_UP:
			viewport.canvas_transform = viewport.canvas_transform.scaled(SCALE_STEP)
		viewport.canvas_transform = viewport.canvas_transform.translated(viewport.get_mouse_position())
		zoom_changed.emit()


func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var viewport_size: Vector2 = Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)
	var viewport_rect: Rect2 = Rect2(Vector2.ZERO, viewport_size)
	viewport_rect.position -= viewport_rect.size / 2
	draw_rect(
		viewport_rect,
		Color.BLUE_VIOLET,
		false,
	)


func _on_zoom_changed() -> void:
	get_tree().call_group(&"upadate_on_viewport_zoom", &"_on_viewport_zoom_changed")


func get_world_mouse_position() -> Vector2:
	if not is_instance_valid(viewport):
		return Vector2.ZERO
	return viewport.get_canvas_transform().affine_inverse() * viewport.get_mouse_position()
