extends "res://Entities/Enemies/Enemy.gd"

@onready var mushroom_scene := load("res://Entities/Enemies/Shroomguy/Mushroom.tscn")

const APPROACH_SPEED := 50.0
const INIT_SHOOT_MAG := 1000.0

var angle := Vector2.ZERO
var mag := 0.0

func change_state(new_state):
	super(new_state)
	match current_state:
		&"alert":
			await get_tree().create_timer(0.5,false).timeout
			conditional_change(&"charging",&"alert")
		&"charging":
			play_sound(&"gulp",-5.0)
			play_animation(&"charging")
			await get_tree().create_timer(0.75,false).timeout
			conditional_change(&"shoot",&"charging")
		&"shoot":
			play_sound(&"cat_belch",-5.0,1.5)
			play_sound(&"impact_death",-10.0,0.9)
			play_animation(&"bounce")
			angle = (global_position-Global.player.global_position).normalized()
			mag = INIT_SHOOT_MAG
			
			var mushroom = mushroom_scene.instantiate()
			mushroom.angle = (Global.player.global_position-global_position).normalized()
			mushroom.spitter = self
			get_tree().current_scene.add_child(mushroom)
			mushroom.global_position = global_position
		&"hurt":
			play_animation(&"bounce")
			await get_tree().create_timer(0.05,false).timeout
			if prev_state != &"shoot": change_state(&"shoot")

func _physics_process(delta):
	super(delta)
	match current_state:
		&"charging":
			angle.x = move_toward(angle.x,(Global.player.global_position-global_position).normalized().x,delta*2)
			angle.y = move_toward(angle.y,(Global.player.global_position-global_position).normalized().y,delta*2)
			velocity = angle * APPROACH_SPEED
		&"shoot":
			mag -= delta*1000
			velocity = angle * mag
			if mag < 10.0: change_state(&"alert")

func on_collision(collision_instance : KinematicCollision2D):
	super(collision_instance)
	if collision_instance != null && collision_instance.get_collider() != null && current_state == &"shoot":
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

func on_water(): pass

func touch_tnt():
	if current_state == &"hurt": super()
	angle *= -1
