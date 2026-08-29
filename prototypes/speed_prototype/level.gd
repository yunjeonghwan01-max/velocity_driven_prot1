extends Node2D

@onready var player: CharacterBody2D = $Player


func _ready() -> void:
	if player.has_signal("died"):
		player.died.connect(_on_player_died)


func _on_player_died() -> void:
	get_tree().reload_current_scene()
