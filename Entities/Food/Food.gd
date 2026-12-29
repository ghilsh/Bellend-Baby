extends "res://Entities/Entity.gd"

@onready var collect_area := $CollectArea
@onready var flasher := $Flasher

@export var heal_amount := 1.0

func collect_check(body):
	if body.is_in_group(&"player"):
		if body.hp == body.MAX_HP: return
		body.receive_health(heal_amount)
		body.expression = &"eating"
		body.play_sound(&"player_eating")
		bounce_tween.kill()
		var timer = get_tree().create_timer(0.75,false)
		timer.timeout.connect(Global.player.finish_eating)
		animation_player.stop()
		play_animation(&"collect")
		await animation_player.animation_finished
		queue_free()

func _ready():
	super()
	animate_bounce(30.0)
	add_to_group(&"food")
	collect_area.body_entered.connect(collect_check)
	
	var sprite_index := randi_range(0,sprite.hframes-1)
	$Sprite2D.frame = sprite_index
	
	await bounced
	play_animation(&"bounce")
	$CollectArea/CollisionShape2D.disabled = false
