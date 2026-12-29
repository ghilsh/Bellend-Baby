extends CanvasLayer

@onready var fade := $ColorRect

var destination := preload("res://Rooms/Unused/RoomTest.tscn")
var time := 0.5
var white := false
var fade_in_colour := Color(0.0, 0.0, 0.0)
var fade_out_colour := Color(0.0, 0.0, 0.0, 0.0)

func _ready():
	if white:
		fade_in_colour = Color(1.0,1.0,1.0)
		fade_out_colour = Color(1.0,1.0,1.0,0.0)
	
	add_to_group(&"trans")
	var fadein_tween := create_tween()
	fadein_tween.tween_property(fade,"color",fade_in_colour,time/2)
	
	await fadein_tween.step_finished
	await get_tree().process_frame
	if get_tree().paused: Global.toggle_pause()
	get_tree().change_scene_to_packed(destination)
	
	await get_tree().create_timer(0.1,false).timeout
	
	var fadeout_tween := create_tween()
	fadeout_tween.tween_property(fade,"color",fade_out_colour,time/2)
	await fadeout_tween.finished
	queue_free()
