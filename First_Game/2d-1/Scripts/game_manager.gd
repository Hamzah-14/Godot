extends Node

signal score_changed(new_score)
signal lives_changed(new_lives)
signal health_changed(new_health)

var score := 0
var lives := 3
var max_health := 3
var health := 3

func add_point():
	score += 1
	emit_signal("score_changed", score)

func lose_life():
	lives -= 1
	emit_signal("lives_changed", lives)

func take_damage(amount: int):
	health -= amount
	health = max(health, 0)  # clamp, never go below 0
	emit_signal("health_changed", health)
	if health <= 0:
		lose_life()
		health = max_health  # reset health on death
		emit_signal("health_changed", health)

func reset():
	score = 0
	lives = 3
	health = max_health
