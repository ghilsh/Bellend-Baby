extends Node2D

@export var id := 0

@onready var bg := $NinePatchRect
@onready var sprite := $Sprite
@onready var durability_bar := $DurabilityBar

func _ready():
	add_to_group(&"slot")
	update()

func update():
	if Global.player == null: return
	var item = Global.player.inventory[id]
	if item == null: sprite.texture = null
	else: sprite.texture = item.sprite.get_texture()
	
	if Global.current_slot == id: bg.modulate = Color(1.0, 1.0, 0.33)
	else: bg.modulate = Color(1.0, 1.0, 1.0)
	
	if item == null or item.durability == item.max_durability: durability_bar.visible = false
	else: 
		durability_bar.visible = true
		durability_bar.value = item.durability
		durability_bar.max_value = item.max_durability
