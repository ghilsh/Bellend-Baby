extends "res://Entities/Items/Ammo/Ammo.gd"

var durability := 3.0

func hit_tile():
	can_hurt_player = true
	direction *= -1
	durability -= 1.0
	if durability <= 0.0: queue_free()

func hit_entity(entity):
	if entity.is_in_group(&"player"): attack_power = 0.5
	can_hurt_player = true
	super(entity)
	direction *= -1
	durability -= 2.0
	if durability <= 0.0: queue_free()

func _ready():
	super()
	free_on_impact = false
