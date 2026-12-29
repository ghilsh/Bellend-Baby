extends "res://Entities/Enemies/Enemy.gd"

@onready var player_range := $PlayerRange

@export var target_rotation := 0

var tile_left := 999999
var tile_right := -999999

const TILES_UNTIL_LOOP := -1
const TILES_AFTER_LOOP := -1
const HORIZ_SPEED_INCREASE := 300.0#500.0
const HORIZ_MAX_SPEED := 500.0 #700.0
const VERT_SPEED_INCREASE := 1000.0#1500.0
const VERT_MAX_SPEED := 500.0
const MAX_LEAP_SPEED := 2000.0
const LEAP_INCREASE_SPEED := 5000.0
const RISE_TIME := 1.0

var move_direction := -1
var retreating := false
var pos := Vector2.ZERO
var leap_speed := 0.0
var rise_timer := 0.0

func change_state(new_state):
	super(new_state)
	vulnerable = true
	collision.disabled = true
	rise_timer = 0.0
	match current_state:
		&"alert":
			await get_tree().create_timer(0.5,false).timeout
			change_state(&"chase")
		&"chase":
			if !retreating: 
				face_pos(Global.player.global_position)
				move_direction = sign(Global.player.global_position.x-global_position.x)
			if move_direction == 0: change_state(&"alert") # failsafe
			$HitBox/CollisionShape2D.disabled = true
			await get_tree().create_timer(0.05,false).timeout
			$HitBox/CollisionShape2D.disabled = false
		&"fade":
			retreating = false
			var fade_tween := create_tween()
			fade_tween.tween_property(self,"modulate",Color(1,1,1,0),0.3)
			
			await fade_tween.finished
			play_sound(&"swish",5.0,0.1)
			create_tween().tween_property(self,"modulate",Color(1,1,1,1),0.6)
			if move_direction == -1.0: global_position.x = tile_right
			else: global_position.x = tile_left
			change_state(&"chase")
		&"rise":
			play_animation(&"rise")
			play_sound(&"swish",0.0,0.6)
			vulnerable = false
			await get_tree().create_timer(0.55,false).timeout
			change_state(&"stomped")
		&"stomped":
			play_sound(&"stomp",0.0)
			collision.disabled = false
			Global.camera.set_screenshake(100)
			velocity = Vector2.ZERO
			
			if check_hitbox() && Global.player.grounded:
				var dire := (Global.player.global_position-global_position).normalized()
				Global.player.velocity = dire * 400
				Global.player.receive_damage(0.5)
			
			await get_tree().create_timer(1.0,false).timeout
			conditional_change(&"chase",&"stomped")
		&"hurt":
			play_animation(&"bounce")
			await get_tree().create_timer(0.05,false).timeout
			if prev_state == &"chase": change_state(&"rise")
			else:
				if !retreating: move_direction *= -1
				retreating = true
				change_state(&"chase")

func _physics_process( delta):
	super(delta)
	if current_state != &"rise": pos = Global.player.global_position
	match current_state:
		&"chase":
			play_animation(&"chase")
			if !retreating:
				for body in player_range.get_overlapping_bodies():
					if body.is_in_group(&"player"): rise_timer += delta
				if rise_timer > RISE_TIME: change_state(&"rise")
			
			velocity.x = move_toward(velocity.x,HORIZ_MAX_SPEED*move_direction,HORIZ_SPEED_INCREASE*delta)
			velocity.y = move_toward(velocity.y,VERT_MAX_SPEED*sign(Global.player.global_position.y-global_position.y),VERT_SPEED_INCREASE*delta)
			
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees,velocity.normalized().x*25,delta*120)
			sprite.position.y = move_toward(sprite.position.y,sprite_orgin.y,delta*50)
			
			if global_position.x < tile_left or global_position.x > tile_right: change_state(&"fade")
			
			if check_hitbox() && Global.player.invince_time <= 0.0:
				Global.player.receive_damage(0.5)
				if !retreating:
					move_direction *= -1
					velocity.x *= -1
					retreating = true
		&"rise":
			var mult := 1
			if sprite.flip_h == false: mult = -1
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees,target_rotation*mult,delta*100)
			
			var angle := (pos-global_position).normalized()
			var norm = abs(angle)
			global_position.x = move_toward(global_position.x,pos.x,delta*leap_speed*norm.x)
			global_position.y = move_toward(global_position.y,pos.y,delta*leap_speed*norm.y)
			
			var new_pos_x := move_toward(pos.x,Global.player.global_position.x,delta*250)
			var new_pos_y := move_toward(pos.y,Global.player.global_position.y,delta*250)
			if is_pos_valid(Vector2(new_pos_x,new_pos_y)):
				pos.x = move_toward(pos.x,Global.player.global_position.x,delta*250)
				pos.y = move_toward(pos.y,Global.player.global_position.y,delta*250)
			
			if leap_speed < MAX_LEAP_SPEED: leap_speed += delta*LEAP_INCREASE_SPEED

func _ready():
	super()
	for cell in get_tree().current_scene.get_node("Ground").get_used_cells():
		if tile_left > cell.x*64: tile_left = (cell.x - TILES_AFTER_LOOP) * 64
		if tile_right < cell.x*64: tile_right = (cell.x + TILES_UNTIL_LOOP) * 64

func animate_bounce(_height = 0.0, _duration = 0.2, _ratio = 2.0): pass
func on_water(): pass

func is_pos_valid(new_pos):
	if get_tree().current_scene.get_node_or_null("Water") == null: return true
	else:
		var tile_map := get_tree().current_scene.get_node("Water")
		var tile_pos = tile_map.local_to_map(new_pos)/2
		if !tile_map.get_used_cells().has(tile_pos): return true
		else: return false
