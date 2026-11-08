class_name CrystalElement
extends PuzzleElement

enum Shape { WHOLE, CRACKED, BROKEN, SHARD }

@export var shape: Shape = Shape.WHOLE
@export var energy_off: float = 0.3
@export var energy_on: float = 1.5
@export var fade_time: float = 0.25

@onready var light: PointLight2D = $PointLight2D

func _ready() -> void:
	sprite.play(Shape.keys()[shape].to_lower())
	light.energy = energy_off
	super()

func _apply_state() -> void:
	var target: float = energy_on if state > 0 else energy_off
	var tween: Tween = create_tween()
	tween.tween_property(light, "energy", target, fade_time)
