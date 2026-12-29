extends "res://Entities/Items/Item.gd"

const CHARGE_TIME := 0.4

func change_state(new_state):
	super(new_state)
	match current_state:
		&"use":
			change_state(&"charge")
		&"charge":
			Global.player.lock_item = true
			var mult = 1
			if (Global.player.global_position.x-global_position.x) > 0: mult = -1
			
			var starter_degrees = sprite.rotation_degrees
			var starter_offset = held_offset
			var anim_tween := create_tween()
			anim_tween.tween_property(self,"held_offset",starter_offset*0.8,CHARGE_TIME) # POSITION
			anim_tween.parallel().tween_property(sprite,"rotation_degrees",starter_degrees-25.0*mult,CHARGE_TIME) # ROTATION
			anim_tween.parallel().tween_property(Global.player.sprite,"rotation_degrees",-25.0*mult,CHARGE_TIME) # PLAYER ROTATION
			Global.player.change_state(&"charging_weapon")
			
			await get_tree().create_timer(CHARGE_TIME,false).timeout
			Global.player.change_state(&"idle")
			change_state(&"hit")

func _physics_process(delta: float) -> void:
	super(delta)
	match current_state:
		&"charge":
			global_position = Global.player.global_position + held_offset
			Global.player.face_pos(global_position)
