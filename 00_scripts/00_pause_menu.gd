extends Node2D

@export var globals : Node
@export var audioPlayer : AudioStreamPlayer

func _ready() -> void:
	$ColorRect/ColorRect/Mudo/mute.visible = AudioControl.mute
	$ColorRect/ColorRect/Mudo/HSlider.value = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Master"))*100
	#print($ColorRect/ColorRect/Mudo/HSlider.value) 

func process(delta):
	if Input.is_action_just_pressed("ui_cancel"):
		resume()

func resume():
	if visible == true:
		visible = false
		get_tree().paused = false
	pass

func new_game():
	if visible == true:
		globals.reset_game()
	pass

func home():
	if visible == true:
		get_tree().paused = false
		get_tree().reload_current_scene()
	pass

func _on_botao_audio_button_up() -> void:
	if audioPlayer.playing:
		audioPlayer.playing = false
		AudioControl.mute = true
		#$AudioStreamPlayer.autoplay = false
	else:
		audioPlayer.playing = true
		AudioControl.mute = false
		#$AudioStreamPlayer.autoplay = true
	$ColorRect/ColorRect/Mudo/mute.visible = AudioControl.mute

func _on_h_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"),linear_to_db(value/100))
