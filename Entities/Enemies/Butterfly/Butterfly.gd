extends "res://Entities/Enemies/Enemy.gd"

@onready var in_range := $InRange
@onready var flier := $Flier

const APPROACH_SPEED := 300.0
const INIT_MAG := 600.0
const DECEL := 405.0

var angle := Vector2.ZERO
var mag := 0.0
var repos_angle_target := Vector2.ZERO

func change_state(new_state):
	super(new_state)
	match current_state:
		&"alert":
			await get_tree().create_timer(0.4,false).timeout
			change_state(&"approach")
		&"approach":
			if !flier.active: flier.play(&"idle")
		&"sweep":
			flier.stop()
			flier.play(&"sweep")
			play_sound(&"swish",-5.0,0.3)
			repos_angle_target = (Global.player.global_position-global_position).normalized()
			mag = INIT_MAG
			angle = angle.normalized()
			
			await get_tree().create_timer(1.0,false).timeout
		&"hurt":
			await get_tree().create_timer(0.05,false).timeout
			conditional_change(&"repos",&"hurt")
		&"repos":
			if !flier.is_playing(): flier.play(&"sweep")
			var player_angle := (Global.player.global_position-global_position).normalized()
			repos_angle_target = Vector2(player_angle.y,-player_angle.x)
			angle = velocity.normalized()
			await get_tree().create_timer(0.3,false).timeout
			change_state(&"approach")
		&"death":
			flier.play(&"death")

func _physics_process(delta):
	super(delta)
	match current_state:
		&"alert":
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees,0.0,delta*100)
		&"approach":
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees,0.0,delta*50)
			var targ_vel = (Global.player.global_position-global_position)
			angle.x = move_toward(angle.x,targ_vel.normalized().x,delta*2)
			angle.y = move_toward(angle.y,targ_vel.normalized().y,delta*2)
			velocity = angle * APPROACH_SPEED
			face_pos(Global.player.global_position)
			for body in in_range.get_overlapping_bodies():
				if body.is_in_group(&"player"):
					change_state(&"sweep")
		&"repos":
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees,velocity.normalized().x*25*(mag/INIT_MAG),delta*50)
			angle.x = move_toward(angle.x,repos_angle_target.x,delta*5)
			angle.y = move_toward(angle.y,repos_angle_target.y,delta*5)
			mag = move_toward(mag,INIT_MAG,delta*3)
			velocity = angle * 500
		&"sweep":
			velocity = angle * mag
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees,velocity.normalized().x*25*(mag/INIT_MAG),delta*50)
			mag -= delta*DECEL
			if mag <= 100.0: change_state(&"approach")
			
			angle.x = move_toward(angle.x,(Global.player.global_position-global_position).normalized().x,delta)
			angle.y = move_toward(angle.y,(Global.player.global_position-global_position).normalized().y,delta)
			
			if check_hitbox():
				if Global.player.invince_time > 0.0: return
				Global.player.velocity = velocity.normalized() * 500
				angle = -velocity.normalized()
				Global.player.receive_damage(0.5)

func on_water(): pass

func animate_bounce(_height = 0.0, _duration = 0.2, _ratio = 2.0): pass

func _ready():
	super()
	collision.disabled = true
	flier.animation_finished.connect(anim_finished)

func anim_finished(anim):
	if anim == &"sweep": flier.play(&"idle")
