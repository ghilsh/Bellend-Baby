extends Node2D

@onready var particles := $Particles
@onready var hurt_range := $Area2D
@onready var area_collision := $Area2D/CollisionPolygon2D

const TIME_UNTIL_FADE := 4.0
const FADE_TIME := 1.0

func _ready():
	await get_tree().create_timer(0.1,false).timeout
	particles.speed_scale = 0.0
	await get_tree().create_timer(0.1,false).timeout
	area_collision.disabled = false
	
	await get_tree().create_timer(TIME_UNTIL_FADE,false).timeout
	var fade_tween := create_tween()
	fade_tween.tween_property(self,"modulate",Color(1.0,1.0,1.0,0.0),FADE_TIME)
	
	await get_tree().create_timer(FADE_TIME/2.0,false).timeout
	area_collision.disabled = true
	
	await fade_tween.finished
	queue_free()

func _physics_process(_delta):
	for entity in hurt_range.get_overlapping_bodies():
		if entity.is_in_group(&"player"): entity.on_vomit()
