extends StaticBody2D

var tutorial := false
var insta_close := true
var opening := false

func _ready():
	add_to_group(&"barrier")
	$ExitArea.body_entered.connect(body_entered)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

	if get_tree().get_nodes_in_group(&"enemy") == [] && !tutorial: open()
	else: insta_close = false

func open():
	if scale.x == 1 && !opening:
		opening = true
		$AnimationPlayer.play_backwards(&"open")
		$Collision.queue_free()
		if !insta_close: Global.place_sound(global_position,&"barrier_close",-10.0)
		else: visible = false

func body_entered(body):
	if body.is_in_group(&"player") && body.current_state != &"leaving":
		body.change_state(&"leaving")
		Global.camera.tween_zoom(1.25,0.5)
		Global.next_room()
		Global.bested_spikes = true

func tutorial_finished():
	if tutorial:
		tutorial = false
		open()
