extends "res://Entities/Enemies/Enemy.gd"

var tile_top := 999999.0
var tile_bottom := -999999.0

const TILES_UNTIL_LOOP := 2.5
const TILES_AFTER_LOOP := 2.5
const HORIZ_SPEED_INCREASE := 1500.0
const HORIZ_MAX_SPEED := 200.0#350.0#500.0
const VERT_SPEED_INCREASE := 500.0
const VERT_MAX_SPEED := 500.0#700.0

var horiz_speed := 0.0
var vert_speed := 0.0

func change_state(new_state):
	super(new_state)
	match current_state:
		&"alert":
			await get_tree().create_timer(0.5,false).timeout
			change_state(&"chase")
		&"chase":
			horiz_speed = 0.0
		&"fade":
			var fade_tween := create_tween()
			fade_tween.tween_property(self,"modulate",Color(1,1,1,0),0.3)
			
			await fade_tween.finished
			
			play_sound(&"swish",5.0,0.1)
			create_tween().tween_property(self,"modulate",Color(1,1,1,1),0.6)
			global_position.y = tile_top
			change_state(&"chase")
		&"hurt":
			play_animation(&"bounce")
			await get_tree().create_timer(0.05,false).timeout
			change_state(&"chase")

func _physics_process(delta):
	super(delta)
	match current_state:
		&"chase":
			velocity.x = horiz_speed
			horiz_speed = move_toward(horiz_speed,HORIZ_MAX_SPEED*sign(Global.player.global_position.x-global_position.x),HORIZ_SPEED_INCREASE*delta)
			
			velocity.y = vert_speed
			vert_speed = move_toward(vert_speed,VERT_MAX_SPEED,VERT_SPEED_INCREASE*delta)
			
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees,velocity.normalized().x*15,delta*20)
			if global_position.y > tile_bottom: change_state(&"fade")
			
			if check_hitbox() && Global.player.invince_time <= 0.0:
				Global.player.receive_damage(0.5)

func _ready():
	super()
	for cell in get_tree().current_scene.get_node("Ground").get_used_cells():
		if tile_top > cell.y*64: tile_top = (cell.y - TILES_AFTER_LOOP) * 64
		if tile_bottom < cell.y*64: tile_bottom = (cell.y + TILES_UNTIL_LOOP) * 64
	tile_top -= TILES_AFTER_LOOP*64
	tile_bottom += TILES_AFTER_LOOP*64

func face_pos(_pos: Vector2): pass
func on_water(): pass
