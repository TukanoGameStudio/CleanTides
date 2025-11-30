class_name SelectMenu extends Node

enum menu_type {title, instruction, pause, gameOver}
@export var menu : menu_type
@export var audioSlide: HSlider
var menu_list = {
	menu_type.title:{
		"new_game": {'down': 'lang_en'},
		"lang_en": {'up': 'new_game', 'right': 'lang_pt'},
		"lang_pt": {'up': 'new_game', 'left': 'lang_en', 'right': 'mute'},
		"mute": {'left':'lang_pt', 'up': 'func_vol_up', 'down':'func_vol_down'}
	},
	menu_type.instruction:{
		"ok": {}
	},
	menu_type.pause:{
		"resume": {'down': 'new_game', 'right': 'mute'},
		"new_game": {'up': 'resume', 'down': 'home', 'right': 'mute'},
		"home": {'up': 'new_game', 'right': 'mute'},
		"mute": {'left':'resume', 'up': 'func_vol_up', 'down':'func_vol_down'}
	},
	menu_type.gameOver:{
		"new_game": {'down': 'home'},
		"home": {'up': 'new_game'},
	},
}
@export var actual_option : String


func _ready() -> void:
	print(menu)
	actual_option = menu_list[menu].keys()[0]
	get_node("Animacao").play(actual_option)
	#self.global_position = menu_list[menu][actual_option]['pos']

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left") and 'left' in menu_list[menu][actual_option].keys():
		actual_option = menu_list[menu][actual_option]['left']
		get_node("Animacao").play(actual_option)
		#self.global_position = menu_list[menu][actual_option]['pos']
	if event.is_action_pressed('ui_right') and 'right' in menu_list[menu][actual_option].keys():
		actual_option = menu_list[menu][actual_option]['right']
		get_node("Animacao").play(actual_option)
		#self.global_position = menu_list[menu][actual_option]['pos']
	if event.is_action_pressed("ui_up") and 'up' in menu_list[menu][actual_option].keys():
		if 'func' not in menu_list[menu][actual_option]['up']:
			actual_option = menu_list[menu][actual_option]['up'] 
			get_node("Animacao").play(actual_option)
			#self.global_position = menu_list[menu][actual_option]['pos']
		else:
			audioSlide.value = min(audioSlide.value + 5,100)
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"),linear_to_db(audioSlide.value/100))
	if event.is_action_pressed('ui_down') and 'down' in menu_list[menu][actual_option].keys():
		if 'func' not in menu_list[menu][actual_option]['down']:
			actual_option = menu_list[menu][actual_option]['down']
			get_node("Animacao").play(actual_option)
			#self.global_position = menu_list[menu][actual_option]['pos']
		else:
			audioSlide.value = max(audioSlide.value-5,0)
			AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"),linear_to_db(audioSlide.value/100))
	if event.is_action_pressed('ui_accept'):
		#print(actual_option)
		var btn = get_tree().get_first_node_in_group("btn_"+str(menu)+"_"+actual_option)
		btn.emit_signal('button_up')
	#print(actual_option)
