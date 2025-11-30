extends Enemy

@export var bubble_attack_scene : PackedScene

func _ready():
	velocity = Vector2(0,0)
	delete_func(2.4)


func attack():
	var bubbles = bubble_attack_scene.instantiate()
	bubbles.position = Vector2(-32,0)
	add_child(bubbles)
	$AudioAttack.play(0)
	pass

func cant_hit_player():
	remove_from_group("enemy")

func can_hit_player():
	add_to_group("enemy")
