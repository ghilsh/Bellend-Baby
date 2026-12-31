extends "res://Entities/Entity.gd"

@export var shroomed_out := false

@onready var overlay_scene := preload("res://UI/Overlay.tscn")
@onready var flash_player := $FlashPlayer
@onready var footsteps := $Footsteps
@onready var mushroom := $Sprite2D/Mushroom

const ACCEL := 3000.0
const DECEL := 1900.0
const EDGE_DECEL := 3000.0
const TURN_SPEED := 3500.0
const MAX_SPEED := 750.0
const JUMP_COOLDOWN := 0.075
const AIRBORNE_SPEED_INIT := 850.0
const AIRBORNE_SPEED_MAX := 950.0
const AIRBORNE_ACCEL := 1000.0
const AIRBORNE_DECEL := 2000.0
const MAX_HP := 4.0
const INVINCE_TIME := 1.0
const COYOTE_TIME_INIT := 0.1
const INIT_JUMP_GRACE_TIME := 0.15
const WEAPON_COOLDOWN_AMOUNT := 0 # not using

var coyote_time := 0.0
var weapon_cooldown := 0.0
var move_direction : Vector2
var consumed_percent := 0.0
var can_jump := true
var invince_time := 0.0
var expression_index := {&"normal":0,&"hurt":2,&"eating":3}
var expression := &"normal"
var spawn_point : Vector2
var edge_count := 0
var jump_grace_time := 0.0

var inventory := {0:null, 1:null, 2:null, 3:null}
var lock_item := false

func _physics_process(delta):
	super(delta)
	move_direction = Input.get_vector("move_left","move_right","move_up","move_down",0.0)
	if shroomed_out: move_direction *= -1
	if invince_time > 0.0 && !flash_player.is_playing(): flash_player.play(&"flash")
	elif invince_time <= 0.0 && flash_player.is_playing(): flash_player.stop()
	if expression == &"eating" && !animation_player.is_playing():
		play_animation(&"eating",false)
	coyote_time -= delta
	invince_time -= delta
	weapon_cooldown -= delta
	jump_grace_time -= delta
	
	match current_state:
		&"idle":
			var target_vel = (move_direction * MAX_SPEED)
			var decel := DECEL
			if edge_count >= 2: decel = EDGE_DECEL
			
			# ACCELERATION - X
			if (target_vel.x > 0 && velocity.x < 0) or (target_vel.x < 0 && velocity.x > 0): velocity.x = move_toward(velocity.x,target_vel.x,TURN_SPEED*delta)
			elif target_vel.x == 0: velocity.x = move_toward(velocity.x,0,decel*delta)
			else: velocity.x = move_toward(velocity.x,target_vel.x,ACCEL*delta)
			
			# ACCELERATION - Y
			if (target_vel.y > 0 && velocity.y < 0) or (target_vel.y < 0 && velocity.y > 0): velocity.y = move_toward(velocity.y,target_vel.y,TURN_SPEED*delta)
			elif target_vel.y == 0: velocity.y = move_toward(velocity.y,0,decel*delta)
			else: velocity.y = move_toward(velocity.y,target_vel.y,ACCEL*delta)
			
			# VISUALS
			if target_vel != Vector2.ZERO: animate_bounce()
			
			if Global.mouse_angle.y < -0.5: sprite.frame = 1
			else: sprite.frame = expression_index[expression]
			if Global.mouse_angle.x < 0: sprite.flip_h = true
			else: sprite.flip_h = false
			
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees,-target_vel.normalized().x*6,delta*100)
			
			# JUMP
			if coyote_time > 0.0 && can_jump: change_state(&"jump")
			
			# SOUNDS
			if velocity != Vector2.ZERO && !footsteps.playing:
				var pitch : float = (randi_range(80,120) / 100.0)
				footsteps.pitch_scale = pitch
				footsteps.play()
		&"jump":
			if velocity.length() < 300.0 && jump_grace_time > 0.0: velocity = move_direction * AIRBORNE_SPEED_INIT
			if move_direction.x != 0.0: velocity.x = move_toward(velocity.x,move_direction.x*AIRBORNE_SPEED_MAX,delta*AIRBORNE_ACCEL)
			else: velocity.x = move_toward(velocity.x,move_direction.x*MAX_SPEED,delta*AIRBORNE_DECEL)
			
			if move_direction.y != 0.0: velocity.y = move_toward(velocity.y,move_direction.y*AIRBORNE_SPEED_MAX,delta*AIRBORNE_ACCEL)
			else: velocity.y = move_toward(velocity.y,move_direction.y*MAX_SPEED,delta*AIRBORNE_DECEL)
		&"hurt":
			velocity.x = move_toward(velocity.x,0.0,delta*100)
			velocity.y = move_toward(velocity.y,0.0,delta*100)
			sprite.rotation_degrees = move_toward(sprite.rotation_degrees,-velocity.normalized().x*10,delta*150)
		&"death":
			velocity.x = move_toward(velocity.x,0.0,delta*1500)
			velocity.y = move_toward(velocity.y,0.0,delta*1500)
			invince_time = 0.0
		&"leaving":
			animate_bounce()
			velocity.x = move_toward(velocity.x,MAX_SPEED,delta*ACCEL)
		&"elevator":
			animate_bounce()
		&"charging_weapon":
			var target_vel = (move_direction * MAX_SPEED/10.0)
			velocity.x = move_toward(velocity.x,target_vel.x,ACCEL*delta)
			velocity.y = move_toward(velocity.y,target_vel.y,ACCEL*delta)

