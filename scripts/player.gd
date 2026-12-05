extends CharacterBody2D
class_name ArvenPlayer

signal health_changed(value: int)
signal attacked

const RUN_SPEED := 118.0
const JUMP_VELOCITY := -300.0
const GRAVITY := 820.0
const GROUND_ACCELERATION := 1050.0
const GROUND_FRICTION := 1350.0
const AIR_ACCELERATION := 620.0
const DASH_ACCELERATION := 2500.0
const IDLE_TEXTURE = preload("res://assets/arven_idle.svg")
const RUN_TEXTURE = preload("res://assets/arven_run.svg")
const RUN_TEXTURE_ALT = preload("res://assets/arven_run_alt.svg")
const RUN_TEXTURE_THIRD = preload("res://assets/arven_run_3.svg")
const JUMP_TEXTURE = preload("res://assets/arven_jump.svg")
const FALL_TEXTURE = preload("res://assets/arven_fall.svg")
const LAND_TEXTURE = preload("res://assets/arven_land.svg")
const ATTACK_READY_TEXTURE = preload("res://assets/arven_attack_ready.svg")
const ATTACK_TEXTURE = preload("res://assets/arven_attack.svg")
const ATTACK_FOLLOW_TEXTURE = preload("res://assets/arven_attack_follow.svg")

var max_health := 100
var attack_damage := 18
var health := 100
var run_speed := RUN_SPEED
var facing := 1
var attack_cooldown := 0.0
var invulnerable := 0.0
var dash_time := 0.0
var dash_cooldown := 0.0
var dash_unlocked := false
var attack_active := false
var attack_time := 0.0
var jump_buffer := 0.0
var coyote_time := 0.0
var landing_time := 0.0
var hit_reaction_time := 0.0
var was_on_floor := false
var animation_clock := 0.0
var touch_left := false
var touch_right := false
var touch_jump := false
var touch_attack := false
var touch_dash := false
var environmental_wind := Vector2.ZERO

@onready var sprite: Sprite2D = $Sprite2D

