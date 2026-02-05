#extends Node
#
#const SAVE_PATH := "user://savegame.save"
#
#var unlocked_levels: int = 1
#var level_stars: Dictionary = {}
#
#func _ready():
	#load_progress()
#
#func unlock_level(level: int) -> void:
	#if level > unlocked_levels:
		#unlocked_levels = level
		#save_progress()
#
#func save_progress() -> void:
	#var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	#if file:
		#var data = {"unlocked_levels": unlocked_levels}
		#file.store_var(data)
		#file.close()
#
#func load_progress() -> void:
	#if not FileAccess.file_exists(SAVE_PATH):
		#return
	#var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	#if file:
		#var data = file.get_var()
		#file.close()
		#unlocked_levels = data.get("unlocked_levels", 1)
		#
#
#
#func reset_progress():
	#unlocked_levels = 1
	#level_stars.clear()
	#save_progress()


#_________________________________

#
#extends Node
#
#const SAVE_PATH := "user://savegame.save"
#
#var unlocked_levels: int = 1   # Level 1 unlocked by default
#var level_stars: Dictionary = {}   # { level_number: stars }
#
#func _ready() -> void:
	#load_progress()
#
## Unlocks a level (only if higher than current)
#func unlock_level(level: int) -> void:
	#if level > unlocked_levels:
		#unlocked_levels = level
		#save_progress()
#
## Saves stars for a level (cannot go backwards)
#func set_stars(level: int, stars: int) -> void:
	#level_stars[level] = max(level_stars.get(level, 0), stars)  # keep best score
	#save_progress()
#
#
## Get stars for a level
#func get_stars(level: int) -> int:
	#return level_stars.get(level, 0)
#
## Save to file
#func save_progress() -> void:
	#var data = {
		#"unlocked_levels": unlocked_levels,
		#"level_stars": level_stars
	#}
	#var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	#file.store_var(data)
	#file.close()
#
## Load from file
#func load_progress() -> void:
	#if not FileAccess.file_exists(SAVE_PATH):
		#return
	#var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	#var data = file.get_var()
	#file.close()
#
	#unlocked_levels = data.get("unlocked_levels", 1)
	#level_stars = data.get("level_stars", {})
	#
#func reset_progress():
	#unlocked_levels = 1
	#level_stars.clear()
	#save_progress()


extends Node

# Save path
const SAVE_PATH := "user://savegame.save"

# Game state
var unlocked_levels: int = 1  # Level 1 is unlocked by default
var level_stars: Dictionary = {}  # Stars earned per level

func _ready() -> void:
	load_progress()
	print("GameManager loaded. Unlocked levels: %s" % unlocked_levels)

# Unlock the next level
func unlock_level(level: int) -> void:
	if level > unlocked_levels:
		unlocked_levels = level
		save_progress()
		print("Unlocked level %d" % level)




func set_stars(level: int, stars: int) -> void:
	level_stars[level] = max(level_stars.get(level, 0), stars)
	save_progress()

func save_progress():
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		var data = {
			"unlocked_levels": unlocked_levels,
			"level_stars": level_stars
			}
		file.store_var(data)
		file.close()

func load_progress():
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var data = file.get_var()
		file.close()
		unlocked_levels = data.get("unlocked_levels", 1)
		level_stars = data.get("level_stars", {})

## Set stars for a completed level
#func set_stars(level: int, stars: int) -> void:
	## Save the best star count achieved
	#level_stars[level] = max(level_stars.get(level, 0), stars)
	#save_progress()
	#print("Level %d stars updated to %d" % [level, level_stars[level]])
	#
#func get_stars(level: int) -> int:
	#return level_stars.get(level, 0)
#
## Save progress to file
#func save_progress() -> void:
	#var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	#if file:
		#var data = {
			#"unlocked_levels": unlocked_levels,
			#"level_stars": level_stars
		#}
		#file.store_var(data)
		#file.close()
		#print("Progress saved")
#
## Load progress from file
#func load_progress() -> void:
	#if not FileAccess.file_exists(SAVE_PATH):
		#return
	#var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	#if file:
		#var data = file.get_var()
		#file.close()
		#unlocked_levels = data.get("unlocked_levels", 1)
		#level_stars = data.get("level_stars", {})
		#print("Progress loaded: Unlocked %d levels" % unlocked_levels)

# Reset progress (for debugging / testing)
func reset_progress() -> void:
	unlocked_levels = 1
	level_stars.clear()
	save_progress()
	print("Progress reset")
