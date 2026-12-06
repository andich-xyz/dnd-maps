class_name ControlsManager
extends CanvasLayer


@onready var mouse_underlight: MouseUnderlight = %MouseUnderlight
@onready var annotation_control: AnnotationControl = %AnnotationControl
@onready var mouse_context: MouseContext = %MouseContext


func _ready() -> void:
	annotation_control.request_mouse_icon.connect(_on_annotation_control_request_mouse_icon)
	mouse_underlight.request_mouse_icon.connect(_on_mouse_underlight_request_mouse_icon)


func _on_annotation_control_request_mouse_icon(icon: Texture2D) -> void:
	if not icon:
		mouse_context.remove_control("annotation_control")
		return
	var texture_rect: TextureRect = create_icon_rect(icon)
	mouse_context.add_control("annotation_control", texture_rect)


func _on_mouse_underlight_request_mouse_icon(icon: Texture2D) -> void:
	if not icon:
		mouse_context.remove_control("mouse_underlight")
		return
	var texture_rect: TextureRect = create_icon_rect(icon)
	mouse_context.add_control("mouse_underlight", texture_rect)


func create_icon_rect(icon: Texture2D) -> TextureRect:
	var texture_rect: TextureRect = TextureRect.new()
	texture_rect.texture = icon
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	texture_rect.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return texture_rect
