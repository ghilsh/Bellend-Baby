extends "res://Entities/Items/Item.gd"

func change_state(new_state):
	super(new_state)
	match current_state:
		&"hit":
			await get_tree().create_timer(attack_speed/2,false).timeout
			hurt_collision.disabled = true
