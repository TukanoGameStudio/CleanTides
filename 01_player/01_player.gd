extends CharacterBody2D

var speed = 180
var can_dash : bool = true
var is_dashing : bool = false
const max_player_depth = 640
const min_player_depth = 76
var gameGlobal
var wave_marker
var stabilize_bar
@export var animation : AnimationPlayer

func _ready():
	velocity = Vector2.ZERO
	gameGlobal = get_node("/root/GerenciadorTelas/Node")
	wave_marker = gameGlobal.get_node("Node2D/Onda/Onda_fundo_topo/Marcador_fundo_topo")
	stabilize_bar = get_tree().get_first_node_in_group("stabilize_bar")

func _physics_process(delta: float) -> void:
	#velocity = Vector2(1,0) * 0.6 * Game.wave_speed_base
	var _velocity = read_input().normalized() * 0.8 # * get_node("/root/Node").wave_speed_base
	var wave_strength =  - ((gameGlobal.wind_speed - 8.0)/10.0 * 0.2 + 0.1) #- speed * 0.3 - speed * 0.2 * min((0.2+(gameGlobal.wave_speed_base/gameGlobal.wave_speed_factor - 8)/10),1)
	var wave_force = Vector2(wave_strength,wave_strength) #/ speed #.normalized() 
	if stabilize_bar.value > 0 and stabilize():
		velocity = (((_velocity + wave_force).normalized() * 0.05) + (_velocity * 0.9)) * speed
		stabilize_bar.value = stabilize_bar.value - 33.0 * delta
		stabilize_bar.value = max(stabilize_bar.value,0.0)
		#print(stabilize_bar.value)
	else:
		velocity = (_velocity + wave_force) * speed
		stabilize_bar.value += 20.0 * delta
		stabilize_bar.value = min(stabilize_bar.value,100.0)
	z_index = int(global_position.y)
	move_and_slide()


func read_input():
	var _direction = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if _direction.y < 0:
		animation.play('up')
	else:
		animation.play('down')
	return _direction

func stabilize():
	if Input.is_action_pressed("ui_accept"):
		return true
	return false 

func hit_enemy(body): #area mask 2
	if body.is_in_group('enemy') or body.is_in_group('enemy_attack'):
		gameGlobal.game_over()
