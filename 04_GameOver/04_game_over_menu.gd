extends Node2D

@export var globals : Node

func _ready():
	#print(get_tree())
	pass

func reset_game():
	if visible == true:
		globals.reset_game()

func title_menu():
	if visible == true:
		get_tree().paused = false
		get_tree().reload_current_scene()
	#get_node('/root/GerenciadorTelas').change_screen("title")
