extends Area2D
class_name PlayerBullet

export var speed: float = 900.0
export var base_damage: float = 10.0
export var life: int = 1
export var angular_velocity: float = 0.0
export var fixed_angle: bool = false
export var delay_frames: int = 0

var direction: Vector2 = Vector2.UP
var arena_rect: Rect2 = Rect2(0, 0, 640, 480)
var delete_margin: float = 64.0

var extra_velocity: Vector2 = Vector2.ZERO

func setup(pos: Vector2, angle_deg: float, spd: float, rect: Rect2, inherit_vel:Vector2 = Vector2.ZERO) -> void:
	global_position = pos
	speed = spd
	arena_rect = rect
	extra_velocity = inherit_vel
	direction = Vector2.RIGHT.rotated(deg2rad(angle_deg))
	if not fixed_angle:
		rotation = direction.angle() + PI / 2.0

func _physics_process(delta: float) -> void:
	if delay_frames > 0:
		delay_frames -= 1
		return
	
	position +=  ((direction * speed) + extra_velocity) * delta
	if angular_velocity != 0.0:
		rotation += angular_velocity * delta
	
	var clip_rect: Rect2 = arena_rect.grow(delete_margin)
	if not clip_rect.has_point(position):
		queue_free()

func get_total_damage() -> float:
	return base_damage * PlayerData.power

func on_hit_enemy() -> void:
	life -= 1
	if life <= 0:
		queue_free()
