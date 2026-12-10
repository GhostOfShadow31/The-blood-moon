extends Enemy

enum HitDirection { LEFT, RIGHT, UP, DOWN }
enum TypeWall { DESTRUCTIBLE, ACTIVABLE }

@export var hit_direction: HitDirection
@export var max_health: int = 3
@export var type_wall: TypeWall
@export var wall_id: String # Id unique pour chaque mur

var health: int

@onready var animation: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	health = max_health

# Un ennemi peut prendre des dégâts
func take_damage(amount: int, source_position: Vector2) -> void:
	if (type_wall == TypeWall.ACTIVABLE or
	is_dead() or
	not is_hit_from_correct_position(source_position)): return
	
	health = max(health - amount, 0)
	if health <= 0: die()

# Recevoir un knockback
func apply_knockback(_source_position: Vector2, _knockback_force: Vector2) -> void:
	pass # Pas de knockback sur un mur

# Savoir si l'entité est morte
func is_dead() -> bool:
	return health <= 0

func die():
	animation.play("openning")
	await animation.animation_finished
	
	set_collision_layer_value(1, false)
	
	GameData.set_world_state(name + "_destroyed", true)

func is_hit_from_correct_position(source_position: Vector2) -> bool:
	var offset: Vector2 = source_position - global_position
	
	match hit_direction:
		HitDirection.LEFT:
			return offset.x < 0
		HitDirection.RIGHT:
			return offset.x > 0
		HitDirection.UP:
			return offset.y < 0
		HitDirection.DOWN:
			return offset.y > 0
	
	return false

# Clé pour enregistrement
func _save_key() -> String:
	return "wall/" + wall_id
