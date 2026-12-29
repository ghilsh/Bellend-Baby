extends "res://Entities/Entity.gd"

@onready var collide_particles_scene := preload("res://Entities/Particles.tscn")

const SPEED := 600.0#900.0

var angle := Vector2.ZERO
var spitter : CharacterBody2D

func _physics_process(delta):
	super(delta)
	velocity = angle * SPEED

func _ready():
	super()
	$HurtBox.body_entered.connect(body_entered)
	$TileDetector.body_entered.connect(tile_body_entered)
	sprite.look_at((angle*SPEED)+global_position)

func body_entered(body):
	if body == spitter: return
	if body.is_in_group(&"entity"):
		if body.is_in_group(&"player"):
			body.receive_damage(0.5,false)
			body.invince_time = body.INVINCE_TIME
		create_particles()
		queue_free()

func tile_body_entered(body):
	if body is TileMapLayer: 
		create_particles()
		queue_free()

func create_particles():
	Global.place_sound(global_position,&"splash",-5.0,2.0)
	var collide_particles := collide_particles_scene.instantiate()
	get_tree().current_scene.add_child(collide_particles)
	collide_particles.global_position = global_position
	collide_particles.particles.position = sprite.position
	collide_particles.particles.scale = Vector2(0.75,0.75)
	collide_particles.modulate = "c4e0ff"
