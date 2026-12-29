extends Node2D

@onready var title_scene := preload("res://Rooms/Title/Title.tscn")

@onready var explosion := $BackLayer/Explosion
@onready var camera := $Camera2D
@onready var overlay := $Overlay
@onready var rank_label := $Overlay/Rank/RankLabel
@onready var rank_sound := $RankSound

var target_pos : Vector2
var state := 0
var displayed_time := 0.0
var displayed_damage := 0.0
var shake_offset := Vector2.ZERO
var shake_strength := 0.0
var rank := 0
var loop_count := false

const CAMERA_INIT_POS := Vector2(736.0,324.0)
const CAMERA_FINAL_POS := Vector2(576.0,324.0)

signal tweened_visible
signal tweened_type

func _ready():
	if Global.total_damage > 0.0: rank += 1
	if Global.total_damage > 8.0: rank += 1
	if Global.total_damage > 12.0: rank += 1
	if rank <= 1: Ngio.request("Medal.unlock", {"id": 96076})
	if Global.total_time <= 240.0: Ngio.request("Medal.unlock", {"id": 96077})
	Ngio.request("ScoreBoard.postScore", {"id": 16632, "value": Global.total_damage*100.0})
	
	match rank:
		0:
			rank_label.text = &"SICK!!!"
			rank_label.modulate = Color(0.917, 0.96, 0.442)
			rank_sound.stream = load("res://Assets/Sounds/cheer.ogg")
		1:
			rank_label.text = &"SICK!!!"
			rank_label.modulate = Color(0.53, 1.0, 1.0)
			rank_sound.stream = load("res://Assets/Sounds/cheer.ogg") 
		2:
			rank_label.text = &"NICE!"
			rank_label.modulate = Color(0.502, 0.96, 0.442)
			rank_sound.stream = load("res://Assets/Sounds/yay.ogg")
			rank_sound.volume_db = -12.0
			rank_sound.pitch_scale = 1.5
		3:
			rank_label.text = &"DOGSHIT"
			rank_label.modulate = Color(0.804, 0.211, 0.251)
			rank_sound.stream = load("res://Assets/Sounds/fart.ogg")
	
	shake_timeout()
	$Overlay/Time/DisplayedTime.text = Global.get_onscreen_time(0.0)
	target_pos = CAMERA_INIT_POS
	create_tween().tween_property(self,"target_pos",CAMERA_FINAL_POS,3.5).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(2.5,false).timeout
	explosion.emitting = true
	$Outside.stop()
	$Explode.play()
	await get_tree().create_timer(0.1,false).timeout
	
	$BackLayer/BabyBack/AnimationPlayer.play(&"jump")
	var explode_tween := create_tween()
	explode_tween.tween_property($BackLayer/Lab,"modulate",Color(1,1,1,0),0.15).set_trans(Tween.TRANS_SINE)
	explode_tween.parallel().tween_property($BackLayer/Lab,"scale",Vector2(2.0,0.1),0.2).set_trans(Tween.TRANS_SINE)
	shake_strength = 20.0
	
	await get_tree().create_timer(1.3,false).timeout
	$Baby/AnimationPlayer.play(&"land")
	await get_tree().create_timer(0.3,false).timeout
	shake_strength = 10.0
	create_tween().tween_property(overlay,"offset",Vector2(600.0,0),0.5).set_trans(Tween.TRANS_SINE)
	Radio.change_song(&"results")
	await get_tree().create_timer(1.0,false).timeout
	next_state()

func next_state():
	state += 1
	match state:
		1:
			set_baby_frame(3)
			type_text($Overlay/TimeTaken)
			await tweened_type
			next_state()
		2:
			tween_visible($Overlay/Time)
			await tweened_visible
			next_state()
		3:
			loop_count = true
		4:
			loop_count = false
			await get_tree().create_timer(0.1,false).timeout
			type_text($Overlay/DamageTaken)
			await tweened_type
			next_state()
		5:
			tween_visible($Overlay/Damage)
			await tweened_visible
			next_state()
		6:
			loop_count = true
		7:
			loop_count = false
			type_text($Overlay/FinalRanking)
			await tweened_type
			next_state()
		8:
			await get_tree().create_timer(0.4,false).timeout
			tween_visible($Overlay/Rank)
			rank_sound.play()
			if rank >= 3: set_baby_frame(4)
			elif rank == 2: set_baby_frame(5)
			else: set_baby_frame(6)
			await tweened_visible
			next_state()
	#	9:
	#		await get_tree().create_timer(5.0,false).timeout
	#		next_state()
		10:
			Global.change_scene(title_scene,1.5)

func _process(delta):
	if loop_count && !$Count.is_playing(): $Count.play()
	shake_strength = lerp(shake_strength,0.0,5.0*delta)
	var viewport := get_viewport()
	var center := viewport.get_visible_rect().size / 2.0
	var mouse_pos = (viewport.get_mouse_position() - center) / 50.0
	
	Global.mouse_angle = mouse_pos.normalized()
	
	camera.global_position = target_pos + Global.mouse_angle - mouse_pos + shake_offset*shake_strength
	
	match state:
		3:
			displayed_time += delta*360.84
			if displayed_time > Global.total_time:
				displayed_time = Global.total_time
				next_state()
			$Overlay/Time/DisplayedTime.text = Global.get_onscreen_time(displayed_time)
		6:
			displayed_damage += 1.0
			if displayed_damage > Global.total_damage:
				displayed_damage = Global.total_damage
				next_state()
			$Overlay/Damage/DisplayedDamage.text = str(displayed_damage)

func _input(event):
	if event.is_action_pressed(&"use") && !event.is_echo():
		match state:
			3:
				displayed_time = Global.total_time
				next_state()
				$Overlay/Time/DisplayedTime.text = Global.get_onscreen_time(displayed_time)
			6:
				displayed_damage = Global.total_damage
				next_state()
				$Overlay/Damage/DisplayedDamage.text = str(displayed_damage)
			9:
				next_state()

func tween_visible(subject):
	$Swish.pitch_scale = randi_range(150,300) / 1000.0
	$Swish.volume_db = -12.0
	$Swish.play()
	var vis_tween := create_tween()
	subject.position.x -= 10.0
	vis_tween.tween_property(subject,"modulate",Color(1,1,1,1),0.3)
	vis_tween.parallel().tween_property(subject,"position",subject.position+Vector2(10,0),0.3)
	await get_tree().create_timer(0.9,false).timeout
	emit_signal("tweened_visible")

func type_text(subject):
	tween_visible(subject)
	var type_tween := create_tween()
	type_tween.tween_property(subject,"visible_ratio",1.0,0.5)
	await get_tree().create_timer(1.2,false).timeout
	emit_signal("tweened_type")

func shake_timeout():
	if !Global.can_shake: shake_strength = 0.0
	shake_offset = Vector2(randf_range(-shake_strength,shake_strength),randf_range(-shake_strength,shake_strength))
	
	await get_tree().create_timer(0.01,false).timeout
	shake_timeout()

func set_baby_frame(new_frame):
	$Baby/AnimationPlayer.play(&"bounce")
	await get_tree().create_timer(0.1,false).timeout
	$Baby/Sprite2D.frame = new_frame
