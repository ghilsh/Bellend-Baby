extends CanvasLayer

@onready var bg := $BG
@onready var continue_button := $ContinueButton
@onready var restart_button := $RestartButton
@onready var options_button := $OptionsButton
@onready var title_button := $TitleButton
@onready var return_button := $Options/ReturnButton
@onready var buttons := [$ContinueButton, $RestartButton, $OptionsButton, $TitleButton]
@onready var options := $Options
@onready var baby := $Baby
@onready var baby_sprite := $Baby/Sprite2D
@onready var header := $Header

const BABY_OFFSET := Vector2(-100,150)

var closing = false
var header_init_pos : Vector2

signal closed

func _ready():
	open_anim()
	add_to_group(&"pause")
	continue_button.pressed.connect(close_anim)
	restart_button.pressed.connect(Global.restart_game)
	options_button.pressed.connect(options_pressed)
	title_button.pressed.connect(Global.change_scene.bind(preload("res://Rooms/Title/Title.tscn")))
	return_button.pressed.connect(return_pressed)
	baby_sprite.frame = 1
	header_init_pos = header.position
	for node in options.get_children():
		if node.get_class() == &"Button":
			node.mouse_entered.connect($Click.play)
			node.pressed.connect($Click.play)
	if Global.in_cutscene: restart_button.text = &"Skip Cutscene"
	$Snore.finished.connect(snored)
	$Lullaby.finished.connect(restart_lullaby)
	$Scratch.play()
	$Swish.play()

func open_anim():
	fade_buttons(true)
	for button in buttons: 
			button.modulate = Color(1,1,1,0)
			button.mouse_entered.connect($Click.play)
	baby.position.x += BABY_OFFSET.x
	baby.position.y += BABY_OFFSET.y
	baby.rotation_degrees = -15.0
	baby.modulate = Color(1,1,1,0)
	header.scale = Vector2(0.5,0.5)
	header.rotation_degrees = 15.0
	header.modulate = Color(1.0, 1.0, 1.0, 0.0)
	bg.color = Color(0.0, 0.0, 0.0, 0.0)
	
	var fade_tween := create_tween()
	fade_tween.tween_property(baby,"position",Vector2(baby.position.x-BABY_OFFSET.x,baby.position.y-BABY_OFFSET.y),0.2).set_trans(Tween.TRANS_SINE)
	fade_tween.parallel().tween_property(baby,"rotation_degrees",0.0,0.2).set_trans(Tween.TRANS_SINE)
	fade_tween.parallel().tween_property(baby,"modulate",Color(1,1,1,1),0.2).set_trans(Tween.TRANS_SINE)
	fade_tween.parallel().tween_property(header,"scale",Vector2(1.0,1.0),0.2).set_trans(Tween.TRANS_SINE)
	fade_tween.parallel().tween_property(header,"rotation_degrees",0.0,0.2).set_trans(Tween.TRANS_SINE)
	fade_tween.parallel().tween_property(header,"modulate",Color(1,1,1,1),0.2).set_trans(Tween.TRANS_SINE)
	fade_tween.parallel().tween_property(bg,"color",Color(0.0, 0.0, 0.0, 0.5),0.2).set_trans(Tween.TRANS_SINE)
	
	await fade_tween.finished
	
	if closing: return
	$Baby/AnimationPlayer.play(&"sleep")
	$Lullaby.play()

func close_anim():
	if closing: return
	closing = true
	Global.toggle_pause()
	$Lullaby.stop()
	$Baby/AnimationPlayer.play(&"wake")
	create_tween().tween_property($ZSpawner,"modulate",Color(1,1,1,0),0.3).set_trans(Tween.TRANS_SINE)
	fade_buttons(false)
	
	await get_tree().create_timer(0.4).timeout
	
	var fade_out_tween := create_tween()
	fade_out_tween.tween_property(header,"scale",Vector2(0.5,0.5),0.2).set_trans(Tween.TRANS_SINE)
	fade_out_tween.parallel().tween_property(header,"rotation_degrees",15.0,0.2).set_trans(Tween.TRANS_SINE)
	fade_out_tween.parallel().tween_property(header,"modulate",Color(1,1,1,0),0.2).set_trans(Tween.TRANS_SINE)
	fade_out_tween.parallel().tween_property(options,"modulate",Color(1,1,1,0),0.15).set_trans(Tween.TRANS_SINE)
	fade_out_tween.parallel().tween_property(options,"position",Vector2(0,-100),0.15).set_trans(Tween.TRANS_SINE)
	fade_out_tween.parallel().tween_property(bg,"color",Color(0.0, 0.0, 0.0, 0.0),0.2).set_trans(Tween.TRANS_SINE)
	await fade_out_tween.finished
	emit_signal(&"closed")

func options_pressed():
	$Swish2.play()
	for button in buttons:
		button.disabled = true
	var options_tween := create_tween()
	options_tween.tween_property(self,"offset",Vector2(680,0),1.0).set_trans(Tween.TRANS_SINE)
	options_tween.parallel().tween_property(header,"position",header_init_pos+Vector2(60,0),1.0).set_trans(Tween.TRANS_SINE)

func return_pressed():
	$Swish2.play()
	for button in buttons:
		button.disabled = false
	var return_tween := create_tween()
	return_tween.tween_property(self,"offset",Vector2(0,0),1.0).set_trans(Tween.TRANS_SINE)
	return_tween.parallel().tween_property(header,"position",header_init_pos,1.0).set_trans(Tween.TRANS_SINE)

func fade_buttons(fade_in):
	var pos_mult := 1
	var fade_colour := Color(1,1,1,0)
	if fade_in: 
		pos_mult = -1
		fade_colour = Color(1,1,1,1)
	else: 
		for button in buttons: 
			button.disabled = true
			button.mouse_entered.disconnect($Click.play)
	
	for button in buttons:
		var button_tween := create_tween()
		button_tween.tween_property(button,"modulate",fade_colour,0.2).set_trans(Tween.TRANS_SINE)
		button_tween.parallel().tween_property(button,"position",button.position+Vector2(50.0*pos_mult,0.0),0.2).set_trans(Tween.TRANS_SINE)
		await get_tree().create_timer(0.05).timeout

func snored():
	$Snore.pitch_scale = randi_range(80,120) / 100.0
	$Snore.volume_db = randi_range(-30,-20)

func restart_lullaby():
	$Lullaby.play()

func _input(event):
	if event.is_action_pressed("pause") && !event.is_echo(): close_anim()
