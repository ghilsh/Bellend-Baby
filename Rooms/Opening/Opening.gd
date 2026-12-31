extends "res://Rooms/Room.gd"

func _ready():
	super()
	Global.reset_gamestate()
	Global.bested_spikes = false
	Global.in_cutscene = true
	Global.camera.offset_mult = 0.25
	Global.player.change_state(&"blocked")
	$Alarm.finished.connect($Alarm.play)
	Global.can_pause = false
	await get_tree().process_frame
	get_tree().call_group(&"overlay",&"queue_free")
	await get_tree().create_timer(0.1,false).timeout
	Global.can_pause = true
