extends Node2D

const SPEED_PROTOTYPE_LEVEL := preload("res://prototypes/speed_prototype/level.tscn")

@onready var game: Node2D = $game


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	game.add_child(SPEED_PROTOTYPE_LEVEL.instantiate())


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
