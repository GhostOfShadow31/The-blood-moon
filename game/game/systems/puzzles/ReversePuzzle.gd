class_name ReversePuzzle
extends Puzzle

enum Phase { IDLE, BUSY, INPUT }

@export var elements: Array[DolmenElement] = []
@export var round_size: Array[int] = [3, 3, 4]
@export var step_time: float = 0.6

var phase: Phase = Phase.IDLE
var round_index: int = 0
var expected: Array = []
var progress: int = 0

func _setup() -> void:
	for e in elements:
		e.state_changed.connect(_on_element_changed)

func _on_element_changed(element: PuzzleElement) -> void:
	if element.state == 0: return
	match phase:
		Phase.IDLE:
			element.reset()
			_start_demo()
		Phase.INPUT:
			_on_answer(element)

func _start_demo() -> void:
	phase = Phase.BUSY
	_lock_all(true)
	
	var pool: Array = elements.duplicate()
	pool.shuffle()
	var sequence: Array = pool.slice(0, round_size[round_index])
	
	await get_tree().create_timer(step_time).timeout
	for e in sequence:
		await e.play_demo()
		await get_tree().create_timer(step_time * 0.5).timeout
	
	expected = sequence.duplicate()
	expected.reverse() # Mwahahah
	progress = 0
	_lock_all(false)
	phase = Phase.INPUT

func _on_answer(element: PuzzleElement) -> void:
	if element != expected[progress]:
		_fail()
		return
	element.locked = true
	progress += 1
	if progress == expected.size():
		_round_won()

func _fail() -> void:
	phase = Phase.BUSY
	await get_tree().create_timer(0.5).timeout
	_reset_all()
	phase = Phase.IDLE

func _round_won() -> void:
	phase = Phase.BUSY
	await get_tree().create_timer(0.8).timeout
	round_index += 1
	if round_index >= round_size.size(): _check()
	else:
		_reset_all()
		phase = Phase.IDLE

func _evaluate() -> bool:
	return round_index >= round_size.size()

func _on_solved(_instant: bool) -> void:
	for e in elements:
		e.set_state(1)
		e.locked = true

func _lock_all(value: bool) -> void:
	for e in elements:
		e.locked = value

func _reset_all() -> void:
	for e in elements:
		e.locked = false
		e.reset()
