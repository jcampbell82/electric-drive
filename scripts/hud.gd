extends CanvasLayer
@export var score_rate: float = 10.0
var score: int = 0

func update_timer(t: float):
	var mins = int(t / 60)
	var secs = int(t) % 60
	var ms = int((t - floor(t)) * 100)
	var time_str := "%02d:%02d.%02d" % [mins, secs, ms]
	$HUD/TimerLabel.text = time_str

	score = int(floor(t * score_rate))
	if $HUD.has_node("ScoreLabel"):
		$HUD/ScoreLabel.text = "Score: %d" % score

	if Engine.is_editor_hint() == false:
		print("[HUD] update_timer: time=", t, " score=", score)
		ScoreManager.score = score


func show_game_over(_t: float):
	
	print("[HUD] show_game_over called. hud.score=", score)
	if Engine.has_singleton("ScoreManager"):
		ScoreManager.score = score
		ScoreManager.submit_final_score()
		print("[HUD] saved to autoload ScoreManager; ScoreManager.score=", ScoreManager.score, " ScoreManager.high_scores=", ScoreManager.high_scores)
	else:
		var path := "user://last_score.tmp"
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f:
			f.store_32(score)
			f.close()
			print("[HUD] ScoreManager not found; wrote fallback score to", path, " value=", score)
		else:
			push_error("HUD: cannot write fallback score to disk.")
			
	$HUD/GameOverPopup.visible = true
	$HUD/GameOverPopup/TimeLabel.text = "Time: " + $HUD/TimerLabel.text
	
	get_tree().change_scene_to_file("res://scenes/game_over.tscn")
