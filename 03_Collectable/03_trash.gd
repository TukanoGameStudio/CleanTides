extends CharacterBody2D

@export var min_lvl : int = 0
@export var born_side : String = "R" # R ou L
@export var movable : bool = true
var h_initial_reference
var h_reference

func _ready():
	velocity = Vector2(-200,0)
	await get_tree().create_timer(10,false).timeout
	delete()

func _physics_process(delta: float) -> void:
	move_and_slide()
	if movable:
		#velocity.y = move_toward(velocity.y,100*(h_reference.global_position.y-h_initial_reference),10*delta)
		velocity.x = -200
		z_index = int(global_position.y)
		#h_initial_reference = h_reference.global_position.y

func collect(body):
	if body.is_in_group("player"):
		get_node("/root/GerenciadorTelas/Node").trash_count += 1
		get_tree().get_first_node_in_group('audioTrash').play(0)
		delete()
	pass

func delete():
	queue_free()
