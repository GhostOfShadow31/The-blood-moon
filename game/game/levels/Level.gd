class_name Level
extends Node

var level_id: StringName
var rooms: Array[Dictionary]

# Ajouter le niveau à GameData
func _init() -> void:
	assert(false, "Must be implemented")

# Définit la limite d'une caméra dans un niveau
func get_camera_bounds() -> Rect2:
	assert(false, "Must be implemented")
	return Rect2()

# Position d'entrée dans le niveau
func get_spawn_position(_spawn_context: SpawnContext) -> Vector2:
	assert(false, "Must be implemented")
	return Vector2.ZERO

# Position où replacer le joueur après avoir pris des dégâts d'environnement (piques, chute, etc.)
func get_safe_recovery_position(_death_position: Vector2) -> Vector2:
	assert(false, "Must be implemented")
	return Vector2.ZERO

# Récupérer la position centrale de la salle ou rien (null)
func get_room_at(position: Vector2) -> Dictionary:
	for room: Dictionary in rooms:
		if room.bounds.has_point(position):
			return room
	return {}

# Position ou placer le pnj "Death" à partir de la mort du joueur
func get_death_position(_death_position: Vector2) -> Vector2:
	assert(false, "Must be implemented")
	return Vector2.ZERO

# Changer la couleur du CanvaModulate pour,l'apparition du pnj "Death"
func switch_to_death_ambiance(_value: bool) -> void:
	assert(false, "Must be implemented")

# Indique si un pique est présent à la position donnée
func is_spike(_from_position: Vector2) -> bool:
	assert(false, "Must be implemented")
	return false
