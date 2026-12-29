extends CPUParticles2D

func _ready():
	await get_tree().create_timer(0.1,false).timeout
	speed_scale = 0.0
