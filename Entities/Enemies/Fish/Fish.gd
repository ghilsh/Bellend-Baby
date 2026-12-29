extends "res://Entities/Enemies/Enemy.gd"

@onready var footsteps := $Footsteps

const INIT_MAG := 800.0
const DECEL := 700.0
const STOP_SPEED := 120.0
const HIT_SPEED := 250.0

var angle := Vector2.ZERO
var mag := 0.0
var splash_timer := 0.0
var consecutive_emerges_from_water := 0

func change_state(new_state):
	super(new_state)
	match current_state:
		&"alert":
			play_animation(&"charge")
			play_sound(&"stretch",-15.0,1.1)
			var time := 0.7
			if prev_state == &"hurt": time = 0.4
			await get_tree().create_timer(time,false).timeout
			conditional_change(&"lunge",&"alert")
		&"lunge":
			consecutive_emerges_from_water = 0
			mag = INIT_MAG
			play_animation(&"RESET")
			animate_bounce(40.0)
			angle = (Global.player.global_position-global_position).normalized()

func _physics_process(delta: float) -> void:
	super(delta)
	if velocity != Vector2.ZERO: splash_timer -= delta
	match current_state:
		&"lunge":
			velocity = angle * mag
			animate_bounce()
			face_pos(global_position+angle)
			if visible:
				if check_hitbox() && speed > 350.0:
					if Global.player.invince_time > 0.0: return
					Global.player.velocity = velocity.normalized() * 100
					angle = -velocity.normalized()
					mag = INIT_MAG
					
					Global.player.receive_damage(0.5)
				mag -= delta * (DECEL + 100*consecutive_emerges_from_water)
			else: 
				mag = INIT_MAG
				var player_direction = (Global.player.global_position-global_position).normalized()
				angle.x = move_toward(angle.x,player_direction.x,delta*0.8)
				angle.y = move_toward(angle.y,player_direction.y,delta*0.8)
			
			if mag < STOP_SPEED: change_state(&"alert")
			
			if velocity != Vector2.ZERO && !footsteps.playing:
				var pitch : float = (randi_range(80,120) / 100.0)
				footsteps.pitch_scale = pitch
				footsteps.play()
	
	if !visible:
		if !terrain_detector.has_overlapping_bodies():
			visible = true
			animate_bounce(40.0)
			play_animation(&"bounce")
			vulnerable = true
			consecutive_emerges_from_water += 1

func on_water():
	visible = false
	vulnerable = false
	if splash_timer < 0.0 && velocity != Vector2.ZERO:
		create_splash(Vector2(1.2,1))
		splash_timer = 0.1

func on_collision(collision_instance : KinematicCollision2D):
	super(collision_instance)
	if collision_instance != null && collision_instance.get_collider() != null && current_state == &"lunge":
		var collider := collision_instance.get_collider()
		if collider is TileMapLayer or collider.is_in_group(&"enemy"):
			var normal := collision_instance.get_normal()
			if normal.x != 0.0: 
				angle.x = normal.x * abs(collision_instance.get_travel().normalized().x)
				if angle.x == 0.0: angle.x = normal.x # fail safe, sometimes travel is wrong direction
			if normal.y != 0.0: 
				angle.y = normal.y * abs(collision_instance.get_travel().normalized().y)
				if angle.y == 0.0: angle.y = normal.y # fail safe, sometimes travel is wrong direction
			animate_bounce(40.0)
			play_animation(&"bounce")
