@tool
class_name FlickeringLight2D
extends PointLight2D


@export_range(0.0, 16.0, 0.01) var base_energy: float = 1.0
@export var amplitude: float = 0.1
@export_range(0.001, 5.0, 0.001) var frequency: float = 0.01:
	set = set_frequency
var noise: FastNoiseLite
var noise_position: float


func _ready() -> void:
	noise = FastNoiseLite.new()
	noise.frequency = frequency


func _process(delta: float) -> void:
	var energy_delta: float = noise.get_noise_1d(noise_position) * amplitude
	energy = maxf(0.0, base_energy + energy_delta)
	noise_position += delta


func set_frequency(_frequency: float) -> void:
	frequency = _frequency
	if not noise:
		return
	noise.frequency = frequency


func _validate_property(property: Dictionary) -> void:
	if property[&"name"] == &"energy":
		property[&"usage"] = PROPERTY_USAGE_NO_EDITOR
