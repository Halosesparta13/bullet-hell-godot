extends Node2D
class_name Player

enum State {
	NORMAL, 
	HIT,    
	DOWN,   
	END     
}

var normal_speed = 240.00 #speedFast_ = 4.0 * 60
var focus_speed = 96.00 #speedSlow_ = 1.6 * 60 

export var frame_rebirth_max: int = 15 # segundos para hacer deathbomb
export var frame_rebirth_loss: int = 0 #frames restados al hacer deathbomb
export var frame_state_down: int = 120 #oculto antes de reaparecer
export var respawn_invincibility: int = 180 #inmunidad al revivir al usar una bomba

export var delete_shot_on_hit: bool = true
export var graze_while_invincible: bool = true


var current_state = State.NORMAL
var state_timer: int = 0
var invincibility_timer: int = 0
var arena_rect: Rect2 = Rect2(0,0, 640, 480) 
var rebirth_pos: Vector2 = Vector2.ZERO

onready var hitbox_dot: Sprite = $Visuals/HitboxDot
onready var sprite: Sprite = $Visuals/Sprite
onready var hitbox_area: Area2D = $Collisions/Hitbox
onready var grazebox_area: Area2D = $Collisions/Grazebox

func _ready() -> void:
	PlayerData.frameRebirth = frame_rebirth_max
	_update_rebirth_position()
	
	hitbox_area.connect("area_entered", self, "_on_hitbox_area_entered")
	grazebox_area.connect("area_entered", self, "_on_grazebox_area_entered")

func set_arena_bounds(rect: Rect2) -> void:
	arena_rect = rect
	_update_rebirth_position()

func _update_rebirth_position() -> void:
	rebirth_pos = Vector2(
		arena_rect.position.x + (arena_rect.size.x / 2.0),
		arena_rect.end.y - 48.0
	)

func _physics_process(delta: float) -> void:
	_handle_invincibility()
	
	match current_state:
		State.NORMAL:
			_handle_movement(delta)
			_check_bomb_input()
		State.HIT:
			_handle_movement(delta)
			_check_bomb_input()
			_process_hit_state()
		State.DOWN:
			hitbox_dot.visible = false
			_process_down_state()
		State.END:
			visible = false

func _handle_movement(delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var is_focused: bool = Input.is_action_pressed("focus")
	
	hitbox_dot.visible = is_focused
	
	#Pequeño efecto de movimiento estetico
	if is_focused:
		hitbox_dot.rotation += 2.5 * delta
	sprite.rotation = lerp(sprite.rotation, input_dir.x * 0.12, 15.0 * delta)
	
	var speed: float = focus_speed if is_focused else normal_speed
	position += input_dir * speed * delta
	position.x = clamp(position.x, arena_rect.position.x, arena_rect.end.x)
	position.y = clamp(position.y, arena_rect.position.y, arena_rect.end.y)

func _check_bomb_input() -> void:
	if Input.is_action_just_pressed("bomb") and PlayerData.countBomb >= 1.0  and invincibility_timer <= 0:
		_call_spell()

func _process_hit_state() -> void:
	state_timer -= 1
	if state_timer < 0:
		PlayerData.life -= 1.0
		PlayerData.frameRebirth = frame_rebirth_max
		PlayerData.emit_signal("stats_changed")
		print("La bala te alcanzó! Vidas restantes: ", PlayerData.life)		
		visible = false
		hitbox_area.set_deferred("monitoring", false)
		grazebox_area.set_deferred("monitoring", false)
		if PlayerData.life >= 0.0:
			current_state = State.DOWN
			state_timer = frame_state_down
		else:
			current_state = State.END
			print("Perdistes")

func _process_down_state() -> void:
	state_timer -= 1
	if state_timer <= 0:
		visible = true
		position = rebirth_pos
		invincibility_timer = respawn_invincibility
		current_state = State.NORMAL
		hitbox_area.monitoring = true
		grazebox_area.monitoring = true

func _handle_invincibility() -> void:
	if invincibility_timer > 0:
		invincibility_timer -= 1
		sprite.modulate.a = 0.5 if(invincibility_timer % 6 < 3) else 1.0
	else:
		sprite.modulate.a = 1.0

func _call_spell() -> void:
	PlayerData.countBomb -= 1
	PlayerData.emit_signal("stats_changed")
	
	if current_state == State.HIT:
		print("Deathbomb exitoso!")
		current_state= State.NORMAL
		PlayerData.frameRebirth = int(max(0, PlayerData.frameRebirth - frame_rebirth_loss))
	else:
		print("Bomba activada! Bombas restantes: ", PlayerData.countBomb)
	invincibility_timer = respawn_invincibility
	#borrar balas eemigas en pantalla
	get_tree().call_group("enemy_bullets", "queue_free")

func _on_hitbox_area_entered(area: Area2D) -> void:
	print("Hitbox tocó a: ", area.name, " | Grupos: ", area.get_groups())
	if current_state != State.NORMAL or invincibility_timer > 0:
		return
	if area.is_in_group("enemy_bullets") or area.is_in_group("enemies"):
		current_state = State.HIT
		state_timer = PlayerData.frameRebirth
		if delete_shot_on_hit and area.is_in_group("enemy_bullets"):
			area.queue_free()

func _on_grazebox_area_entered(area: Area2D) -> void:
	if current_state != State.NORMAL:
		return
	if not graze_while_invincible and invincibility_timer > 0:
		return
	if area.is_in_group("enemy_bullets") and not area.has_meta("grazed"):
		area.set_meta("grazed", true)
		PlayerData.add_graze(1)
		print("Graze: ", PlayerData.graze, " | Score: ", PlayerData.score)
