class_name ControlsManager
extends CanvasLayer


@onready var mouse_underlight: MouseUnderlight = %MouseUnderlight
@onready var annotation_control: AnnotationControl = %AnnotationControl
@onready var mouse_context: MouseContext = %MouseContext
@onready var ui_canvas_layer: CanvasLayer = %UiCanvasLayer

@onready var annotation_button_line: Button = %AnnotationButtonLine
@onready var annotation_button_circle: Button = %AnnotationButtonCircle
@onready var annotation_button_rectangle: Button = %AnnotationButtonRectangle
@onready var annotation_color_picker_button: ColorPickerButton = %AnnotationColorPickerButton
@onready var annotation_width_spin_box: SpinBox = %AnnotationWidthSpinBox


func _ready() -> void:
	annotation_control.request_mouse_icon.connect(_on_annotation_control_request_mouse_icon)
	mouse_underlight.request_mouse_icon.connect(_on_mouse_underlight_request_mouse_icon)
	
	annotation_button_line.pressed.connect(annotation_control.set_active_shape.bind(AnnotationLine2D))
	annotation_button_circle.pressed.connect(annotation_control.set_active_shape.bind(AnnotationCircle2D))
	annotation_button_rectangle.pressed.connect(annotation_control.set_active_shape.bind(AnnotationRectangle2D))
	annotation_control.shape_changed.connect(_on_annotation_control_shape_changed)
	annotation_control.aborted_drawing.connect(unpress_annotation_control_center_buttons)
	
	annotation_control.color = annotation_color_picker_button.color
	annotation_color_picker_button.color_changed.connect(annotation_control.set_color)
	annotation_control.width = annotation_width_spin_box.value
	annotation_width_spin_box.value_changed.connect(annotation_control.set_width)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"hide_ui"):
		ui_canvas_layer.visible = not ui_canvas_layer.visible


func _on_annotation_control_shape_changed(new_shape: GDScript) -> void:
	match new_shape:
		AnnotationLine2D:
			annotation_button_line.button_pressed = true
		AnnotationCircle2D:
			annotation_button_circle.button_pressed = true
		AnnotationRectangle2D:
			annotation_button_rectangle.button_pressed = true
		_:
			unpress_annotation_control_center_buttons()


func unpress_annotation_control_center_buttons() -> void:
	var pressed_button: BaseButton = annotation_button_line.button_group.get_pressed_button()
	if pressed_button:
		pressed_button.button_pressed = false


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
