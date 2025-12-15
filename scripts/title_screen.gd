extends Control
@export var start_scene := "res://scenes/main.tscn"

var _can_start := false

func _ready() -> void:
	await get_tree().create_timer(0.5).timeout
	_can_start = true


func _input(event: InputEvent) -> void:
	if not _can_start:
		return

	if event.is_pressed():
		_start_game()

func _start_game() -> void:
	get_tree().change_scene_to_file(start_scene)
