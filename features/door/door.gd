@tool @icon("res://assets/icons/door.svg")
class_name Door
extends Node2D


@export var opened: bool = false:
	set = set_opened
@onready var area_2d: Area2D = %Area2D
@onready var sprite_2d: Sprite2D = %Sprite2D
@onready var animation_player: AnimationPlayer = %AnimationPlayer


func _ready() -> void:
	area_2d.input_event.connect(_on_area_2d_input_event)


func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		var mouse_button_event: InputEventMouseButton = event
		if mouse_button_event.button_index == MOUSE_BUTTON_LEFT \
			and mouse_button_event.pressed:
				opened = not opened


func set_opened(_opened: bool) -> void:
	if animation_player.is_playing():
		return
	opened = _opened
	if opened:
		open()
	else:
		close()


func open() -> void:
	if animation_player.is_playing():
		return
	animation_player.play(&"open")
	opened = true


func close() -> void:
	if animation_player.is_playing():
		return
	animation_player.play(&"close")
	opened = false
