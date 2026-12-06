@abstract @tool
class_name AnnotationPrimitive2D
extends Node2D


signal clicked
const NAME_LABEL_SETTINGS: LabelSettings = preload("uid://b08baekcnfgn7")
@export var draw_control_position: Vector2:
	set = set_draw_control_position
@export var color: Color = Color.WHITE:
	set = set_color
@export var width: float = -1:
	set = set_width
@export var annotation_name: String:
	set = set_annotation_name
var area_2d: Area2D
var shape_2d: Shape2D
var name_label: Label


func _ready() -> void:
	area_2d = Area2D.new()
	area_2d.collision_layer = 8
	area_2d.collision_mask = 8
	area_2d.monitoring = false
	area_2d.input_event.connect(_on_area_2d_input_event)
	
	var collision_shape_2d: CollisionShape2D = CollisionShape2D.new()
	shape_2d = construct_shape_2d()
	collision_shape_2d.shape = shape_2d
	
	area_2d.add_child(collision_shape_2d)
	add_child(area_2d)
	
	name_label = Label.new()
	name_label.text = annotation_name
	name_label.label_settings = NAME_LABEL_SETTINGS
	name_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	add_child(name_label)


@abstract func _draw() -> void


@abstract func construct_shape_2d() -> Shape2D


@abstract func update_shape_2d() -> void


func build_controls(size: Vector2) -> Control:
	var v_box_container: VBoxContainer = VBoxContainer.new()
	v_box_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	var texture_rect: TextureRect = TextureRect.new()
	texture_rect.texture = get_icon()
	texture_rect.custom_minimum_size.y = size.y
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	v_box_container.add_child(texture_rect)
	
	var color_picker_button: ColorPickerButton = ColorPickerButton.new()
	color_picker_button.color = color
	color_picker_button.add_to_group(&"annotation_color_picker_button")
	color_picker_button.custom_minimum_size.y = size.y
	color_picker_button.color_changed.connect(_on_color_picker_button_color_changed)
	v_box_container.add_child(color_picker_button)
	
	var width_spin_box: SpinBox = SpinBox.new()
	width_spin_box.min_value = -1.0
	width_spin_box.step = 0.1
	width_spin_box.max_value = 10.0
	width_spin_box.allow_greater = true
	width_spin_box.allow_lesser = false
	width_spin_box.value = width
	width_spin_box.custom_minimum_size.y = size.y
	width_spin_box.value_changed.connect(_on_width_spin_box_value_changed)
	v_box_container.add_child(width_spin_box)
	
	var name_line_edit: LineEdit = LineEdit.new()
	name_line_edit.text = annotation_name
	name_line_edit.placeholder_text = TranslationServer.translate("NAME")
	name_line_edit.custom_minimum_size.y = size.y
	name_line_edit.text_changed.connect(_on_name_line_edit_text_changed)
	v_box_container.add_child(name_line_edit)
	
	return v_box_container


static func get_icon() -> Texture2D:
	return


func set_draw_control_position(_draw_control_position:  Vector2) -> void:
	draw_control_position = _draw_control_position
	update_shape_2d()
	queue_redraw()


func set_color(_color: Color) -> void:
	color = _color
	queue_redraw()


func set_width(_width: float) -> void:
	width = _width
	queue_redraw()


func set_annotation_name(_annotation_name:  String) -> void:
	annotation_name = _annotation_name
	name_label.text = annotation_name


func _on_area_2d_input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		var mouse_button_event: InputEventMouseButton = event
		if mouse_button_event.button_index == MOUSE_BUTTON_RIGHT \
			and mouse_button_event.pressed:
			clicked.emit()


func _on_color_picker_button_color_changed(picker_color: Color) -> void:
	color = picker_color


func _on_width_spin_box_value_changed(value: float) -> void:
	if value <= 0:
		width = -1.0
		return
	width = value


func _on_name_line_edit_text_changed(text: String) -> void:
	annotation_name = text
