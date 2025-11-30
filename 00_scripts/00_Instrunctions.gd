extends Node2D

@export var global : Node


func _ok():
	self.visible = false
	global._GameStart()
	get_tree().paused = false
	queue_free()
