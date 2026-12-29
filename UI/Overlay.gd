extends CanvasLayer

@onready var hearts_full := $Health/Full
@onready var hearts_empty := $Health/Empty
@onready var timer := $Timer
@onready var timer_label := $Timer/Label
@onready var damage := $Damage
@onready var damage_label := $Damage/Label
@onready var floor_indicator := $Floor
@onready var room_label := $Floor/RoomLabel
@onready var floor_label := $Floor/FloorLabel

func _ready():
	add_to_group(&"overlay")
	
	hearts_empty.size.x = Global.player.MAX_HP * 30
	update_health()

func update_health():
	hearts_full.size.x = Global.player.hp * 30

func _process(_delta):
	floor_label.text = "Floor "+str(Global.current_floor)
	if Global.max_rooms < Global.current_room: room_label.text = "Done"
	else: room_label.text = str(Global.current_room)+"/"+str(Global.max_rooms)
	
	timer.visible = Global.show_timer
	timer_label.text = Global.get_onscreen_time(Global.total_time)
	if floor_indicator.visible: timer.position.y = 60
	
	damage.position = Vector2.ZERO
	var damage_offset := 0
	if Global.show_timer: damage_offset += 60
	if floor_indicator.visible: damage_offset += 60
	damage.position.y = damage_offset
	damage.visible = Global.show_damage
	damage_label.text = str(Global.total_damage)
