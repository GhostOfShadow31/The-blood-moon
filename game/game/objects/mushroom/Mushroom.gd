@tool
extends Interactable

const FADE_DURATION: float = 0.8

@export var collectible: Item:
	set(value):
		collectible = value
		if is_node_ready():
			_refresh_sprite()

var is_collected: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var light: PointLight2D = $PointLight2D

# Met à jour la texture du sprite d'après la ressource
func _refresh_sprite() -> void:
	sprite.texture = collectible.icon if collectible else null

# Se supprime si déjà collecté, sinon vérifie la ressource
func _ready() -> void:
	_refresh_sprite()
	if Engine.is_editor_hint(): return
	super()
	assert(collectible != null, "Le collectible%s n'a pas d'Item" % name)
	assert(collectible.category == Item.CATEGORY_COLLECTIBLES, "%s n'est pas un collectible" % name)
	assert(collectible.journal_slot >= 0, "%s n'a pas de journal_slot" % name)
	if GameData.has_collectible(collectible):
		queue_free()

# Ramasse le champignon et l'ajoute au journal
func interact() -> void:
	if not can_interact(): return
	GameData.add_collectible(collectible)
	UI.get_feedback({collectible: 1})
	_play_collect_effect()

# Indique si le champignon peut encore être ramassé
func can_interact() -> bool:
	return not is_collected

# Cache le sprite et éteint la lumière progressivement
func _play_collect_effect() -> void:
	sprite.hide()
	var tween: Tween = create_tween()
	tween.tween_property(light, "energy", 0.0, FADE_DURATION)
	tween.tween_callback(light.hide)
