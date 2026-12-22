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
var invicibility_timer: int = 0
var arena_rect: Rect2 = Rect2(0,0, 640, 480) 
var rebirth_pos: Vector2 = Vector2.ZERO

onready var hitbox_dot: Sprite = $Visuals/HitboxDot
onready var sprite: Sprite = $Visuals/Sprite
onready var hitbox: CollisionShape2D = $Collisions/Hitbox/HitboxShape
onready var grazebox: CollisionShape2D = $Collisions/Grazebox/GrazeShape

func _physics_process(delta: float) -> void:
	match current_state:
		State.NORMAL, State.HIT:
			_handle_movement(delta)
		State.DOWN, State.END:
			hitbox_dot.visible = false

func set_arena_bounds(rect: Rect2) -> void:
	arena_rect = rect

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
