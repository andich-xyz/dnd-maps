@tool
class_name Braizer
extends Node2D


@export var lit: bool = true:
	set = set_lit
@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var glow: Sprite2D = %Glow
@onready var gpu_particles_2d: GPUParticles2D = %GPUParticles2D
@onready var fire: AnimatedSprite2D = %Fire
@onready var point_light_2d_2: PointLight2D = %PointLight2D2
@onready var area_2d: Area2D = %Area2D


func _ready() -> void:
	fire.play()
	if not lit:
		_hide_lights()
		animation_player.stop()
	
	area_2d.input_event.connect(_on_area_2d_input_event)


func set_lit(_lit: bool) -> void:
	if lit == _lit:
			return
	lit = _lit
	_update_lit_state()


func turn_on() -> void:
	lit = true


func turn_off() -> void:
	lit = false


func _update_lit_state() -> void:
	if not is_node_ready():
		if lit:
			await ready
		else:
			return
	
	if lit:
		animation_player.play("turn_on")
	else:
		#if Engine.is_editor_hint():
			#_hide_lights()
		#else:
		animation_player.play("turn_off")


func _hide_lights() -> void:
	glow.hide()
	gpu_particles_2d.hide()
	fire.hide()
	point_light_2d_2.hide()


func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		var mouse_button_event: InputEventMouseButton = event
		if mouse_button_event.button_index == MOUSE_BUTTON_LEFT \
			and mouse_button_event.pressed:
			lit = not lit
