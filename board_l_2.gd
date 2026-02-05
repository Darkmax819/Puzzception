extends Node2D
@export var level_number: int = 1  
const COLS := 2
const ROWS := 2

#@onready var board_sprite := $Board4
var cell_width := 145
var cell_height := 137
var current_cell
var initial_positions = {}  # Stores pawn starting cells
@onready var reset_l_1_sfx: AudioStreamPlayer2D = $"../Reset game/reset_l1sfx"
@onready var win_popup1 = get_tree().root.get_node("main/winpopup1")
func _ready():
	# Save each pawn’s starting cell
	for child in get_children():
		if child is Area2D and "current_cell" in child:
			initial_positions[child] = child.current_cell

	$"../Reset game".pressed.connect(_on_reset_button_pressed)

func _on_reset_button_pressed():
	# Reset each pawn to starting cell
	for child in get_children():
		if child in initial_positions:
			child.current_cell = initial_positions[child]
			child.snap_to_cell(child.current_cell.x, child.current_cell.y)
			child.is_selected = false
			reset_l_1_sfx.play()
			child.modulate = child.default_modulate
			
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
