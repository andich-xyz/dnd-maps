@tool @icon("res://assets/icons/fire.svg")
class_name Braizer
extends Node2D


@export var lit: bool = true:
	set = set_lit
@export_range(0.0, 16.0, 0.01) var energy: float = 1.0:
	set = set_energy
@export var amplitude: float = 0.1:
	set = set_amplitude
@export_range(0.001, 5.0, 0.001) var frequency: float = 0.01:
	set = set_frequency
@onready var animation_player: AnimationPlayer = %AnimationPlayer
@onready var glow: Sprite2D = %Glow
@onready var gpu_particles_2d: GPUParticles2D = %GPUParticles2D
@onready var fire: AnimatedSprite2D = %Fire
@onready var flickering_light_2d: FlickeringLight2D = %FlickeringLight2D
@onready var area_2d: Area2D = %Area2D


func _ready() -> void:
	fire.play()
	if not lit:
		_hide_lights()
		animation_player.stop()
	
	area_2d.input_event.connect(_on_area_2d_input_event)
	flickering_light_2d.base_energy = energy
	flickering_light_2d.amplitude = amplitude
	flickering_light_2d.frequency = frequency


func set_lit(_lit: bool) -> void:
	if lit == _lit:
			return
	lit = _lit
	_update_lit_state()


func set_energy(_energy:  float) -> void:
	energy = _energy
	if is_instance_valid(flickering_light_2d):
		flickering_light_2d.base_energy = energy


func set_amplitude(_amplitude: float) -> void:
	amplitude = _amplitude
	if is_instance_valid(flickering_light_2d):
		flickering_light_2d.amplitude = amplitude


func set_frequency(_frequency: float) -> void:
	frequency = _frequency
	if is_instance_valid(flickering_light_2d):
		flickering_light_2d.frequency = frequency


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
	flickering_light_2d.hide()


func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		var mouse_button_event: InputEventMouseButton = event
		if mouse_button_event.button_index == MOUSE_BUTTON_LEFT \
			and mouse_button_event.pressed:
			lit = not lit
