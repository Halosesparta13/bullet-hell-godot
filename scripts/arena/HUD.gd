extends Control
class_name HUD

onready var score_label: Label = $VBoxContainer/ScoreLabel
onready var life_label: Label = $VBoxContainer/LifeLabel
onready var bomb_label: Label = $VBoxContainer/BombLabel
onready var power_label: Label = $VBoxContainer/PowerLabel
onready var graze_label: Label = $VBoxContainer/GrazeLabel
onready var fps_label: Label = $FPSLabel

func _ready() -> void:
	PlayerData.connect("stats_changed", self, "_update_hud")
	_update_hud()

func _process(delta: float) -> void:
	fps_label.text = "%.1ffps" % Engine.get_frames_per_second()

func _update_hud() -> void:
	score_label.text = "Score: %09d" % PlayerData.score
	
	# Muestra vidas y bombas evitando números negativos al perder
	var display_lives: int = int(max(0, PlayerData.life))
	var display_bombs: int = int(max(0, PlayerData.countBomb))
	life_label.text = "Player: %d" % display_lives
	bomb_label.text = "Spell: %d" % display_bombs
	
	# Muestra el poder con 2 decimales (ej. 1.00 / 4.00)
	power_label.text = "Power: %.2f / 4.00" % PlayerData.power
	graze_label.text = "Graze: %d" % PlayerData.graze
