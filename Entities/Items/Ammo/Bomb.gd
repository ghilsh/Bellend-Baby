extends "res://Entities/Items/Ammo/Ammo.gd"

@onready var explosion_scene := load("res://Entities/Explosion.tscn")
var explode_time := 0.7

func explode():
	var explosion = explosion_scene.instantiate()
	explosion.global_position = global_position
	explosion.scale = Vector2(1.25,1.25)
	explosion.attack_power = 3.0
	await get_tree().process_frame
	get_tree().current_scene.add_child(explosion)
	queue_free()

func hit_entity(entity):
	if entity.grounded:
		explode()

func hit_tile():
	explode()

func _physics_process(delta):
	super(delta)
	direction.x = move_toward(direction.x, 0.0, delta*5)
	direction.y = move_toward(direction.y, 0.0, delta*5)
	explode_time -= delta
	if explode_time <= 0.0: explode()

func _ready():
	super()
	animate_bounce()
	sprite.rotation_degrees = 0.0
	bounced.connect(play_animation.bind(&"bounce"))
