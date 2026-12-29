extends Camera2D

var target : Node2D
var shake_strength := 0.0
var shake_offset := Vector2.ZERO
var follow_target := true
var target_pos : Vector2
var teleport_offset := Vector2.ZERO
var offset_mult := 1.0
var cutscene_offset := Vector2.ZERO

func _ready():
	if Global.player != null: target = Global.player
	shake_timeout()

func _physics_process(delta):
	var viewport := get_viewport()
	var center := viewport.get_visible_rect().size / 2.0
	var mouse_pos = (viewport.get_mouse_position() - center) / 6.0
	
	Global.mouse_angle = mouse_pos.normalized()
	
	if follow_target: global_position = target.global_position - Global.camera_offset + mouse_pos*offset_mult + shake_offset + teleport_offset + cutscene_offset
	
	shake_strength = lerp(shake_strength,0.0,10.0*delta)
	teleport_offset = lerp(teleport_offset,Vector2.ZERO,15.0*delta)
	if shake_strength < 0.2: shake_strength = 0.0

func tween_zoom(zoom_mag,time,rebound:=false):
	var zoom_tween := create_tween()
	zoom_tween.tween_property(self,"zoom",Vector2(zoom_mag,zoom_mag),time).set_ease(Tween.EASE_IN)
	if rebound: zoom_tween.tween_property(self,"zoom",Vector2(1.0,1.0),time).set_ease(Tween.EASE_IN)

func shake_timeout():
	if !Global.can_shake: shake_strength = 0.0
	shake_offset = Vector2(randf_range(-shake_strength,shake_strength),randf_range(-shake_strength,shake_strength))
	
	await get_tree().create_timer(0.01,false).timeout
	shake_timeout()

func set_screenshake(new_value):
	if new_value > shake_strength: shake_strength = new_value
