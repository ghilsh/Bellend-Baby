extends Node2D

@export var exit := true

@onready var sprite := $AnimatedSprite2D
@onready var player_area := $PlayerDetector
@onready var warp := $Warp
@onready var animation_player := $AnimationPlayer

var warping := false

func _ready():
	add_to_group("elevator")
	if exit:
		match Global.current_floor:
			3: 
				Ngio.request("Medal.unlock", {"id": 96073})
				if Global.total_damage == 0.0: Ngio.request("Medal.unlock", {"id": 96078})
			2: Ngio.request("Medal.unlock", {"id": 96074})
			1: Ngio.request("Medal.unlock", {"id": 96075})
		player_area.body_entered.connect(detect_player.bind(true))
		player_area.body_exited.connect(detect_player.bind(false))
		warp.body_entered.connect(warp_player)
		Radio.fade_song(&"elevator",0.5)
	else: 
		close()
		await get_tree().process_frame
		Global.camera.zoom = Vector2(1.5,1.5)
		Global.camera.tween_zoom(1.0,0.5)
		Global.place_sound(global_position,&"elevator_ding",-5.0)
		Global.place_sound(global_position,&"elevator_open",-10.0,0.8)
		Radio.fade_song(&"floor"+str(Global.current_floor))
		Global.current_room = 0

func detect_player(body,entered):
	if warping: return
	if body.is_in_group(&"player"):
		if entered: sprite.play(&"default")
		else: sprite.play_backwards(&"default")
	Global.place_sound(global_position,&"elevator_open",-10.0,0.8)
	animation_player.stop()
	animation_player.play(&"bounce")

func warp_player(body):
	if body.is_in_group(&"player"):
		warping = true
		body.animation_player.stop()
		body.change_state(&"elevator")
		if Global.current_floor == 1: 
			Global.progress_time = false
			Radio.fade_song()
		body.velocity = ((global_position-Vector2(0,200))-body.global_position).normalized() * 100
		
#		Global.current_floor -= 1
#		Global.generate_floor()
#		Global.next_room()
		Global.save_items()
		Global.change_scene(preload("res://Rooms/ElevatorTransition.tscn"),1.0)
		
		Global.camera.tween_zoom(3.0,1.0)
		Global.camera.follow_target = false
		create_tween().tween_property(Global.camera,"global_position",global_position-Vector2(0,42),1.0)
		for item in get_tree().get_nodes_in_group(&"item"):
			if item.current_state != &"idle":
				create_tween().tween_property(item,"modulate",Color(1,1,1,0),0.15)

func close():
	sprite.play_backwards(&"default")
	animation_player.play(&"bounce")
