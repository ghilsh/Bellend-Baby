extends "res://Entities/Enemies/Enemy.gd"

const MAX_LEAP_SPEED := 1250.0

var pos := Vector2.ZERO
var leap_speed := 0.0

func change_state(new_state):
	super(new_state)
	vulnerable = true
	if current_state != &"death": collision.disabled = false
	match current_state:
		&"alert":
			await get_tree().create_timer(0.5,false).timeout
			conditional_change(&"charge",&"alert")
		&"charge":
			Global.place_sound(global_position,&"stretch",-20.0,0.7)
			play_animation(&"charge")
			await animation_player.animation_finished
			conditional_change(&"leap",&"charge")
		&"leap":
			Global.place_sound(global_position,&"swish")
			collision.disabled = true
			vulnerable = false
			play_animation(&"leap")
			grounded = false
			
			await animation_player.animation_finished
			grounded = true
			conditional_change(&"landed",&"leap")
		&"landed":
			if check_hitbox() && Global.player.grounded:
				var dire := (Global.player.global_position-global_position).normalized()
				Global.player.velocity = dire * 400
			#	velocity = dire * -400
				
				Global.player.receive_damage(0.5)
			
			Global.place_sound(global_position,&"stomp",-5.0)
			Global.camera.set_screenshake(35)
			play_animation(&"landed")
			await animation_player.animation_finished
			conditional_change(&"alert",&"landed")
		&"hurt":
			play_animation(&"bounce")
			await get_tree().create_timer(0.5,false).timeout
			if current_state != &"leap": change_state(&"leap")

func _physics_process(delta):
	super(delta)
	if current_state != &"leap":
		if is_pos_valid(Global.player.global_position): 
			pos = Global.player.global_position
	match current_state:
		&"charge":
			face_pos(Global.player.global_position)
		&"leap":
			var angle := (pos-global_position).normalized()
			var norm = abs(angle)
			global_position.x = move_toward(global_position.x,pos.x,delta*leap_speed*norm.x)
			global_position.y = move_toward(global_position.y,pos.y,delta*leap_speed*norm.y)
			
			var new_pos_x := move_toward(pos.x,Global.player.global_position.x,delta*250)
			var new_pos_y := move_toward(pos.y,Global.player.global_position.y,delta*250)
			if is_pos_valid(Vector2(new_pos_x,new_pos_y)):
				pos.x = move_toward(pos.x,Global.player.global_position.x,delta*250)
				pos.y = move_toward(pos.y,Global.player.global_position.y,delta*250)
			
			if leap_speed < MAX_LEAP_SPEED: leap_speed += delta*MAX_LEAP_SPEED
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees,angle.x*-10,delta*100)

func on_water():
	pass

func is_pos_valid(new_pos):
	if get_tree().current_scene.get_node_or_null("Water") == null: return true
	else:
		var tile_map := get_tree().current_scene.get_node("Water")
		var tile_pos = tile_map.local_to_map(new_pos)/2
		if !tile_map.get_used_cells().has(tile_pos): return true
		else: return false
