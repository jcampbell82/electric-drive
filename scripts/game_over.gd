extends Control

func _ready():
	$CenterContainer/VBoxContainer/Retry.pressed.connect(_on_retry_pressed)
	$CenterContainer/VBoxContainer/Ranking.pressed.connect(_on_ranking_pressed)
	print(ScoreManager.score)

func _on_retry_pressed():
	ScoreManager.score = 0
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_ranking_pressed():
	get_tree().change_scene_to_file("res://scenes/ranking.tscn")
