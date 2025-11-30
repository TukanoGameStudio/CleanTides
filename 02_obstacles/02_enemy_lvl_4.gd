extends Enemy

var can_thunderbolt : bool = true
var is_thundering : bool = false

func _ready():
	velocity = Vector2(-150,0)
	delete_func()

func detect_player(body):
	if body.is_in_group("player") and can_thunderbolt:
		charge_thunderbolt()
	elif body.is_in_group("player") and is_thundering:
		body.hit_enemy(self)

func charge_thunderbolt():
	can_thunderbolt = false
	$AnimationPlayer.play('charge_thunderbolt')

func thunderbolt():
	$AnimationPlayer.play('thunderbolt')
	is_thundering = true
	for body in $AreaChoque.get_overlapping_bodies().filter(func(b): return b.is_in_group('player')):
		body.hit_enemy(self)

func cooldown():
	is_thundering = false
	await get_tree().create_timer(1).timeout
	can_thunderbolt = true
