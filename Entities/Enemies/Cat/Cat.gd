extends "res://Entities/Enemies/Enemy.gd"

@onready var furball_scene := load("res://Entities/Enemies/Cat/Furball.tscn")

const INIT_SPEED := 1000.0#1500.0
const DECEL := 100.0#300.0

var angle := Vector2.ZERO
var slide_mag := 0.0

func change_state(new_state):
	super(new_state)
	match current_state:
		&"alert":
			var time := 0.5
			if prev_state == &"cough": time = 1.0
			elif prev_state == &"hurt": time = 0.1
			await get_tree().create_timer(time,false).timeout
			conditional_change(&"brace",&"alert")
		&"brace":
			play_sound(&"stretch",-5.0,0.7)
			play_sound(&"cat_hiss",0.0,1.0,true)
			play_animation(&"brace")
			await animation_player.animation_finished
			conditional_change(&"cough",&"brace")
		&"cough":
			play_sound(&"cat_belch",-5.0,1.5)
			play_sound(&"impact_death",0.0,0.7)
			slide_mag = INIT_SPEED
			
			var furball = furball_scene.instantiate()
			angle = (global_position-Global.player.global_position).normalized()
			furball.angle = -angle
			furball.add_collision_exception_with(self)
			get_tree().current_scene.add_child(furball)
			furball.global_position = global_position
			add_collision_exception_with(furball)
			
			animate_bounce(50.0)
		&"hurt":
			await get_tree().create_timer(0.1,false).timeout
			if prev_state == &"brace": change_state(&"cough")

func _physics_process(delta):
	super(delta)
	match current_state:
		&"brace":
			face_pos(Global.player.global_position)
		&"cough":
			slide_mag -= delta*1250
			if slide_mag < 100: change_state(&"alert")
			velocity = angle*slide_mag

func on_collision(collision_instance : KinematicCollision2D):
	super(collision_instance)
	if collision_instance != null && collision_instance.get_collider() != null:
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
			angle *= 0.5
