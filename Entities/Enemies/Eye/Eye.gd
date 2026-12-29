extends "res://Entities/Enemies/Enemy.gd"

@onready var pupil := $PupilBase/Pupil

const MAX_DISTANCE := 6.0
const CHARGE_INCREASE := 1.0
const CHARGE_DECREASE := 30.0
const CHARGE_MAX := 1.5
const CHARGE_BEFORE_BLAST := 1.5
const CHARGE_FADE_RATIO := 0.2
const CHARGE_WIDTH_RATIO := 3.0
const LERP_AMOUNT := 4.2#0.07
const BLAST_MAG := 500.0

var pupil_base_pos := Vector2.ZERO
var target_pos := Vector2.ZERO
var charge := 0.0
var charging_rotation_amount := 5.0
var lerp_amount_while_charging := LERP_AMOUNT
var mag := 0.0
var angle := Vector2.ZERO

func _physics_process(delta):
	super(delta)
	match current_state:
		&"alert":
			raycast.look_at(target_pos)
			target_pos = target_pos.lerp(Global.player.global_position, LERP_AMOUNT*delta)
			charge += CHARGE_INCREASE*delta
			if charge >= CHARGE_MAX: change_state(&"charging")
		&"charging":
			raycast.look_at(target_pos)
			if lerp_amount_while_charging > 0.0:
				target_pos = target_pos.lerp(Global.player.global_position, lerp_amount_while_charging*delta)
				lerp_amount_while_charging -= delta*6.0
			charge += CHARGE_INCREASE*delta
		&"blast":
			hit_box.scale.x = sprite.position.distance_to(raycast.get_collision_point()-global_position)
			if check_hitbox() && Global.player.invince_time <= 0.0:
				Global.player.receive_damage(0.5)
			charge -= CHARGE_DECREASE*delta
			velocity = angle*mag
			mag -= delta*BLAST_MAG
			if mag < 10.0: conditional_change(&"alert",&"blast")
			
	queue_redraw()
	
	var pos = target_pos - global_position
	var dir = Vector2.ZERO.direction_to(pos)
	var dist = pos.length()
	var point_lerp_to = pupil_base_pos + (dir * min(dist,MAX_DISTANCE))
	pupil.position = pupil.position.lerp(point_lerp_to, 60.0*delta) # 1.0
	pupil.position.x *= 2

func change_state(new_state):
	super(new_state)
	match current_state:
		&"alert":
			if prev_state == &"hurt":
				change_state(&"charging")
				charge = 1.5
				return
			charge = 0.0
			raycast_lookat = false
			raycast.target_position.x = 9999
			target_pos = Global.player.global_position
			for entity in get_tree().get_nodes_in_group("entity"):
				raycast.add_exception(entity)
		&"charging":
			play_sound(&"laser_charge",-10.0)
			play_animation(&"charging2")
			lerp_amount_while_charging = LERP_AMOUNT
			await animation_player.animation_finished
			conditional_change(&"blast",&"charging")
		&"blast":
			Global.camera.set_screenshake(50)
			animation_player.stop()
			animation_player.play(&"RESET")
			scale = Vector2(1,1)
			play_sound(&"laser",-5.0)
			play_sound(&"laser",-5.0,0.5)
			mag = BLAST_MAG
			angle = (global_position-raycast.get_collision_point()).normalized()
			charge = 15.0
			play_animation(&"bounce")
			await get_tree().process_frame
			hit_box.look_at(raycast.get_collision_point())
			hit_box_collision.disabled = false
			
			await get_tree().create_timer(0.25,false).timeout
			hit_box_collision.disabled = true
		&"hurt":
			if prev_state == &"charging":
				await get_tree().create_timer(0.4,false).timeout
				change_state(&"blast")
				return
			charge *= 0.75
			play_animation(&"hurt")

func on_collision(collision_instance : KinematicCollision2D):
	super(collision_instance)
	if collision_instance != null && collision_instance.get_collider() != null && current_state == &"blast":
		var collider := collision_instance.get_collider()
		if collider is TileMapLayer or collider.is_in_group(&"enemy"):
			var normal := collision_instance.get_normal()
			if normal.x != 0.0: 
				angle.x = normal.x * abs(collision_instance.get_travel().normalized().x)
				if angle.x == 0.0: angle.x = normal.x # fail safe, sometimes travel is wrong direction
			if normal.y != 0.0: 
				angle.y = normal.y * abs(collision_instance.get_travel().normalized().y)
				if angle.y == 0.0: angle.y = normal.y # fail safe, sometimes travel is wrong direction
			play_sound(&"impact",-10.0)

func _ready():
	super()
	pupil_base_pos = pupil.position
	add_to_group(&"eye")

func _draw():
	if current_state == &"hurt": return 
	draw_line(sprite.position, raycast.get_collision_point()-global_position, Color(0.75,0,0,charge*CHARGE_FADE_RATIO), charge*CHARGE_WIDTH_RATIO)

func on_water(): pass
func animate_bounce(_height = 0.0, _duration = 0.2, _ratio = 2.0): pass

func touch_tnt():
	if current_state == &"hurt": super()
	angle *= -1
