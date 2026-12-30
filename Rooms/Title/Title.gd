extends Node2D

@onready var baby := $Parallax2D/Tube/Baby
@onready var overlay := $Overlay
@onready var start_button := $Overlay/StartButton
@onready var options_button := $Overlay/OptionsButton
@onready var hint_button := $Overlay/HintButton
@onready var quit_button := $Overlay/QuitButton
@onready var return_button := $Options/ReturnButton
@onready var buttons := [$Overlay/StartButton, $Overlay/OptionsButton, $Overlay/HintButton, $Overlay/QuitButton, $Overlay/TwitterButton, $Overlay/BlueskyButton]
@onready var options := $Options
@onready var hints := $Hints
@onready var hints_pivot := $Hints/Pivot
@onready var pages := $Hints/Pivot/Pages
@onready var hint_back_button := $Hints/Pivot/BackButton
@onready var hint_next_button := $Hints/Pivot/NextButton
@onready var hint_page_num := $Hints/Pivot/PageNum
@onready var twitter_button := $Overlay/TwitterButton
@onready var bluesky_button := $Overlay/BlueskyButton
@onready var camera := $Camera2D
@onready var opening_scene := preload("res://Rooms/Opening/Opening.tscn")

var target_pos : Vector2
var page_num := 0
var turning_page := false
var bubbles_init_vol := 0.0

func _ready():
	Global.can_pause = false
	hints.visible = false
	hints_pivot.modulate = Color(1,1,1,0)
	
	start_button.pressed.connect(start_pressed)
	options_button.pressed.connect(options_pressed)
	hint_button.pressed.connect(hint_pressed)
	quit_button.pressed.connect(quit_pressed)
	return_button.pressed.connect(return_pressed)
	hint_back_button.pressed.connect(hint_back_pressed)
	hint_next_button.pressed.connect(hint_next_pressed)
	twitter_button.pressed.connect(socials_pressed.bind("https://x.com/ghilsh"))
	bluesky_button.pressed.connect(socials_pressed.bind("https://bsky.app/profile/ghilsh.bsky.social"))
	for button in buttons: 
		button.mouse_entered.connect($Click.play)
	for node in options.get_children():
		if node.get_class() == &"Button":
			node.mouse_entered.connect($Click.play)
			node.pressed.connect($Click.play)
	$Bubbles.finished.connect(loop_bubbles)
	bubbles_init_vol = $Bubbles.volume_db
	Radio.change_song(&"title")
	
	target_pos = camera.global_position
	get_tree().call_group(&"overlay",&"queue_free")

func _process(_delta):
	var viewport := get_viewport()
	var center := viewport.get_visible_rect().size / 2.0
	var mouse_pos = (viewport.get_mouse_position() - center) / 50.0
	
	Global.mouse_angle = mouse_pos.normalized()
	
	camera.global_position = target_pos + Global.mouse_angle - mouse_pos 

func start_pressed():
	$Parallax2D/Tube/AnimationPlayer.stop()
	$Parallax2D/Tube/Crack.visible = true
	$Glass.play()
	$Impact.play()
	Radio.stop_song()
	for button in buttons:
		button.disabled = true
	
	var start_tween := create_tween()
	create_tween().tween_property(overlay,"offset",Vector2(1000,0),0.4).set_trans(Tween.TRANS_SINE)
	start_tween.tween_property(baby,"scale",Vector2(5.0,5.0),0.1).set_trans(Tween.TRANS_SINE)
	start_tween.parallel().tween_property(baby,"rotation_degrees",15.0,0.1).set_trans(Tween.TRANS_SINE)
	start_tween.parallel().tween_property(camera,"zoom",Vector2(1.1,1.1),0.1).set_trans(Tween.TRANS_SINE)
	start_tween.tween_property(baby,"scale",Vector2(4.3,4.3),0.1).set_trans(Tween.TRANS_SINE)
	start_tween.parallel().tween_property(baby,"rotation_degrees",-5.0,0.1).set_trans(Tween.TRANS_SINE)
	start_tween.parallel().tween_property(camera,"zoom",Vector2(1.0,1.0),0.1).set_trans(Tween.TRANS_SINE)
	start_tween.tween_property(baby,"scale",Vector2(4.5,4.5),0.1).set_trans(Tween.TRANS_SINE)
	start_tween.parallel().tween_property(baby,"rotation_degrees",0.0,0.1).set_trans(Tween.TRANS_SINE)
	start_tween.tween_property(self,"target_pos",Vector2(220.0,target_pos.y),1.0).set_trans(Tween.TRANS_SINE)
	start_tween.parallel().tween_property(camera,"zoom",Vector2(1.1,1.1),1.0).set_trans(Tween.TRANS_SINE)
	
	await start_tween.finished
	
	$Swish.play()
	var zoom_tween := create_tween()
	zoom_tween.tween_property(camera,"rotation_degrees",-45,0.5).set_trans(Tween.TRANS_SINE)
	zoom_tween.parallel().tween_property(camera,"zoom",Vector2(5,5),0.5).set_trans(Tween.TRANS_SINE)
	Global.change_scene(opening_scene)

