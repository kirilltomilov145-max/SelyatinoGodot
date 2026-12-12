class_name SelyatinoStreetLamp
extends Node3D

@export var base_energy: float = 3.2
@export var light_color: Color = Color(1.0, 0.72, 0.36)
@export var b_flicker: bool = false

var _flicker_timer: float = 0.0
@onready var light: OmniLight3D = get_node_or_null("OmniLight3D")


func _ready() -> void:
	if not light:
		light = OmniLight3D.new()
		light.name = "OmniLight3D"
		light.position = Vector3(0.0, 5.85, -1.15)
		light.omni_range = 16.0
		light.omni_attenuation = 1.3
		light.light_color = light_color
		light.light_energy = base_energy
		light.shadow_enabled = false
		add_child(light)
	else:
		light.light_color = light_color
		light.light_energy = base_energy


func _process(delta: float) -> void:
	if not b_flicker or not light:
		return

	_flicker_timer += delta
	if _flicker_timer >= 0.08:
		_flicker_timer = 0.0
		var r := randf()
		if r < 0.08:
			light.light_energy = base_energy * 0.15
		elif r < 0.20:
			light.light_energy = base_energy * 0.75
		else:
			light.light_energy = base_energy
