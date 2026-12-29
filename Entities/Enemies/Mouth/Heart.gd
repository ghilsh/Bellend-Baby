extends "res://Entities/Entity.gd"

@onready var collide_particles_scene := preload("res://Entities/Particles.tscn")

const SPEED := 225.0
const TIME := 2.0

var angle := Vector2.ZERO
var spitter : CharacterBody2D

func _physics_process(delta):
	super(delta)
	velocity = angle * SPEED
	sprite.rotation_degrees = move_toward(sprite.rotation_degrees,angle.x*-10.0,delta*5)

func _ready():
	super()
	$HurtBox.body_entered.connect(body_entered)
	$TileDetector.body_entered.connect(tile_body_entered)
	add_to_group(&"ammo")
	
	await get_tree().create_timer(TIME,false).timeout
	
	var fade_tween := create_tween()
	fade_tween.tween_property(self,"modulate",Color(1,1,1,0),0.2)
	await fade_tween.finished
	
	queue_free()

func body_entered(body):
	if body == spitter: return
	if body.is_in_group(&"entity"):
		if body.is_in_group(&"player"): 
			body.receive_damage(0.5,false)
			body.invince_time = body.INVINCE_TIME
		if body.is_in_group(&"tnt"): body.activated()
		create_particles()
		queue_free()

func tile_body_entered(body):
	if body is TileMapLayer:
		create_particles()
		queue_free()

func create_particles():
	Global.place_sound(global_position,&"glass",-10.0)
	var collide_particles := collide_particles_scene.instantiate()
	get_tree().current_scene.add_child(collide_particles)
	collide_particles.global_position = global_position
	collide_particles.particles.position = sprite.position
	collide_particles.particles.scale = Vector2(0.4,0.4)
	collide_particles.modulate = "ffc4fc"
