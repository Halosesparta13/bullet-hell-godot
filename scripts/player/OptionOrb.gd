extends Sprite

export var spin_speed: float = 3.0
var spin_direction: float = 1.0

func _process(delta) -> void:
	rotation += spin_speed * spin_direction * delta
