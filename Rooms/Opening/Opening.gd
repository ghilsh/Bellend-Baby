extends "res://Rooms/Room.gd"

func _ready():
	super()
	Global.reset_gamestate()
	Global.in_cutscene = true
	Global.camera.offset_mult = 0.25
	Global.player.change_state(&"blocked")
	$Alarm.finished.connect($Alarm.play)
	await get_tree().process_frame
	get_tree().call_group(&"overlay",&"queue_free")
