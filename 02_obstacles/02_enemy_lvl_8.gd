extends Enemy

func _ready():
	velocity = Vector2(-200,0)
	delete_func()

func _physics_process(delta: float) -> void:
	move_and_slide()
	z_index = min(max(int(global_position.y),0),648)
	#$Tentaculos.rotate(PI*45/180*delta)

func play_default():
	$AnimationPlayer.play("default")
