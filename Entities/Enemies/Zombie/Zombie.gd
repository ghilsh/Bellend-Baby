extends "res://Entities/Enemies/Enemy.gd"

var tile_left := 999999
var tile_right := -999999

const TILES_UNTIL_LOOP := 1
const TILES_AFTER_LOOP := 1
const HORIZ_SPEED_INCREASE := 300.0#500.0
const HORIZ_MAX_SPEED := 500.0#700.0
const VERT_SPEED_INCREASE := 1000.0#1500.0
const VERT_MAX_SPEED := 500.0

var move_direction := -1
var retreating := false

func change_state(new_state):
	super(new_state)
	match current_state:
		&"alert":
			await get_tree().create_timer(0.5,false).timeout
			change_state(&"chase")
		&"chase":
			velocity.x = 0.0
			if !retreating: 
				face_pos(Global.player.global_position)
				move_direction = sign(Global.player.global_position.x-global_position.x)
			if move_direction == 0: change_state(&"alert") # failsafe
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
		&"hurt":
			play_animation(&"bounce")
			await get_tree().create_timer(0.05,false).timeout
		#	if !retreating: move_direction *= -1
		#	retreating = true
			change_state(&"chase")

func _physics_process(delta):
	super(delta)
	match current_state:
		&"chase":
			velocity.x = move_toward(velocity.x,HORIZ_MAX_SPEED*move_direction,HORIZ_SPEED_INCREASE*delta)
			
			velocity.y = move_toward(velocity.y,VERT_MAX_SPEED*sign(Global.player.global_position.y-global_position.y),VERT_SPEED_INCREASE*delta)
		#	global_position.y = move_toward(global_position.y,Global.player.global_position.y,VERT_SPEED_INCREASE*delta)
			
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees,-velocity.normalized().x*10,delta*20)
			if global_position.x < tile_left or global_position.x > tile_right: change_state(&"fade")
			
			if check_hitbox() && Global.player.invince_time <= 0.0:
				Global.player.receive_damage(0.5)
				if !retreating:
					move_direction *= -1
					velocity.x *= -1
					retreating = true
			
			if retreating: sprite.frame = 1
			else: sprite.frame = 0

func _ready():
	super()
	for cell in get_tree().current_scene.get_node("Ground").get_used_cells():
		if tile_left > cell.x*64: tile_left = (cell.x - TILES_AFTER_LOOP) * 64
		if tile_right < cell.x*64: tile_right = (cell.x + TILES_UNTIL_LOOP) * 64

func on_water(): pass
