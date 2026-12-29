extends Button

func _ready():
	pressed.connect(on_pressed)

func _process(_delta):
	var enabled_text := &"ON"
	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN: enabled_text = &"OFF"
	text = &"Fullscreen: " + enabled_text

func on_pressed():
	Global.toggle_fullscreen()
