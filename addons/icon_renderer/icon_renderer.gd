@tool
class_name IconRenderer
extends Node2D


@export_tool_button("Render") var tool_render: Callable = render
@export var file_name: String
@export var texture_size: Vector2i = Vector2i(16, 16):
	set = set_texture_size
@export var render_texture_filter: Viewport.DefaultCanvasItemTextureFilter = Viewport.DefaultCanvasItemTextureFilter.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
var rendering: bool = false


func render() -> void:
	rendering = true
	DisplayServer.cursor_set_shape(DisplayServer.CURSOR_BUSY)
	
	var _sub_viewport: SubViewport = SubViewport.new()
	_sub_viewport.size = texture_size
	_sub_viewport.transparent_bg = true
	_sub_viewport.canvas_item_default_texture_filter = render_texture_filter
	_sub_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	
	var camera_2d: Camera2D = Camera2D.new()
	camera_2d.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	camera_2d.editor_draw_limits = false
	camera_2d.editor_draw_screen = false
	camera_2d.editor_draw_drag_margin = false
	_sub_viewport.add_child(camera_2d)
	
	for child: Node in get_children():
		child = child.duplicate()
		_sub_viewport.add_child(child)
	
	add_child(_sub_viewport)
	
	if not EditorInterface.get_edited_scene_root():
		return
	
	var current_scene_path: String = EditorInterface.get_edited_scene_root().scene_file_path
	var save_file_name: String = file_name
	if not save_file_name:
		save_file_name = current_scene_path.get_file().get_basename()
	var texture_save_path: String = current_scene_path.get_base_dir().path_join(save_file_name) + ".png"
	
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var texture: Image = _sub_viewport.get_texture().get_image()
	texture.save_png(texture_save_path)
	_sub_viewport.queue_free()
	
	DisplayServer.cursor_set_shape(DisplayServer.CURSOR_ARROW)
	
	var file_system: EditorFileSystem = EditorInterface.get_resource_filesystem()
	if not file_system.is_scanning():
		file_system.scan()
	await file_system.get_tree().process_frame
	if not file_system.is_importing():
		file_system.reimport_files([texture_save_path])
	
	rendering = false


func set_texture_size(_texture_size: Vector2i) -> void:
	texture_size = _texture_size
	queue_redraw()


func _draw() -> void:
	if rendering:
		return
	draw_rect(
		Rect2(Vector2.ZERO, texture_size),
		Color(Color.YELLOW, 0.3),
		false,
		-1,
		false
	)
