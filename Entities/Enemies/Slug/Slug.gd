extends "res://Entities/Enemies/Enemy.gd"

@onready var vomit_scene := load("res://Entities/Enemies/Slug/VomitSlug.tscn")

const MIN := 100
const MAG := 500#1000

var rotate_mult := 1.0
var can_bounce := 0.0
var towards_player_count = 0

func change_state(new_state):
	super(new_state)
	grounded = true
	match current_state:
		&"alert":
			var time : float = randi_range(70,120) / 100.0 # 40,140
			
			await get_tree().create_timer(0.1,false).timeout
			var vomit = vomit_scene.instantiate()
			get_tree().current_scene.add_child(vomit)
			vomit.global_position = global_position
			play_sound(&"splat",-10)
			
			await get_tree().create_timer(time,false).timeout
			play_animation(&"release")
			conditional_change(&"leap",&"alert")
		&"leap":
			grounded = false
			var x = randi_range(MIN,MAG)
			var y = randi_range(MIN,MAG)
			if randi_range(0,1) == 1: x *= -1
			if randi_range(0,1) == 1: y *= -1
			rotate_mult = 1.0
			if towards_player_count == 2: 
				velocity = (Global.player.global_position-global_position).normalized()*randi_range(MIN*2,MAG*2)
				towards_player_count = 0
			else: 
				velocity = Vector2(x,y)
				towards_player_count += 1
			animate_bounce(70.0)
			await bounced
			play_animation(&"bounced")
			conditional_change(&"alert",&"leap")

func _physics_process(delta):
	super(delta)
	sprite.rotation_degrees = move_toward(sprite.rotation_degrees,velocity.normalized().x*10*rotate_mult,delta*500)
	can_bounce -= delta

func on_collision(collision_instance : KinematicCollision2D):
	super(collision_instance)
	if collision_instance != null && collision_instance.get_collider() != null:
		var collider := collision_instance.get_collider()
		if collider is TileMapLayer or collider.is_in_group(&"enemy"):
			if can_bounce <= 0.0:
				var norm = collision_instance.get_normal()
				velocity += norm*speed
				can_bounce = 0.2

func _ready():
	super()
	await get_tree().process_frame
	add_collision_exception_with(Global.player)

func face_pos(_pos):
	pass
