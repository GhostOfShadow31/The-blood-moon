extends Enemy

enum HitDirection { LEFT, RIGHT, UP, DOWN }
enum TypeWall { DESTRUCTIBLE, ACTIVABLE }

const type_wall_animation_name: Dictionary[TypeWall, String] = {
	TypeWall.DESTRUCTIBLE: "destructible",
	TypeWall.ACTIVABLE: "activable"
}

@export var hit_direction: HitDirection
@export var max_health: int = 3
@export var type_wall: TypeWall
@export var wall_id: String # ex. "01", unique par mur
@export var puzzle: Puzzle # Utilisé seulement en mode ACTIVABLE

var health: int

@onready var animation: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	assert(wall_id != "", "Le mur %s n'a pas de wall_id" % name)
	add_to_group("wall")
	for other in get_tree().get_nodes_in_group("wall"):
		assert(other == self or other.wall_id != wall_id, "wall_id est en double : %s" % wall_id)
	
	for s: AnimatedSprite2D in $Sprite.get_children():
		s.play(type_wall_animation_name[type_wall])
	
	health = max_health
	
	if type_wall == TypeWall.ACTIVABLE:
		puzzle.solved.connect(_on_puzzle_solved)
	elif GameData.get_level_state(_save_key(), false):
		health = 0
		_open(true)

# Un ennemi peut prendre des dégâts
func take_damage(amount: int, source_position: Vector2) -> void:
	if (type_wall == TypeWall.ACTIVABLE or
	is_dead() or
	not is_hit_from_correct_position(source_position)): return
	
	health = max(health - amount, 0)
	if health <= 0: die()

# Savoir si l'entité est morte
func is_dead() -> bool:
	return health <= 0

func die():
	GameData.set_level_state(_save_key(), true)
	_open(false)

func _on_puzzle_solved(instant: bool) -> void:
	health = 0
	GameData.set_level_state(_save_key(), true) 
	_open(instant)

func _open(instant: bool) -> void:
	animation.play("openning")
	if instant:
		animation.seek(animation.current_animation_length, true)
	else:
		await animation.animation_finished
	set_deferred("collision_layer", 0)

func is_hit_from_correct_position(source_position: Vector2) -> bool:
	var offset: Vector2 = source_position - global_position
	match hit_direction:
		HitDirection.LEFT: return offset.x < 0
		HitDirection.RIGHT: return offset.x > 0
		HitDirection.UP: return offset.y < 0
		HitDirection.DOWN: return offset.y > 0
	return false

func _save_key() -> String:
	return "wall/" + wall_id
