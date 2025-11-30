extends Node2D

var global_node

func _ready() -> void:
	global_node = get_tree().get_first_node_in_group('global')

func _physics_process(delta: float) -> void:
	$Control/Sprite2D.rotate(-PI/180*delta*90*global_node.wind_speed/6)
