class_name CrystalElement
extends LitElement

enum Shape { WHOLE, CRACKED, BROKEN, SHARD }

@export var shape: Shape = Shape.WHOLE

func _ready() -> void:
	sprite.play(Shape.keys()[shape].to_lower())
	super()
