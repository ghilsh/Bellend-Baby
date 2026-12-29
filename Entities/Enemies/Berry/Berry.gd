extends "res://Entities/Enemies/Enemy.gd"

const DAMAGE := 0.5
const MAX_SPEED := 600.0
const ACCEL := 1000.0#1200.0#1500.0#2000.0
const TURN_ACCEL := 500
const ALERT_TIME := 0.1

var target_vel : Vector2
var bouncedd := false

func change_state(new_state):
	super(new_state)
	match current_state:
		&"alert": 
			await get_tree().create_timer(ALERT_TIME,false).timeout
			change_state(&"follow")
		&"hurt": 
			play_animation(&"bounce")
			await get_tree().create_timer(0.5,false).timeout # fail safe regarding common usage of bounce tween
			conditional_change(&"alert",&"hurt")

func process_pathfinding():
	pass
#	if !nav_agent.is_target_reached():
#		var nav_point_direction = to_local(nav_agent.get_next_path_position()).normalized()
#		target_vel = nav_point_direction * 1000.0
	
func _physics_process(delta):
	super(delta)
	target_vel = (Global.player.global_position - global_position).normalized() * MAX_SPEED
	sprite.rotation_degrees += velocity.normalized().x * 5.0
	default_jump_height = velocity.normalized().x * 25.0
	if default_jump_height < 0.0: default_jump_height *= -1
	
	match current_state:
		&"follow":
			face_pos(global_position+target_vel)
			
			# ACCELERATION - X
			if (target_vel.x > 0 && velocity.x < 0) or (target_vel.x < 0 && velocity.x > 0): velocity.x = move_toward(velocity.x,target_vel.x,TURN_ACCEL*delta)
			else: velocity.x = move_toward(velocity.x,target_vel.x,ACCEL*delta)
			
			# ACCELERATION - Y
			if (target_vel.y > 0 && velocity.y < 0) or (target_vel.y < 0 && velocity.y > 0): velocity.y = move_toward(velocity.y,target_vel.y,TURN_ACCEL*delta)
			else: velocity.y = move_toward(velocity.y,target_vel.y,ACCEL*delta)
			
			if check_hitbox():
				Global.player.receive_damage(DAMAGE)
				Global.player.velocity = (Global.player.global_position - global_position).normalized() * 650
				change_state(&"bumped")
				velocity *= -1
		&"bumped":
			await get_tree().create_timer(0.2,false).timeout
			change_state(&"follow")
		
	animate_bounce()

func face_pos(pos):
	if pos.x > global_position.x: sprite.frame = 1
	else: sprite.frame = 2

func on_collision(collision_instance : KinematicCollision2D):
	super(collision_instance)
	if collision_instance != null && collision_instance.get_collider() is TileMapLayer or collision_instance.get_collider().is_in_group(&"enemy"):
		if bouncedd: return
		if collision_instance.get_angle(Vector2(1,0)) == 0.0 or collision_instance.get_angle(Vector2(-1,0)) == 0.0:
			velocity.x = -collision_instance.get_travel().normalized().x * MAX_SPEED
		else: velocity.y = -collision_instance.get_travel().normalized().y * MAX_SPEED
		animate_bounce(50.0)
		bouncedd = true
		await get_tree().create_timer(0.05,false).timeout
		bouncedd = false

func _ready():
	super()
