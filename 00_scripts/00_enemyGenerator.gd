class_name EnemyGenerator extends Node

var lins = [null,null,null,null,null,null,null,null,null]
var cols = [null,null,null,null,null,null,null,null,null]
var enemy_list = {
	0:preload("res://02_obstacles/02_enemy_lvl_0.tscn"), 
	1:preload("res://02_obstacles/02_enemy_lvl_1.tscn"), 
	2:preload("res://02_obstacles/02_enemy_lvl_2.tscn"), 
	3:preload("res://02_obstacles/02_enemy_lvl_3.tscn"), 
	4:preload("res://02_obstacles/02_enemy_lvl_4.tscn"), 
	5:preload("res://02_obstacles/02_enemy_lvl_5.tscn"), 
	6:preload("res://02_obstacles/02_enemy_lvl_6.tscn"), 
	7:preload("res://02_obstacles/02_enemy_lvl_7.tscn"), 
	8:preload("res://02_obstacles/02_enemy_lvl_8.tscn"), 
	9:preload("res://02_obstacles/02_enemy_lvl_9.tscn")}
var enemy_list_ok : bool = false
var enemy_buffer = []
var trash_lin = null
#var enemy_data = preload("res://02_obstacles/02_obstacles_metadata.tres")['data']
var enemy_data #= preload("res://02_obstacles/02_metadata.txt")
var max_lin
var coord
var enemies_node
var global

func _ready():
	enemy_data = load_file("res://02_obstacles/02_metadata.txt")

func settings(_coord_node, _enemies_node, _global):
	coord = _coord_node
	enemies_node = _enemies_node
	global = _global
	load_obstacles()
	_generate(_global.difficulty_level, _global.wave_level)


func _generate(_lvl, _wave_lvl):
	max_lin = 4 + _wave_lvl
	var _qtt = _set_qtt(_lvl)
	_set_trash(_wave_lvl)
	generate_enemies(_qtt, _lvl, _wave_lvl)
	_set_timer(_lvl, _wave_lvl)


func _set_timer(_lvl, _wave_lvl):
	if global != null and global.is_inside_tree():
		await global.get_tree().create_timer(2,false).timeout
		if global != null and global.is_inside_tree():
			_generate(global.difficulty_level, global.wave_level)


func _set_trash(_wave_lvl):
	var _last_trash = trash_lin
	var _new_trash = []
	if _last_trash == null:
		trash_lin = RandomNumberGenerator.new().randi_range(0, max_lin - 1)
	else:
		#lins[trash_lin] = null if 'trash' in str(lins[trash_lin]) else lins[trash_lin]
		_new_trash = [_last_trash] + range(_last_trash+1,_last_trash+3) + range(_last_trash-1,_last_trash-3,-1)
		trash_lin = _new_trash.filter(func(a): return a > -1 and a < max_lin)
		trash_lin = max_lin if trash_lin == null or trash_lin.size() == 0 else trash_lin.pick_random()
	lins[trash_lin] = "trash"
	var _inst_trash = load("res://03_Collectable/03_lvl0_trash.tscn").instantiate()
	var global_pos = Vector2.ZERO
	global_pos.y = coord.get_children().filter(func(c): return "R"+str(trash_lin) in c.name)[0].global_position.y
	global_pos.x = coord.get_children().filter(func(c): return "C"+str(0) in c.name)[0].global_position.x
	_inst_trash.global_position = Vector2(global_pos)
	enemies_node.add_child(_inst_trash)


func _set_qtt(_lvl):
	#var max_lvl_qtd = int((_lvl)/2)+1
	var max_lvl_qtd = min(int(_lvl/4)+3,max_lin)
	return RandomNumberGenerator.new().randi_range(1,max_lvl_qtd)


func generate_enemies(_qtt, _lvl, _wave_lvl):
	var possible_enemies = range(_lvl+1)
	for _ii in range(_qtt):
		var _enemy = EnemyManager.new()
		_enemy.id = possible_enemies.pick_random()
		_enemy.type = ""
		_enemy.lin = range(lins.size()).filter(func(l): return lins[l]==null and l<=max_lin).pick_random() if _enemy.id not in [6,7] else 0 if _enemy.id in [6] else max_lin
		lins[_enemy.lin] = _enemy.id
		_enemy.col = 0 if _enemy.id in [0,1,2,3,4,8] else 9 if _enemy.id in [5] else RandomNumberGenerator.new().randi_range(0,8)
		
		var _inst_enemy = enemy_list[_enemy.id].instantiate()
		_inst_enemy.name = 'enemy_'+str(_enemy.id)
		var global_pos = Vector2.ZERO
		global_pos.y = coord.get_children().filter(func(c): return "R"+str(_enemy.lin) in c.name)[0].global_position.y
		global_pos.x = coord.get_children().filter(func(c): return "C"+str(_enemy.col) in c.name)[0].global_position.x
		_inst_enemy.global_position = Vector2(global_pos)
		
		enemies_node.add_child(_inst_enemy)
		_enemy.queue_free()
	#print(lins)
	for ii in range(lins.size()):
		lins[ii] = null

func load_file(filePath):
	var file = FileAccess.open(filePath, FileAccess.READ)
	var content = file.get_as_text()
	file.close()
	return JSON.parse_string(content)


func load_obstacles():
	#var dir = DirAccess.open("res://02_obstacles/")
	#for item in dir.get_files():
		#if "lvl" in item and "tscn" in item:
			#var obstacle_scene = "res://02_obstacles/" + item
			#var _lvl = item.substr(item.find("_lv")+4,2)
			#_lvl = _lvl.replace("_","")
			#var _obstacle = load(obstacle_scene)
			#enemy_list[int(_lvl)] = _obstacle
	enemy_list_ok = true


#=======================================
