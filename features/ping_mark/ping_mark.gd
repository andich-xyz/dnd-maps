class_name PingMark
extends Node2D


@export var ping_radius: float = 100.0
@export var ping_width: float = 10.0
var ping_tween: Tween


func _ready() -> void:
	ping()


func _process(_delta: float) -> void:
	queue_redraw()


func ping() -> void:
	if not is_node_ready():
		await ready
	
	if ping_tween:
		ping_tween.kill()
	ping_tween = get_tree().create_tween()
	
	ping_tween.finished.connect(queue_free)
	
	ping_tween.set_ease(Tween.EASE_OUT)
	ping_tween.set_trans(Tween.TRANS_CUBIC)
	ping_tween.set_parallel()
	var _ping_tweener: PropertyTweener = ping_tween.tween_property(
		self,
		^"ping_radius",
		0.0,
		0.5
	)
	
	var _ping_width_tweener: PropertyTweener = ping_tween.tween_property(
		self,
		^"ping_width",
		0.0,
		0.5
	).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CIRC)


func _draw() -> void:
	if not ping_tween or not ping_tween.is_running():
		return
	
	draw_circle(
		Vector2.ZERO,
		ping_radius / get_viewport_transform().get_scale().length(),
		Color.WHITE,
		false,
		ping_width / get_viewport_transform().get_scale().length(),
		true
	)
