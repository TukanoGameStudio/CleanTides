extends Node

var volume : int = 80
var mute : bool = false
var difficulty_level = 0
var can_start : bool = false
#var previous_difficulty_level = -1

var wind_speed = 18 #m/s
var target_wind_speed = wind_speed #m/s
const range_wind_speed = 3 #m/s
const delta_wind_speed = 0.6 #m/s
const max_wind_speed = 18 #m/s
const min_wind_speed = 8 #m/s
var wind_speed_screen

var wave_speed_base
const wave_speed_factor = 0.97
const delta_wave_speed = 200 #m/s

var wave_height
var wave_level = 1
const wave_height_factor = 0.025
const min_wave_height = 1.5 #m
const max_wave_height = 8.5 #m
const height_pixel_a = -20.0
const height_pixel_b = 488.0
const height_pixel_wave = 220.0

var wave_angle = 0.0 #rad
const delta_angle = PI #rad

var wave_duration = 2 #s
const min_wave_duration = 5 #s
const max_wave_duration = 10 #s
var wave_timer 

var t0_score_timer
var time_passed = 0
var actual_score = 0
var save_path = 'user://wavegame_save.txt'
var records = {}
var score_screen
@export var stabilize_bar : Node2D

var enemy_generator : EnemyGenerator
var obstacle_list = {0:[], 1:[], 2:[], 3:[], 4:[], 5:[], 6:[], 7:[], 8:[], 9:[], 10:[]}
var obstacle_buffer = []
const min_obstacle_line_respawn = 704.0
var max_obstacle_line_respawn = 0.0 #$Node2D/Onda_fundo_topo/Marcador_topo.position.y
const left_obstacle_respawn = -128.0
const right_obstacle_respawn = 1280.0
var left_respawn_line = []
var right_respawn_line = []

var trash_dict = {}
var trash_list = []
var trash_count = 0

var player_character


#=== Functions ===
func _ready():
	enemy_generator = EnemyGenerator.new()
	enemy_generator.settings($Node2D/Onda/PontoNascimento, $Node2D/Onda/Onda_fundo_topo/Obstacles, self)
	records = get_parent().load_data()
	initiate_screen()
	_update_language()
	audio_update()
	_instrunctions()
	


func _instrunctions():
	$Instrucoes.visible = true
	get_tree().paused = true
	pass


func _GameStart():
	reset_score_timer()
	show_level_sign()
	can_start = true
	await get_tree().create_timer(wave_duration,false).timeout
	update_wind_speed()


func _physics_process(delta: float) -> void:
	if is_inside_tree() and can_start:
		start_score_timer(delta)
		wave_angle += delta_angle * delta
		if wave_angle > PI * 2:
			wave_angle -= PI * 2
		update_wave_parameters(delta)
		update_difficulty_level()
		if Input.is_action_just_pressed("ui_cancel"):
			pause_game()


func initiate_screen():
	wind_speed_screen = get_tree().get_nodes_in_group("wind_speed_value_score")[0]
	score_screen = get_tree().get_nodes_in_group("time_value_score")[0]


func update_wind_speed(): #chamada uma vez para mudar a "batelada" de velocidade do vento
	var ranked_min = (int((9-difficulty_level)/9))*10+min_wind_speed + RandomNumberGenerator.new().randf_range(-0.5,0.5)
	var new_wind_speed = RandomNumberGenerator.new().randf_range(wind_speed - range_wind_speed, wind_speed + range_wind_speed)
	target_wind_speed = max(min(new_wind_speed,max_wind_speed),ranked_min)
	wave_duration = RandomNumberGenerator.new().randi_range(min_wave_duration,max_wave_duration)
	var wave_proportion = int((target_wind_speed-8)/10)
	wave_level = 1 if wave_proportion < 0.25 else 2 if wave_proportion < 0.5 else 3 if wave_proportion < 0.75 else 4
	if is_inside_tree() != false:
		await get_tree().create_timer(wave_duration,false).timeout
		update_wind_speed()


func update_wave_parameters(delta): #chama constantemente para atualização até velocidade correspondente de onda
	wind_speed = move_toward(wind_speed,target_wind_speed,delta_wind_speed * delta)
	wind_speed_screen.text = "%02.1f m/s" % wind_speed
	wave_speed_base = wind_speed * wave_speed_factor
	wave_height = wave_height_factor * wind_speed**2
	max_obstacle_line_respawn = $Node2D/Onda/Onda_fundo_topo/Marcador_fundo_topo.global_position.y
	$Node2D/Onda/Onda_fundo_topo.global_position.y = height_pixel_a * wind_speed + height_pixel_b +25
	$Node2D/Onda_frente.global_position.y = height_pixel_a * wind_speed + height_pixel_b -120#- height_pixel_wave


func reset_score_timer():
	actual_score = 0
	time_passed = 0
	#t0_score_timer = Time.get_ticks_msec()


func start_score_timer(delta):
	time_passed += delta
	actual_score = int(time_passed)#int((Time.get_ticks_msec() - t0_score_timer)/1000)
	if score_screen:
		score_screen.text = "%05d s" % (actual_score)


