class_name RespawnArea extends Area2D

var isEmpty: bool
@export var col : int
@export var lin : int

func _body_in(body):
	if body.is_in_group("enemy"):
		isEmpty = false

func _body_out(body):
	if body.is_in_group("enemy"):
		var overlaps_bodies = get_overlapping_bodies().filter(func(b): return body.is_in_group('enemy'))
		if overlaps_bodies.size() == 0:
			isEmpty = true
