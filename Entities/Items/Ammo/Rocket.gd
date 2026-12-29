extends "res://Entities/Items/Ammo/Ammo.gd"

@onready var explosion_scene := load("res://Entities/Explosion.tscn")

func explode():
	var explosion = explosion_scene.instantiate()
	explosion.global_position = global_position
	explosion.scale = Vector2(3,3)
	explosion.attack_power = attack_power
	await get_tree().process_frame
	get_tree().current_scene.add_child(explosion)
	queue_free()

func hit_entity(_entity):
	explode()

func hit_tile():
	explode()
