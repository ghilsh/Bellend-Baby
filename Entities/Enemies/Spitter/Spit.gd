extends "res://Entities/Items/Ammo/Ammo.gd"

var spitter : CharacterBody2D

func _ready():
	sprite.position.y = -32
	direction = (Global.player.global_position-global_position).normalized()
	attack_power = 0.5
	attack_speed = 850.0
	super()

func hit_entity(entity):
	if entity == spitter: return
	elif entity.is_in_group(&"enemy"): queue_free()
	else: super(entity)
