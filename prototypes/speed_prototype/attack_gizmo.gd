extends Node2D

## Debug/feedback gizmo: draws the player's melee attack range as a faint ring
## at all times, and flashes it brighter for a moment whenever an attack fires.

@export var radius := 56.0
@export var idle_color := Color(1, 1, 1, 0.15)
@export var flash_color := Color(1, 0.9, 0.3, 0.6)
@export var flash_duration := 0.15

var flash_timer := 0.0


func _ready() -> void:
	queue_redraw()


func _process(delta: float) -> void:
	if flash_timer > 0.0:
		flash_timer = max(0.0, flash_timer - delta)
		queue_redraw()


func _draw() -> void:
	var ring_color := idle_color
	if flash_timer > 0.0:
		var t := flash_timer / flash_duration
		ring_color = idle_color.lerp(flash_color, t)
		var fill_color := flash_color
		fill_color.a *= t * 0.3
		draw_circle(Vector2.ZERO, radius, fill_color)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, ring_color, 2.0)


func flash() -> void:
	flash_timer = flash_duration
	queue_redraw()
