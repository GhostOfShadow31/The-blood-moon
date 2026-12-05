class_name MirrorElement
extends PuzzleElement

# État 0, le mirroir fait face en haut à droite, puis 90° dans le sens horaire à chaque état
func get_normal() -> Vector2:
	return Vector2.from_angle(deg_to_rad(-45.0 + 90.0 * state))
