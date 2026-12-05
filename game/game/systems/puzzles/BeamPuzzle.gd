class_name BeamPuzzle
extends Puzzle

@export var mirrors: Array[MirrorElement] = []
@export var trigger: PuzzleElement
@export var source: Marker2D
@export var target: StaticBody2D
@export var beam_line: Line2D
@export_flags_2d_physics var beam_mask: int = 0
@export var max_bounces: int = 8
@export var max_length: float = 2000.0
@export var beam_duration: float = 1.5
@export var beam_direction: Vector2 = Vector2.DOWN
@export var target_light: PointLight2D

var reached: bool = false

func _setup() -> void:
	beam_line.clear_points()
	trigger.state_changed.connect(_on_trigger)

func _on_trigger(_element: PuzzleElement) -> void:
	if trigger.state == 0 or is_solved: return
	_fire()

func _fire() -> void:
	_lock_all(true)
	reached = _trace()
	await get_tree().create_timer(beam_duration).timeout
	if reached: _check()
	else:
		beam_line.clear_points()
		_lock_all(false)
		trigger.reset()

func _evaluate() -> bool:
	return reached

func _on_solved(_instant: bool) -> void:
	trigger.set_state(0)
	if target_light:
		create_tween().tween_property(target_light, "energy", 1.5, 0.5)
	_lock_all(true)

func _lock_all(value: bool) -> void:
	trigger.locked = value
	for m in mirrors:
		m.locked = value

# Trace le faisceau, le dessine, et renvoie true s'il atteint la cible
func _trace() -> bool:
	var space: PhysicsDirectSpaceState2D = source.get_world_2d().direct_space_state
	var pos: Vector2 = source.global_position
	var dir: Vector2 = beam_direction.normalized()
	var points: Array[Vector2] = [pos]
	var hit_target: bool = false
	var excluded: Array[RID] = []
	
	for i in max_bounces + 1:
		var query := PhysicsRayQueryParameters2D.create(pos, pos + dir * max_length, beam_mask)
		query.exclude = excluded
		var hit: Dictionary = space.intersect_ray(query)
	
		if hit.is_empty():
			points.append(pos + dir * max_length)
			break
		
		excluded = [hit.rid]
		var collider: Node = hit.collider as Node
		
		if collider == target:
			points.append(hit.position)
			hit_target = true
			break
		
		var mirror: MirrorElement = collider.get_parent() as MirrorElement
		if mirror == null or dir.dot(mirror.get_normal()) >= 0.0:
			points.append(hit.position) # Mur, obstacle ou dos du mirroir
			break
			
		pos = mirror.global_position
		points.append(pos)
		dir = dir.bounce(mirror.get_normal())
	
	beam_line.clear_points()
	for p in points:
		beam_line.add_point(beam_line.to_local(p))
	return hit_target
