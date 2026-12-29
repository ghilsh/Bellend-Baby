extends Node2D

@export var debug_camera_zoom := 1.0

func _ready():
	Global.current_room += 1
	
	add_to_group(&"room")
	RenderingServer.set_default_clear_color(Color(0,0,0))
	
	Global.player = get_tree().get_nodes_in_group(&"player")[0]
	
	var camera = Camera2D.new()
	var script = load("res://UI/Camera.gd")
	camera.set_script(script)
	add_child(camera)
	camera.zoom = Vector2(debug_camera_zoom,debug_camera_zoom)
	camera.enabled = true
	Global.camera = camera
	
	if get_node_or_null("Collision") != null: get_node("Collision").visible = false
	
	await get_tree().process_frame
	Global.setup_inventory()

func get_valid_ground_tile():
	var valid_tiles := []
	for cell in get_node("Ground").get_used_cells():
		if !get_node("Glass").get_used_cells().has(cell): valid_tiles.append(cell)
	var rand = randi_range(0,valid_tiles.size()-1)
	return valid_tiles[rand]

func check_enemies():
	await get_tree().process_frame
	var count := get_tree().get_nodes_in_group(&"enemy").size()
	if count == 0: get_tree().call_group(&"barrier",&"open")
