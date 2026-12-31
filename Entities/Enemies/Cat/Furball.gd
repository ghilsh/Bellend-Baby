extends "res://Entities/Entity.gd"

@onready var hurt_box := $HurtBox
@onready var bounce_noise := $BounceNoise

const SPEED_INIT := 300.0
const SPEED_MAX := 800.0
const ACCEL := 1000.0
const MAX_BOUNCES := 2
const MAX_TIME := 2.0

var angle := Vector2.ZERO
var movement_speed := SPEED_INIT
var can_bounce := 0.1
var active_timer := MAX_TIME
var bounces := 0

func _physics_process(delta):
	super(delta)
	can_bounce -= delta
	active_timer -= delta
	
	sprite.rotation_degrees += delta*500*velocity.normalized().x
	animate_bounce()
	velocity = angle * movement_speed
	match current_state:
		&"idle":
			if !bounce_noise.is_playing(): bounce_noise.play()
			
			if movement_speed < SPEED_MAX: movement_speed += ACCEL*delta
			else: movement_speed = SPEED_MAX
			
			if active_timer < 0.0: change_state(&"fade")
			if hurt_box.get_overlapping_bodies().has(Global.player):
				Global.player.velocity = angle * 300
				angle = (global_position-Global.player.global_position).normalized()
				Global.player.receive_damage(0.5)
				change_state(&"fade")

func change_state(new_state):
	super(new_state)
	match current_state:
		&"fade":
			for enemy in get_tree().get_nodes_in_group(&"enemy"):
				add_collision_exception_with(enemy)
			var fade_tween := get_tree().create_tween()
			fade_tween.tween_property(self,"modulate",Color(1,1,1,0),0.5)
			await fade_tween.finished
			queue_free()

func on_collision(collision_instance : KinematicCollision2D):
	super(collision_instance)
	if collision_instance != null && collision_instance.get_collider() != null:
		var collider := collision_instance.get_collider()
		if collider is TileMapLayer or collider.is_in_group(&"entity"):
			if can_bounce > 0.0: return
			var norm = collision_instance.get_normal()
			if norm.x != 0.0: angle.x *= -1
			if norm.y != 0.0: angle.y *= -1
			can_bounce = 0.1
			bounces += 1
			if bounces == MAX_BOUNCES: change_state(&"fade")

func _ready():
	super()
	default_jump_height = 25.0
	add_collision_exception_with(Global.player)
