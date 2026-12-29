extends "res://Entities/Enemies/Enemy.gd"

@onready var spit_scene := load("res://Entities/Enemies/Frog/FrogSpit.tscn")

const APPROACH_SPEED := 50.0
const INIT_SPIT_MAG := 1000.0

var angle := Vector2.ZERO
var mag := 0.0
var can_bounce := 0.0

func change_state(new_state):
	super(new_state)
	match current_state:
		&"alert":
			await get_tree().create_timer(0.5,false).timeout
			conditional_change(&"charging",&"alert")
		&"charging":
			play_sound(&"gulp",0.7)
			play_animation(&"charging")
			await get_tree().create_timer(0.75,false).timeout
			conditional_change(&"spit",&"charging")
		&"spit":
			play_sound(&"spit",0.8)
			play_sound(&"swish",-5.0,0.5)
			can_bounce = 0.05
			play_animation(&"bounce")
			angle = (global_position-Global.player.global_position).normalized()
			mag = INIT_SPIT_MAG
			
			var spit = spit_scene.instantiate()
			spit.angle = (Global.player.global_position-global_position).normalized()
			spit.spitter = self
			get_tree().current_scene.add_child(spit)
			spit.global_position = global_position
		&"hurt":
			await get_tree().create_timer(0.05,false).timeout
			if prev_state != &"spit": change_state(&"spit")

func _physics_process(delta):
	super(delta)
	match current_state:
		&"charging":
			angle.x = move_toward(angle.x,(Global.player.global_position-global_position).normalized().x,delta*2)
			angle.y = move_toward(angle.y,(Global.player.global_position-global_position).normalized().y,delta*2)
			velocity = angle * APPROACH_SPEED
		&"spit":
			mag -= delta*1000
			velocity = angle * mag
			if mag < 10.0: change_state(&"alert")
	can_bounce -= delta

func on_collision(collision_instance : KinematicCollision2D):
	super(collision_instance)
	if current_state != &"spit": return
	if collision_instance != null && collision_instance.get_collider() != null && can_bounce <= 0.0:
		var collider := collision_instance.get_collider()
		if collider is TileMapLayer or collider.is_in_group(&"enemy"):
			if current_state == &"vomit": animate_bounce(30)
			var normal := collision_instance.get_normal()
			if normal.x != 0.0: 
				angle.x = normal.x * abs(collision_instance.get_travel().normalized().x)
				if angle.x == 0.0: angle.x = normal.x # fail safe, sometimes travel is wrong direction
			if normal.y != 0.0: 
				angle.y = normal.y * abs(collision_instance.get_travel().normalized().y)
				if angle.y == 0.0: angle.y = normal.y # fail safe, sometimes travel is wrong direction
		angle *= 0.8
		play_animation(&"bounce")
		play_sound(&"impact",-10.0)

func face_pos(_pos: Vector2): pass
func animate_bounce(_height = 0.0, _duration = 0.2, _ratio = 2.0): pass
func on_water(): pass
