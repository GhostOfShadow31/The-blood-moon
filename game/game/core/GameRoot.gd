extends Node

# -- CONFIGURATION --
const LEVELS = {
	"cave": preload("res://game/levels/cave/CaveLevel.tscn")
}
const START_LEVEL: String = "cave" # Modifier ici pour jouer un autre niveau au démarrage

const SPIKE_DAMAGE: int = 1
const SPIKE_RECOVERY_DELAY: float = 0.25
const HIT_FREEZE_DURATION: float = 0.025
const DEATH_DURATION: float = 5.0

var current_level: Level
var is_recovering_from_spikes: bool = false

@onready var world: Node2D = $World
@onready var player: Player = $Player
@onready var death: Node2D = $Death
@onready var camera: Camera2D = $Camera2D

# -- CYCLE DE VIE --
# Démarre le jeu et écoute le joueur
func _ready() -> void:
	start_game()
	player.health_changed.connect(_on_player_health_changed)
	player.died.connect(_on_player_died)

# Détecte les piques sous le joueur
func _physics_process(_delta: float) -> void:
	if is_recovering_from_spikes or player.is_dead(): return
	if current_level.is_spike(player.get_hurtbox().global_position):
		_on_player_hit_spike()

# Entrées globales (le journal et la carte soint gérés avec par UI)
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_input"):
		# Mettre ici ce que l'on veut pour debuguer (la touche est "!")
		GameData.show_all()
		print("GameRoot.gd:28 à supprimer")

# -- NIVEAUX --
# Démarre le jeu sur le niveau de départ
func start_game() -> void:
	var spawn_context: SpawnContext = SpawnContext.new()
	spawn_context.type = SpawnContext.Type.FIRST_SPAWN
	change_level(START_LEVEL, spawn_context)

# Changer de niveau : charge, relie l'UI, place le joueur, puis la caméra
func change_level(level_id: String, spawn_context: SpawnContext) -> void:
	load_level(level_id)
	UI.initialize(player, current_level)
	place_player(spawn_context)
	camera.setup(player, current_level)

# Charger un niveau et remplace l'ancien
func load_level(level_id: String) -> void:
	assert(LEVELS.has(level_id), "Niveau incconu : %s" % level_id)
	if current_level != null: current_level.queue_free()
	var scene: PackedScene = LEVELS[level_id]
	current_level = scene.instantiate()
	world.add_child(current_level)

# Placer un joueur à l'entrée demandée
func place_player(spawn_context: SpawnContext) -> void:
	player.global_position = current_level.get_spawn_position(spawn_context)

# -- REACTIONS AU JOUEUR --
# Active l'ambiance de mort à 1PV ou moins, la coupe sinon
func _on_player_health_changed(current: int, _maximum: int) -> void:
	current_level.switch_to_death_ambiance(current <= 1)

# Séquence de mort : La Mort apparaît, le joueur est replacé, puis revit
func _on_player_died() -> void:
	death.show_death(true)
	death.go_to(current_level.get_death_position(player.global_position))
	
	# Démarrer dialogue ici
	
	player.recover(current_level.get_safe_recovery_position(player.global_position))
	await get_tree().create_timer(DEATH_DURATION).timeout
	
	death.show_death(false)
	player.set_hp(player.max_health)

# -- ENVIRONNEMENT --
# Piques : dégâts, gel d'écran, puis retour au dernier endroit sûr
func _on_player_hit_spike() -> void:
	is_recovering_from_spikes = true
	
	if player.can_take_damage():
		player.take_damage(SPIKE_DAMAGE, player.global_position)
		hit_freeze(HIT_FREEZE_DURATION)
	
	await get_tree().create_timer(SPIKE_RECOVERY_DELAY).timeout
	
	if not player.is_dead():
		player.recover(current_level.get_safe_recovery_position(player.global_position))
	is_recovering_from_spikes = false

# Gèle l'écran (le timer subit le time_scale : 0.025 s valent environ 0.5 s réelles)
func hit_freeze(duration: float) -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true).timeout
	Engine.time_scale = 1.0
