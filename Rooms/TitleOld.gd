extends Node2D

@export var room := preload("res://Rooms/Floor01/Start/RoomFloor01Start.tscn")

@onready var start_button := $StartButton

@onready var start_room := preload("res://Rooms/Floor03/Start/RoomFloor03Start.tscn")

func _ready():
	Global.can_pause = false
	Global.can_force_enemy_groups = false
	Radio.change_song(&"floor3")
	
	$StartButton.pressed.connect(Global.change_scene.bind(preload("res://Rooms/Opening/Opening.tscn")))
	$FloorThreeButton.pressed.connect(Global.restart_game)
	$FloorTwoButton.pressed.connect(Global.restart_game.bind(2))
	$FloorOneButton.pressed.connect(Global.restart_game.bind(1))
	$TestButton.pressed.connect(Global.change_scene.bind(preload("res://Rooms/Unused/RoomTest.tscn")))
	$ChosenButton.pressed.connect(chosen_room_pressed)
	$TitleButton.pressed.connect(Global.change_scene.bind(preload("res://Rooms/Title/Title.tscn")))

func chosen_room_pressed():
	Global.can_force_enemy_groups = true
	Global.change_scene(room)