func change_state(new_state):
	if current_state == &"death" or current_state == &"elevator" or current_state == &"leaving": return
	visible = true
	super(new_state)
	match current_state:
		&"jump":
			jump_grace_time = INIT_JUMP_GRACE_TIME
			play_sound(&"swish",-20.0,1.1)
			coyote_time = 0.0
			grounded = false
			velocity = move_direction * AIRBORNE_SPEED_INIT#JUMP_SPEED
			animate_bounce(50.0,0.3)
			sprite.scale = Vector2(2,2)
			animation_player.play(&"spin")
			animation_player.speed_scale = 1.5
			
			await bounced
			
			velocity *= 0.8
			animation_player.play(&"bounce")
			if current_state != &"charging_weapon": change_state(&"idle")
			animation_player.speed_scale = 1.0
			
			play_sound(&"player_land",-25.0,0.7)
			grounded = true
			can_jump = false
			await get_tree().create_timer(JUMP_COOLDOWN,false).timeout
			can_jump = true
			play_sound(&"player_walk",-20.0,0.7)
		&"hurt":
			invince_time = INVINCE_TIME
			expression = &"hurt"
			sprite.frame = 2
			play_animation(&"extra_bounce")
			animate_bounce(30.0)
			await get_tree().create_timer(0.2,false).timeout
			change_state(&"idle")
			await get_tree().create_timer(0.1,false).timeout
			if expression == &"hurt": expression = &"normal"
		&"death":
			Ngio.request("Medal.unlock", {"id": 96079})
			Global.can_pause = false
			play_sound(&"player_death",0.0,1.0)
			for item in get_tree().get_nodes_in_group(&"item"):
				if !(item.current_state == &"pocketed" or item.current_state == &"idle"): 
					item.change_state(&"drop")
			
			if bounce_tween: bounce_tween.kill()
			play_animation(&"death2")
			lock_item = true
			await get_tree().create_timer(0.3,false).timeout
			Global.restart_game()
			Global.camera.tween_zoom(2.5,0.3)
		&"elevator":
			await get_tree().process_frame
			collision.disabled = true
			sprite.frame = 1
			create_tween().tween_property(self,"modulate",Color(1,1,1,0),0.3)
		&"drowned":
			collision.disabled = true
			visible = false
			velocity = Vector2.ZERO
			if invince_time <= 0.0: receive_damage(0.5,false,false)
			get_tree().call_group(&"overlay",&"update_health")
			if hp <= 0.0:
				change_state(&"death")
				visible = false
				return
			invince_time = INVINCE_TIME
			await get_tree().create_timer(0.6,false).timeout
			global_position = spawn_point
			await get_tree().process_frame
			collision.disabled = false
			change_state(&"idle")
			invince_time = INVINCE_TIME

