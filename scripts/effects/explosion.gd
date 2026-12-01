extends Node2D

func _ready() -> void:
	var particles := CPUParticles2D.new()
	particles.amount = 24
	particles.lifetime = 0.6
	particles.one_shot = true
	particles.explosiveness = 0.9
	particles.spread = 180.0
	particles.initial_velocity_min = 40.0
	particles.initial_velocity_max = 120.0
	particles.scale_amount_min = 3.0
	particles.scale_amount_max = 6.0
	particles.color = Color(1.0, 0.6, 0.2, 0.9)
	add_child(particles)
	particles.emitting = true
	get_tree().create_timer(0.8).timeout.connect(func():
		if is_instance_valid(self):
			queue_free()
	)
