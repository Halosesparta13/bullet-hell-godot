extends Area2D
class_name Enemy

signal defeated(enemy)
signal life_changed(current_hp, max_hp)

export var max_hp: float = 200.0
export var score_value: int = 1000

export var shot_damage_rate: float = 1.0
export var spell_damage_rate: float = 1.0
export var max_damage_per_frame: float = 0.0
export var auto_delete_frames: int = 0
export var hurts_player_on_touch: bool = true

#Balas
export var enemy_bullet_scene: PackedScene
export var fire_interval: float = 1.2
export var bullet_per_ring: int = 12
export var bullet_speed: float = 150.0

var shoot_timer: float = 0.5

var current_hp: float = 200.0
var damage_this_frame: float = 0.0
var alive_frames: int = 0
var flash_timer: float = 0.0

onready var sprite: Sprite = $Sprite

func _ready() -> void:
	current_hp = max_hp
	if sprite.material:
		sprite.material = sprite.material.duplicate() 
	connect("area_entered", self, "_on_area_entered")

func _physics_process(delta: float) -> void:
	damage_this_frame = 0.0
	
	if flash_timer > 0.0:
		flash_timer -= delta
		if flash_timer <= 0.0 and sprite.material:
			sprite.material.set_shader_param("flash_active", false)
	
	if auto_delete_frames > 0:
		alive_frames +=1
		if alive_frames >= auto_delete_frames:
			queue_free()
	
	if enemy_bullet_scene:
		shoot_timer -= delta
		if shoot_timer <= 0.0:
			_shoot_ring()
			shoot_timer = fire_interval

func _shoot_ring() -> void:
	var arena: Rect2 = Rect2(0,0, 640, 480)
	var player = get_tree().current_scene.find_node("Player", true, false)
	if player and "arena_rect" in player:
		arena = player.arena_rect
	
	for i in range(bullet_per_ring):
		var angle: float = (360.0 / bullet_per_ring) * i
		var bullet: EnemyBullet = enemy_bullet_scene.instance()
		get_tree().current_scene.add_child(bullet)
		bullet.setup(global_position, angle, bullet_speed, arena)

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("player_bullets"):
		if area.has_method("get_total_damage"):
			take_damage(area.get_total_damage(), false)
		if area.has_method("on_hit_enemy"):
			area.on_hit_enemy()
		
	elif hurts_player_on_touch and area.name == "Hitbox":
		var player = area.owner
		if player is Player:
			if player.current_state == Player.State.NORMAL and player.invincibility_timer <= 0:
				player.current_state = Player.State.HIT
				player.state_timer = PlayerData.frameRebirth

func take_damage(raw_amount: float, is_speel:bool = false) -> void:
	if current_hp <= 0.0:
		return
	var rate: float = spell_damage_rate if is_speel else shot_damage_rate
	var final_damage: float = raw_amount * rate
	
	if max_damage_per_frame > 0.0:
		var remaining_cap: float = max(0.0, max_damage_per_frame - damage_this_frame)
		final_damage = min(final_damage, remaining_cap)
		damage_this_frame += final_damage	
	
	if final_damage <= 0.0:
		return
	
	current_hp -= final_damage
	emit_signal("life_changed", current_hp, max_hp)
	
	if flash_timer <= 0.02:
		if sprite.material:
			sprite.material.set_shader_param("flash_active", true)
		flash_timer = 0.08
	
	if current_hp <= 0.0:
		_die()

func _die() -> void:
	PlayerData.score += score_value
	PlayerData.emit_signal("stats_changed")
	emit_signal("defeated", self)
	queue_free()
