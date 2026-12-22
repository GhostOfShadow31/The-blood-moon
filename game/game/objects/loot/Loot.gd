extends Interactable

const FADE_DURATION: float = 1.2

var has_interacted: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var light: PointLight2D = $PointLight2D
@onready var dust: CPUParticles2D = $CPUParticles2D

@export var loot: Dictionary[Item, int] = {}
@export var loot_id: String # ex. "01", unique par loot

# Restaure l'état sauvegardé sans rejouer k'animation
func _ready() -> void:
	super()
	assert(loot_id != "", "Le loot %s n'a pas de loot_id" % name)
	has_interacted = GameData.get_level_state(_save_key(), false)
	if has_interacted:
		_apply_opened_state()
	else:
		sprite.play("default")

# Ouvre la cache : sauvegarde, récompense, puis effets
func interact() -> void:
	if not can_interact(): return
	has_interacted = true
	GameData.set_level_state(_save_key(), true)
	_give_loot()
	sprite.play("looted")
	_play_open_effect()

# Indique si la cache êut encore être ouverte
func can_interact() -> bool:
	return not has_interacted

# CLé de sauvegarde de cette cache dans l'état du niveau
func _save_key() -> String:
	return "loot/" + loot_id

# Donne les objets au joueur et affiche le popup
func _give_loot() -> void:
	for item: Item in loot:
		GameData.add_consumable(item, loot[item])
	UI.get_feedback(loot)

# Applique directement l'état final : sprite ouvert, lumière éteinte
func _apply_opened_state() -> void:
	sprite.play("looted")
	light.energy = 0.0
	light.visible = false

# Éteint la lumière,progressivement et lance la poussière
func _play_open_effect() -> void:
	dust.emitting = true
	var tween: Tween = create_tween()
	tween.tween_property(light, "energy", 0.0, FADE_DURATION)
	tween.tween_callback(func() -> void: light.visible = false)