func _physics_process(delta: float) -> void:
	animation_clock += delta
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_time = maxf(0.0, attack_time - delta)
	attack_active = attack_time > 0.0
	invulnerable = maxf(0.0, invulnerable - delta)
	dash_time = maxf(0.0, dash_time - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	landing_time = maxf(0.0, landing_time - delta)
	hit_reaction_time = maxf(0.0, hit_reaction_time - delta)
	jump_buffer = maxf(0.0, jump_buffer - delta)

	var axis := Input.get_axis("move_left", "move_right")
	if touch_left:
		axis -= 1.0
	if touch_right:
		axis += 1.0
	axis = clampf(axis, -1.0, 1.0)
	if axis != 0.0:
		facing = 1 if axis > 0.0 else -1

	if dash_time > 0.0:
		velocity.x = move_toward(velocity.x, facing * 340.0, DASH_ACCELERATION * delta)
	else:
		var acceleration := GROUND_ACCELERATION if is_on_floor() else AIR_ACCELERATION
		var target_speed := clampf(axis * run_speed + environmental_wind.x, -run_speed * 1.5, run_speed * 1.5)
		if axis == 0.0 and is_on_floor():
			velocity.x = move_toward(velocity.x, 0.0, GROUND_FRICTION * delta)
		else:
			velocity.x = move_toward(velocity.x, target_speed, acceleration * delta)

	if is_on_floor():
		coyote_time = 0.11
	else:
		coyote_time = maxf(0.0, coyote_time - delta)
		velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("jump") or touch_jump:
		jump_buffer = 0.13
		touch_jump = false
	if jump_buffer > 0.0 and coyote_time > 0.0:
		velocity.y = JUMP_VELOCITY
		jump_buffer = 0.0
		coyote_time = 0.0
		landing_time = 0.0

	if (Input.is_action_just_pressed("dash") or touch_dash) and dash_unlocked:
		if dash_cooldown <= 0.0:
			dash_time = 0.18
			dash_cooldown = 0.65
			invulnerable = maxf(invulnerable, 0.24)
		touch_dash = false

	if Input.is_action_just_pressed("attack") or touch_attack:
		attack()
		touch_attack = false

	move_and_slide()
	if is_on_floor() and not was_on_floor:
		landing_time = 0.15
	was_on_floor = is_on_floor()
	_update_visual(axis, delta)

func _update_visual(axis: float, delta: float) -> void:
	if sprite == null:
		return
	sprite.flip_h = facing < 0
	var grounded := is_on_floor()
	var moving := absf(velocity.x) > 12.0 and grounded
	var run_step := animation_clock * (10.5 + absf(velocity.x) * 0.012)
	var phase := run_step * TAU / 3.0
	var stretch := Vector2.ONE
	var offset_y := -7.0
	var offset_x := 0.0
	var tilt := 0.0

	if attack_active:
		sprite.texture = ATTACK_TEXTURE
		var progress := clampf(1.0 - attack_time / 0.22, 0.0, 1.0)
		sprite.texture = ATTACK_READY_TEXTURE if progress < 0.28 else (ATTACK_TEXTURE if progress < 0.72 else ATTACK_FOLLOW_TEXTURE)
		var anticipation := 1.0 - clampf(progress / 0.25, 0.0, 1.0)
		var strike := sin(clampf((progress - 0.25) / 0.43, 0.0, 1.0) * PI)
		var follow_through := clampf((progress - 0.68) / 0.32, 0.0, 1.0)
		stretch = Vector2(1.0 + anticipation * 0.07 + strike * 0.11 - follow_through * 0.035, 1.0 - anticipation * 0.08 - strike * 0.12 + follow_through * 0.04)
		offset_x = float(facing) * (anticipation * -2.0 + strike * 5.0 + follow_through * 1.5)
		offset_y += anticipation * 1.5 - strike * 1.5 + follow_through * 0.8
		tilt = float(facing) * (-anticipation * 0.055 + strike * 0.075 - follow_through * 0.025)
	elif hit_reaction_time > 0.0:
		sprite.texture = IDLE_TEXTURE
		var recoil := hit_reaction_time / 0.22
		stretch = Vector2(1.0 + recoil * 0.10, 1.0 - recoil * 0.12)
		offset_x = -float(facing) * recoil * 3.0
		offset_y -= recoil * 1.5
		tilt = -float(facing) * recoil * 0.06
	elif dash_time > 0.0:
		sprite.texture = RUN_TEXTURE
		var dash_progress := dash_time / 0.18
		stretch = Vector2(1.18 + dash_progress * 0.08, 0.82 - dash_progress * 0.06)
		offset_x = float(facing) * 2.0
		offset_y = -5.0
		tilt = float(facing) * 0.10
	elif landing_time > 0.0:
		sprite.texture = LAND_TEXTURE
		var impact := landing_time / 0.15
		stretch = Vector2(1.0 + (1.0 - impact) * 0.11, 1.0 - (1.0 - impact) * 0.16)
		offset_y += (1.0 - impact) * 2.0
	elif not grounded:
		if velocity.y < -35.0:
			sprite.texture = JUMP_TEXTURE
			stretch = Vector2(0.91, 1.12)
			offset_y = -9.0
			tilt = -0.035 * float(facing)
		elif velocity.y > 70.0:
			sprite.texture = FALL_TEXTURE
			stretch = Vector2(1.10, 0.89)
			offset_y = -6.0
			tilt = 0.045 * float(facing)
		else:
			sprite.texture = JUMP_TEXTURE
			stretch = Vector2(1.02, 0.98)
			offset_y = -8.0
	elif moving:
		var stride := sin(phase)
		var run_frame := int(run_step) % 3
		sprite.texture = RUN_TEXTURE if run_frame == 0 else (RUN_TEXTURE_ALT if run_frame == 1 else RUN_TEXTURE_THIRD)
		offset_y += stride * 1.25
		stretch = Vector2(1.0 + absf(stride) * 0.035, 1.0 - absf(stride) * 0.04)
		tilt = sin(phase * 0.5) * 0.022 * float(facing)
	else:
		sprite.texture = IDLE_TEXTURE
		var breath := sin(animation_clock * 2.4)
		offset_y += breath * 0.7
		stretch = Vector2(1.0, 1.0 + breath * 0.018)
		tilt = sin(animation_clock * 1.2) * 0.008

	var visual_blend := minf(1.0, delta * 20.0)
	sprite.position = sprite.position.lerp(Vector2(offset_x, offset_y), visual_blend)
	sprite.scale = sprite.scale.lerp(stretch, visual_blend)
	sprite.rotation = lerp_angle(sprite.rotation, tilt, visual_blend)
	sprite.modulate = Color(1.0, 1.0, 1.0, 0.62) if invulnerable > 0.0 and int(animation_clock * 18.0) % 2 == 0 else Color.WHITE

func attack() -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.34
	attack_time = 0.22
	attack_active = true
	attacked.emit()

func take_damage(amount: int, source_x: float) -> void:
	if invulnerable > 0.0:
		return
	health = maxi(0, health - amount)
	hit_reaction_time = 0.22
	invulnerable = 0.65
	velocity.x = -signf(source_x - global_position.x) * 115.0
	velocity.y = -115.0
	health_changed.emit(health)
