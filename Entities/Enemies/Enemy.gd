extends "res://Entities/Entity.gd"

@onready var food_scene := load("res://Entities/Food/Food.tscn")
@onready var hurt_box := $HurtBox
@onready var raycast := $RayCast2D
@onready var nav_agent := $NavigationAgent2D
@onready var hit_box := $HitBox
@onready var hit_box_collision := $HitBox/CollisionShape2D
@onready var health_bar := $HealthBar

@export var max_hp := 8.0
@export var sprite_index: Dictionary[StringName, int] = {&"idle": 0, &"hurt": 1, &"alert": 0}
@export var hurt_sound := &""
@export var hurt_pitch := 1.0
@export var friction := 3000.0
@export var knockback_mult := 1.0
@export var can_teleport := true

var self_knockback : float
var player_knockback : float
var vulnerable := true
var hitting_weapon : CharacterBody2D
var raycast_lookat := true
var drop_pos : Vector2

func _physics_process(delta):
	super(delta)
	health_bar.value = hp
	
	var valid_ground := true
	if terrain_detector != null:
		for body in terrain_detector.get_overlapping_bodies():
			if body.name == &"Water": valid_ground = false
	if valid_ground: drop_pos = global_position
	
	for overlapping_area in hurt_box.get_overlapping_areas():
		if vulnerable && overlapping_area.is_in_group(&"item_hurtbox") && overlapping_area.get_parent().current_state == &"hit" && current_state != &"hurt":
			hitting_weapon = overlapping_area.get_parent()
			var shake_amount = hitting_weapon.contact_shake
			self_knockback = hitting_weapon.enemy_knockback * knockback_mult
			player_knockback = hitting_weapon.player_knockback
			receive_damage(hitting_weapon.damage,hitting_weapon.stagger_enemy)
			hitting_weapon.durability -= 1.0
			Global.place_sound(global_position,&"impact")
			hitting_weapon.play_sound(hitting_weapon.use_sound,hitting_weapon.use_sound_vol)
			hitting_weapon.hurt_collision.disabled = true
			if hitting_weapon.contact_zoom && Global.can_shake: Global.camera.tween_zoom(1.25,0.1,true)
			if player_knockback != 0.0: 
				Global.player.velocity = (Global.player.global_position-hitting_weapon.global_position).normalized() * player_knockback
			var hitting_weapon_pos = hitting_weapon.global_position # may be queue freed post process_frame
			await get_tree().process_frame
			if current_state == &"hurt": velocity = (hitting_weapon_pos - Global.player.global_position).normalized() * self_knockback
			Global.camera.set_screenshake(shake_amount)
	
	if raycast_lookat: raycast.look_at(Global.player.global_position-Vector2(0,5))
	
	match current_state:
		&"idle":
			if raycast.get_collider() != null && raycast.get_collider().is_in_group(&"player"):
				change_state(&"alert")
			
			velocity.x = move_toward(velocity.x,0.0,delta*friction)
			velocity.y = move_toward(velocity.y,0.0,delta*friction)
		&"follow":
			process_pathfinding()
		&"alert":
			face_pos(Global.player.global_position)
			
			velocity.x = move_toward(velocity.x,0.0,delta*friction)
			velocity.y = move_toward(velocity.y,0.0,delta*friction)
	
	if hp != max_hp: health_bar.visible = true

func change_state(new_state):
	if current_state == &"death": return
	super(new_state)
	play_animation(&"change_state")
	if sprite_index.has(new_state): sprite.frame = sprite_index[new_state]
	match current_state:
		&"follow":
			pathfinding_timer_timeout()
		&"hurt":
			var time := 0.3
			animate_bounce(20.0,time)
			if hurt_sound != &"": play_sound(hurt_sound,0.0,hurt_pitch)
			
			await get_tree().create_timer(time,false).timeout
			conditional_change(&"alert",&"hurt")#change_state(&"alert")
		&"death":
			if hurt_sound != &"": Global.place_sound(global_position,hurt_sound,0.0,hurt_pitch*0.7)
			Global.place_sound(global_position,&"impact_death")
			velocity = (global_position - Global.player.global_position).normalized() * 500
			
			await get_tree().create_timer(0.01,false).timeout
			
			drop_item()
			var fade_tween = create_tween()
			fade_tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.3)
			play_animation(&"death")
			await fade_tween.finished
			get_tree().call_group(&"room",&"check_enemies")
			queue_free()

func drop_item():
	# FOOD
	var food = food_scene.instantiate()
	var offset = 0
	if Global.current_floor == 1:
		offset = 1
	var chance := randi_range(0,6-Global.no_food_drop-offset)
	if chance == 0 && Global.no_food_drop > 4:
		food.global_position = drop_pos
		get_tree().current_scene.add_child(food)
		Global.no_food_drop = 1
		if Global.current_floor == 1: Global.no_food_drop += 1
		return
	else: Global.no_food_drop += 1
	
	# WEAPON
	if Global.no_weapon_drop >= 4 && randi_range(0,7-Global.no_weapon_drop) == 0:
		var chosen_list = []
		if Global.rand_ranged_value == Global.weapon_drop_cycle:
			chosen_list = Global.items_list[&"Supplemental"].duplicate()
			Global.no_weapon_drop = 2
		else:
			chosen_list = Global.items_list[&"Melee"].duplicate()
			Global.no_weapon_drop = 0
		chosen_list.erase(Global.last_weapon)
		var rand = randi_range(0,chosen_list.size()-1)
		
		var chosen_weapon = chosen_list[rand].instantiate()
		get_tree().current_scene.add_child(chosen_weapon)
	#	Global.place_sound(global_position,&"item_drop",15.0,0.0)
		chosen_weapon.global_position = drop_pos
		chosen_weapon.animate_bounce(60.0)
		Global.last_weapon = chosen_list[rand]
		
		if Global.weapon_drop_cycle == 2: 
			Global.weapon_drop_cycle = 0
			Global.rand_ranged_value = randi_range(0,2)
		else: Global.weapon_drop_cycle += 1
	else: Global.no_weapon_drop += 1

func process_pathfinding():
	if !nav_agent.is_target_reached():
		var nav_point_direction = to_local(nav_agent.get_next_path_position()).normalized()
		velocity = nav_point_direction * 400.0

func pathfinding_timer_timeout():
	if Global.player == null or current_state != &"follow": return
	if nav_agent.target_position != Global.player.global_position:
		nav_agent.target_position = Global.player.global_position
	await get_tree().create_timer(0.1,false).timeout
	pathfinding_timer_timeout()

func _ready():
	super()
	
	hp = max_hp
	health_bar.max_value = max_hp
	add_to_group(&"enemy")
	
	await get_tree().process_frame
	raycast.enabled = true # prevents bug where raycast can see through tiles on first frame
	add_collision_exception_with(Global.player)
	
	for barrier in get_tree().get_nodes_in_group(&"barrier"):
		if barrier.scale.x > 0.0:
			drop_pos = barrier.global_position - Vector2(10,0)
	
	var time = randi_range(20,40) / 10.0
	await get_tree().create_timer(time,false).timeout
	conditional_change(&"alert",&"idle")

func check_hitbox():
	for body in hit_box.get_overlapping_bodies():
		if body.is_in_group(&"player") && ![&"death",&"drowned"].has(body.current_state):
			return true

func touch_tnt():
	velocity *= -1
