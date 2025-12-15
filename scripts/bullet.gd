extends Area2D

@export var speed: float = 0.1
var velocity: Vector2 = Vector2.ZERO
@export var life_time: float = 15.0
var _debug_first_frame := true

func _ready() -> void:
	connect("body_entered", Callable(self, "_on_body_entered"))
	set_physics_process(true)
	add_to_group("hazard")
	#print("[Bullet] _ready; position=", global_position, " velocity=", velocity)

func _physics_process(delta: float) -> void:
	if _debug_first_frame:
		#print("[Bullet] start physics; pos=", global_position, " vel=", velocity)
		_debug_first_frame = false

	global_position += velocity * delta

	life_time -= delta
	if life_time <= 0:
		queue_free()

	#if Engine.get_frames_drawn() % 30 == 0:
		#print("[Bullet] pos=", global_position, " vel=", velocity)

func _on_body_entered(body):
	if body.is_in_group("player"):
		body.die()
		queue_free()
