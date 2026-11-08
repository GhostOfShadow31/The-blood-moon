class_name PuzzleInteraction
extends Interactable

@onready var element: PuzzleElement = get_parent()
@onready var area: Area2D = $"../Area2D"

var player: Player = null

func _ready() -> void:
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

func interact() -> void:
	element.activate()

func _on_body_entered(body: Node2D) -> void:
	if body is not Player or element.locked: return
	player = body
	player.interactable = self

func _on_body_exited(body: Node2D) -> void:
	if body is not Player: return
	if player != null and player.interactable == self:
		player.interactable = null
	player = null
