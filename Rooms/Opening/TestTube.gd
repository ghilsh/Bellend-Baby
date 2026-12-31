extends StaticBody2D

@export var has_player := false

@onready var player_pivot := $Pivot/PlayerPivot

const ROTATE_MAX := 5.0

var state := &"start"
var rotate_tween : Tween
var hits := 0
var sfx_vol := 0.0

func _ready():
	change_state(&"start")
	player_pivot.rotation_degrees = -ROTATE_MAX
	player_pivot.visible = has_player
	start_rotate_tween()

func change_state(new_state):
	if !has_player: return
	state = new_state
	match state:
		&"start":
			$"../Murmur".play()
			await get_tree().process_frame
			Global.camera.cutscene_offset.y = 420
			await get_tree().create_timer(3.5,false).timeout
			$"../Flasher".play(&"flash")
			await get_tree().create_timer(0.2).timeout
			$"../Murmur".stop()
			$"../Alarm".play()
			await get_tree().create_timer(0.5,false).timeout
			get_tree().call_group(&"scientist",&"change_state",&"alarmed")
			await get_tree().create_timer(1.4,false).timeout
			change_state(&"idle")
			await get_tree().create_timer(0.1,false).timeout
			$"../Crowbar".global_position = $"../Scientist".global_position
			$"../Crowbar".visible = true
			$"../Crowbar".animate_bounce(50.0)
			await get_tree().create_timer(0.6,false).timeout
			$"../TutorialSpikes".visible = true
			$"../SpikeRise".play()
		&"hit":
			if hits == 3: 
				Global.first_time = true
				Global.restart_game(3,true)
				var explosion_sound = Global.create_2d_sound(&"explode",10.0,1.2)
				var splash_sound = Global.create_2d_sound(&"splash",15.0,1.0)
				for sound in [explosion_sound, splash_sound]:
					get_tree().root.add_child(sound)
					sound.global_position = global_position
			else: 
				$TestTubeCracks.frame += 1
				sfx_vol += 8.0

func _process(delta):
	if !has_player: return
	match state:
		&"start":
			Global.camera.cutscene_offset.y = lerp(Global.camera.cutscene_offset.y,0.0,delta*0.7)

func start_rotate_tween():
	rotate_tween = create_tween()
	rotate_tween.tween_property(player_pivot,"rotation_degrees",ROTATE_MAX,2.0).set_trans(Tween.TRANS_SINE)
	rotate_tween.tween_property(player_pivot,"rotation_degrees",-ROTATE_MAX,2.0).set_trans(Tween.TRANS_SINE)
	await rotate_tween.finished
	if state != &"hit": start_rotate_tween()

func _input(event):
	if event.is_action_pressed(&"use") && state == &"idle":
		hits += 1
		Global.place_sound(global_position,&"glass",sfx_vol)
		Global.place_sound(global_position,&"impact",sfx_vol)
		Global.camera.set_screenshake(25)
		Global.camera.tween_zoom(Global.camera.zoom.x+0.2,0.1)
		change_state(&"hit")
		rotate_tween.kill()
		rotate_tween = create_tween()
		rotate_tween.tween_property(player_pivot,"scale",Vector2(1.4,1.4),0.1)
		rotate_tween.parallel().tween_property(player_pivot,"rotation_degrees",5.0,0.1)
		rotate_tween.tween_property(player_pivot,"scale",Vector2(0.95,0.95),0.1)
		rotate_tween.parallel().tween_property(player_pivot,"rotation_degrees",-5.0,0.1)
		rotate_tween.tween_property(player_pivot,"scale",Vector2(1.0,1.0),0.1)
		rotate_tween.parallel().tween_property(player_pivot,"rotation_degrees",0.0,0.1)
		await rotate_tween.finished
		change_state(&"idle")
