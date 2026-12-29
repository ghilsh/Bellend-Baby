extends "res://Entities/Enemies/Enemy.gd"

const INIT_MAG := 300.0
const MAG_INCREASE := 10.0
const MAG_CAP := 900.0

var angle := Vector2.ZERO
var mag := INIT_MAG

func change_state(new_state):
	super(new_state)
	match current_state:
		&"alert":
			await get_tree().create_timer(0.5,false).timeout
			change_state(&"fly")
		&"fly":
			angle = (Global.player.global_position-global_position).normalized()

func _physics_process(delta):
	super(delta)
	match current_state:
		&"fly":
			velocity = angle.normalized() * mag
			if check_hitbox():
				if Global.player.invince_time > 0.0: return
				Global.player.velocity = velocity.normalized() * 500
				angle = -velocity.normalized()
				Global.player.receive_damage(0.5)
				mag *= 0.8
				if mag < INIT_MAG: mag = INIT_MAG
	
	if mag < MAG_CAP: mag += delta*MAG_INCREASE

func on_collision(collision_instance : KinematicCollision2D):
	super(collision_instance)
	if collision_instance != null && collision_instance.get_collider() != null:
		var collider := collision_instance.get_collider()
		var rand := randi_range(5,15) / 10.0
		if collider is TileMapLayer or collider.is_in_group(&"enemy"):
			if current_state == &"vomit": animate_bounce(30)
			var normal := collision_instance.get_normal()
			if normal.x != 0.0: 
				angle.x = normal.x * rand
		#	elif (Global.player.global_position.x > global_position.x && angle.x < 0) or (Global.player.global_position.x < global_position.x && angle.x > 0):
		#		angle.x *= -1
			if normal.y != 0.0: 
				angle.y = normal.y * rand
		#	elif (Global.player.global_position.y > global_position.y && angle.y < 0) or (Global.player.global_position.y < global_position.y && angle.y > 0):
		#		angle.y *= -1
			play_animation(&"bounce")

func face_pos(_pos: Vector2): pass
func animate_bounce(_height = 0.0, _duration = 0.2, _ratio = 2.0): pass
func on_water(): pass
