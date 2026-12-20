extends Sprite

export var spin_speed: float = 3.0

func _process(delta) -> void:
	rotation += spin_speed * delta
