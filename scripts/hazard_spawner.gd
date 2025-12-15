extends Node2D

@export var emitter_scene: PackedScene = preload("res://scenes/emitter.tscn")
@export var spawn_interval: float = 4.0
@export var offscreen_margin: float = 150.0

var active: bool = true
var spawn_timer: float = 0.0
func _process(delta: float) -> void:
	if not active:
		return
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = spawn_interval
		spawn_random_emitter()

func random_point_offscreen(margin: float = 100.0) -> Vector2:
	var view_rect: Rect2 = get_viewport_rect()
	var side: int = randi() % 4
	var x: float
	var y: float
	match side:
		0:
			x = view_rect.position.x - margin
			y = randf_range(view_rect.position.y, view_rect.position.y + view_rect.size.y)
		1:
			x = view_rect.position.x + view_rect.size.x + margin
			y = randf_range(view_rect.position.y, view_rect.position.y + view_rect.size.y)
		2:
			y = view_rect.position.y - margin
			x = randf_range(view_rect.position.x, view_rect.position.x + view_rect.size.x)
		3:
			y = view_rect.position.y + view_rect.size.y + margin
			x = randf_range(view_rect.position.x, view_rect.position.x + view_rect.size.x)
	return Vector2(x, y)

func spawn_random_emitter() -> void:
	if emitter_scene == null:
		push_error("HazardSpawner: emitter_scene is null!")
		return
	var e: Node2D = emitter_scene.instantiate()
	e.global_position = random_point_offscreen(offscreen_margin)
	var patterns := ["radial", "rotating", "cone"]
	e.pattern_type = patterns[randi() % patterns.size()]
	e.bullets_per_shot = 8
	add_child(e)

func stop_spawning() -> void:
	active = false
