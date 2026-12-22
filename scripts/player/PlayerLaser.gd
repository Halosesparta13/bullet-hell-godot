extends Area2D
class_name PlayerLaser

export var dps: float = 120.0
export var damage_tick_rate: float = 0.08

var damage_timer: float = 0.0
var arena_rect: Rect2 = Rect2(0, 0, 640, 480)

onready var sprite: Sprite = $Sprite
onready var collision_shape: CollisionShape2D = $CollisionShape2D

func setup(rect: Rect2) -> void:
	arena_rect = rect
	set_active(false)

func set_active(active: bool) -> void:
	visible = active
	monitoring = active
	set_physics_process(active)

func _physics_process(delta: float) -> void:
	var current_length: float = max(0.0, global_position.y - arena_rect.position.y)
	
	sprite.region_rect.size.y = current_length
	sprite.position.y = -current_length
	
	var rect_shape: RectangleShape2D = collision_shape.shape as RectangleShape2D
	if rect_shape:
		rect_shape.extents.y = current_length / 2
		collision_shape.position.y  = -current_length/ 2.0
	
	if damage_timer > 0.0:
		damage_timer -= delta
	else:
		for area in get_overlapping_areas():
			if area.is_in_group("enemies") and area.has_method("take_damage"):
				area.take_damage(dps * damage_tick_rate * PlayerData.power)
		damage_timer = damage_tick_rate
