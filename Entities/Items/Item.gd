extends "res://Entities/Entity.gd"

@onready var collection_area := $CollectionArea
@onready var hurt_box := $HurtBox
@onready var hurt_collision := $HurtBox/CollisionShape2D

enum item_types {Melee, Ranged, Other}
@export var type : item_types
@export var ammo_scene := preload("res://Entities/Items/Ammo/Ammo.tscn")
@export var max_durability := 999.0
@export var stagger_enemy := true
@export var rotate_around := false
@export var enemy_knockback := 100.0
@export var player_knockback := 750.0
@export var damage := 1.0
@export var attack_speed := 0.2
@export var disabled_ratio := 0.75
@export var launch_mag := 600.0
@export var use_sound := &""
@export var use_sound_vol := 0.0
@export var held_distance := 35.0
@export var contact_shake := 20.0
@export var contact_zoom := false

const USE_TIME_INIT := 0.2

var use_time := 0.0
var active := false
var durability := 999.0:
	set(value):
		durability = value
		get_tree().call_group(&"slot", &"update")
		if value == 0.0: change_state(&"break")
var held_height := 30.0
var held_offset : Vector2
var cooldown_timer : Timer
var can_hit := true
var held_angle : Vector2
var shadow_tween : Tween
var held_by_player := false

func change_state(new_state):
	super(new_state)
	if Global.player.current_state != &"death": Global.player.lock_item = false
	elif new_state != &"drop": return
	set_deferred("collision.disabled",false)
	if shadow_tween: shadow_tween.kill()
	
	match current_state:
		&"drop":
			if held_by_player:
				shadow_tween = create_tween()
				shadow_tween.tween_property(shadow,"modulate",Color(1,1,1,0),0.1)
			
			animate_bounce(-held_height+10.0,0.1)
			velocity = Global.mouse_angle * 150 + Global.player.velocity*1.5
			Global.player.inventory[Global.current_slot] = null
			if Global.player.current_state != &"death": Global.player.velocity = -Global.mouse_angle*350
			get_tree().call_group(&"slot", &"update")
			await get_tree().create_timer(0.1,false).timeout
			change_state(&"idle")
			play_animation(&"bounce",false)
		&"use":
			Global.player.weapon_cooldown = Global.player.WEAPON_COOLDOWN_AMOUNT
			if type == item_types.Melee:
				if can_hit: change_state(&"hit")
				else: change_state(&"held")
			elif type == item_types.Ranged: 
				if can_hit: change_state(&"shoot")
				else: change_state(&"held")
		&"hit":
			play_sound(&"swish",-10.0,0.9)
			Global.player.lock_item = true
			hurt_collision.disabled = false
			
			Global.player.velocity += (global_position-Global.player.global_position).normalized() * launch_mag
			
			var mult = 1
			if (Global.player.global_position.x-global_position.x) > 0: mult = -1
			
			var starter_degrees = sprite.rotation_degrees
			var starter_offset  = held_angle * held_distance + Vector2(0,5)
			var anim_tween := create_tween()
			anim_tween.tween_property(self,"held_offset",starter_offset*2.0,attack_speed/2) # POSITION
			anim_tween.parallel().tween_property(sprite,"rotation_degrees",starter_degrees+90.0*mult,attack_speed/2) # ROTATION
			anim_tween.parallel().tween_property(Global.player.sprite,"rotation_degrees",15.0*mult,attack_speed/2) # PLAYER ROTATION
			anim_tween.tween_property(self,"held_offset",starter_offset,attack_speed/2)
			anim_tween.parallel().tween_property(sprite,"rotation_degrees",starter_degrees,attack_speed/2)
			anim_tween.parallel().tween_property(Global.player.sprite,"rotation_degrees",0.0,attack_speed/2)
			
			var ratioed_speed = attack_speed * disabled_ratio
			await get_tree().create_timer(ratioed_speed,false).timeout
			
			hurt_collision.disabled = true
			await get_tree().create_timer(attack_speed-ratioed_speed,false).timeout
			
			use_time = 0.0
			Global.player.conditional_change(&"idle",&"hit")
			conditional_change(&"held",&"hit")
			can_hit = false
			await get_tree().create_timer(0.1,false).timeout
			can_hit = true
		&"shoot":
			if use_sound != &"": Global.place_sound(global_position,use_sound,use_sound_vol)
			Global.camera.set_screenshake(30.0)
			var mult = 1
			if (Global.player.global_position.x-global_position.x) > 0: mult = -1
			var starter_degrees = sprite.rotation_degrees
			
			var anim_tween := create_tween()
			anim_tween.tween_property(self,"held_offset",held_offset/1.2,attack_speed/2) # POSITION
			anim_tween.parallel().tween_property(sprite,"rotation_degrees",starter_degrees-20.0*mult,attack_speed-attack_speed/4) # ROTATION
			anim_tween.tween_property(self,"held_offset",held_offset,attack_speed/2)
			anim_tween.parallel().tween_property(sprite,"rotation_degrees",starter_degrees,attack_speed/4)
			
			Global.player.velocity += (Global.player.global_position-global_position).normalized() * launch_mag
			durability -= 1.0
			var ammo := ammo_scene.instantiate()
			ammo.global_position = global_position
			ammo.attack_power = damage
			
			ammo.direction = ((global_position - Global.player.global_position)-Vector2(0,4)).normalized()
			
			ammo.weapon = self
			get_tree().current_scene.add_child(ammo)
			ammo.sprite.position.y = sprite_orgin.y-held_height
			
			await get_tree().create_timer(0.1,false).timeout
			
			change_state(&"held")
			can_hit = false
			await get_tree().create_timer(0.1,false).timeout
			can_hit = true
		&"held":
			held_by_player = true
			shadow.modulate = Color(1,1,1,1)
			get_tree().call_group(&"slot", &"update")
			get_tree().call_group(&"barrier", &"tutorial_finished")
			visible = true
		&"pocketed":
			collision.disabled = true
			get_tree().call_group(&"slot", &"update")
			visible = false
		&"break":
			Global.place_sound(global_position,&"weapon_break",12.0,0.7)
			Global.player.inventory[Global.current_slot] = null
			if Global.player.current_state == &"hit": 
				if Global.player.prev_state == &"jump": Global.player.change_state(&"jump")
				else: Global.player.change_state(&"idle")
			get_tree().call_deferred(&"call_group",&"slot", &"update")
			queue_free()

