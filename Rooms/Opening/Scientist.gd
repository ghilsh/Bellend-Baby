extends "res://Entities/Entity.gd"

@export var step_up := false

@onready var footsteps := $Footsteps

func _ready():
	super()
	add_to_group(&"scientist")
	if step_up: change_state(&"step_up_start")
	else: sprite.frame = 1
	default_jump_height = 8.0
	
	if global_position.x > 736.0: sprite.flip_h = true

func change_state(new_state):
	super(new_state)
	match current_state:
		&"step_up_start":
			sprite.frame = 2
			await get_tree().create_timer(1.25,false).timeout
			change_state(&"step_up")
		&"step_up":
			sprite.frame = 1
		&"alarmed":
			sprite.frame = 0
			if step_up: play_sound(&"whip",10.0)
			$AnimationPlayer.play(&"stretch")
			await get_tree().create_timer(1.2,false).timeout
			change_state(&"move_down")
		&"move_down":
			sprite.flip_h = false

func _physics_process(delta):
	super(delta)
	if velocity != Vector2.ZERO: animate_bounce()
	match current_state:
		&"idle":
			velocity = Vector2.ZERO
		&"step_up":
			velocity.y = -80.0
			if global_position.y <= 448.0: 
				global_position.y = 448.0
				change_state(&"idle")
		&"move_down":
			velocity = lerp(velocity,Vector2(200.0,500.0),delta*3.0)
			if global_position.x > 850.0: velocity.x = 0.0
			if global_position.y >= 580.0: change_state(&"move_right")
		&"move_right":
			velocity = lerp(velocity,Vector2(500.0,0.0),delta*3.0)
