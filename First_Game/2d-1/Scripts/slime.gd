extends CharacterBody2D

const SPEED_PATROL = 60.0
const SPEED_CHASE = 120.0
const ATTACK_RANGE = 32.0
const CHASE_RANGE = 200.0

enum State { PATROL, CHASE, ATTACK }

var state = State.PATROL
var direction = 1
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var player = null

@onready var ray_cast_right = $RayCastRight
@onready var ray_cast_left = $RayCastLeft
@onready var animated_sprite = $AnimatedSprite2D
@onready var detection_zone = $DetectionZone

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta

	match state:
		State.PATROL:
			_patrol(delta)
		State.CHASE:
			_chase(delta)
		State.ATTACK:
			_attack(delta)
	move_and_slide()
	
	
# --- States ---

func _patrol(_delta):
	animated_sprite.play("walk")

	if ray_cast_right.is_colliding():
		direction = -1
		animated_sprite.flip_h = true
	elif ray_cast_left.is_colliding():
		direction = 1
		animated_sprite.flip_h = false

	velocity.x = direction * SPEED_PATROL

func _chase(_delta):
	animated_sprite.play("walk")

	if player == null:
		state = State.PATROL
		return

	var distance = global_position.distance_to(player.global_position)

	# Lost the player
	if distance > CHASE_RANGE:
		state = State.PATROL
		return

	# Close enough to attack
	if distance < ATTACK_RANGE:
		state = State.ATTACK
		return

	# Move toward player
	var chase_direction = sign(player.global_position.x - global_position.x)
	velocity.x = chase_direction * SPEED_CHASE
	animated_sprite.flip_h = chase_direction < 0

func _attack(_delta):
	velocity.x = 0
	animated_sprite.play("idle")  # swap for "attack" animation later

	if player == null:
		state = State.PATROL
		return

	var distance = global_position.distance_to(player.global_position)
	if distance > ATTACK_RANGE:
		state = State.CHASE
		return

	# Damage is handled by Killzone — no extra code needed here

# --- Detection ---

func _on_detection_zone_body_entered(body):
	if body.has_method("die"):
		player = body
		state = State.CHASE

func _on_detection_zone_body_exited(body):
	if body.has_method("die"):
		player = null
		state = State.PATROL
