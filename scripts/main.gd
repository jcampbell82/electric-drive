extends Node2D

@onready var player = $player
@onready var ui = $UI
@onready var spawner = $HazardSpawner

var time_survived: float = 0.0
var running: bool = true

func _ready():
	player.connect("died", Callable(self, "_on_player_died"))
	#$Audio.play("res://audio/music/game.wav")

func _process(delta):
	if running:
		time_survived += delta
		ui.call_deferred("update_timer", time_survived)

func _on_player_died():
	running = false
	ui.call_deferred("show_game_over", time_survived)
	spawner.call_deferred("stop_spawning")

func die():
	get_tree().change_scene_to_file("res://scenes/game_over.tscn")
