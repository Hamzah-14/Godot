extends CharacterBody2D

const SPEED = 130.0
const JUMP_VELOCITY = -300.0

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

# Coyote time & jump buffer
var coyote_timer := 0.0
const COYOTE_TIME := 0.12  # seconds after leaving floor you can still jump
var jump_buffer_timer := 0.0
const JUMP_BUFFER_TIME := 0.12  # seconds a jump input is remembered

@onready var animated_sprite = $AnimatedSprite2D
@onready var jump_sound = $JumpSound      # AudioStreamPlayer, Bus: SFX
@onready var death_sound = $DeathSound    # AudioStreamPlayer, Bus: SF
@onready var camera = $Camera2D
@onready var dust_particles = $DustParticles
@onready var hurt_sound = $HurtSound
var was_on_floor := false
var is_invincible := false
const INVINCIBILITY_DURATION := 1.2  # seconds of iframes after being hit

func _physics_process(delta):

	# --- Gravity ---
	if not is_on_floor():
		velocity.y += gravity * delta

	# --- Coyote time: count down when off floor ---
	if is_on_floor():
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer -= delta

	# --- Jump buffer: count down from when jump was pressed ---
	if Input.is_action_just_pressed("Jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		jump_buffer_timer -= delta

	# --- Jump: fire if buffer is active and coyote time is valid ---
	if jump_buffer_timer > 0 and coyote_timer > 0:
		velocity.y = JUMP_VELOCITY
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
		jump_sound.play()
		
	var just_landed = is_on_floor() and not was_on_floor
	was_on_floor = is_on_floor()
	if just_landed and velocity.y > 100:
		camera.shake(3.0, 0.15)
		dust_particles.emitting = true
	
	# --- Horizontal movement ---
	var direction = Input.get_axis("move_left", "move_right")
	if direction > 0:
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true

	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# --- Animations ---
	if is_on_floor():
		if direction == 0:
			animated_sprite.play("Idle")
		else:
			animated_sprite.play("run")
	else:
		animated_sprite.play("jump")

	move_and_slide()
func take_damage(amount: int):
		if is_invincible:
			return  # ignore hits during iframes

		hurt_sound.play()
		GameManager.take_damage(amount)
		_start_invincibility()

		if GameManager.health <= 0:
			die()

func _start_invincibility():
	is_invincible = true
	# Flash the sprite to signal iframes to the player
	var tween = create_tween()
	tween.tween_property(animated_sprite, "modulate:a", 0.2, 0.1)
	tween.tween_property(animated_sprite, "modulate:a", 1.0, 0.1)
	tween.set_loops(6)  # flash 6 times
	tween.finished.connect(func(): is_invincible = false)
func die():
	Engine.time_scale = 0.5
	set_physics_process(false)
	GameManager.lose_life()
	death_sound.play()
	camera.shake(8.0, 0.4)
	animated_sprite.play("idle")
