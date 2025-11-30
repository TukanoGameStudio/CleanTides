extends Enemy
var delta_vel = 10
var target_vel = -300
var base_vel = 100

func _ready():
	velocity = Vector2(-200,0)
	await get_tree().create_timer(5,false).timeout
	_dive()

func _physics_process(delta: float) -> void:
	velocity.x = move_toward(velocity.x,target_vel, delta_vel)
	if abs(velocity.x) == abs(target_vel):
		target_vel = 0 if target_vel == -200 else -200
	move_and_slide()
	z_index = int(global_position.y)

func _dive():
	$AnimationPlayer.play("dive")
	delete_func(0.2)
