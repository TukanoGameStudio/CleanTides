class_name Enemy extends CharacterBody2D

@export var lvl : int = 0
@export var born_side : String = "R" # R ou L
@export var movable : bool = true
@export var body_area : Area2D
@export var enemy_area : Area2D
var h_initial_reference
var h_reference
signal remove_node
enum states {default, submerged}
var state = states.default

func _ready():
	velocity = Vector2(-200,0)
	delete_func()
	#remove_node.connect(force_delete)

func _physics_process(delta: float) -> void:
	move_and_slide()
	z_index = max(int(global_position.y),0)

func delete_func(wait_time = 10):
	await get_tree().create_timer(wait_time,false).timeout
	delete()

func delete():
	call_deferred("free")
	#queue_free()
	#print('node ',self,' deleted (', is_instance_valid(self),")")

#func _exit_tree() -> void:
	#print('node ',self,' deleted (', is_instance_valid(self),")")
	#call_deferred("free")

func dive():
	state = states.submerged
	$Audio.play(0)
	$AnimationPlayer.play("dive")
	await get_tree().create_timer(0.4,false).timeout
	emerge()
	#await get_tree().create_timer(0.5,false).timeout
	#recover(null)
	pass

func emerge():
	$AnimationPlayer.play('emerge')

func recover(body):
	pass
	#if not body.is_in_group('enemy') or (body.is_in_group('enemy') and body.lvl > lvl):
		#return
	#if lvl == 0:
		#pass
	#var overlaps_bodies = enemy_area.get_overlapping_bodies().filter(func(b): return b.is_in_group('enemy'))
	#if overlaps_bodies.size() == 0 and state == states.submerged:
		#$AnimationPlayer.play("emerge")
		#state = states.default
	#elif is_inside_tree() and state == states.submerged:
		#await get_tree().create_timer(0.5,false).timeout
		#recover(body)

func enemy_encounter(body):
	if body.is_in_group("enemy"):
		if body.lvl > lvl:
			dive()
