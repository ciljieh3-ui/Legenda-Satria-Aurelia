extends CharacterBody2D
class_name SlimeEnemy

signal defeated

enum BrainState { PATROL, CHASE, WINDUP, RECOVER, STAGGER }

const GRAVITY := 820.0
const DETECTION_RANGE := 210.0
const BOSS_DETECTION_RANGE := 420.0
const ATTACK_RANGE := 43.0
const VERTICAL_TOLERANCE := 48.0
const SLIME_BASE_TEXTURE = preload("res://assets/slime.svg")
const SLIME_MOVE_TEXTURE = preload("res://assets/slime_move.svg")
const SLIME_MOVE_THIRD = preload("res://assets/slime_move_3.svg")
const SLIME_ATTACK_TEXTURE = preload("res://assets/slime_attack.svg")
const SLIME_HIT_TEXTURE = preload("res://assets/slime_hit.svg")
const GOBLIN_BASE_TEXTURE = preload("res://assets/goblin.svg")
const GOBLIN_MOVE_TEXTURE = preload("res://assets/goblin_run.svg")
const GOBLIN_MOVE_THIRD = preload("res://assets/goblin_run_3.svg")
const GOBLIN_ATTACK_TEXTURE = preload("res://assets/goblin_attack.svg")
const GOBLIN_HIT_TEXTURE = preload("res://assets/goblin_hit.svg")
const GORGUL_BASE_TEXTURE = preload("res://assets/gorgul.svg")
const GORGUL_ATTACK_TEXTURE = preload("res://assets/gorgul_attack.svg")
const GORGUL_MOVE_TEXTURE = preload("res://assets/gorgul_move_2.svg")
const GORGUL_MOVE_THIRD = preload("res://assets/gorgul_move_3.svg")
const GORGUL_HIT_TEXTURE = preload("res://assets/gorgul_hit.svg")

var health := 32
var speed := 34.0
var direction := -1.0
var target: ArvenPlayer
var is_boss := false
var creature_kind := "slime"
var phase_two := false
var home_x := 0.0
var animation_clock := 0.0
var state: BrainState = BrainState.PATROL
var state_time := 0.0
var attack_cooldown := 0.0
var hit_flash := 0.0
var attack_pose_time := 0.0
var windup_duration := 0.22
var stagger_duration := 0.16
var landing_time := 0.0
var was_on_floor := false
var patrol_half_width := 52.0

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	home_x = global_position.x

func _physics_process(delta: float) -> void:
	if target == null or health <= 0:
		return

	animation_clock += delta
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	attack_pose_time = maxf(0.0, attack_pose_time - delta)
	landing_time = maxf(0.0, landing_time - delta)
	state_time = maxf(0.0, state_time - delta)

	var offset := target.global_position - global_position
	var horizontal_distance := absf(offset.x)
	var vertically_aligned := absf(offset.y) <= VERTICAL_TOLERANCE
	var detection_range := BOSS_DETECTION_RANGE if is_boss else DETECTION_RANGE
	var detected := horizontal_distance <= detection_range and vertically_aligned

	match state:
		BrainState.PATROL:
			_patrol(delta)
			if detected:
				_change_state(BrainState.CHASE, 0.0)
		BrainState.CHASE:
			if not detected and horizontal_distance > detection_range * 1.15:
				_change_state(BrainState.PATROL, 0.0)
			elif vertically_aligned and horizontal_distance <= ATTACK_RANGE and attack_cooldown <= 0.0:
				velocity.x = move_toward(velocity.x, 0.0, 700.0 * delta)
				var windup := 0.32 if is_boss else (0.34 if creature_kind == "slime" else 0.18)
				_change_state(BrainState.WINDUP, windup)
			else:
				_chase(offset.x, delta)
		BrainState.WINDUP:
			velocity.x = move_toward(velocity.x, 0.0, 850.0 * delta)
			if state_time <= 0.0:
				_perform_attack()
		BrainState.RECOVER:
			velocity.x = move_toward(velocity.x, 0.0, 650.0 * delta)
			if state_time <= 0.0:
				_change_state(BrainState.CHASE if detected else BrainState.PATROL, 0.0)
		BrainState.STAGGER:
			velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)
			if state_time <= 0.0:
				_change_state(BrainState.CHASE if detected else BrainState.PATROL, 0.0)

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	if is_on_floor() and not was_on_floor:
		landing_time = 0.12
	was_on_floor = is_on_floor()
	_update_visual()

