class_name DolmenElement
extends PuzzleElement

@export var energy_off: float = 0.0
@export var energy_on: float = 1.5
@export var energy_demo: float = 0.3
@export var fade_time: float = 0.25

@onready var light: PointLight2D = $PointLight2D

func _ready() -> void:
	light.energy = energy_off
	sprite.play("idle")
	super()

func _apply_state() -> void:
	_fade_light(_state_energy())

func _state_energy() -> float:
	return energy_on if state > 0 else energy_off

func _fade_light(target: float) -> void:
	create_tween().tween_property(light, "energy", target, fade_time)

func play_demo() -> void:
	_fade_light(_state_energy() + energy_demo)
	sprite.play("demo")
	await sprite.animation_finished
	sprite.play("idle")
	_fade_light(_state_energy())
