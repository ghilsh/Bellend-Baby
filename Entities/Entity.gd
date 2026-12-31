extends CharacterBody2D

@onready var blood_particles_scene := load("res://Entities/BloodParticles.tscn")
@onready var blood_splatter_scene := load("res://Entities/BloodSplatter.tscn")
@onready var splash_scene := load("res://Rooms/Splash.tscn")
@onready var sprite : Sprite2D
@onready var shadow := $Shadow
@onready var collision := $CollisionShape2D
var animation_player : AnimationPlayer
var terrain_detector : Area2D

var sprite_orgin : Vector2
var grounded := true
var current_state := &"idle"
var prev_state := &""
var bounce_tween : Tween
var default_jump_height := 10.0
var hp := 999.0
var hazard_invince := 0.0
var speed := 0.0
var portal_timer := 0.0
var collide_instead := false

signal bounced
signal changed_state

func _ready():
	if get_node_or_null("Sprite2D") != null: sprite = get_node("Sprite2D")
	elif get_node_or_null("SpritePivot/Sprite2D") != null: sprite = get_node("SpritePivot/Sprite2D")
	sprite_orgin = sprite.position
	
	add_to_group(&"entity")
	if get_node_or_null("AnimationPlayer") != null: animation_player = get_node("AnimationPlayer")
	if get_node_or_null("TerrainDetector") != null: terrain_detector = get_node("TerrainDetector")

func change_state(new_state):
	emit_signal(&"changed_state")
	prev_state = current_state
	current_state = new_state

func conditional_change(new_state,cond_state):
	if current_state == cond_state: change_state(new_state)

func _physics_process(delta):
	if velocity != Vector2.ZERO: 
		if !collide_instead: move_and_slide()
		else: move_and_collide(velocity)
		if velocity.length() != 0.0: speed = velocity.length()
	
	for coll in get_slide_collision_count(): 
		if get_slide_collision_count() > 0:
			on_collision( get_slide_collision( 0 ) )
	#	on_collision(get_slide_collision(coll))
	
	if terrain_detector != null: 
		for body in terrain_detector.get_overlapping_bodies():
			match body.name:
				&"Spike": on_hazard()
				&"Glass": on_glass()
				&"Water": on_water()
				&"TutorialSpikes": on_tutorial_spikes()
	
	hazard_invince -= delta
	portal_timer -= delta

func on_collision(_collision_instance : KinematicCollision2D):
	if _collision_instance == null: return

func play_sound(sound_string, vol : float = 0.0, pitch_mult : float = 1.0, state_override := false):
	var audio = Global.create_2d_sound(sound_string,vol,pitch_mult)
	if sound_string != &"":
		add_child(audio)
		if state_override:
			changed_state.connect(audio.queue_free)

func animate_bounce(height = 0.0, duration = 0.2, ratio = 2.0):
	if sprite.position != sprite_orgin && height == 0.0: return
	
	if bounce_tween: bounce_tween.kill()
	bounce_tween = create_tween()
	if height == 0.0: height = default_jump_height
	bounce_tween.tween_property(sprite, "position", Vector2(sprite.position.x,sprite_orgin.y-height), duration/ratio).set_ease(Tween.EASE_OUT)
	bounce_tween.tween_property(sprite, "position", Vector2(sprite.position.x,sprite_orgin.y), duration-(duration/ratio)).set_ease(Tween.EASE_IN)
	await bounce_tween.finished
	emit_signal(&"bounced")

func face_pos(pos: Vector2):
	if pos >= global_position: sprite.flip_h = false
	else: sprite.flip_h = true

func play_animation(anim,override := true):
	if get_node_or_null("AnimationPlayer") != null:
		if animation_player.has_animation(anim):
			if animation_player.is_playing() && override: animation_player.stop()
			animation_player.play(anim)

func receive_damage(damage:float,react:=true,bleed:=true):
	hp -= damage
	if hp > 0.0: 
		if react: change_state(&"hurt")
		else:
			sprite.modulate = Color(1.0,0.5,0.5)
			create_tween().tween_property(sprite,"modulate",Color(1.0, 1.0, 1.0),0.3)
	else: change_state(&"death")
	
	if bleed:
		# BLOOD PARTICLES
		var blood_particles = blood_particles_scene.instantiate()
		blood_particles.amount = damage*50
		blood_particles.emitting = true
		blood_particles.global_position = sprite.global_position# global_position+sprite_orgin
		get_tree().current_scene.add_child(blood_particles) 
		blood_particles.finished.connect(blood_particles.queue_free) 
		
		# BLOOD SPLATTER
		var blood_splatter = blood_splatter_scene.instantiate()
		blood_splatter.global_position = global_position
		blood_splatter.direction = Global.mouse_angle
		blood_splatter.amount = 32
		if current_state != &"death": blood_splatter.amount /= 3
		
		await get_tree().process_frame
		if is_in_group(&"player"): blood_splatter.direction = velocity
		get_tree().current_scene.add_child(blood_splatter)

func receive_health(heal_amount):
	hp += heal_amount
#	sprite.modulate = Color(0.442, 0.85, 0.442)
#	create_tween().tween_property(sprite,"modulate",Color(1.0, 1.0, 1.0),0.2)

func on_hazard():
	if hazard_invince > 0.0 or !grounded or current_state == &"death": return
	hazard_invince = 0.5
	receive_damage(0.5,false,false)

func on_glass():
	if !grounded or current_state == &"death": return
	
	var glass := get_tree().current_scene.get_node("Glass")
	var pos = global_position/64
	if global_position.x < 0: pos -= Vector2(1,0)
	if global_position.y < 0: pos -= Vector2(0,1)
	
	if glass.get_cell_source_id(pos) == -1: return
	glass.set_cell(pos,-1)
	receive_damage(0.5,false,false)
	Global.place_sound(global_position,&"glass")

func on_water():
	if !grounded or [&"drowned",&"death"].has(current_state): return
	change_state(&"drowned")
	create_splash()

func create_splash(scale_var = Vector2(1,1)):
	var splash = splash_scene.instantiate()
	if is_in_group(&"player"): splash.vol = 10.0
	get_tree().current_scene.add_child(splash)
	splash.global_position = global_position
	splash.scale = scale_var

func on_vomit():
	if hazard_invince <= 0.0 && grounded && current_state != &"death": Global.place_sound(global_position,&"splat",-5.0)
	on_hazard()

func on_tutorial_spikes():
	pass
