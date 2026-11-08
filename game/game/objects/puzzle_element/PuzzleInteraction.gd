class_name PuzzleInteraction
extends Interactable

@onready var element: PuzzleElement = get_parent()
@onready var area: Area2D = $"../Area2D"
@onready var indicator: AnimatedSprite2D = $"../Indicator"

var player: Player = null

func _ready() -> void:
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	show_indicator(false)

func interact() -> void:
	element.activate()
	show_indicator(not element.locked)

func _on_body_entered(body: Node2D) -> void:
	if body is not Player or element.locked: return
	player = body
	player.interactable = self
	show_indicator(true)

func _on_body_exited(body: Node2D) -> void:
	if body is not Player: return
	if player != null and player.interactable == self:
		player.interactable = null
	player = null
	show_indicator(false)

func show_indicator(show: bool = true) -> void:
	if show:
		indicator.visible = true
		indicator.play("default")
	else:
		indicator.visible = false
		indicator.stop()
