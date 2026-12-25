extends CanvasLayer

enum CurrentPanel { NONE, JOURNAL, MAP, DIALOG }
var current: CurrentPanel = CurrentPanel.NONE

@onready var journal: Control = $Journal
@onready var feedback: Control = $Feedback
@onready var map: Control = $Map
@onready var dialog: Dialog = $Dialog

var player: Player = null

# Ouvre ou ferme le journal et la carte selon les entrées
func _unhandled_input(event: InputEvent) -> void:
	if player == null: return
	if event.is_action_pressed("ui_journal"): toggle_journal()
	elif event.is_action_pressed("ui_map"): toggle_map()

# Initialise la map avec le joueur et le niveau dans lequel il est présent
func initialize(p: Player, l: Level) -> void:
	player = p
	map.initialize(p, l)

# Détermine si le journal doit être affiché ou non
func toggle_journal() -> void:
	if current == CurrentPanel.JOURNAL: _close()
	elif current == CurrentPanel.NONE: _open(CurrentPanel.JOURNAL)

# Détermine si la carte doit être affichée ou non
func toggle_map() -> void:
	if current == CurrentPanel.MAP: _close()
	elif current == CurrentPanel.NONE: _open(CurrentPanel.MAP)

# Consomme unn objet consommable et renvoie un tableau des effets
func consume(item: Item) -> Array[ItemEffect]:
	return journal.consume(item)

# Affiche un feedback lors de la récupération d'un objet
func get_feedback(items: Dictionary) -> void:
	feedback.show_loot(items)

# Découvrir une salle sur la carte
func discover_room(room_id: int) -> void:
	map.discover_room(room_id)

# Ouvrir le dialogue
func open_dialogue(dialogue: DialogueData) -> void:
	if current == CurrentPanel.DIALOG: return
	if current != CurrentPanel.NONE: _close()
	current = CurrentPanel.DIALOG
	player.is_ui_open = true
	dialog.start(dialogue)
	await dialog.finished
	await get_tree().physics_frame
	await get_tree().physics_frame
	current = CurrentPanel.NONE
	player.is_ui_open = false

func _open(panel: CurrentPanel) -> void:
	current = panel
	player.is_ui_open = true
	match current:
		CurrentPanel.JOURNAL: journal.set_active(true)
		CurrentPanel.MAP: map.set_active(true)

func _close() -> void:
	match current:
		CurrentPanel.JOURNAL: journal.set_active(false)
		CurrentPanel.MAP: map.set_active(false)
	current = CurrentPanel.NONE
	player.is_ui_open = false
