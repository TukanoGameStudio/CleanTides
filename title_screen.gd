extends Node2D

var result

func _ready():
	AudioControl.mute = false
	result = get_parent().load_data()
	_update_language()
	print(result)
	

	#var file = FileAccess.open_encrypted_with_pass(save_path, FileAccess.READ,"save_game")

func _on_botao_novo_jogo_button_up() -> void:
	get_node('/root/GerenciadorTelas').change_screen("game")


func _on_botao_audio_button_up() -> void:
	if $AudioStreamPlayer.playing:
		$AudioStreamPlayer.playing = false
		AudioControl.mute = true
		#$AudioStreamPlayer.autoplay = false
	else:
		$AudioStreamPlayer.playing = true
		AudioControl.mute = false
		#$AudioStreamPlayer.autoplay = true
	$Menu/botao_audio/Mute.visible = AudioControl.mute

func _on_h_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"),linear_to_db(value/100))


func _update_language():
	if Language_Control.language == Language_Control.language_options.en:
		$Menu/botao_novo_jogo.text = "New game"
		$Menu/botao_pranchas.text = "Surfboards"
		$Menu/botao_pranchas/Label.text = "Soon"
		$Records/Panel/Valores.text = "Total time: "+result['duracao']+"\nCollected trash: "+result['lixo']+"\nTotal points: " + result['total']
	else:
		$Menu/botao_novo_jogo.text = "Jogo novo"
		$Menu/botao_pranchas.text = "Pranchas de surf"
		$Menu/botao_pranchas/Label.text = "Em breve"
		$Records/Panel/Valores.text = "Tempo total: "+result['duracao']+"\nLixo coletado: "+result['lixo']+"\nPontuação total: " + result['total']

func _on_botao_idioma_ingles_button_up() -> void:
	Language_Control.language = Language_Control.language_options.en
	_update_language()


func _on_botao_idioma_portugues_button_up() -> void:
	Language_Control.language = Language_Control.language_options.pt
	_update_language()
