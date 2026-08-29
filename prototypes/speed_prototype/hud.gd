extends CanvasLayer

@export var player_path: NodePath

@onready var player: Node = get_node(player_path)
@onready var speed_label: Label = $Panel/SpeedLabel
@onready var hp_label: Label = $Panel/HpLabel
@onready var state_label: Label = $Panel/StateLabel


func _ready() -> void:
	player.speed_changed.connect(_on_speed_changed)
	player.hp_changed.connect(_on_hp_changed)
	player.slowed_state_changed.connect(_on_slowed_state_changed)
	_on_speed_changed(player.move_speed)
	_on_hp_changed(player.hp, player.max_hp)
	_on_slowed_state_changed(player.is_slowed)


func _on_speed_changed(new_speed: float) -> void:
	speed_label.text = "SPEED: %d" % round(new_speed)


func _on_hp_changed(new_hp: float, max_hp: float) -> void:
	hp_label.text = "HP: %d / %d" % [round(new_hp), round(max_hp)]


func _on_slowed_state_changed(is_slowed: bool) -> void:
	state_label.text = "SLOWED (HP DRAIN)" if is_slowed else ""
