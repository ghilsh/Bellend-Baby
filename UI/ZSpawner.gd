extends Node2D

var times := 0

func create_z():
	var Z := Sprite2D.new()
	Z.scale = Vector2(0.1,0.1)
	Z.texture = preload("res://Assets/Images/z.png")
	Z.modulate = Color(1,1,1,0)
	Z.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(Z)
	
	var move_tween := create_tween()
	move_tween.tween_property(Z,"position",Vector2(50,-25),0.5)
	move_tween.parallel().tween_property(Z,"scale",Vector2(1.0,1.0),0.5)
	move_tween.parallel().tween_property(Z,"modulate",Color(1,1,1,1),0.5)
	move_tween.tween_property(Z,"position",Vector2(75,-100),0.5)
	move_tween.parallel().tween_property(Z,"scale",Vector2(3.0,3.0),0.5)
	move_tween.tween_property(Z,"position",Vector2(125,-150),0.5)
	move_tween.parallel().tween_property(Z,"scale",Vector2(5.0,5.0),0.5)
	move_tween.parallel().tween_property(Z,"modulate",Color(1,1,1,0),0.5)

func z_timing():
	if times < 3:
		create_z()
		await get_tree().create_timer(0.3).timeout
		times += 1
		z_timing()
	else:
		await get_tree().create_timer(1.6).timeout
		times = 0
		z_timing()

func _ready():
	await get_tree().create_timer(0.3).timeout
	z_timing()
