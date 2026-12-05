class_name Puzzle
extends Node

signal solved(instant: bool)

@export var puzzle_id: String # Unique par enigme

var is_solved: bool = false

func _ready() -> void:
	if GameData.get_state_world(_save_key(), false):
		_restore_solved.call_deferred()
	else:
		_setup()

func _save_key() -> String:
	return "puzzle/" + puzzle_id

func _check() -> void:
	if is_solved or not _evaluate():
		return
	is_solved = true
	GameData.set_world_state(_save_key(), true)
	_on_solved(false)
	print("Énimge ", puzzle_id, " résolue")
	solved.emit(false)

func _restore_solved() -> void:
	is_solved = true
	_on_solved(true)
	solved.emit(true)

# À surcharger
func _setup() -> void:
	pass

func _evaluate() -> bool:
	return false

func _on_solved(_instant: bool) -> void:
	pass
