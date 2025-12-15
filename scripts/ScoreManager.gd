extends Node

var score: int = 0
var high_scores: Array = []

const SAVE_PATH := "user://scores.save"
const MAX_SCORES := 10

func _ready() -> void:
	load_scores()

func add_score(value: int) -> void:
	score += int(value)

func submit_final_score() -> void:
	high_scores.append(score)
	high_scores.sort()
	high_scores.reverse()
	if high_scores.size() > MAX_SCORES:
		high_scores = high_scores.slice(0, MAX_SCORES)
	save_scores()

func save_scores() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_var(high_scores)
		f.close()
	else:
		push_error("ScoreManager: failed to open " + SAVE_PATH + " for writing.")

func load_scores() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if f:
			high_scores = f.get_var()
			f.close()
		else:
			push_error("ScoreManager: failed to open " + SAVE_PATH + " for reading.")
	else:
		high_scores = []