func _ready():
	super()
	spawn_point = global_position
	add_to_group(&"player")
	hp = MAX_HP
	
	if get_tree().get_nodes_in_group(&"overlay") == []:
		var overlay = overlay_scene.instantiate()
		get_tree().get_root().add_child.call_deferred(overlay)
	
	await get_tree().process_frame
	get_tree().call_group(&"overlay",&"update_health")
	get_tree().call_group(&"slot",&"update")
	
	await get_tree().create_timer(0.75,false).timeout
	Global.can_pause = true

func _input(event):
	if event.is_action_pressed(&"jump"):
		coyote_time = COYOTE_TIME_INIT
	
	if !lock_item:
		if event.is_action_pressed(&"scroll_left"):
			var new_slot = Global.current_slot - 1
			if new_slot == -1: new_slot = 3
			change_held(new_slot)
		if event.is_action_pressed(&"scroll_right"):
			var new_slot = Global.current_slot + 1
			if new_slot == 4: new_slot = 0
			change_held(new_slot)
		if event.is_action_pressed(&"slot_1"): change_held(0)
		if event.is_action_pressed(&"slot_2"): change_held(1)
		if event.is_action_pressed(&"slot_3"): change_held(2)
		if event.is_action_pressed(&"slot_4"): change_held(3)

func change_held(num):
	if inventory[Global.current_slot] != null:
		inventory[Global.current_slot].change_state(&"pocketed")
	Global.current_slot = num
	if inventory[Global.current_slot] != null:
		inventory[Global.current_slot].change_state(&"held")
	get_tree().call_group(&"slot", &"update")

func receive_damage(damage:float,react:=true,bleed:=true):
	if is_invince(): return
	super(damage,react,bleed)
	if current_state != &"death": play_sound(&"player_ow",-5.0,1.3)
	get_tree().call_group(&"overlay",&"update_health")
	Global.total_damage += damage

func receive_health(heal_amount):
	super(heal_amount)
	if hp > MAX_HP: hp = MAX_HP
	get_tree().call_group(&"overlay",&"update_health")

func trigger_shroomed():
	$Sprite2D/Mushroom/AnimationPlayer.stop()
	$Sprite2D/Mushroom/AnimationPlayer.play("shroom")

func on_hazard():
	if hazard_invince > 0.0 or !grounded or current_state == &"death": return
#	hazard_invince = 0.5
	receive_damage(0.5,false,false)
	if hp >= 0.5: invince_time = INVINCE_TIME

func on_vomit():
	if !is_invince(): 
		super()

func is_invince():
	if invince_time >= 0 or current_state == &"hurt": return true
	else: return false

func equip_item(item):
	if inventory[Global.current_slot] == null:
		inventory[Global.current_slot] = item
		item.change_state(&"held")
	else:
		for slot in inventory:
			if inventory[slot] == null:
				inventory[slot] = item
				item.change_state(&"pocketed")
				return

func finish_eating():
	if expression == &"eating": expression = &"normal"
	if animation_player.is_playing() && animation_player.current_animation == &"eating": animation_player.stop()

func on_water():
	var tile_map := get_tree().current_scene.get_node("Water")
	var size = collision.get_shape().get_rect().size
	var points := [
		Vector2(size.x/2,size.y/2),
		Vector2(-size.x/2,size.y/2),
		Vector2(-size.x/2,-size.y/2),
		Vector2(size.x/2,-size.y/2)]
	
	edge_count = 0
	for point in points:
		var pos = tile_map.local_to_map(collision.global_position + point)
		if pos.x < 0: pos.x -= 1
		if pos.y < 0: pos.y -= 1
		pos /= 2
		if tile_map.get_used_cells().has(pos): edge_count += 1
	if edge_count == 4: super()

func on_tutorial_spikes():
	if grounded: 
		velocity.y = -400
		receive_damage(0.5,true,false)
