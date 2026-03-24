extends Camera2D

var shake_amount := 0.0
var shake_duration := 0.0

func shake(amount: float, duration: float):
	shake_amount = amount
	shake_duration = duration

func _process(delta):
	if shake_duration > 0:
		shake_duration -= delta
		# Random offset within shake_amount range
		offset = Vector2(
			randf_range(-shake_amount, shake_amount),
			randf_range(-shake_amount, shake_amount)
		)
	else:
		# Smoothly reset offset back to zero
		offset = offset.lerp(Vector2.ZERO, 0.2)
