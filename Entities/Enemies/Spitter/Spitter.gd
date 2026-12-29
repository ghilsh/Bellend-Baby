extends "res://Entities/Enemies/Enemy.gd"

@onready var spit_scene := load("res://Entities/Enemies/Spitter/Spit.tscn")
@onready var on_screen_notifier := $VisibleOnScreenNotifier2D

var on_screen := true

func change_state(new_state):
	super(new_state)
	vulnerable = false

	match new_state:
		&"alert":
			vulnerable = true
			await get_tree().create_timer(0.5,false).timeout
			change_state(&"dig_down")
		&"dig_down":
			vulnerable = true
			play_animation(&"dig_down")
			await animation_player.animation_finished
			global_position = get_tree().current_scene.get_valid_ground_tile() * 64 + Vector2i(32,32)
			if current_state == &"dig_down": change_state(&"dig_up")
		&"dig_up":
			play_animation(&"dig_up")
			await animation_player.animation_finished
			if current_state == &"dig_up": change_state(&"spit")
		&"spit":
			vulnerable = true
			var spit = spit_scene.instantiate()
			spit.global_position = global_position
			spit.spitter = self
			
			await get_tree().create_timer(1.5,false).timeout
			
			if on_screen:
				get_tree().current_scene.add_child(spit)
				play_animation(&"spit")
				await animation_player.animation_finished
			if current_state == &"spit": change_state(&"dig_down")

func _physics_process(delta):
	super(delta)
	match current_state:
		&"dig_up": face_pos(Global.player.global_position)
		&"dig_down": face_pos(Global.player.global_position)
		&"spit": face_pos(Global.player.global_position)

func _ready():
	super()
	on_screen_notifier.screen_entered.connect(screen_status.bind(true))
	on_screen_notifier.screen_exited.connect(screen_status.bind(false))

func screen_status(value):
	on_screen = value

func drop_item():
	pass