func update_difficulty_level():
	var previous_difficulty_level = difficulty_level
	difficulty_level = min(int(actual_score/30.),10)
	if previous_difficulty_level != difficulty_level:
		print("Previous level: ", previous_difficulty_level,"\tNew level: ",difficulty_level)
		if difficulty_level < 10:
			$LevelSign/Panel/Label.text = "Level " + "%2d" % difficulty_level if Language_Control.language == Language_Control.language_options.en else "Nível " + "%2d" % difficulty_level
		else:
			$LevelSign/Panel/Label.text = "-- Endless --" if Language_Control.language == Language_Control.language_options.en else "-- Infinito --"
		show_level_sign()


func show_level_sign():
	$LevelSign.visible = true
	await get_tree().create_timer(1,false).timeout
	hide_level_sign()

func hide_level_sign():
	$LevelSign.visible = false

func pause_game():
	$PauseMenu/ColorRect/ColorRect/Seletor.menu = $PauseMenu/ColorRect/ColorRect/Seletor.menu_type.pause
	$PauseMenu.visible = true
	get_tree().paused = true

func game_over():
	get_tree().get_first_node_in_group('audioEndGame').play(0)
	$GameOverMenu/Seletor.menu = $GameOverMenu/Seletor.menu_type.gameOver
	var actual_results = {
		'duracao': "%05d s" % actual_score,
		'lixo': "%05d" % trash_count,
		'total': "%05d" % (actual_score + 30 * trash_count)
	}
	if records == null or actual_results['total'] > records['total']:
		records = actual_results
		var json_string = JSON.stringify(records)
		var file = FileAccess.open_encrypted_with_pass(save_path, FileAccess.WRITE,"save_game")
		if file:
			file.store_string(json_string)
			file.close()
	$GameOverMenu.visible = true
	$GameOverMenu/Duracao_valor.text = actual_results['duracao']
	$GameOverMenu/Lixo_valor.text = actual_results['lixo']
	$GameOverMenu/Pontuacao_valor.text = actual_results['total']
	get_tree().paused = true


func reset_game():
	$GameOverMenu.visible = false
	get_tree().paused = false
	print(get_tree().get_node_count())
	#for _enemy in get_tree().get_nodes_in_group('enemy'):
		#_enemy.queue_free()
	#for _trash in get_tree().get_nodes_in_group('trash'):
		#_trash.queue_free()
	#for _player in get_tree().get_nodes_in_group('player'):
		#_player.queue_free()
	print(get_tree().get_node_count())
	get_node('/root/GerenciadorTelas').change_screen("game")
	queue_free()
	#get_tree().reload_current_scene()


func wave_out_limits(body: Node2D) -> void:
	if body.is_in_group('player'):
		game_over()


func _update_language():
	if Language_Control.language == Language_Control.language_options.en:
		$Instrucoes/Panel/Instrucoes.text = "Instructions:\n1. Get the trash;\n2. Avoid the animals.\n\nGood luck!"
		$Instrucoes/Panel/Instrucoes/Legend.text = "Move\n\n\nStabilize"
		$Instrucoes/Panel/Continue.text = 'Press "Stabilize" button'
		$GameOverMenu/ColorRect/Label.text = "Game Over"
		$GameOverMenu/Duracao_rotulo.text = "Total time  "
		$GameOverMenu/Lixo_label.text = "Collected trash  "
		$GameOverMenu/Pontuacao_label.text = "Total points  "
		$GameOverMenu/Botao_JogarNovamente.text = "Play again"
		$GameOverMenu/Botao_Principal.text = "Title Screen"
		$Node2D/wind_speed/Control/Label.text = "Wind speed"
		$Node2D/Score/Label.text = "Time"
		$LevelSign/Panel/Label.text = "Level 0"
	else:
		$Instrucoes/Panel/Instrucoes.text = "Instruções:\n1. Pegue o lixo;\n2. Evite os animais.\n\nBoa sorte!"
		$Instrucoes/Panel/Instrucoes/Legend.text = "Movimentar\n\n\nEstabilizar"
		$Instrucoes/Panel/Continue.text = 'Aperte o botão "Estabilizar"'
		$GameOverMenu/ColorRect/Label.text = "Fim de jogo"
		$GameOverMenu/Duracao_rotulo.text = "Tempo total  "
		$GameOverMenu/Lixo_label.text = "Lixo coletado  "
		$GameOverMenu/Pontuacao_label.text = "Pontuação total  "
		$GameOverMenu/Botao_JogarNovamente.text = "Jogar de novo"
		$GameOverMenu/Botao_Principal.text = "Tela inicial"
		$Node2D/wind_speed/Control/Label.text = "Vel. do vento"
		$Node2D/Score/Label.text = "Tempo"
		$LevelSign/Panel/Label.text = "Nível 0"

func audio_update():
	if AudioControl.mute == true:
		$AudioStreamPlayer.playing = false
	else:
		$AudioStreamPlayer.playing = true
	pass
