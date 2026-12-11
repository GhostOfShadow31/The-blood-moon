class_name Game_data
extends Node

var data: Dictionary = {
	"global": {},
	"journal": {
		"consumables": {}, "collectibles": {}, "quests": {},
		"bestiary": {}, "abilities": {}
	},
	"levels": {}
}

var current_level: String = ""

func show_all() -> void:
	print("--- GameData ---")
	print(data)
	print("-----")

# Ajouter un niveau
func set_current_level(level: String) -> void:
	print("called with: '%s'" % level)
	current_level = level
	if not data["levels"].has(level):
		data["levels"][level] = {"state": {}, "rooms": [], "markers": []}

# -- GLOBAL --
func set_global(key: String, value: Variant) -> void:
	data["global"][key] = value

func get_global(key: String, default_value: Variant = null) -> Variant:
	return data["global"].get(key, default_value)

# -- LEVELS --
func _level(level: String) -> String:
	var result: String = level if level != "" else current_level
	assert(data["levels"].has(result), "Niveau inconnu ou non défini : '%s" % result)
	return result

func set_level_state(key: String, value: Variant, level: String = "") -> void:
	data["levels"][_level(level)]["state"][key] = value

func get_level_state(key: String, default_value: Variant = null, level: String = "") -> Variant:
	return data["levels"][_level(level)]["state"].get(key, default_value)

func set_level_room(room_id: int, level: String = "") -> void:
	var rooms: Array = data["levels"][_level(level)]["rooms"]
	if not rooms.has(room_id):
		rooms.append(room_id)

func get_level_room(room_id: int, level: String = "") -> bool:
	return data["levels"][_level(level)]["rooms"].has(room_id)

func add_level_marker(marker: PlaceableMarker, level: String = "") -> void:
	data["levels"][_level(level)]["markers"].append({
		"type": marker.current_marker_type,
		"x": marker.global_position.x,
		"y": marker.global_position.y
	})

func remove_level_marker(marker: PlaceableMarker, level: String = "") -> void:
	var markers: Array = data["levels"][_level(level)]["markers"]
	var size = markers.size()
	for i in range(size):
		if (markers[i]["x"] == marker.global_position.x and
			markers[i]["y"] == marker.global_position.y):
			markers.remove_at(i)
			return

# -- CONSOMMABLES --
func add_consumable(consumable: Item, quantity: int) -> void:
	var consumables: Dictionary = data["journal"]["consumables"]
	consumables[consumable.id] = consumables.get(consumable.id, 0) + quantity

func remove_consumable(consumable: Item, quantity: int) -> void:
	var consumables: Dictionary = data["journal"]["consumables"]
	consumables[consumable.id] = consumables.get(consumable.id, 0) - quantity
	if consumables.get(consumable.id, 0) <= 0:
		data["journal"]["consumables"].erase(consumable.id)

func get_consumable_quantity(consumable: Item, default_value: Variant = null) -> Variant:
	return data["journal"]["consumables"].get(consumable.id, default_value)

func get_all_consumables() -> Dictionary:
	return data["journal"]["consumables"]

func has_consumable(consumable: Item) -> bool:
	return data["journal"]["consumables"].has(consumable.id)

# -- QUETES --
func _quest_data(quest: Quest) -> Dictionary:
	return data["journal"]["quests"].get(quest.id, {})

func add_quest(quest: Quest, state: Quest.State) -> void:
	data["journal"]["quests"][quest.id] = {
		"state": state,
		"clues": quest.clues_bool.duplicate()
	}

func set_quest_state(quest: Quest, state: Quest.State) -> void:
	var quest_data: Dictionary = _quest_data(quest)
	if quest_data.is_empty(): return
	quest_data["state"] = state

func get_quest_state(quest: Quest) -> Variant:
	return _quest_data(quest).get("state")

func get_quest_clues(quest: Quest) -> Variant:
	return _quest_data(quest).get("clues")

func validate_quest_clue(quest: Quest, clue_index: int) -> void:
	var clues: Array = _quest_data(quest).get("clues", [])
	if clue_index >= 0 or clue_index < clues.size():
		clues[clue_index] = true

func has_quest(quest: Quest) -> bool:
	return data["journal"]["quests"].has(quest.id)

# Base de code extraite pour Collectible, Bestiaire et Capacités
func unlock(category: String, resource: GameResource) -> void:
	data["journal"][category][resource.id] = true

func is_unlocked(category: String, resource: GameResource) -> bool:
	return data["journal"][category].has(resource.id)

# -- COLLECTIBLES --
func add_collectible(collectible: Item) -> void:
	unlock("collectibles", collectible)

func has_collectible(collectible: Item) -> bool:
	return is_unlocked("collectibles", collectible)

# -- BESTIAIRE --
func discover_enemy(enemy: Item) -> void:
	unlock("bestiary", enemy)

func has_discovered_enemy(enemy: Item) -> bool:
	return is_unlocked("bestiary", enemy)

# -- CAPACITES --
func unlock_ability(ability: Ability) -> void:
	unlock("abilities", ability)

func has_ability(ability: Ability) -> bool:
	return is_unlocked("abilities", ability)
