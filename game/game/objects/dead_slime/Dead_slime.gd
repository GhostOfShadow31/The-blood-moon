extends Interactable

@onready var slime: AnimatedSprite2D = $Slime
@onready var shine_effect: PointLight2D = $Shine_effect

var has_interacted: bool = false

func _ready() -> void:
	super()
	if GameData.get_state_world("sword_collected"):
		has_interacted = true
		slime.play("idle_without_sword")
		shine_effect.energy = 0.5

func interact() -> void:
	if not can_interact(): return
	
	has_interacted = true
	slime.play("idle_without_sword")
	player.has_sword = true
	shine_effect.energy = 0.5
	
	GameData.set_world_state("sword_collected", true)

func can_interact() -> bool:
	return not has_interacted
