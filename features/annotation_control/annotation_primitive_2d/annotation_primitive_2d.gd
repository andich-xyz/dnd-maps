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
var undo_redo: UndoRedo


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
	color_picker_button.popup_closed.connect(_on_color_picker_button_color_popup_closed.bind(color, color_picker_button))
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
	width_spin_box.tree_exiting.connect(_on_width_spin_box_tree_exiting.bind(width, width_spin_box))
	v_box_container.add_child(width_spin_box)
	
	var name_line_edit: LineEdit = LineEdit.new()
	name_line_edit.text = annotation_name
	name_line_edit.placeholder_text = TranslationServer.translate("NAME")
	name_line_edit.custom_minimum_size.y = size.y
	name_line_edit.text_changed.connect(_on_name_line_edit_text_changed)
	name_line_edit.tree_exiting.connect(_on_name_line_edit_tree_exiting.bind(annotation_name, name_line_edit))
	v_box_container.add_child(name_line_edit)
	
	var h_box_container: HBoxContainer = HBoxContainer.new()
	
	var delete_button: Button = Button.new()
	delete_button.icon = preload("uid://b3qg0f6nul81f")
	delete_button.pressed.connect(_on_delete_button_pressed)
	h_box_container.add_child(delete_button)
	
	v_box_container.add_child(h_box_container)
	
	v_box_container = _build_controls(v_box_container)
	return v_box_container


func _build_controls(control: Control) -> Control:
	return control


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


func _on_delete_button_pressed() -> void:
	queue_free()


func _on_color_picker_button_color_popup_closed(previous_color: Color, color_picker_button: ColorPickerButton) -> void:
	if not previous_color == color_picker_button.color:
		undo_redo.create_action("Set color for %s" % self)
		undo_redo.add_do_property(self, &"color", color_picker_button.color)
		undo_redo.add_undo_property(self, &"color", previous_color)
		undo_redo.commit_action()


func _on_width_spin_box_tree_exiting(previous_width: float, width_spin_box: SpinBox) -> void:
	if not previous_width == width_spin_box.value:
		undo_redo.create_action("Set width for %s" % self)
		undo_redo.add_do_property(self, &"width", width_spin_box.value)
		undo_redo.add_undo_property(self, &"width", previous_width)
		undo_redo.commit_action()


func _on_name_line_edit_tree_exiting(previous_annotation_name: String, name_line_edit: LineEdit) -> void:
	if not previous_annotation_name == name_line_edit.text:
		undo_redo.create_action("Set annotation_name for %s" % self)
		undo_redo.add_do_property(self, &"annotation_name", name_line_edit.text)
		undo_redo.add_undo_property(self, &"annotation_name", previous_annotation_name)
		undo_redo.commit_action()
		
