extends Node

const SAVE_PATH := "user://savegame.save"

var unlocked_levels: int = 1
var level_stars: Dictionary = {}   # e.g. {1:3, 2:2, 3:1} meaning Level1=3★, Level2=2★

func _ready():
	load_progress()

func unlock_level(level: int, stars: int = 0) -> void:
	# unlock next level
	if level > unlocked_levels:
		unlocked_levels = level

	# update stars for previous level
	var prev_level = level - 1
	if prev_level > 0 and stars > 0:
		set_stars(prev_level, stars)

	save_progress()

func set_stars(level: int, stars: int) -> void:
	# keep the highest achieved star rating
	level_stars[level] = max(level_stars.get(level, 0), stars)

func save_progress() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		var data = {"unlocked_levels": unlocked_levels, "level_stars": level_stars}
		file.store_var(data)
		file.close()

func load_progress() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var data = file.get_var()
		file.close()
		unlocked_levels = data.get("unlocked_levels", 1)
		level_stars = data.get("level_stars", {})
