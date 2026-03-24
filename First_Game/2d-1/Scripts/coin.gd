extends Area2D

@onready var animation_player = $AnimationPlayer
@onready var pickup_sound = $PickupSound
@onready var particles = $GPUParticles2D

func _on_body_entered(body):
	# Tell the world a coin was collected
	GameManager.add_point()
	animation_player.play("pickup")
	particles.emitting = true   # burst fires
	
	$AnimatedSprite2D.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	await get_tree().create_timer(0.5).timeout
	queue_free()
	
	# Wait for animation to finish, then remove the coin
	#await animation_player.animation_finished
	#queue_free()
