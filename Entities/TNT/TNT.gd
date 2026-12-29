extends "res://Entities/Entity.gd"

@onready var explosion_scene := preload("res://Entities/Explosion.tscn")
@onready var contact_area := $CollisionArea
var active = false

func activated():
	play_sound(&"impact")
	$Ticking.play()
	animate_bounce()
	active = true
	play_animation(&"exploding")
	$PitchManipulator.play(&"new_animation")
	await get_tree().create_timer(1.0,false).timeout
	explode()

func explode():
	var explosion = explosion_scene.instantiate()
	explosion.global_position = global_position
	explosion.scale = Vector2(2.75,2.75)
	explosion.attack_power = 3.0
	await get_tree().process_frame
	get_tree().current_scene.add_child(explosion)
	queue_free()

func _physics_process(delta):
	super(delta)
	velocity.x = move_toward(velocity.x,0.0,delta*200)
	velocity.y = move_toward(velocity.y,0.0,delta*200)
	
	if active: return
	for area in contact_area.get_overlapping_areas():
		if area.is_in_group(&"item_hurtbox") && area.get_parent().current_state == &"hit":
			activated()
			var hitting_weapon = area.get_parent()
			velocity = (hitting_weapon.global_position-Global.player.global_position).normalized() * hitting_weapon.enemy_knockback
			Global.player.velocity = (Global.player.global_position-hitting_weapon.global_position).normalized() * hitting_weapon.player_knockback
		if area.name == &"CollisionArea" && area.get_parent().is_in_group(&"ammo"):
			activated()
		if area.name == &"HitBox" && area.get_parent().is_in_group(&"eye"):
			activated()
	
	for body in contact_area.get_overlapping_bodies():
		if body.is_in_group(&"enemy"):
			body.touch_tnt()
			activated()

func _ready():
	super()
	add_to_group(&"tnt")
	$Ticking.finished.connect(loop_ticking)

func loop_ticking():
	$Ticking.play()
