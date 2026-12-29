extends Node2D

var cam_init : Vector2
var shake_power := 5.0

func _ready():
	cam_init = $Camera2D.global_position
	Global.current_floor -= 1
	if Global.current_floor != 0:
		Global.generate_floor()
	for thing in get_tree().get_nodes_in_group(&"overlay"): thing.queue_free()
	
	await get_tree().create_timer(0.005,false).timeout
	
	Global.next_room()

func _physics_process(delta):
	var rand_x := randi_range(-1,1)
	var rand_y := randi_range(-1,1)
	$Camera2D.global_position = cam_init + Vector2(rand_x,rand_y)*shake_power
	if shake_power > 0.0: shake_power -= delta*2
