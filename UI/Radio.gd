extends Node

@onready var audio_player := $AudioStreamPlayer

func change_song(song_string:String):
	var stream: AudioStreamOggVorbis
	stream = load("res://Assets/Sounds/Music/"+song_string+".ogg")
	audio_player.stream = stream
	audio_player.play()

func fade_song(song_string := &"", duration := 1.0):
	var new_player := AudioStreamPlayer.new()
	add_child(new_player)
	new_player.bus = &"music"
	new_player.volume_db = -40.0
	new_player.finished.connect(new_player.play)
	
	var old_player = audio_player
	audio_player = new_player
	var fade_tween := create_tween()
	fade_tween.tween_property(new_player,"volume_db",0.0,duration)
	fade_tween.tween_property(old_player,"volume_db",-80.0,duration*2.0)
	if song_string != &"": change_song(song_string)
	await fade_tween.finished
	old_player.queue_free()
 
func stop_song():
	audio_player.stop()

func _ready():
	audio_player.finished.connect(audio_player.play)
