class_name DolmenElement
extends LitElement

@export var energy_demo: float = 0.3

func _ready() -> void:
	sprite.play("idle")
	super()

func play_demo() -> void:
	_fade_light(_state_energy() + energy_demo)
	sprite.play("demo")
	await sprite.animation_finished
	sprite.play("idle")
	_fade_light(_state_energy())
