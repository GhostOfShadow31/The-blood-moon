class_name Interactable
extends Node

@export var area: Area2D
@export var indicator: AnimatedSprite2D # Optionnel

var player: Player = null

func _ready() -> void:
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	_show_indicator(false)

# À implémenter
func interact() -> void:
	assert(false, "Must be implemented")

# À surcharger si l'interaction peut être désactivée 
func can_interact() -> bool:
	return true

func _on_body_entered(body: Node2D) -> void:
	if body is not Player or not can_interact(): return
	player = body
	player.interactable = self
	_show_indicator(true)

func _on_body_exited(body: Node2D) -> void:
	if body is not Player: return
	if player != null and player.interactable == self:
		player.interactable = null
	player = null
	_show_indicator(false)

func _show_indicator(visible: bool) -> void:
	if indicator == null: return
	indicator.visible = visible
	if visible:
		indicator.play("idle")
	else:
		indicator.stop()
