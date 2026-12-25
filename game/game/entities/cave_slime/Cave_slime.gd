extends Enemy

# --- CONFIGURATION ---
const INVULNERABILITY_TIME: float = 0.5
const GROUND_FRICTION: float = 400.0
const DAMAGE: int = 1

@export var jump_height: float = 5.0
@export var time_to_apex: float = 0.30
@export var move_speed: float = 30.0
@export var jump_cooldown: float = 2.0
@export var knockback_force: Vector2 = Vector2(25, 25)
@export var max_health: int = 2
@export var damage: int = 1
@export var bestiary_entry: Item # ENtrée du journal

# --- ÉTAT ---
enum State { ROAM, CHASE, HURT, DEAD }

var state: State = State.ROAM
var direction: int = 0 # 1 = Right / -1 = Left
var target: Player = null
var health: int = 0
var invulnerability_timer: float = 0.0

var gravity:
	get:
		return (2.0 * jump_height) / pow(time_to_apex, 2)
var jump_velocity:
	get:
		return -gravity * time_to_apex

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var jump_timer: Timer = $JumpTimer
@onready var hit_box: Area2D = $HitBox

# --- CYCLE DE VIE ---
# Initialise la vie, le timer de saut et les animations
func _ready() -> void:
	assert(bestiary_entry != null, "Le slime %s n'a pas de bestiary_entry" % name)
	assert(bestiary_entry.category == Item.CATEGORY_BESTIARY, "L'entrée de %s n'est pas une entrée de bestiaire" % name)
	health = max_health
	jump_timer.wait_time = jump_cooldown
	jump_timer.one_shot = true
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play("idle")

# Boucle physique : l'état décide qui contrôle le mouvement
func _physics_process(delta: float) -> void:
	apply_gravity(delta)
	update_timers(delta)
	match state:
		State.ROAM, State.CHASE:
			handle_movement()
		State.HURT, State.DEAD:
			apply_ground_friction(delta)
	_damage_over_lapping_player()
	move_and_slide()
	update_animation()

# --- MOUVEMENT ---
# Applique la gravité tant que le slime est en l'air
func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

# Freine le glissement horizontal au sol (blessure, mort)
func apply_ground_friction(delta: float) -> void:
	if is_on_floor():
		velocity.x = move_toward(velocity.x, 0.0, GROUND_FRICTION * delta)

# Saute vers la direction choisie dès que le délai est écoulé
func handle_movement() -> void:
	if not is_on_floor(): return
		
	if not jump_timer.is_stopped():
		velocity.x = 0.0
		sprite.play("idle")
		return
	
	if state == State.ROAM:
		define_direction_roam()
	else:
		define_direction_chase()
		
	sprite.flip_h = direction == -1
	velocity.x = direction * move_speed
	velocity.y = jump_velocity
	jump_timer.start()
	sprite.play("jump")

# CHoisit une direction au hasard, si aucune n'est définie
func define_direction_roam() -> void:
	if direction == 0: direction = 1 if randf() > 0.5 else -1

# Se dirige vers le joueur
func define_direction_chase() -> void:
	if not target: return
	direction = sign(target.global_position.x - global_position.x)

# --- COMBAT ---
# Subit des dégâts ; ignoré si mort ou invulnérable
func take_damage(amount: int, source_position: Vector2 = Vector2.INF) -> void:
	if is_dead() or invulnerability_timer > 0.0: return
	
	invulnerability_timer = INVULNERABILITY_TIME
	health = max(health - amount, 0)
	
	if health <= 0:
		die()
		return
	
	state = State.HURT
	sprite.play("hurt")
	
	if source_position != Vector2.INF: _apply_knockback(source_position)

# Repousse le slime à l'opposé de la source
func _apply_knockback(source_position: Vector2) -> void:
	if is_dead() or invulnerability_timer > 0.0: return
	
	var dir: int = int(signf(global_position.x - source_position.x))
	velocity.x = dir * knockback_force.x * knockback_force.x
	velocity.y = -knockback_force.y * knockback_force.y

# Passe à l'état mort et enregistre l'ennemi dans le bestiaire
func die() -> void:
	state = State.DEAD
	velocity = Vector2.ZERO
	sprite.play("die")
	_discover_in_bestiary()

# Indique si le slime est mort
func is_dead() -> bool:
	return state == State.DEAD

# Ajout l'ennemi au bestiaire s'il n'y est pas encore
func _discover_in_bestiary() -> void:
	if GameData.has_discovered_enemy(bestiary_entry): return
	GameData.discover_enemy(bestiary_entry)

# --- TIMERS ET ANIMATIONS ---
# Décrément le timer d'invulnérabilité
func update_timers(delta: float) -> void:
	if invulnerability_timer > 0.0: invulnerability_timer -= delta

# Passe de l'animation de saut à celle de chute
func update_animation() -> void:
	if velocity.y > 0 and sprite.animation == "jump":
		sprite.play("fall")

func _on_animation_finished() -> void:
	if state == State.HURT and sprite.animation == "hurt":
		state = State.CHASE if target else State.ROAM

# --- DÉTECTION ---
# Fait demi-tour contre un mur
func _on_wall_detector_body_entered(body: Node2D) -> void:
	if body is TileMapLayer: direction *= -1

# Repère le joueur sans interrompre une blessure
func _on_player_detector_body_entered(body: Node2D) -> void:
	if body is Player and not is_dead():
		target = body
		if state == State.ROAM:
			state = State.CHASE

# Inflige des dégâts au joueur au contact
func _on_hit_box_body_entered(body: Node2D) -> void:
	if body is Player and not is_dead():
		body.take_damage(DAMAGE, global_position)

# Blesse le joueur tant qu'il touche le slime (il gère lui-même son individualité)
func _damage_over_lapping_player() -> void:
	if is_dead(): return
	for body: Node2D in hit_box.get_overlapping_bodies():
		if body is Player:
			body.take_damage(damage, global_position)
