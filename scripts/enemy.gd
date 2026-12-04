extends CharacterBody2D
class_name SlimeEnemy

signal defeated

const GRAVITY := 820.0
const SLIME_BASE_TEXTURE := preload("res://assets/slime.svg")
const SLIME_MOVE_TEXTURE := preload("res://assets/slime_move.svg")
const GOBLIN_BASE_TEXTURE := preload("res://assets/goblin.svg")
const GOBLIN_MOVE_TEXTURE := preload("res://assets/goblin_run.svg")
const GORGUL_BASE_TEXTURE := preload("res://assets/gorgul.svg")
const GORGUL_MOVE_TEXTURE := preload("res://assets/gorgul_attack.svg")
var health := 32
var speed := 34.0
var direction := -1.0
var target: ArvenPlayer
var attack_lock := 0.0
var attack_windup := 0.0
var hit_stun := 0.0
var hit_flash := 0.0
var is_boss := false
var creature_kind := "slime"
var phase_two := false
var home_x := 0.0
var animation_clock := 0.0
@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	home_x = global_position.x

func _physics_process(delta: float) -> void:
	if target == null or health <= 0:
		return
	animation_clock += delta
	attack_lock = maxf(0.0, attack_lock - delta)
	hit_stun = maxf(0.0, hit_stun - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	var dx := target.global_position.x - global_position.x
	var distance := absf(dx)
	if hit_stun <= 0.0:
		if distance <= (420.0 if is_boss else 210.0):
			if distance > 34.0:
				direction = signf(dx)
				velocity.x = direction * (speed * (1.25 if phase_two else 1.0))
			else:
				velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
				if attack_lock <= 0.0 and attack_windup <= 0.0:
					attack_windup = 0.2 if is_boss else 0.14
		else:
			var patrol_target := home_x + direction * 42.0
			if absf(global_position.x - patrol_target) < 5.0:
				direction *= -1.0
			velocity.x = direction * speed * 0.42
	if attack_windup > 0.0:
		attack_windup = maxf(0.0, attack_windup - delta)
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
		if attack_windup == 0.0:
			if distance <= 43.0:
				target.take_damage(18 if is_boss and phase_two else (14 if is_boss else 8), global_position.x)
			attack_lock = 1.0 if is_boss else 1.35
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	if sprite:
		sprite.flip_h = direction < 0.0
		var moving := absf(velocity.x) > 5.0
		var frame := int(animation_clock * (8.0 if moving else 2.5)) % 2
		match creature_kind:
			"slime":
				sprite.texture = SLIME_MOVE_TEXTURE if moving and frame == 1 else SLIME_BASE_TEXTURE
			"goblin":
				sprite.texture = GOBLIN_MOVE_TEXTURE if moving and frame == 1 else GOBLIN_BASE_TEXTURE
			"boss":
				sprite.texture = GORGUL_MOVE_TEXTURE if moving and frame == 1 else GORGUL_BASE_TEXTURE
		var bob := sin(animation_clock * (8.0 if is_boss else 10.0))
		sprite.scale = Vector2(1.0 + absf(bob) * 0.035, 1.0 - absf(bob) * 0.045)
		sprite.modulate = Color("#ffb5a5") if hit_flash > 0.0 else Color.WHITE

func receive_hit(amount: int) -> void:
	if health <= 0:
		return
	health -= amount
	hit_stun = 0.16
	hit_flash = 0.12
	attack_windup = 0.0
	velocity.x = -direction * (92.0 if is_boss else 68.0)
	velocity.y = -48.0
	if is_boss and health <= 50:
		phase_two = true
	if health <= 0:
		defeated.emit()
		queue_free()
