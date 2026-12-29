extends "res://Entities/Entity.gd"

@onready var collision_area := $CollisionArea

var weapon : CharacterBody2D
var direction := Vector2(1,0)
var attack_speed := 2000.0#1250.0
var attack_power := 0.0
var free_on_impact := true
var can_hurt_player := false

func _physics_process(delta):
	super(delta)
	global_position += direction * attack_speed * delta

func _ready():
	super()
	add_to_group(&"ammo")
	collision_area.body_entered.connect(body_entered)
	collision_area.area_entered.connect(area_entered)
	
	sprite.look_at(direction+global_position)

func hit_entity(entity):
	if !can_hurt_player && entity.is_in_group(&"player"): return
	Global.place_sound(global_position,&"impact",-15.0)
	entity.receive_damage(attack_power,false)
	if free_on_impact: queue_free()

func hit_tile():
	queue_free()

func body_entered(body):
	if body is TileMapLayer: hit_tile()

func area_entered(area):
	if area.name == &"HurtBox": 
		if area.get_parent().is_in_group(&"player") or area.get_parent().is_in_group(&"enemy"):
			hit_entity(area.get_parent())
