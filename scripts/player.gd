extends CharacterBody2D
class_name ArvenPlayer

signal health_changed(value: int)
signal attacked

const RUN_SPEED := 118.0
const JUMP_VELOCITY := -300.0
const GRAVITY := 820.0
const IDLE_TEXTURE := preload("res://assets/arven_idle.svg")
const RUN_TEXTURE := preload("res://assets/arven_run.svg")
const ATTACK_TEXTURE := preload("res://assets/arven_attack.svg")
var max_health := 100
var attack_damage := 18
var health := 100
var facing := 1
var attack_cooldown := 0.0
var invulnerable := 0.0
var dash_time := 0.0
var dash_ready := true
var dash_unlocked := false
var attack_active := false
var animation_clock := 0.0
var touch_left := false
var touch_right := false
var touch_jump := false
var touch_attack := false
var touch_dash := false
@onready var sprite: Sprite2D = $Sprite2D

func _physics_process(delta: float) -> void:
	animation_clock += delta
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	invulnerable = maxf(0.0, invulnerable - delta)
	dash_time = maxf(0.0, dash_time - delta)
	var axis := Input.get_axis("move_left", "move_right")
	if touch_left:
		axis -= 1.0
	if touch_right:
		axis += 1.0
	axis = clampf(axis, -1.0, 1.0)
	if axis != 0.0:
		facing = 1 if axis > 0.0 else -1
		if sprite:
			sprite.flip_h = facing < 0
	if dash_time > 0.0:
		velocity.x = facing * 340.0
	else:
		velocity.x = move_toward(velocity.x, axis * RUN_SPEED, 950.0 * delta)
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	elif velocity.y > 0.0:
		velocity.y = 0.0
	if (Input.is_action_just_pressed("jump") or touch_jump) and is_on_floor():
		velocity.y = JUMP_VELOCITY
		touch_jump = false
	if (Input.is_action_just_pressed("dash") or touch_dash) and dash_unlocked:
		if dash_ready:
			dash_time = 0.18
			invulnerable = 0.24
			dash_ready = false
			get_tree().create_timer(0.65).timeout.connect(func(): dash_ready = true)
		touch_dash = false
	if Input.is_action_just_pressed("attack") or touch_attack:
		attack()
		touch_attack = false
	move_and_slide()
	_update_visual()

func _update_visual() -> void:
	if sprite == null:
		return
	var grounded := is_on_floor()
	var moving := absf(velocity.x) > 12.0 and grounded
	var phase := animation_clock * 12.0
	var bob := sin(phase)
	if attack_active:
		sprite.texture = ATTACK_TEXTURE
		sprite.position.y = -7.0
		sprite.scale = Vector2(1.035, 0.965)
		sprite.rotation = 0.025 * float(facing)
	elif not grounded:
		sprite.texture = RUN_TEXTURE
		sprite.position.y = -8.0
		sprite.scale = Vector2(1.045, 0.955)
		sprite.rotation = -0.035 * float(facing)
	elif moving:
		var run_frame := int(animation_clock * 10.0) % 2
		sprite.texture = RUN_TEXTURE if run_frame == 0 else IDLE_TEXTURE
		sprite.position.y = -7.0 + bob * 1.15
		var stride := absf(sin(phase))
		sprite.scale = Vector2(1.0 + stride * 0.018, 1.0 - stride * 0.022)
		sprite.rotation = sin(phase * 0.5) * 0.018 * float(facing)
	else:
		sprite.texture = IDLE_TEXTURE
		var breath := sin(animation_clock * 2.4)
		sprite.position.y = -7.0 + breath * 0.65
		sprite.scale = Vector2(1.0, 1.0 + breath * 0.018)
		sprite.rotation = sin(animation_clock * 1.2) * 0.008
	sprite.position.x = float(facing * 2) if attack_active else 0.0
	sprite.modulate = Color(1.0, 1.0, 1.0, 0.62) if invulnerable > 0.0 and int(animation_clock * 18.0) % 2 == 0 else Color.WHITE

func attack() -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.34
	attack_active = true
	attacked.emit()
	get_tree().create_timer(0.14).timeout.connect(func(): attack_active = false)

func take_damage(amount: int, source_x: float) -> void:
	if invulnerable > 0.0:
		return
	health = maxi(0, health - amount)
	invulnerable = 0.65
	velocity.x = -signf(source_x - global_position.x) * 115.0
	velocity.y = -115.0
	health_changed.emit(health)
