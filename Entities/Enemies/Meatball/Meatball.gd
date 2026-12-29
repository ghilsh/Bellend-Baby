extends "res://Entities/Enemies/Enemy.gd"

@onready var shape_cast := $ShapeCast2D

const DAMAGE := 0.5
const ALERT_TIME := 0.8 #0.7
const BUMP_TIME := 0.8 # 0.5
const LUNGE_SPEED_INIT := 750.0
const LUNGE_SPEED_MAX := 1500.0
const LUNGE_ACCEL := 1300.0

var lunge_speed := 0.0
var bump_tween : Tween
var lunge_direction : Vector2
var can_bounce := 0.0
var hit_player := false

func change_state(new_state):
	super(new_state)
	vulnerable = true
	match new_state:
		&"alert":
			await get_tree().create_timer(ALERT_TIME,false).timeout
			if current_state == &"alert":
				if raycast.is_colliding() && raycast.get_collider().is_in_group(&"player"): change_state(&"lunge")
				else: change_state(&"follow")
		&"lunge":
			can_bounce = 0.01
			play_sound(&"swish",-15.0,0.3)
			vulnerable = false
			lunge_direction = (Global.player.global_position - global_position).normalized()
			lunge_speed = LUNGE_SPEED_INIT
		&"bump":
			play_sound(&"impact",-10.0)
			bump_tween = create_tween()
			bump_tween.tween_property(self,"velocity",Vector2.ZERO,0.5)
			await get_tree().create_timer(BUMP_TIME-0.2, false).timeout
			change_state(&"alert")
		&"follow":
			play_animation(&"walking")
		&"hurt":
			if bump_tween: bump_tween.kill()
			if prev_state == &"bump": vulnerable = false
			await get_tree().create_timer(0.2,false).timeout
			if current_state == &"hurt": vulnerable = true

func _physics_process(delta):
	super(delta)
	can_bounce -= delta
	match current_state:
		&"follow":
			if raycast.is_colliding() && raycast.get_collider() != null && raycast.get_collider().is_in_group(&"player"):
				if check_shapecast(): change_state(&"lunge")
		&"lunge":
			lunge_speed += LUNGE_ACCEL*delta
			if lunge_speed > LUNGE_SPEED_MAX: lunge_speed = LUNGE_SPEED_MAX
			velocity = lunge_direction * lunge_speed
			
			if check_hitbox():
				Global.player.velocity = lunge_direction * 600
				velocity = lunge_direction * -800.0#-400
				
				Global.player.receive_damage(DAMAGE)
				change_state(&"bump")
			
			if velocity == Vector2.ZERO: change_state(&"alert") # failsafe

func on_collision(collision_instance : KinematicCollision2D):
	super(collision_instance)
	if collision_instance != null && collision_instance.get_collider() != null:
		var collider := collision_instance.get_collider()
		if collider is TileMapLayer or collider.is_in_group(&"enemy") or collider.is_in_group(&"barrier"):
			if current_state == &"lunge" && can_bounce < 0.0:
				var normal := collision_instance.get_normal()
				
				velocity = (-collision_instance.get_travel() * 25) + (normal * 50)
				change_state(&"bump")
				can_bounce = 0.1

func check_shapecast():
	shape_cast.target_position = (Global.player.global_position - global_position)
	if shape_cast.is_colliding() && shape_cast.get_collider(0) != null:
		if shape_cast.get_collider(0).is_in_group(&"player"):
			return true
	else: return false
