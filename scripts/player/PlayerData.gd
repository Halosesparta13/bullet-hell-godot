extends Node

signal stats_changed

var life: float = 2.0
var countBomb: float = 3.0
var power: float = 1.0
var frameRebirth: int = 12 # Ventana actual de deathbomb en frames (60 FPS)

var graze: int = 0
var score: int = 0

func add_graze(amount: int = 1) -> void:
	graze += amount
	score += 100 * amount
	emit_signal("stats_changed")

func reset_stats() -> void:
	life = 2.0
	countBomb = 3.0
	power = 1.0
	frameRebirth = 12
	graze = 0
	score = 0
	emit_signal("stats_changed")
