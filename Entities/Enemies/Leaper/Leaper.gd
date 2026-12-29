extends "res://Entities/Enemies/Enemy.gd"

@onready var charge_sound := $ChargeSound

const AIRBORNE_TIME := 0.55
const DAMAGE := 0.5
const LUNGE_DAMAGE := 1.0

var pogo_timer : Timer
var tried_launch := false
var pogo_direction := Vector2.ZERO

func change_state(new_state):
	super(new_state)
	charge_sound.stop()
	vulnerable = true
	match new_state:
		&"alert":
			await get_tree().create_timer(0.5,false).timeout
			change_state(&"pogo")
		&"pogo":
			play_sound(&"boing",-5.0,0.7)
			play_animation(&"pogoed")
			pogo_direction = (Global.player.global_position-global_position).normalized()
			velocity = pogo_direction * randi_range(500,700) # 600
			sprite.flip_h = !sprite.flip_h
			animate_bounce(40.0, AIRBORNE_TIME, 1.5)
			await get_tree().create_timer(AIRBORNE_TIME,false).timeout
			if current_state == &"pogo":
				var rand = randi_range(0,14)
				if rand == 0 && !tried_launch: conditional_change(&"retreat",&"pogo") 
				else: conditional_change(&"pogo",&"pogo")
		&"retreat":
			velocity = -(Global.player.global_position-global_position).normalized() * 300
			sprite.flip_h = !sprite.flip_h
			animate_bounce(40.0, AIRBORNE_TIME/2, 1.5)
			await get_tree().create_timer(AIRBORNE_TIME/2,false).timeout
			if current_state == &"retreat": change_state(&"charge")
		&"charge":
			charge_sound.pitch_scale = 1.0
			charge_sound.play()
			play_sound(&"motorbike_start",-5)
			tried_launch = true
			velocity = Vector2.ZERO
			play_animation(&"charge")
			await get_tree().create_timer(0.8,false).timeout
			if current_state == &"charge": change_state(&"launched")
		&"launched":
			play_sound(&"motorbike_revved",-10.0)
			play_sound(&"swish",0.0,0.7)
			vulnerable = false
			pogo_direction = (Global.player.global_position-global_position).normalized()
			velocity = pogo_direction * 1500
			animate_bounce(50.0,1.0)
			await bounced
			if current_state == &"launched": change_state(&"alert")
		&"bump":
			play_sound(&"impact",0.0)
			play_sound(&"swish",-10.0,0.7)
			animate_bounce()
			await bounced
			play_sound(&"player_land",-20.0,0.7)
			change_state(&"alert")
		&"hurt":
			Global.place_sound(global_position,&"leaper_ow",-5.0)
		&"death":
			Global.place_sound(global_position,&"leaper_ow",-7.0,0.7)

func _physics_process(delta):
	super(delta)
	match current_state:
		&"alert":
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees, 0.0, delta*300)
		&"pogo":
			if check_hitbox():
				Global.player.velocity = pogo_direction * 1000
				velocity = pogo_direction * -500
				
				Global.player.receive_damage(DAMAGE)
				change_state(&"bump")
			
			animate_bounce()
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees, (Global.player.global_position-global_position).normalized().x*15, delta*200)
		&"retreat": 
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees, (Global.player.global_position-global_position).normalized().x*15, delta*200)
		&"charge":
			charge_sound.pitch_scale += delta
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees, 0.0, delta*300)
			face_pos(Global.player.global_position)
		&"launched":
			if check_hitbox():
				Global.player.velocity = pogo_direction * 1000
				velocity = pogo_direction * -400
				
				Global.player.receive_damage(DAMAGE)
				change_state(&"bump")
			 
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees, (global_position-Global.player.global_position).normalized().x*15, delta*500)
		&"bump":
			velocity.x = move_toward(velocity.x, 0.0, delta*1000)
			velocity.y = move_toward(velocity.y, 0.0, delta*1000)

func _ready():
	super()
	default_jump_height = 40.0

func on_collision(collision_instance : KinematicCollision2D):
	super(collision_instance)
	if collision_instance != null && collision_instance.get_collider() != null:
		if collision_instance.get_collider() is TileMapLayer or collision_instance.get_collider().is_in_group(&"enemy"):
			if current_state == &"launched":
				velocity = -collision_instance.get_travel() * 75
				change_state(&"bump")
