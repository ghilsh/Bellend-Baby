extends Area2D

@onready var particles := $CPUParticles2D
@onready var player_range := $PlayerRange
@onready var collision := $CollisionShape2D

var attack_power := 10.0
var active := false

func _ready():
	particles.emitting = true
	body_entered.connect(on_body_entered)
	Global.camera.set_screenshake(200)
	Global.place_sound(global_position,&"explode",5.0,1.0)
	
	await get_tree().create_timer(0.2,false).timeout
	collision.disabled = true
	
	await particles.finished
	queue_free()

func on_body_entered(body):
	if body.is_in_group(&"enemy") or body.is_in_group(&"player") && !active:
		active = true
		if body.is_in_group(&"player"):
			await get_tree().process_frame
			if !player_range.get_overlapping_bodies().has(body): return
			body.receive_damage(attack_power/2)
		else: body.receive_damage(attack_power)
		body.velocity = (body.global_position-global_position).normalized() * 1000
		await get_tree().process_frame
		if body.is_in_group(&"enemy") && body.current_state == &"death": body.velocity *= 5
