extends "res://Entities/Enemies/Enemy.gd"

@onready var vomit_scene := load("res://Entities/Enemies/Vomiter/Vomit.tscn")

var collided := false
var slide_mag := 0.0
var angle := Vector2.ZERO

func change_state(new_state):
	super(new_state)
	match new_state:
		&"alert":
			await get_tree().create_timer(0.5,false).timeout
			if current_state == &"alert": change_state(&"brace")
		&"brace":
			play_sound(&"stretch",-20.0,0.7)
			play_animation(&"brace")
			await get_tree().create_timer(0.75,false).timeout
			if current_state == &"brace": change_state(&"vomit")
		&"vomit":
			play_sound(&"impact_death",5.0,0.7)
			play_sound(&"vomiter_vomit")
			
			angle = -(Global.player.global_position-global_position).normalized()
			slide_mag = 1500.0
			animate_bounce(30)
			
			var vomit = vomit_scene.instantiate()
			get_tree().current_scene.add_child(vomit)
			vomit.global_position = global_position# + angle*Vector2(80,25)
			vomit.look_at(Global.player.global_position)
		#	await get_tree().create_timer(1.0,false).timeout
		#	if current_state == &"vomit": change_state(&"alert")
		&"hurt":
			await get_tree().create_timer(0.05,false).timeout
			if prev_state != &"vomit": change_state(&"vomit")
			else: play_sound(&"vomiter_hurt")
		&"death":
			Global.place_sound(global_position,&"vomiter_hurt",0.0,0.7)

func _physics_process(delta):
	super(delta)
	slide_mag -= delta*1000#1250
	match current_state:
		&"brace": face_pos(Global.player.global_position)
		&"vomit":
			if slide_mag < 100: change_state(&"alert")
			velocity = angle*slide_mag
			
		#	if check_hitbox():
		#		if [&"hurt",&"death"].has(Global.player.current_state) or speed < 800.0: return
		#		Global.player.velocity = velocity.normalized() * 1000
		#		angle = -velocity.normalized()
		#		
		#		Global.player.receive_damage(0.5)

func _ready():
	super()
	add_to_group(&"vomiter")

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
