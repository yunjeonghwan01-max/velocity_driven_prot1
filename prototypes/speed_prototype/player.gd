extends CharacterBody2D

## Speed-driven platformer prototype player.
## Core loop: move_speed is the central stat — it decays over time, is restored
## by landing melee hits or jumping over enemies, and gates both attack damage
## and a low-speed HP-drain penalty state.

signal died
signal speed_changed(new_speed: float)
signal hp_changed(new_hp: float, max_hp: float)
signal slowed_state_changed(is_slowed: bool)

@export var base_move_speed := 220.0
@export var max_move_speed := 700.0
@export var speed_decay_per_sec := 40.0
@export var speed_gain_on_attack_hit := 60.0
@export var speed_gain_on_jump_over := 90.0

@export var jump_velocity := -420.0
@export var gravity := 1400.0

@export var base_attack_damage := 5.0
@export var attack_damage_per_speed := 0.05
@export var attack_cooldown := 0.35

@export var low_speed_threshold := 300.0
@export var low_speed_damage := 5.0
@export var low_speed_damage_interval := 1.0

@export var max_hp := 100.0

var move_speed: float
var hp: float
var facing := 1
var attack_cooldown_timer := 0.0
var low_speed_timer := 0.0
var is_slowed := false

@onready var attack_area: Area2D = $AttackArea
@onready var attack_gizmo: Node2D = $AttackArea/AttackGizmo
@onready var speed_boost_particles: CPUParticles2D = $SpeedBoostParticles
@onready var sprite: ColorRect = $Sprite

var sprite_base_color: Color


func _ready() -> void:
	move_speed = base_move_speed
	hp = max_hp
	add_to_group("player")
	attack_area.monitoring = true
	sprite_base_color = sprite.color

	var attack_shape := (attack_area.get_node("CollisionShape2D").shape as CircleShape2D)
	if attack_shape:
		attack_gizmo.radius = attack_shape.radius


func _physics_process(delta: float) -> void:
	_decay_speed(delta)
	_apply_movement(delta)
	move_and_slide()
	_process_attack_input(delta)
	_process_low_speed_state(delta)


func _decay_speed(delta: float) -> void:
	move_speed = max(base_move_speed, move_speed - speed_decay_per_sec * delta)
	speed_changed.emit(move_speed)


func _apply_movement(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0

	var dir := Input.get_axis("player_move_left", "player_move_right")
	if dir != 0.0:
		facing = sign(dir)
	velocity.x = dir * move_speed

	if Input.is_action_just_pressed("player_jump") and is_on_floor():
		velocity.y = jump_velocity


func _process_attack_input(delta: float) -> void:
	attack_cooldown_timer = max(0.0, attack_cooldown_timer - delta)
	if Input.is_action_just_pressed("player_attack") and attack_cooldown_timer <= 0.0:
		attack_cooldown_timer = attack_cooldown
		_perform_attack()


func _perform_attack() -> void:
	attack_gizmo.flash()
	var damage := base_attack_damage + move_speed * attack_damage_per_speed
	var hit_any := false
	for body in attack_area.get_overlapping_bodies():
		if body.is_in_group("enemy") and body.has_method("take_damage"):
			body.take_damage(damage)
			hit_any = true
	if hit_any:
		gain_speed(speed_gain_on_attack_hit)


func gain_speed(amount: float) -> void:
	if amount <= 0.0:
		return
	move_speed = min(max_move_speed, move_speed + amount)
	speed_changed.emit(move_speed)
	_play_speed_boost_effect()


func _play_speed_boost_effect() -> void:
	speed_boost_particles.restart()
	speed_boost_particles.emitting = true
	sprite.color = Color(1.0, 1.0, 0.4)
	var tween := create_tween()
	tween.tween_property(sprite, "color", sprite_base_color, 0.25)


func _process_low_speed_state(delta: float) -> void:
	var should_be_slowed := move_speed < low_speed_threshold
	if should_be_slowed != is_slowed:
		is_slowed = should_be_slowed
		low_speed_timer = 0.0
		slowed_state_changed.emit(is_slowed)

	if is_slowed:
		low_speed_timer += delta
		if low_speed_timer >= low_speed_damage_interval:
			low_speed_timer = 0.0
			take_damage(low_speed_damage)


func take_damage(amount: float) -> void:
	hp = max(0.0, hp - amount)
	hp_changed.emit(hp, max_hp)
	if hp <= 0.0:
		died.emit()


func on_enemy_passed_over() -> void:
	gain_speed(speed_gain_on_jump_over)