func _physics_process(delta):
	super(delta)
#	hurt_box.rotation_degrees = -sprite.rotation_degrees
	use_time -= delta
	match current_state:
		&"idle":
			velocity.x = move_toward(velocity.x,0.0,delta*100000)
			velocity.y = move_toward(velocity.y,0.0,delta*100000)
		&"held":
			held_angle = Global.mouse_angle
			if use_time > 0.0 && Global.player.current_state != &"drowned" && Global.player.weapon_cooldown < 0.0: change_state(&"use")
			visible = Global.player.visible
			if sprite.position.y >= sprite_orgin.y-held_height: sprite.position.y -= delta*500
			held_offset = held_angle * held_distance + Vector2(0,5)
		#	hurt_box.look_at(Global.player.global_position-held_offset)
			global_position = Global.player.global_position + held_offset
			
			if rotate_around:
				sprite.look_at(Global.player.global_position-Vector2(0,40))
				if global_position.x > Global.player.global_position.x: sprite.scale = Vector2(-2,-2)
				else: sprite.scale = Vector2(-2,2)
		&"hit":
			global_position = Global.player.global_position + held_offset
			if Global.player.current_state == &"hurt": hurt_collision.disabled = true
		&"shoot":
			global_position = Global.player.global_position + held_offset

func set_active(body,entered):
	if body.is_in_group(&"player"):
		if entered: active = true
		else: active = false

func _ready():
	super()
	collection_area.body_entered.connect(set_active.bind(true))
	collection_area.body_exited.connect(set_active.bind(false))
	add_to_group(&"item")
	durability = max_durability

func _input(event):
	match current_state:
		&"idle":
			if event.is_action_pressed(&"interact") && active && ![&"death",&"drowned"].has(Global.player.current_state): 
				Global.player.equip_item(self)
		&"held":
			if event.is_action_pressed(&"drop"): change_state(&"drop")
	
	if current_state != &"pocketed": if event.is_action_pressed(&"use"): use_time = USE_TIME_INIT

func on_water():
	if current_state == &"idle": 
		super()
		queue_free()

func create_splash(scale_var = Vector2(0.75,0.75)):
	var splash = splash_scene.instantiate()
	if is_in_group(&"player"): splash.vol = 10.0
	get_tree().current_scene.add_child(splash)
	splash.global_position = global_position
	splash.scale = scale_var
