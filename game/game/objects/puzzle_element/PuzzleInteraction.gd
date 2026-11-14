class_name PuzzleInteraction
extends Interactable

@onready var element: PuzzleElement = get_parent()

func interact() -> void:
	element.activate()
