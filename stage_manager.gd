extends Node

@onready var title_screen = preload("res://title_screen.tscn")
@onready var game_screen = preload("res://game_main.tscn")

func _ready():
	for child in get_children():
		remove_child(child)
	add_child(title_screen.instantiate())

func change_screen(_screen):
	for child in get_children():
		remove_child(child)
	if _screen == "title":
		get_tree().reload_current_scene()
	elif _screen == "game":
		add_child(game_screen.instantiate())
	#print(get_tree().get_nodes_in_group("player"))

func load_data():
	var save_path = 'user://wavegame_save.txt'
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open_encrypted_with_pass(save_path, FileAccess.READ,"save_game")
		var json_string = file.get_as_text()
		file.close()
		var json_result = JSON.parse_string(json_string)
		return json_result
	else:
		return {
			'duracao': '00000 s',
			'lixo': '00000',
			'total':'00000'
		}
