extends Node2D
class_name PlayerShooter

export var center_lane_scene: PackedScene
export var side_lane_scene: PackedScene
export var option_orb_scene: PackedScene

export var fire_rate: float = 0.06
export var can_fire: bool = true

#Disparo en el centro
export var center_lanes: int = 1
export var center_spacing: float = 8.0

# Orbes laterales
export var side_pairs: int = 1
export var lane_spacing: float = 28.0
export var focus_lane_spacing: float = 12.0
export var option_y_offset: float = 0.0
export var retract_backward: bool = true 
export var focus_y_distance: float = 14.0

export var orb_sub_lanes: int = 1
export var orb_sub_spacing: float = 6.0
export(float, 0.0, 1.0) var horizontal_inherit: float = 0.35


# Configuraciones de patrón
export var shot_way: int = 1
export var shot_stack: int = 1
export var speed_base: float = 900.0
export var speed_argument: float = 900.0
export var angle_base: float = -90.0
export var angle_argument: float = 10.0
export var fire_radius_offset: float = 0.0


var cooldown_timer: float = 0.0
var option_orbs: Array = []
var center_lasers: Array = []
var is_center_continuos_laser: bool = false

onready var player: Player = get_parent()
onready var shot_spawn: Position2D = $Shotspawn

func _ready() -> void:
	_setup_center_weapon()
	_setup_options()

func _setup_center_weapon() -> void: 
	for laser in center_lasers:
		if is_instance_valid(laser):
			laser.queue_free()
	center_lasers.clear()
	is_center_continuos_laser =  false
	
	if center_lane_scene and center_lanes > 0:
		var test_instance = center_lane_scene.instance()
		if test_instance is PlayerLaser:
			is_center_continuos_laser = true
			test_instance.queue_free()
		
			var start_x: float = -(center_spacing * (center_lanes - 1)) / 2.0
			for i in range(center_lanes):
				var laser: PlayerLaser = center_lane_scene.instance()
				add_child(laser)
				laser.position = shot_spawn.position + Vector2(start_x + (i * center_spacing), 0)
				laser.setup(player.arena_rect)
				center_lasers.append(laser)
		else:
			test_instance.queue_free()

func _setup_options() -> void:
	for orb in option_orbs:
		if is_instance_valid(orb):
			orb.queue_free()
	option_orbs.clear()
	
	if option_orb_scene and side_pairs > 0:
		for i in range(side_pairs * 2):
			var orb: Sprite = option_orb_scene.instance()
			add_child(orb)
			orb.position = shot_spawn.position + Vector2(0, option_y_offset)
			
			if i % 2 == 1:
				orb.flip_h = true
				if "spin_direction" in orb:
					orb.spin_direction = -1.0
			option_orbs.append(orb)

func _physics_process(delta: float) -> void:
	_update_options_movement(delta)
	
	if cooldown_timer > 0.0:
		cooldown_timer -= delta
	
	var state_allows: bool = player.current_state in [
		Player.State.NORMAL,
		Player.State.HIT
	]
	var is_shooting: bool = can_fire and state_allows and Input.is_action_pressed("shoot")
	
	if is_center_continuos_laser:
		for laser in center_lasers:
			laser.set_active(is_shooting)
	
	if is_shooting and cooldown_timer <= 0.0:
		_fire_all_lanes()
		cooldown_timer = fire_rate

func _update_options_movement(delta: float) -> void:
	var is_alive: bool = player.current_state in [Player.State.NORMAL, Player.State.HIT]
	var is_focused: bool = Input.is_action_pressed("focus")
	var target_spacing: float = focus_lane_spacing if is_focused else lane_spacing
	
	var target_y: float = option_y_offset
	
	if is_focused:
		if retract_backward:
			target_y = option_y_offset + focus_y_distance
		else:
			target_y = option_y_offset - focus_y_distance
	
	for i in range(side_pairs):
		var left_idx: int = i * 2
		var right_idx: int = i * 2 + 1
		if right_idx >= option_orbs.size():
			break
		
		var offset_x: float = (i + 1) * target_spacing
		var left_target: Vector2 = shot_spawn.position + Vector2(-offset_x, target_y)
		var right_target: Vector2 = shot_spawn.position + Vector2(offset_x, target_y)
		
		var left_orb: Sprite = option_orbs[left_idx]
		var right_orb: Sprite = option_orbs[right_idx]
		
		left_orb.visible = is_alive
		right_orb.visible = is_alive
		
		left_orb.position = left_orb.position.linear_interpolate(left_target, 18.0 * delta)
		right_orb.position = right_orb.position.linear_interpolate(right_target, 18.0 * delta)

func _fire_all_lanes() -> void:
	var origin: Vector2 = shot_spawn.global_position
	
	if center_lane_scene and center_lanes > 0 and not is_center_continuos_laser:
		_fire_parallel_group(center_lane_scene, origin, center_lanes, center_spacing)
	
	if side_lane_scene and side_pairs > 0:
		if option_orbs.size() >= side_pairs * 2:
			for orb in option_orbs:
				_fire_parallel_group(side_lane_scene, orb.global_position, orb_sub_lanes, orb_sub_spacing)
		else:
			var spacing: float = focus_lane_spacing if Input.is_action_pressed("focus") else lane_spacing
			for i in range(1, side_pairs + 1):
				var offset: float = i * spacing
				_fire_parallel_group(side_lane_scene, origin + Vector2(-offset, 0), orb_sub_lanes, orb_sub_spacing)
				_fire_parallel_group(side_lane_scene, origin + Vector2(offset, 0), orb_sub_lanes, orb_sub_spacing)

func _fire_parallel_group(scene: PackedScene, group_origin: Vector2, count: int, spacing: float) -> void:
	var start_x: float = -(spacing * (count - 1)) / 2.0
	for c in range(count):
		var lane_pos: Vector2 = group_origin + Vector2(start_x + (c * spacing), 0)
		_spawn_way_stack(scene, lane_pos)

func _spawn_way_stack(scene: PackedScene, lane_origin: Vector2) -> void:
	var start_angle: float = angle_base - (angle_argument * (shot_way - 1)) / 2.0
	
	for w in range(shot_way):
		var current_angle: float = start_angle + (w * angle_argument)
		var dir: Vector2 = Vector2.RIGHT.rotated(deg2rad(current_angle))
		var spawn_pos: Vector2 = lane_origin + (dir * fire_radius_offset)
		
		for s in range(shot_stack):
			var t: float = float(s) / max(1, shot_stack - 1) if shot_stack > 1 else 0.0
			var current_speed: float = lerp(speed_base, speed_argument, t)
			
			var bullet: PlayerBullet = scene.instance()
			get_tree().current_scene.add_child(bullet)
			bullet.setup(spawn_pos, current_angle, current_speed, player.arena_rect)
