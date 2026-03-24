extends CanvasLayer
@onready var score_label = $ScoreLabel
@onready var lives_label = $LivesLabel
@onready var health_label = $HealthLabel

func _ready():
	# Connect to GameManager signals
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.health_changed.connect(_on_health_changed)
	
	# Initialize display
	score_label.text = "Coins: 0"
	lives_label.text = "Lives: 3"

func _on_score_changed(new_score):
	score_label.text = "Coins: " + str(new_score)

func _on_lives_changed(new_lives):
	lives_label.text = "HP: " + str(new_heal)

func set_sfx_volume(value: float):
	AudioServer.set_bus_volume_db(
		AudioServer.get_bus_index("SFX"), 
		linear_to_db(value)
	)

func set_music_volume(value: float):
	AudioServer.set_bus_volume_db(
		AudioServer.get_bus_index("Music"), 
		linear_to_db(value)
	)
