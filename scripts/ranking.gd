extends Control
@onready var score_list := $MarginContainer/VBoxContainer/ScoreList
@onready var player_label := $MarginContainer/VBoxContainer/PlayerScoreList

func _ready() -> void:
	$MarginContainer/VBoxContainer/Button.pressed.connect(Callable(self, "_on_back"))
	update_score_list()

func _read_fallback_score() -> int:
	var path := "user://last_score.tmp"
	if FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.READ)
		if f:
			var v := int(f.get_32())
			f.close()
			return v
	return 0

func _get_score_manager():
	if Engine.has_singleton("ScoreManager"):
		return ScoreManager
	var root = get_tree().get_root()
	if root.has_node("ScoreManager"):
		return root.get_node("ScoreManager")
	return null

func update_score_list() -> void:
	var list = $MarginContainer/VBoxContainer/ScoreList
	$MarginContainer/VBoxContainer/PlayerScoreList.text = "Your Score: %d" % int(ScoreManager.score)
	if Engine.has_singleton("ScoreManager"):
		print("[Ranking] found autoload ScoreManager. ScoreManager.score=", ScoreManager.score, " high_scores=", ScoreManager.high_scores)
		var scores := ScoreManager.high_scores
		for i in range(scores.size()):
			list.add_item("%d.   %d" % [i + 1, int(scores[i])])
		if $MarginContainer/VBoxContainer.has_node("PlayerScoreList"):
			$MarginContainer/VBoxContainer/PlayerScoreList.text = "Your Score: %d" % int(ScoreManager.score)
		return
	
	var save_path := "user://scores.save"
	if FileAccess.file_exists(save_path):
		var f := FileAccess.open(save_path, FileAccess.READ)
		if f:
			var scores = f.get_var()
			f.close()
			print("[Ranking] Loaded saved high_scores from", save_path, scores)
			for i in range(scores.size()):
				list.add_item("%d.   %d" % [i + 1, int(scores[i])])
		else:
			push_error("Ranking: could not open save file.")
	else:
		print("[Ranking] No autoload and no save file; ScoreList will be empty.")

	var fallback_path := "user://last_score.tmp"
	if FileAccess.file_exists(fallback_path):
		var fr := FileAccess.open(fallback_path, FileAccess.READ)
		if fr:
			var last = int(fr.get_32())
			fr.close()
			if $MarginContainer/VBoxContainer.has_node("PlayerScoreList"):
				$MarginContainer/VBoxContainer/PlayerScoreList.text = "Your Score: %d" % last
			print("[Ranking] fallback last_score.tmp =", last)

func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/game_over.tscn")
