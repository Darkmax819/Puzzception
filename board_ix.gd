extends Node2D
@export var level_number: int = 8
const COLS := 4
const ROWS := 6

var cell_width := 80
var cell_height := 70
var current_cell
var initial_positions = {} 
var captured_pawns = []   
@onready var reset_L2sfx: AudioStreamPlayer2D = $"../restbutL8/reset_L2sfx"

	 # already tracking who sits where

func _ready():
	# Save each pawn’s starting cell
	for child in get_children():
		if child is Area2D and "current_cell" in child:
			initial_positions[child] = child.current_cell
			
	# Connect ResetButton
	$"../restbutL8".pressed.connect(_on_reset_button_pressed)

# Called by knight when capturing a pawn
func mark_pawn_captured(pawn_name: String):
	if pawn_name not in captured_pawns:
		captured_pawns.append(pawn_name)

func _on_reset_button_pressed():
	for child in get_children():
		if child in initial_positions and "current_cell" in child:
			child.current_cell = initial_positions[child]
			child.snap_to_cell(child.current_cell.x, child.current_cell.y)
			
			# Only reset selection if it exists on this child
			if "is_selected" in child:
				child.is_selected = false
				
			# Restore appearance and play sound
			if "default_modulate" in child:
				child.modulate = child.default_modulate
	
				
	captured_pawns.clear()
	reset_L2sfx.play()

			
func _draw():
	# Optional: draw cell lines to debug grid mapping
	for x in range(COLS):
		for y in range(ROWS):
			var pos = Vector2(x * cell_width, y * cell_height)
			draw_rect(Rect2(pos, Vector2(cell_width, cell_height)), Color(1, 0, 0, 0.1), false)

func snap_to_grid(world_pos: Vector2) -> Vector2:
	var local_pos = to_local(world_pos)
	var col = int(local_pos.x / cell_width)
	var row = int(local_pos.y / cell_height)
	col = clamp(col, 0, COLS - 1)
	row = clamp(row, 0, ROWS - 1)
	return Vector2(col * cell_width, row * cell_height)
	
func is_cell_empty(cell: Vector2i) -> bool:
	for child in get_children():
		if child is Area2D and "current_cell" in child:
			if child.current_cell == cell:
				return false
	return true

#extends Node2D
#
#@export var level_number: int = 8
#const COLS := 4
#const ROWS := 6
#
#var cell_width := 80
#var cell_height := 70
#var current_cell
#
## Store pawn data
#var initial_pawn_data = {}        # { "pawn1": {"scene": Node, "cell": Vector2i}, ... }
#var captured_pawns = []           # Stores the names of pawns that were captured
#
#@onready var reset_l2sfx: AudioStreamPlayer2D = $"../restbutL8/reset_L2sfx"
#
#
#func _ready():
	## Store only pawn nodes (not knight)
	#for child in get_children():
		#if child is Area2D and child.name.begins_with("pawn"):
			#initial_pawn_data[child.name] = {
				#"scene": child.duplicate(),
				#"cell": child.current_cell
			#}
#
	## Connect reset button
	#$"../restbutL8".pressed.connect(_on_reset_button_pressed)
#
#
## Called by knight when capturing a pawn
#func mark_pawn_captured(pawn_name: String):
	#if pawn_name not in captured_pawns:
		#captured_pawns.append(pawn_name)
#
#
#func _on_reset_button_pressed():
	## Only respawn the captured pawns
	#for pawn_name in captured_pawns:
		#if pawn_name in initial_pawn_data:
			#var info = initial_pawn_data[pawn_name]
			#var new_pawn = info["scene"].duplicate()
			#new_pawn.name = pawn_name
			#new_pawn.current_cell = info["cell"]
			#add_child(new_pawn)
			#new_pawn.snap_to_cell(info["cell"].x, info["cell"].y)
#
	## Clear list after respawning
	#captured_pawns.clear()
#
	#reset_l2sfx.play()
#
#
#func _draw():
	#for x in range(COLS):
		#for y in range(ROWS):
			#var pos = Vector2(x * cell_width, y * cell_height)
			#draw_rect(Rect2(pos, Vector2(cell_width, cell_height)), Color(1, 0, 0, 0.1), false)
#
#
#func snap_to_grid(world_pos: Vector2) -> Vector2:
	#var local_pos = to_local(world_pos)
	#var col = int(local_pos.x / cell_width)
	#var row = int(local_pos.y / cell_height)
	#col = clamp(col, 0, COLS - 1)
	#row = clamp(row, 0, ROWS - 1)
	#return Vector2(col * cell_width, row * cell_height)
#
#
#func is_cell_empty(cell: Vector2i) -> bool:
	#for child in get_children():
		#if child is Area2D and "current_cell" in child:
			#if child.current_cell == cell:
				#return false
	#return true
