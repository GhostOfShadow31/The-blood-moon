class_name PuzzleSequence
extends Puzzle

@export var elements: Array[PuzzleElement] = [] # Dans l'ordre attendu

var progress: int = 0

func _setup() -> void:
	for e in elements:
		e.state_changed.connect(_on_element_changed)

func _on_element_changed(element: PuzzleElement) -> void:
	if element.state == 0: # reset
		return
	
	if element == elements[progress]:
		element.locked = true # État irréversible
		progress += 1
		_check()
	else:
		_reset_all()

func _evaluate() -> bool:
	return progress == elements.size()

func _reset_all() -> void:
	progress = 0
	for e in elements:
		e.locked = false
		e.reset()

func _on_solved(_instant: bool) -> void:
	for e in elements:
		e.set_state(1)
		e.locked = true
