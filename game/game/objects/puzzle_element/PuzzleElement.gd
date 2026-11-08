class_name PuzzleElement
extends Node2D

signal state_changed(element: PuzzleElement)

@export var state_count: int = 2
@export var initial_state: int = 0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var state: int = 0
var locked: bool = false

func _ready() -> void:
	state = initial_state
	_apply_state()

func activate() -> void:
	if locked: return
	set_state(state + 1)

func set_state(value: int) -> void:
	value = posmod(value, state_count)
	if value == state: return
	state = value
	_apply_state()
	state_changed.emit(self)

func _apply_state() -> void:
	sprite.play("state_%d" % state)

func reset() -> void:
	locked = false
	set_state(0)
	_apply_state()
