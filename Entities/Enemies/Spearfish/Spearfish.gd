extends "res://Entities/Enemies/Enemy.gd"

var angle := Vector2.ZERO
var mag := 0.0
var splash_timer := 0.0
var can_bounce := 0.0
var non_zero_vel : Vector2

const SWIM_MAG := 800.0
const LUNGE_SPEED_INIT := 750.0
const LUNGE_SPEED_MAX := 1500.0
const LUNGE_ACCEL := 2000.0

func change_state(new_state):
	super(new_state)
	vulnerable = true
	match current_state:
		&"alert":
			var time := 0.5
			if prev_state == &"swimming": time = 0.2
			await get_tree().create_timer(time,false).timeout
			conditional_change(&"charge",&"alert")
		&"charge":
			play_animation(&"charge")
			play_sound(&"stretch",-5.0,0.8)
			await get_tree().create_timer(0.7,false).timeout
		#	if current_state != &"swimming" && prev_state != &"swimming": change_state(&"leap")
			conditional_change(&"leap",&"charge")
		&"leap":
			play_sound(&"boing",0.0,0.7)
			play_sound(&"swish",-10.0,0.4)
			can_bounce = 0.05
			play_animation(&"leap")
			vulnerable = false
			angle = (Global.player.global_position-global_position).normalized()
			mag = LUNGE_SPEED_INIT
			animate_bounce(60.0,0.4)
			grounded = false
			await bounced
			play_sound(&"player_land",-20.0,0.7)
			grounded = true
			conditional_change(&"alert",&"leap")
		&"swimming":
			visible = false
			vulnerable = false
			angle = velocity.normalized()
		&"bump":
			check_damage()

func _physics_process(delta):
	super(delta)
	if velocity != Vector2.ZERO: non_zero_vel = velocity
	match current_state:
		&"alert":
			if velocity != Vector2.ZERO: check_damage()
		&"charge":
			face_pos(Global.player.global_position)
		&"leap":
			check_damage()
			
			mag += LUNGE_ACCEL*delta
			if mag > LUNGE_SPEED_MAX: mag = LUNGE_SPEED_MAX
			velocity = angle * mag
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees,velocity.normalized().x*15.0,delta*50)
		&"swimming":
			mag = SWIM_MAG
			var player_direction = (Global.player.global_position-global_position).normalized()
			angle.x = move_toward(angle.x,player_direction.x,delta*0.8)
			angle.y = move_toward(angle.y,player_direction.y,delta*0.8)
			velocity = angle * mag
			
			if splash_timer < 0.0 && velocity != Vector2.ZERO:
				create_splash(Vector2(1.2,1))
				splash_timer = 0.1
			
			if !terrain_detector.has_overlapping_bodies():
				visible = true
				animate_bounce(50.0)
				vulnerable = true
				change_state(&"alert")
	
	if velocity != Vector2.ZERO: splash_timer -= delta
	if current_state != &"leap": sprite.rotation_degrees = move_toward(sprite.rotation_degrees,0.0,delta*40)
	can_bounce -= delta

func on_water():
	if grounded && current_state != &"swimming": change_state(&"swimming")
 
func check_damage():
	if check_hitbox():
		if Global.player.invince_time > 0.0: return
		Global.player.velocity = non_zero_vel.normalized() * 100
		if current_state == &"leap": angle = -non_zero_vel.normalized()
		else: velocity = -non_zero_vel.normalized() * 1300.0
		
		Global.player.receive_damage(0.5)

func on_collision(collision_instance : KinematicCollision2D):
	super(collision_instance)
	if collision_instance != null && collision_instance.get_collider() != null && can_bounce <= 0.0 && [&"leap",&"swimming"].has(current_state):
		var collider := collision_instance.get_collider()
		if collider is TileMapLayer or collider.is_in_group(&"enemy"):
			var normal := collision_instance.get_normal()
			if normal.x != 0.0: 
				angle.x = normal.x * abs(collision_instance.get_travel().normalized().x)
				if angle.x == 0.0: angle.x = normal.x # fail safe, sometimes travel is wrong direction
			if normal.y != 0.0: 
				angle.y = normal.y * abs(collision_instance.get_travel().normalized().y)
				if angle.y == 0.0: angle.y = normal.y # fail safe, sometimes travel is wrong direction
			if current_state == &"leap": 
				mag *= 0.5
				can_bounce = 0.05
			animate_bounce(40.0)
			play_sound(&"impact",-10.0)
