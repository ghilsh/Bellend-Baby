extends "res://Entities/Entity.gd"

@onready var collide_particles_scene := preload("res://Entities/Particles.tscn")

const SPEED := 500.0

var angle := Vector2.ZERO
var spitter : CharacterBody2D

func _physics_process(delta):
	super(delta)
	velocity = angle * SPEED
	sprite.rotation_degrees += delta*300.0

func _ready():
	super()
	$HurtBox.body_entered.connect(body_entered)
	$TileDetector.body_entered.connect(tile_body_entered)
	sprite.look_at((angle*SPEED)+global_position)

func body_entered(body):
	if body == spitter: return
	if body.is_in_group(&"entity"):
		if body.is_in_group(&"tnt"): body.activated()
		if body.is_in_group(&"player"):
			body.trigger_shroomed()
			body.receive_damage(0.5)
		create_particles()
		queue_free()

func tile_body_entered(body):
	if body is TileMapLayer: 
		create_particles()
		queue_free()

func create_particles():
	Global.place_sound(global_position,&"impact",-10.0)
	var collide_particles := collide_particles_scene.instantiate()
	get_tree().current_scene.add_child(collide_particles)
	collide_particles.global_position = global_position
	collide_particles.particles.position = sprite.position
	collide_particles.particles.scale = Vector2(0.6,0.6)
	collide_particles.modulate = "8d835c"
