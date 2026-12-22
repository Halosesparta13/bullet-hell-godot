extends Node2D


onready var player: Player = $Player
onready var play_area: ReferenceRect = $PlayArea

func _ready() -> void:
	player.set_arena_bounds(play_area.get_rect())
