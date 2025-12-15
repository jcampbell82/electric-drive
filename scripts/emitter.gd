extends Node2D

@export var fire_rate := 0.5
@export var bullets_per_shot := 6
@export var bullet_speed := 300.0
@export var pattern_type := "radial"
@export var rotating_speed := 0.35

@export var telegraph_time := 1.0
@export var telegraph_pulse_speed := 0.6
@export var telegraph_scale := 1.0

var angle_offset: float = 0.0
var bullet_scene: PackedScene = preload("res://scenes/Bullet.tscn")
var _telegraph_tween: Tween = null

func _ready() -> void:
	if bullet_scene == null:
		push_error("Bullet scene failed to load in emitter.")
		return

	var t: Timer = get_node_or_null("Timer")
	var preview: Timer = get_node_or_null("PreviewTimer")
	var tele = get_node_or_null("Telegraph") as Sprite2D

	if tele == null:
		push_error("Emitter: Telegraph Sprite2D not found. Add a child named 'Telegraph'.")
	else:
		tele.visible = true
		tele.scale = Vector2.ONE * telegraph_scale
		tele.modulate = Color(1,1,1,0.0)

	if t == null:
		push_error("Emitter: Timer node not found. Make sure there's a child node named 'Timer' of type Timer.")
	else:
		var safe_rate = max(0.0001, float(fire_rate))
		t.wait_time = 1.0 / safe_rate
		if not t.is_connected("timeout", Callable(self, "_on_Timer_timeout")):
			t.connect("timeout", Callable(self, "_on_Timer_timeout"))

	if preview == null:
		push_error("Emitter: PreviewTimer node not found. Add a child Timer named 'PreviewTimer'. Starting firing immediately.")
		if t:
			t.start()
		if tele:
			tele.visible = false
	else:
		preview.one_shot = true
		preview.wait_time = telegraph_time
		if not preview.is_connected("timeout", Callable(self, "_on_preview_timeout")):
			preview.connect("timeout", Callable(self, "_on_preview_timeout"))
		_start_telegraph_pulse(tele)
		preview.start()

func _start_telegraph_pulse(tele: Sprite2D) -> void:
	if tele == null:
		return
	tele.visible = true
	if _telegraph_tween:
		_telegraph_tween.kill()
		_telegraph_tween = null

	_telegraph_tween = create_tween()
	_telegraph_tween.set_loops()
	_telegraph_tween.tween_property(tele, "scale", tele.scale * 1.12, telegraph_pulse_speed/2)
	_telegraph_tween.tween_property(tele, "scale", tele.scale, telegraph_pulse_speed/2)

func _stop_telegraph(tele: Sprite2D) -> void:
	if tele == null:
		return
	tele.visible = false
	tele.modulate = Color(1,1,1,0.0)
	tele.scale = Vector2.ONE * telegraph_scale
	if _telegraph_tween:
		_telegraph_tween.kill()
		_telegraph_tween = null

func _on_preview_timeout() -> void:
	var tele = get_node_or_null("Telegraph") as Sprite2D
	_stop_telegraph(tele)
	var t = get_node_or_null("Timer") as Timer
	if t:
		t.start()
	
func _on_Timer_timeout() -> void:
	spawn_shot()
	angle_offset += rotating_speed

func spawn_shot() -> void:
	match pattern_type:
		"radial":
			for i in bullets_per_shot:
				var angle = i * (TAU / bullets_per_shot) + angle_offset
				spawn_bullet(angle)
		"rotating":
			spawn_bullet(angle_offset)
		_:
			spawn_bullet(angle_offset)

func spawn_bullet(angle: float) -> void:
	var b = bullet_scene.instantiate()
	b.global_position = global_position
	b.velocity = Vector2.RIGHT.rotated(angle) * bullet_speed
	get_parent().add_child(b)
