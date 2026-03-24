extends Area2D

const SPEED = 60.0
const FLOAT_AMPLITUDE = 40.0  # how far up/down it oscillates in pixels
const FLOAT_FREQUENCY = 2.0   # how fast it oscillates

var direction = 1
var player = null
var start_y: float
var time := 0.0

@onready var animated_sprite = $AnimatedSprite2D

func _ready():
	start_y = global_position.y
	$DetectionZone.body_entered.connect(_on_detection_zone_body_entered)
	$DetectionZone.body_exited.connect(_on_detection_zone_body_exited)

func _process(delta):
	time += delta

	# Sine wave on Y axis — oscillates around the start position
	global_position.y = start_y + sin(time * FLOAT_FREQUENCY) * FLOAT_AMPLITUDE

	if player:
		_chase_player(delta)
	else:
		_patrol(delta)

func _patrol(delta):
	animated_sprite.play("fly")
	global_position.x += direction * SPEED * delta
	animated_sprite.flip_h = direction < 0

func _chase_player(delta):
	animated_sprite.play("fly")
	var chase_direction = sign(player.global_position.x - global_position.x)
	global_position.x += chase_direction * SPEED * 1.5 * delta
	animated_sprite.flip_h = chase_direction < 0

func _on_detection_zone_body_entered(body):
	if body.has_method("take_damage"):
		player = body

func _on_detection_zone_body_exited(body):
	if body.has_method("take_damage"):
		player = null

func _on_body_entered(body):
	if body.has_method("take_damage"):
		body.take_damage(1)
