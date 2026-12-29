extends "res://Entities/Enemies/Enemy.gd"

@onready var pupil := $Pupil

const MAX_DISTANCE := 6.0
const LASER_OFFSET := 10.0
const TURN_SPEED := 12.0
const CHARGE_INCREASE := 1.0
const CHARGE_DECREASE := 0.5
const CHARGE_MIN := 0.5

var pupil_base_pos := Vector2.ZERO
var target_pos := Vector2.ZERO
var charge := 0.0

func _physics_process(delta):
	super(delta)
	match current_state:
		&"alert":
		#	raycast.rotation_degrees = move_toward(raycast.rotation_degrees,rad_to_deg(global_position.angle_to_point(Global.player.global_position)),delta*TURN_SPEED)
			target_pos = target_pos.lerp(Global.player.global_position, 0.2)
			raycast.look_at(target_pos)
			if raycast.get_collider() == Global.player: charge += CHARGE_INCREASE*delta
			else: charge -= CHARGE_DECREASE*delta
			if charge < CHARGE_MIN: charge = CHARGE_MIN
	
	queue_redraw()
	var pos = target_pos - global_position
	var dir = Vector2.ZERO.direction_to(pos)
	var dist = pos.length()
	pupil.position = pupil_base_pos + (dir * min(dist,MAX_DISTANCE))
	pupil.position.x *= 2

func change_state(new_state):
	super(new_state)
	match current_state:
		&"alert":
			raycast_lookat = false
			raycast.target_position.x = 9999
			target_pos = Global.player.global_position
		&"hurt":
			play_animation(&"bounce")

func _draw():
	var offset = Vector2.ZERO
	draw_line(sprite.position, raycast.get_collision_point()-global_position + offset, Color(0.75,0,0,charge*0.6), charge*5)

func _ready():
	super()
	pupil_base_pos = pupil.position

func on_water(): pass
func animate_bounce(_height = 0.0, _duration = 0.2, _ratio = 2.0): pass
