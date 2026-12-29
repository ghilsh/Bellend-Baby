extends Button

@export var base_text := &""
@export var variable_string := &""

var fetched_variable

func _ready():
	pressed.connect(on_pressed)

func _process(_delta):
	fetched_variable = Global.get(variable_string)
	var enabled_text := &"ON"
	if !fetched_variable: enabled_text = &"OFF"
	text = base_text + enabled_text

func on_pressed():
	Global.set(variable_string,!fetched_variable)