func _patrol(delta: float) -> void:
	var patrol_target := home_x + direction * patrol_half_width
	if absf(global_position.x - patrol_target) <= 5.0:
		direction *= -1.0
	velocity.x = move_toward(velocity.x, direction * speed * 0.42, 320.0 * delta)

func _chase(horizontal_offset: float, delta: float) -> void:
	if absf(horizontal_offset) > 2.0:
		direction = signf(horizontal_offset)
	var chase_multiplier := 1.28 if phase_two else (0.82 if creature_kind == "slime" else 1.12)
	velocity.x = move_toward(velocity.x, direction * speed * chase_multiplier, 420.0 * delta)

func _perform_attack() -> void:
	var offset := target.global_position - global_position
	attack_pose_time = 0.19
	if absf(offset.x) <= ATTACK_RANGE and absf(offset.y) <= VERTICAL_TOLERANCE:
		var damage := 18 if is_boss and phase_two else (14 if is_boss else (6 if creature_kind == "slime" else 10))
		target.take_damage(damage, global_position.x)
	attack_cooldown = 1.0 if is_boss else (1.35 if creature_kind == "slime" else 0.95)
	var recovery := 0.38 if is_boss else (0.34 if creature_kind == "slime" else 0.22)
	_change_state(BrainState.RECOVER, recovery)

func _change_state(next_state: BrainState, duration: float) -> void:
	state = next_state
	state_time = duration
	if next_state == BrainState.WINDUP:
		windup_duration = maxf(duration, 0.01)

