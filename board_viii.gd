extends Node2D
@export var level_number: int = 7
const COLS := 4
const ROWS := 5

var cell_width := 95
var cell_height := 92
var current_cell
var initial_positions = {} 
@onready var reset_l_2_sfx: AudioStreamPlayer2D = $"../restbutL2/reset_L2sfx"
	 # already tracking who sits where

func _ready():
	# Save each pawn’s starting cell
	for child in get_children():
		if child is Area2D and "current_cell" in child:
			initial_positions[child] = child.current_cell
			
	# Connect ResetButton
	$"../restbutL2".pressed.connect(_on_reset_button_pressed)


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
				
	reset_l_2_sfx.play()

			
func _draw():
	# Optional: draw cell lines to debug grid mapping
	for x in range(COLS):
		for y in range(ROWS):
			var pos = Vector2(x * cell_width, y * cell_height)
			draw_rect(Rect2(pos, Vector2(cell_width, cell_height)), Color(1, 1, 1, 0.1), false)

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
