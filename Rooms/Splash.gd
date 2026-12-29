extends Node2D

var vol := -5.0

func _ready():
	if Global.current_floor == 1: $SpritePivot/Sprite2D.modulate = Color(0.565, 0.272, 0.282)
	else: $SpritePivot/Sprite2D.modulate = Color(0.431, 0.733, 0.416)
	await get_tree().process_frame
	Global.place_sound(global_position,&"splash",vol)
	await $AnimationPlayer.animation_finished
	queue_free()
