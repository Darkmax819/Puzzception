extends Node2D

@export var level_number: int = 4
const COLS := 4
const ROWS := 4

var cell_width := 117
var cell_height := 107
var current_cell
var initial_positions = {} 



func _ready():
	# Save each pawn’s starting cell
	for child in get_children():
		if child is Area2D and "current_cell" in child:
			initial_positions[child] = child.current_cell
	$"../reset_L6".pressed.connect(_on_reset_button_pressed)
# Board.gd
# Example promotion cell(s) – change these to your actual coordinates
var promotion_cells: Array[Vector2i] = [
	Vector2i(3, 0),  # top-right cell
	Vector2i(0, 3)   # bottom-left cell
]

func _on_reset_button_pressed():
	# Reset each pawn to starting cell
	for child in get_children():
		if child in initial_positions:
			child.current_cell = initial_positions[child]
			child.snap_to_cell(child.current_cell.x, child.current_cell.y)
			child.is_selected = false
			child.modulate = child.default_modulate
			# ✅ Reset promotion (if Pawn promoted to Queen)
			if child.has_method("reset_promotion"):
				child.reset_promotion()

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
			if child.visible and child.current_cell == cell:
				return false
	return true
