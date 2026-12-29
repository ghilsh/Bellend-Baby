extends Node2D

@export var forced_group : Node

var chosen_group : Node2D

func _ready():
	await get_tree().process_frame
	var rand = randi_range(0,get_children().size()-1)
	if forced_group == null or !Global.can_force_enemy_groups: chosen_group = get_children()[rand]
	else: 
		chosen_group = forced_group
		print(&"forced group")
	
	for enemy in chosen_group.get_children():
		enemy.reparent(get_tree().current_scene)
	
	queue_free()
