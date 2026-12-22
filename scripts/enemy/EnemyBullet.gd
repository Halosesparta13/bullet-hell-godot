extends Area2D
class_name EnemyBullet

export var speed: float = 180.0
export var acceleration: float = 0.0
export var max_speed: float = 600.0
export var angular_velocity: float = 0.0 #curvatura
export var fixed_angle: bool = false

var move_angle_deg: float = 90.0
var arena_rect: Rect2 = Rect2(0,0,640,480)
var delete_margin: float = 64.0

func setup(pos: Vector2, angle_deg: float, spd: float, rect: Rect2) -> void:
	global_position = pos
	move_angle_deg = angle_deg
	speed = spd
	arena_rect = rect
	_update_visual_rotation()

func _physics_process(delta: float):
	if acceleration != 0.0:
		speed = clamp(speed + acceleration * delta, 0.0, max_speed)
	if angular_velocity != 0.0:
		move_angle_deg += angular_velocity * delta
		_update_visual_rotation()
	
	var dir: Vector2 = Vector2.RIGHT.rotated(deg2rad(move_angle_deg))
	position += dir * speed * delta
	
	if not arena_rect.grow(delete_margin).has_point(position):
		queue_free()

func _update_visual_rotation() -> void:
	if not fixed_angle:
		rotation = deg2rad(move_angle_deg) + PI / 2.0
