extends CharacterBody2D

@export var speed: float = 400.0
@export var jump_force: float = 10000.0 
@export var gravity: float = 16000.0

signal died

func _ready():
	add_to_group("player")
	$Hitbox.connect("body_entered", Callable(self, "_on_hitbox_body_entered"))

func _physics_process(_delta):
	var input_vec = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if input_vec != Vector2.ZERO:
		velocity = input_vec.normalized() * speed
	else:
		velocity = Vector2.ZERO
	if not is_on_floor():
		velocity.y += gravity * _delta
	else:
		if Input.is_action_just_pressed("ui_up"):
			velocity.y = -jump_force
	move_and_slide()

func _on_hitbox_body_entered(body):
	if body.is_in_group("hazard") and not Engine.is_editor_hint():
		emit_signal("died")
		queue_free()
		get_tree().quit()
		
func die():
	get_tree().change_scene_to_file("res://scenes/game_over.tscn")