func _update_visual() -> void:
	if sprite == null:
		return
	if absf(velocity.x) > 5.0:
		direction = signf(velocity.x)
	sprite.flip_h = direction < 0.0
	var moving := absf(velocity.x) > 5.0
	var animation_rate := 8.4 if creature_kind == "slime" else (7.2 if creature_kind == "goblin" else 6.5)
	var frame_step := animation_clock * animation_rate
	var phase := frame_step * TAU / 3.0
	var gait := sin(phase)
	var locomotion_frame := int(frame_step) % 3
	var squash := Vector2.ONE
	var offset_y := 0.0
	var offset_x := 0.0
	var tilt := 0.0

	match creature_kind:
		"slime":
			if state == BrainState.WINDUP:
				sprite.texture = SLIME_ATTACK_TEXTURE
			else:
				sprite.texture = SLIME_BASE_TEXTURE if not moving or locomotion_frame == 0 else (SLIME_MOVE_TEXTURE if locomotion_frame == 1 else SLIME_MOVE_THIRD)
			if state == BrainState.WINDUP:
				var charge := 1.0 - clampf(state_time / windup_duration, 0.0, 1.0)
				squash = Vector2(1.12 + charge * 0.08, 0.84 - charge * 0.10)
				offset_y = 1.5 + charge * 1.5
			elif state == BrainState.RECOVER or state == BrainState.STAGGER:
				squash = Vector2(1.12, 0.88)
			elif moving:
				squash = Vector2(1.0 + absf(gait) * 0.10, 1.0 - absf(gait) * 0.13)
				offset_y = -absf(gait) * 2.0
			else:
				squash = Vector2(1.0 + sin(phase * 0.45) * 0.035, 1.0 - sin(phase * 0.45) * 0.035)
		"goblin":
			if state == BrainState.WINDUP:
				sprite.texture = GOBLIN_ATTACK_TEXTURE
			else:
				sprite.texture = GOBLIN_BASE_TEXTURE if not moving or locomotion_frame == 0 else (GOBLIN_MOVE_TEXTURE if locomotion_frame == 1 else GOBLIN_MOVE_THIRD)
			if state == BrainState.WINDUP:
				var charge := 1.0 - clampf(state_time / 0.22, 0.0, 1.0)
				squash = Vector2(1.04 + charge * 0.05, 0.96 - charge * 0.08)
				offset_y = 1.0 + charge * 2.0
				tilt = -0.045 * direction - charge * 0.035 * direction
			elif moving:
				offset_y = -absf(gait) * 1.3
				tilt = gait * 0.035 * direction
				squash = Vector2(1.0 + absf(gait) * 0.025, 1.0 - absf(gait) * 0.025)
			elif state == BrainState.STAGGER:
				tilt = -0.12 * direction
			else:
				var idle_breath := sin(animation_clock * 2.1 + 0.4)
				squash = Vector2(1.0 + idle_breath * 0.012, 1.0 - idle_breath * 0.016)
				offset_y = idle_breath * 0.45
				tilt = sin(animation_clock * 0.9) * 0.006 * direction
		"boss":
			if state == BrainState.WINDUP:
				sprite.texture = GORGUL_ATTACK_TEXTURE
			elif moving and locomotion_frame == 1:
				sprite.texture = GORGUL_MOVE_TEXTURE
			elif moving and locomotion_frame == 2:
				sprite.texture = GORGUL_MOVE_THIRD
			else:
				sprite.texture = GORGUL_BASE_TEXTURE
			if state == BrainState.WINDUP:
				var charge := 1.0 - clampf(state_time / windup_duration, 0.0, 1.0)
				squash = Vector2(1.06 + charge * 0.07, 0.94 - charge * 0.10)
				offset_y = 1.0 + charge * 2.5
				tilt = -0.035 * direction - charge * 0.025 * direction
			elif moving:
				squash = Vector2(1.0 + absf(gait) * 0.035, 1.0 - absf(gait) * 0.045)
				offset_y = -absf(gait) * 1.2
			else:
				var idle_breath := sin(animation_clock * 1.55)
				squash = Vector2(1.0 + idle_breath * 0.009, 1.0 - idle_breath * 0.012)
				offset_y = idle_breath * 0.35
				tilt = sin(animation_clock * 0.72) * 0.004 * direction

	if state == BrainState.STAGGER:
		sprite.texture = SLIME_HIT_TEXTURE if creature_kind == "slime" else (GOBLIN_HIT_TEXTURE if creature_kind == "goblin" else GORGUL_HIT_TEXTURE)
		var recoil := clampf(state_time / maxf(stagger_duration, 0.01), 0.0, 1.0)
		offset_x = -direction * recoil * (4.0 if is_boss else 2.5)
		offset_y -= recoil * 1.5
		squash.x *= 1.0 + recoil * 0.07
		squash.y *= 1.0 - recoil * 0.09
		tilt -= direction * recoil * (0.075 if is_boss else 0.11)

	if attack_pose_time > 0.0:
		var strike := 1.0 - attack_pose_time / 0.19
		var impact := sin(clampf(strike, 0.0, 1.0) * PI)
		offset_x = direction * impact * (5.0 if is_boss else 3.0)
		squash.x += impact * (0.10 if creature_kind == "slime" else 0.035)
		squash.y -= impact * (0.12 if creature_kind == "slime" else 0.045)
		offset_y -= impact * 1.5
		tilt += direction * impact * 0.035

	if landing_time > 0.0 and state != BrainState.WINDUP and state != BrainState.STAGGER and attack_pose_time <= 0.0:
		var landing_impact := 1.0 - landing_time / 0.12
		squash.x *= 1.0 + landing_impact * 0.06
		squash.y *= 1.0 - landing_impact * 0.10
		offset_y += landing_impact * 1.2

	sprite.position = Vector2(offset_x, offset_y)
	sprite.scale = squash
	sprite.rotation = tilt
	sprite.modulate = Color("#ffb5a5") if hit_flash > 0.0 else Color.WHITE

func receive_hit(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(0, health - amount)
	hit_flash = 0.12
	var recoil_speed := 110.0 if is_boss else (58.0 if creature_kind == "slime" else 82.0)
	velocity.x = -direction * recoil_speed
	velocity.y = -48.0 if creature_kind == "slime" else -62.0
	stagger_duration = 0.20 if is_boss else (0.22 if creature_kind == "slime" else 0.15)
	_change_state(BrainState.STAGGER, stagger_duration)
	if is_boss and health <= 50:
		phase_two = true
	if health <= 0:
		defeated.emit()
		queue_free()
