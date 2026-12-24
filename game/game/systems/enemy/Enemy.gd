class_name Enemy
extends CharacterBody2D

# Un ennemi peut prendre des dégâts
func take_damage(_amount: int, _source_position: Vector2) -> void:
	assert(false, "Must be implemented")

# Recevoir un knockback
func apply_knockback(_source_position: Vector2, _knockback_force: Vector2) -> void:
	assert(false, "Must be implemented")

# Savoir si l'entité est morte
func is_dead() -> bool:
	assert(false, "Must be implemented")
	return false
