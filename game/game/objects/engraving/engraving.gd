extends Interactable

@export var dialogue: DialogueData

func interact() -> void:
	UI.open_dialogue(dialogue)
