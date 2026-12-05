class_name DolmenElement
extends PuzzleElement

@export var energy_off: float = 0.0
@export var energy_on: float = 0.1
@export var fade_time: float = 0.25

@onready var light: PointLight2D = $PointLight2D

func _ready() -> void:
	super()
	sprite.play("default")

func _apply_state() -> void:
	var target: float = energy_on if state > 0 else energy_off
	var tween: Tween = create_tween()
	tween.tween_property(light, "energy", target, fade_time)
