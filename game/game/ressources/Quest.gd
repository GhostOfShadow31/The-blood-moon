class_name Quest
extends GameResource

enum State {
	TRACKED,
	COMPLETED,
	IN_PROGRESS
}

@export var title: String
@export_multiline var description: String

@export var clues: Array[QuestClue] = []
var clues_bool:
	get:
		var arr: Array[bool] = []
		for clue in clues:
			arr.append(false)
		return arr
