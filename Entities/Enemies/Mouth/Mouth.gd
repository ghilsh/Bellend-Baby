extends "res://Entities/Enemies/Enemy.gd"

@onready var heart_scene := load("res://Entities/Enemies/Mouth/Heart.tscn")
@onready var kiss_area := $KissArea

const APPROACH_SPEED := 650.0
const RETREAT_SPEED := 300.0#600.0
const RETREAT_DECEL := 600.0
const COOLDOWN_AMOUNT := 1.5

var angle := Vector2.ZERO
var mag := 0.0
var kisses := 0
var cooldown := 0.0

func change_state(new_state):
	super(new_state)
	match current_state:
		&"alert":
			await get_tree().create_timer(0.5,false).timeout
			conditional_change(&"kiss",&"alert")
		&"kiss":
			play_sound(&"kiss",-5.0)
			play_animation(&"kiss")
			kisses += 1
			
			await get_tree().create_timer(0.3,false).timeout
			
			if current_state != &"kiss": return
			var heart = heart_scene.instantiate()
			heart.angle = (Global.player.global_position-global_position).normalized()
			heart.spitter = self
			get_tree().current_scene.add_child(heart)
			heart.global_position = global_position
			mag += 10.0
			angle += -heart.angle
			if kisses >= 3: change_state(&"retreat")
			else: change_state(&"kiss")
		&"retreat":
			cooldown = COOLDOWN_AMOUNT
			mag = RETREAT_SPEED
			kisses = 0
		&"hurt":
			await get_tree().create_timer(0.35,false).timeout
			change_state(&"kiss")

func _physics_process(delta):
	super(delta)
	sprite.rotation_degrees = move_toward(sprite.rotation_degrees,velocity.normalized().x*5.0,delta*50)
	cooldown -= delta
	
	match current_state:
		&"approach":
			angle.x = move_toward(angle.x,(Global.player.global_position-global_position).normalized().x,delta)
			angle.y = move_toward(angle.y,(Global.player.global_position-global_position).normalized().y,delta)
			mag = move_toward(mag,APPROACH_SPEED,delta*300)
			velocity = angle * mag
			face_pos(Global.player.global_position)
			for body in kiss_area.get_overlapping_bodies():
				if body.is_in_group(&"player") && cooldown < 0.0:
					change_state(&"kiss")
		&"kiss":
			face_pos(Global.player.global_position)
			velocity = angle * mag
			if mag > 0.0: mag -= delta*100.0
			else: mag = 0.0
		&"retreat":
			velocity = angle * mag
			mag -= delta*RETREAT_DECEL
			if mag < 250.0: change_state(&"approach")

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
		angle *= 0.8
		if !animation_player.is_playing(): play_animation(&"bounce")

func on_water(): pass

func touch_tnt():
	if current_state == &"hurt": super()
	angle *= -1
