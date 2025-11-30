extends Enemy
enum dir_values {up, down}
var dir = dir_values.up

func _ready():
	velocity = Vector2(-100,-100)
	delete_func(15)

func detect_limits(area):
	if area.is_in_group("star_limits") and dir == dir_values.up:
		velocity.y = 100
		dir = dir_values.down
	elif area.is_in_group("star_limits") and dir == dir_values.down:
		velocity.y = -100
		dir = dir_values.up

func default_move():
	$AnimationPlayer.play("default")
