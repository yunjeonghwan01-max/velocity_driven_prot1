extends CharacterBody2D

## Patrols forward until it hits a wall, then reverses direction and repeats.
## Deals contact damage to the player and emits a signal when the player
## passes over its top (used by the player to build up movement speed).

signal player_passed_over(enemy: Node)

@export var move_speed := 120.0
@export var gravity := 1400.0
@export var contact_damage := 8.0
@export var contact_damage_interval := 0.5
@export var max_hp := 30.0

var direction := 1
var hp: float
var player_in_contact: Node = null
var contact_timer := 0.0

@onready var pass_over_detector: Area2D = $PassOverDetector
@onready var hurt_box: Area2D = $HurtBox


func _ready() -> void:
	hp = max_hp
	add_to_group("enemy")
	pass_over_detector.body_entered.connect(_on_pass_over_body_entered)
	hurt_box.body_entered.connect(_on_hurt_box_body_entered)
	hurt_box.body_exited.connect(_on_hurt_box_body_exited)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0

	velocity.x = direction * move_speed
	move_and_slide()

	if is_on_wall():
		direction *= -1
	scale.x = direction

	if player_in_contact:
		contact_timer += delta
		if contact_timer >= contact_damage_interval:
			contact_timer = 0.0
			_deal_contact_damage()


func take_damage(amount: float) -> void:
	hp -= amount
	if hp <= 0.0:
		queue_free()


func _on_pass_over_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		player_passed_over.emit(self)
		if body.has_method("on_enemy_passed_over"):
			body.on_enemy_passed_over()


func _on_hurt_box_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_contact = body
		contact_timer = 0.0
		_deal_contact_damage()


func _on_hurt_box_body_exited(body: Node) -> void:
	if body == player_in_contact:
		player_in_contact = null


func _deal_contact_damage() -> void:
	if player_in_contact and player_in_contact.has_method("take_damage"):
		player_in_contact.take_damage(contact_damage)
