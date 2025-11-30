extends Enemy

func _ready():
	velocity = Vector2(-100,-100)
	delete_func()

func detect_limits(area):
	if area.is_in_group("squid_limits"):
		queue_free()
		
