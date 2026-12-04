extends CharacterBody2D
class_name SlimeEnemy

signal defeated
const GRAVITY := 820.0
var health := 32
var speed := 34.0
var direction := -1.0
var target: ArvenPlayer
var attack_lock := 0.0
var is_boss := false
var phase_two := false
@onready var sprite: Sprite2D = $Sprite2D

func _physics_process(delta: float) -> void:
	if target == null or health <= 0:
		return
	attack_lock = maxf(0.0, attack_lock - delta)
	var dx := target.global_position.x - global_position.x
	if absf(dx) > 25.0:
		direction = signf(dx)
	velocity.x = direction * (speed * (1.25 if phase_two else 1.0))
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	if sprite:
		sprite.flip_h = direction < 0.0
	if global_position.distance_to(target.global_position) < 31.0 and attack_lock <= 0.0:
		attack_lock = 1.0 if is_boss else 1.35
		target.take_damage(14 if is_boss else 8, global_position.x)

func receive_hit(amount: int) -> void:
	if health <= 0:
		return
	health -= amount
	if is_boss and health <= 50:
		phase_two = true
	if health <= 0:
		defeated.emit()
		queue_free()
