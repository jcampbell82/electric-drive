extends Control
@export var next_scene := "res://scenes/title_screen.tscn"

func _ready() -> void:
	$VideoStreamPlayer.finished.connect(_on_video_finished)
	$VideoStreamPlayer.play()

func _input(event):
	if event.is_pressed():
		_skip()

func _on_video_finished() -> void:
	_skip()

func _skip() -> void:
	get_tree().change_scene_to_file(next_scene)
