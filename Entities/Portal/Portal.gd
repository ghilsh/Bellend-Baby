extends Node2D

@export var tag := 0

@onready var sprite := $Sprite2D
@onready var particles := $CPUParticles2D
@onready var animation_player := $AnimationPlayer
@onready var tp_area := $Area2D

var active := true
var other_portal : Node2D
var init_mod : Color

#func _physics_process(_delta):
#	for body in tp_area.get_overlapping_bodies():
#		if (body.is_in_group(&"player") or (body.is_in_group(&"enemy") && body.can_teleport)) && active && body.portal_timer < 0.0:
#		#	var relative_pos = body.global_position - global_position
#			body.global_position = other_portal.global_position# + relative_pos
#			body.portal_timer = 0.5
#			for thing in [body,self,other_portal]:
#				thing.modulate = Color(1,1,1,0)
#				create_tween().tween_property(thing,"modulate",Color(1,1,1,1),0.4)
#			if body.is_in_group(&"player"):
#				Global.camera.teleport_offset = global_position - body.global_position#-relative_pos
#				get_tree().call_group(&"portal",&"show_inactive")

func body_entered(body):
	if (body.is_in_group(&"player") or (body.is_in_group(&"enemy") && body.can_teleport)) && active && body.portal_timer < 0.0:
	#	var relative_pos = body.global_position - global_position
		body.global_position = other_portal.global_position# + relative_pos
		Global.place_sound(other_portal.global_position,&"teleport",5.0)
		body.portal_timer = 0.1
		for thing in [body,self,other_portal]:
			thing.modulate = Color(1,1,1,0)
			create_tween().tween_property(thing,"modulate",Color(1,1,1,1),0.4)
		if body.is_in_group(&"player"):
			Global.camera.teleport_offset = global_position - body.global_position#-relative_pos
			get_tree().call_group(&"portal",&"show_inactive")

func _ready():
	tp_area.body_entered.connect(body_entered)
	add_to_group(&"portal")
	init_mod = sprite.modulate
	await get_tree().process_frame
	for portal in get_tree().get_nodes_in_group("portal"):
		if portal != self && portal.tag == tag: other_portal = portal
	if tag == 1: 
		sprite.frame = 1
		particles.color = "914d4b"
		animation_player.speed_scale = 0.95

func show_inactive(): # changed to only be visible change
#	active = false
	animation_player.stop()
	particles.emitting = false
	var tween := create_tween()
	tween.tween_property(sprite,"modulate",init_mod-Color(0,0,0,0.6),0.25)
	tween.parallel().tween_property(sprite,"rotation_degrees",12.0,0.25)
	tween.parallel().tween_property(sprite,"scale",Vector2(1.6,1.6),0.25)
	tween.parallel().tween_property(particles,"modulate",init_mod-Color(0,0,0,0.6),0.25)
	
#	await get_tree().create_timer(0.5,false).timeout
	
	await tween.finished
	
	var tween2 := create_tween()
	tween2.tween_property(sprite,"modulate",init_mod,0.1)
	tween2.parallel().tween_property(sprite,"rotation_degrees",0.0,0.1)
	tween2.parallel().tween_property(sprite,"scale",Vector2(2,2),0.1)
	tween2.parallel().tween_property(particles,"modulate",init_mod,0.1)
	
#	await tween2.finished
	
#	active = true
	animation_player.play(&"idle")
