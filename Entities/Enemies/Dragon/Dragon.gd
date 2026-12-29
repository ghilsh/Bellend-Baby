extends "res://Entities/Enemies/Enemy.gd"

@onready var flame_scene := preload("res://Entities/Enemies/Dragon/Flame.tscn")

const INIT_SHOOT_MAG := 1000.0
const SHOOT_MAG_DECAY := 1000.0
const CHARGE_MOVEMENT_SPEED := 40.0

var angle := Vector2.ZERO
var mag := 0.0

func change_state(new_state):
	super(new_state)
	match current_state:
		&"alert":
			await get_tree().create_timer(0.5,false).timeout
			conditional_change(&"charge",&"alert")
		&"charge":
			mag = CHARGE_MOVEMENT_SPEED
			play_animation(&"charging")
			await get_tree().create_timer(0.5,false).timeout
			conditional_change(&"shoot",&"charge")
		&"shoot":
			play_sound(&"swish",-10.0,0.3)
			play_sound(&"flame",-5.0,1.2)
			angle = (global_position-Global.player.global_position).normalized()
			mag = INIT_SHOOT_MAG
			
			var flame = flame_scene.instantiate()
			flame.angle = (Global.player.global_position-global_position).normalized()
			flame.spitter = self
			get_tree().current_scene.add_child(flame)
			var offset := Vector2(50,0)
			if sprite.flip_h == true: offset *= -1
			flame.global_position = global_position + offset
		&"hurt":
			await get_tree().create_timer(0.05,false).timeout
			if prev_state != &"shoot": change_state(&"shoot")

func _physics_process(delta: float) -> void:
	super(delta)
	match current_state:
		&"charge":
			angle = (Global.player.global_position-global_position).normalized()
			face_pos(Global.player.global_position)
			velocity = angle * mag
		&"shoot":
			velocity = angle * mag
			mag -= delta*SHOOT_MAG_DECAY
			if mag <= 100.0: change_state(&"alert")

func on_collision(collision_instance : KinematicCollision2D):
	super(collision_instance)
	if current_state != &"shoot": return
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
		angle *= 0.8
		play_animation(&"change_state")
		play_sound(&"impact",-10.0)

func on_water(): pass
