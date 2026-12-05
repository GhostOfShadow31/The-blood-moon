class_name Dialog
extends Control

signal finished

@onready var label: Label = %Label

var keys: Array[String] = []
var index: int = 0
var accepting: bool = false

func _ready() -> void:
	TranslationServer.set_locale("en")
	hide()

func start(dialogue: DialogueData) -> void:
	keys = dialogue.lines
	index = 0
	accepting = false
	show()
	_show_line()
	await get_tree().process_frame
	accepting = true

func _unhandled_input(event: InputEvent) -> void:
	if not visible or not accepting: return
	if event.is_action_pressed("ui_interact"):
		get_viewport().set_input_as_handled()
		_next()

func _show_line() -> void:
	print(keys)
	print(tr(keys[index]))
	print("--")
	label.text = tr(keys[index])

func _next() -> void:
	index += 1
	if index >= keys.size():
		hide()
		accepting = false
		finished.emit()
	else:
		_show_line()
