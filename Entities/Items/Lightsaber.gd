extends "res://Entities/Items/Item.gd"

@onready var collide_particles_scene := preload("res://Entities/Particles.tscn")

const CHARGE_TIME := 0.2

var new_angle : Vector2

func change_state(new_state):
	super(new_state)
	match current_state:
	#	&"use":
	#		change_state(&"charge")
		&"charge": # UNUSED
			Global.player.lock_item = true
			new_angle = (Global.mouse_angle+(Vector2(Global.mouse_angle.y,-Global.mouse_angle.x))).normalized()
			
			var mult = 1
			if (Global.player.global_position.x-global_position.x) > 0: mult = -1
			
			var starter_degrees = sprite.rotation_degrees
			var anim_tween := create_tween()
			anim_tween.tween_property(self,"held_angle",new_angle,CHARGE_TIME) # POSITION
			anim_tween.parallel().tween_property(sprite,"rotation_degrees",starter_degrees-90.0*mult,CHARGE_TIME) # ROTATION
			anim_tween.parallel().tween_property(Global.player.sprite,"rotation_degrees",-25.0*mult,CHARGE_TIME) # PLAYER ROTATION
			Global.player.change_state(&"charging_weapon")
			
			await get_tree().create_timer(CHARGE_TIME,false).timeout
			Global.player.change_state(&"idle")
			change_state(&"hit")
	#	&"hit":
	#		create_particles()
			
	#		new_angle = Vector2(-Global.mouse_angle.y,Global.mouse_angle.x).normalized()
	#		var anim_tween := create_tween()
	#		anim_tween.tween_property(self,"held_angle",new_angle,CHARGE_TIME) # POSITION

func _physics_process(delta: float) -> void:
	super(delta)
	match current_state:
		&"charge":
			global_position = Global.player.global_position + held_angle * held_distance + Vector2(0,5)

func create_particles():
	var collide_particles := collide_particles_scene.instantiate()
	get_tree().current_scene.add_child(collide_particles)
	collide_particles.global_position = global_position
	collide_particles.particles.position = sprite.position
	collide_particles.particles.scale = Vector2(1.0,1.0)
	collide_particles.modulate = "647aa3"