func options_pressed():
	$Swish2.play()
	for button in buttons:
		button.disabled = true
	
	var move_tween := create_tween()
	move_tween.tween_property(self,"target_pos",Vector2(-220.0,324.0),1.0).set_trans(Tween.TRANS_SINE)
	move_tween.parallel().tween_property(overlay,"offset",Vector2(654,0),1.0).set_trans(Tween.TRANS_SINE)
	move_tween.parallel().tween_property(options,"offset",Vector2(654,0),1.0).set_trans(Tween.TRANS_SINE)

func return_pressed():
	$Swish2.play()
	for button in buttons:
		button.disabled = false
	
	var move_tween := create_tween()
	move_tween.tween_property(self,"target_pos",Vector2(576.0,324.0),1.0).set_trans(Tween.TRANS_SINE)
	move_tween.parallel().tween_property(overlay,"offset",Vector2(0,0),1.0).set_trans(Tween.TRANS_SINE)
	move_tween.parallel().tween_property(options,"offset",Vector2(0,0),1.0).set_trans(Tween.TRANS_SINE)

func hint_pressed():
	$Swish2.play()
	for button in buttons:
		button.disabled = true
	
	hints.visible = true
	pages.position.y = -200
	var hint_tween := create_tween()
	hint_tween.tween_property(self,"target_pos",Vector2(576.0,-300.0),1.0).set_trans(Tween.TRANS_SINE)
	hint_tween.parallel().tween_property(overlay,"offset",Vector2(654,300),0.8).set_trans(Tween.TRANS_SINE)
	hint_tween.parallel().tween_property(hints_pivot,"modulate",Color(1,1,1,1),0.7).set_trans(Tween.TRANS_SINE).set_delay(0.3)
	hint_tween.parallel().tween_property(pages,"position",Vector2(0,0),0.7).set_trans(Tween.TRANS_SINE).set_delay(0.3)
	hint_tween.parallel().tween_property($Bubbles,"volume_db",-40.0,0.7).set_trans(Tween.TRANS_SINE)

func hint_back_pressed():
	$Swish2.play()
	for button in buttons:
		button.disabled = false
	
	var hint_tween := create_tween()
	hint_tween.tween_property(self,"target_pos",Vector2(576.0,324.0),1.0).set_trans(Tween.TRANS_SINE)
	hint_tween.parallel().tween_property(overlay,"offset",Vector2(0,0),0.8).set_trans(Tween.TRANS_SINE).set_delay(0.2)
	hint_tween.parallel().tween_property(hints_pivot,"modulate",Color(1,1,1,0),0.5).set_trans(Tween.TRANS_SINE)
	hint_tween.parallel().tween_property(pages,"position",Vector2(0,-200),0.5).set_trans(Tween.TRANS_SINE)
	hint_tween.parallel().tween_property($Bubbles,"volume_db",bubbles_init_vol,0.7).set_trans(Tween.TRANS_SINE)
	await hint_tween.finished
	hints.visible = false

func hint_next_pressed():
	if turning_page: return
	var page_order := pages.get_children()
	var size := pages.get_children().size()-1
	turning_page = true
	var current_page := page_order[page_num]
	var new_page := page_order[0]
	if page_num < size: new_page = page_order[page_num+1]
	new_page.position.x = -100
	$Swish2.play()
	
	var flip_tween := create_tween()
	flip_tween.tween_property(current_page,"modulate",Color(1,1,1,0),0.3).set_trans(Tween.TRANS_SINE)
	flip_tween.parallel().tween_property(current_page,"position",Vector2(100,0),0.3).set_trans(Tween.TRANS_SINE)
	flip_tween.parallel().tween_property(new_page,"modulate",Color(1,1,1,1),0.3).set_trans(Tween.TRANS_SINE)
	flip_tween.parallel().tween_property(new_page,"position",Vector2(0,0),0.3).set_trans(Tween.TRANS_SINE)
	
	page_num += 1
	if page_num > size: page_num = 0
	hint_page_num.text = str(page_num+1)+"/4"
	await flip_tween.finished
	turning_page = false

func quit_pressed():
	if !OS.has_feature("web"): get_tree().quit()
	else: $Error.play()

func loop_bubbles():
	$Bubbles.pitch_scale = randi_range(70,90) / 100.0
	$Bubbles.play()

func socials_pressed(link_string):
	OS.shell_open(link_string)
