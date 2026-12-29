extends "res://Entities/Entity.gd"

@onready var pointer := $Pointer
@onready var point := $Pointer/Point
@onready var collide_particles_scene := preload("res://Entities/Particles.tscn")

const SPEED := 400.0
const TURN_SPEED := 35.0#50.0#100.0

var angle := Vector2.ZERO
var spitter : CharacterBody2D

func _physics_process(delta):
	super(delta)
	angle = (point.global_position-pointer.global_position).normalized()
	velocity = (angle * SPEED)
	pointer.rotation_degrees = move_toward(pointer.rotation_degrees,rad_to_deg(global_position.angle_to_point(Global.player.global_position)),delta*TURN_SPEED)

func _ready():
	super()
	$HurtBox.body_entered.connect(body_entered)
	$TileDetector.body_entered.connect(tile_body_entered)
	
	await get_tree().process_frame
	pointer.look_at(Global.player.global_position)

func body_entered(body):
	if body == spitter: return
	if body.is_in_group(&"player"):
		body.receive_damage(0.5,false)
		body.invince_time = body.INVINCE_TIME
	var collide_particles := collide_particles_scene.instantiate()
	Global.place_sound(global_position,&"flame",-10.0,2.0)
	Global.place_sound(global_position,&"impact",-15.0,1.0)
	get_tree().current_scene.add_child(collide_particles)
	collide_particles.global_position = global_position
	collide_particles.particles.position = sprite.position
	collide_particles.modulate = "ffae45"
	queue_free()

func tile_body_entered(body):
	if body is TileMapLayer: queue_free()

func create_particles():
	var collide_particles := collide_particles_scene.instantiate()
	get_tree().current_scene.add_child(collide_particles)
	collide_particles.global_position = global_position
	collide_particles.particles.position = sprite.position
	collide_particles.particles.scale = Vector2(0.4,0.4)
	collide_particles.modulate = "ffc4fc"
