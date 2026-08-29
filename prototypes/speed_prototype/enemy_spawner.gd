extends Node2D

## Periodically spawns enemies at one of its spawn point children, keeping
## the arena populated indefinitely (capped at max_enemies concurrently).

@export var enemy_scene: PackedScene
@export var spawn_interval := 3.0
@export var max_enemies := 6
@export var spawn_points: Array[NodePath] = []

@onready var timer: Timer = $Timer

var spawn_markers: Array[Node2D] = []


func _ready() -> void:
	for path in spawn_points:
		var marker := get_node(path) as Node2D
		if marker:
			spawn_markers.append(marker)

	timer.wait_time = spawn_interval
	timer.timeout.connect(_on_timer_timeout)
	timer.start()

	_spawn_enemy()


func _on_timer_timeout() -> void:
	if get_tree().get_nodes_in_group("enemy").size() >= max_enemies:
		return
	_spawn_enemy()


func _spawn_enemy() -> void:
	if enemy_scene == null or spawn_markers.is_empty():
		return
	var marker: Node2D = spawn_markers[randi() % spawn_markers.size()]
	var enemy := enemy_scene.instantiate()
	get_parent().add_child.call_deferred(enemy)
	enemy.global_position = marker.global_position
