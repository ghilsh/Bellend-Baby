extends "res://Rooms/Room.gd"

func _ready():
	super()
	if Global.first_time:
		$Barrier.tutorial = true
		Global.player.velocity.y = 700.0
		Global.camera.zoom = Vector2(2.0,2.0)
		Global.camera.tween_zoom(1.0,0.2)
		Global.camera.offset_mult = 0.2
		create_tween().tween_property(Global.camera,"offset_mult",1.0,0.2)
	else:
		Global.player.global_position = Vector2(736.0, 480.0)
		Global.current_slot = 0
		Global.player.equip_item($Crowbar)
		if Global.bested_spikes:
			$SpikeDeactivated.queue_free()
			$TutorialSpikes.queue_free()
	Global.reset_gamestate()
	Global.progress_time = true
	Global.first_time = false
	Radio.change_song(&"floor3")
	Global.current_room = 0
