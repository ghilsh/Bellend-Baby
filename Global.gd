extends Node

@onready var trans_scene := preload("res://UI/TransitionScreen.tscn")
@onready var pause_scene := preload("res://UI/Pause.tscn")

var current_floor := 3
var floor_gen := {
	3:{&"Start":1,&"Easy":1,&"Normal":3,&"Hard":1,&"End":1},
	2:{&"Start":1,&"Easy":1,&"Normal":3,&"Hard":1,&"End":1},
	1:{&"Start":1,&"Easy":1,&"Normal":3,&"Hard":1,&"End":1}
}

var items_list := {
	&"Melee":
		[preload("res://Entities/Items/Crowbar.tscn"),preload("res://Entities/Items/Lightsaber.tscn")],
	&"Supplemental":
		[preload("res://Entities/Items/Knife.tscn"),preload("res://Entities/Items/Axe.tscn")],
	&"Ranged":
		[preload("res://Entities/Items/Gun.tscn"),preload("res://Entities/Items/LaserGun.tscn")]
}

var player : CharacterBody2D
var camera : Camera2D
var mouse_angle : Vector2
var camera_offset := Vector2(0,18)
var current_slot := 0

var rooms_queue := []
var saved_inventory := { 0:["res://Entities/Items/Crowbar.tscn",30.0], 1:["res://Entities/Items/Knife.tscn",30.0],2:null,3:null}#{0:null, 1:null, 2:null, 3:null}
var last_weapon
var saved_hp = 0.0
var can_force_enemy_groups := true
var no_food_drop := 0
var no_weapon_drop := 0
var weapon_drop_cycle := 0
var rand_ranged_value := 0
var can_pause := false
var mouse_pos : Vector2
var total_damage := 0.0
var total_time := 0.0
var current_room := 0
var max_rooms := 0
var progress_time := false
var first_time := false
var in_cutscene := false
var show_timer := false
var show_damage := false
var can_shake := true
var bested_spikes := false

func _ready():
	randomize()
	process_mode = Node.PROCESS_MODE_ALWAYS
	last_weapon = Global.items_list[&"Melee"][0]

func _process(delta):
	if progress_time && !get_tree().paused: total_time += delta

func _input(event):
	if event.is_action_pressed("fullscreen"): toggle_fullscreen()
	if event.is_action_pressed("pause") && !event.is_echo(): toggle_pause()

func toggle_pause():
	if !can_pause: return
	var viewport := get_viewport()
	if get_tree().paused:
		for node in get_tree().get_nodes_in_group(&"pause"):
			if node.closing: await node.closed
			node.queue_free()
			get_tree().paused = false
		if get_tree().get_nodes_in_group(&"trans") == []: Input.warp_mouse(mouse_pos)
	else:
		mouse_pos = viewport.get_mouse_position()
		var pause = pause_scene.instantiate()
		get_tree().get_root().add_child(pause)
		get_tree().paused = true

func generate_floor():
	randomize()
	max_rooms = 0
	rooms_queue = []
	var difficulty_order = floor_gen[current_floor]
	for value in difficulty_order.keys():
		var string_start = "res://Rooms/Floor0"+str(current_floor)+"/"+value+"/"
		var rooms_list = ResourceLoader.list_directory(string_start)
		for file in rooms_list:
			if file.get_extension() != &"tscn": rooms_list.remove_at(rooms_list.find(file))
		var amount = difficulty_order[value]
		if value != &"Start" && value != &"End":
			max_rooms += amount
		add_rooms(rooms_list,amount,string_start)

func add_rooms(rooms_list,amount,string_start):
	if amount > 0:
		amount -= 1
		var rand = randi_range(0,rooms_list.size()-1)
		var room_string = rooms_list[rand]
		var room = load(string_start+room_string+"/")
		rooms_queue.append(room)
		rooms_list.remove_at(rand)
		add_rooms(rooms_list,amount,string_start)

func create_2d_sound(sound_string, vol : float = 0.0, pitch_mult : float = 1.0):
	if sound_string == &"": return
	var audio_player := AudioStreamPlayer2D.new()
	audio_player.volume_db = vol
	if pitch_mult != 0.0: audio_player.pitch_scale = (randi_range(85,115) / 100.0) * pitch_mult
	audio_player.stream = load("res://Assets/Sounds/"+sound_string+".ogg")
	audio_player.autoplay = true
	audio_player.finished.connect(audio_player.queue_free)
	return audio_player

func place_sound(pos,sound_string, vol : float = 0.0, pitch_mult : float = 1.0):
	var audio = create_2d_sound(sound_string,vol,pitch_mult)
	if get_tree().current_scene == null: return
	get_tree().current_scene.add_child(audio)
	audio.global_position = pos

func toggle_fullscreen():
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func change_scene(destination,time := 0.5, fade_white := false):
	var trans := trans_scene.instantiate()
	trans.destination = destination
	trans.time = time
	trans.white = fade_white
	add_child(trans)

func next_room():
	var destination = preload("res://Rooms/TitleOld.tscn") # fail safe
	if current_floor == 0: destination = preload("res://Rooms/Results/Results.tscn")
	elif rooms_queue != []:
		destination = rooms_queue[0]
		Global.rooms_queue.remove_at(0)
	change_scene(destination,1.0)
	save_items()
	can_pause = false

func save_items():
	if player == null: return
	saved_hp = player.hp
	for entry in player.inventory:
		if player.inventory[entry] == null: saved_inventory[entry] = null
		else:
			var item = player.inventory[entry]
			saved_inventory[entry] = [item.get_scene_file_path(),item.durability]

func setup_inventory():
	if saved_hp != 0.0: player.hp = saved_hp
	get_tree().call_group(&"overlay",&"update_health")
	
	for entry in saved_inventory:
		if saved_inventory[entry] != null:
			var new_item = saved_inventory[entry][0]
			var new_scene = load(new_item).instantiate()
			get_tree().current_scene.add_child(new_scene)
			player.inventory[entry] = new_scene
			new_scene.durability = saved_inventory[entry][1]
			if current_slot == entry: new_scene.change_state(&"held")
			else: new_scene.change_state(&"pocketed")

func reset_gamestate():
	can_pause = true
	no_food_drop = 0
	no_weapon_drop = 3
	weapon_drop_cycle = 0
	rand_ranged_value = randi_range(0,2)
	can_force_enemy_groups = false
	player.hp = player.MAX_HP
	saved_hp = player.MAX_HP
	current_slot = 0
	saved_inventory = {0:null, 1:null, 2:null, 3:null}
	get_tree().call_group(&"overlay",&"update_health")
	last_weapon = Global.items_list[&"Melee"][0]

func restart_game(floor_to_go := 3, fade_white := false):
	current_floor = floor_to_go
	generate_floor()
	change_scene(rooms_queue[0],0.5,fade_white)
	rooms_queue.remove_at(0)
	total_damage = 0.0
	progress_time = false
	total_time = 0.0
	in_cutscene = false

func get_onscreen_time(inputted_time := total_time):
	var milliseconds := fmod(inputted_time,1) * 100
	var seconds := fmod(inputted_time,60)
	var minutes := fmod(inputted_time,3600) / 60.0
	return "%02d:" % minutes + "%02d." % seconds + "%02d" % milliseconds
