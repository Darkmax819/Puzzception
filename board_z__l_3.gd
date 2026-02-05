#extends Node2D
#@export var winpopup_L3: Control
#const COLS := 5
#const ROWS := 4
#
#var cell_width := 105
#var cell_height := 88
#var current_cell
#var initial_positions = {} 
#
#var pawns_at_destination := []
#
## Define destination cells
#var destination_cells = [
	#Vector2i(3, 0),  
	#Vector2i(3, 1),  
	#Vector2i(4, 1),  
	#Vector2i(3, 2),
	#Vector2i(4, 2),
	#Vector2i(4, 3)
	##Vector2i(1, 0),  
	##Vector2i(0, 1),  
	##Vector2i(1, 1),  
	##Vector2i(0, 2),
	##Vector2i(1, 2),
	##Vector2i(0, 3)   
#]
#
#func _ready():
	## Save each pawn’s starting cell
	#for child in get_children():
		#if child is Area2D and "current_cell" in child:
			#initial_positions[child] = child.current_cell
			#
#
#func _draw():
	## Optional: draw cell lines to debug grid mapping
	#for x in range(COLS):
		#for y in range(ROWS):
			#var pos = Vector2(x * cell_width, y * cell_height)
			#draw_rect(Rect2(pos, Vector2(cell_width, cell_height)), Color(1, 1, 1, 0.1), false)
			#
	#$"../reset_L3".pressed.connect(_on_reset_button_pressed)
#
#
#func _on_reset_button_pressed():
	## Reset each pawn to starting cell
	#for child in get_children():
		#if child in initial_positions:
			#child.current_cell = initial_positions[child]
			#child.snap_to_cell(child.current_cell.x, child.current_cell.y)
			#child.is_selected = false
			#
			#child.modulate = child.default_modulate
#
#func snap_to_grid(world_pos: Vector2) -> Vector2:
	#var local_pos = to_local(world_pos)
	#var col = int(local_pos.x / cell_width)
	#var row = int(local_pos.y / cell_height)
	#col = clamp(col, 0, COLS - 1)
	#row = clamp(row, 0, ROWS - 1)
	#return Vector2(col * cell_width, row * cell_height)
	#
#func is_cell_empty(cell: Vector2i) -> bool:
	#for child in get_children():
		#if child is Area2D and "current_cell" in child:
			#if child.current_cell == cell:
				#return false
	#return true
#
#
#func check_pawn_destination(pawn: Area2D, cell: Vector2i):
	#if cell in destination_cells:
		#if not pawns_at_destination.has(pawn):
			#pawns_at_destination.append(pawn)
	#else:
		## If pawn leaves destination, remove it
		#if pawns_at_destination.has(pawn):
			#pawns_at_destination.erase(pawn)
#
	## If 4 pawns reached, show popup
	#if pawns_at_destination.size() >= 6:
		#$"../winpopup_L3".show()
#--------------------------------------------------------------------------------

extends Node2D
@export var level_number: int = 6
@export var winpopup_L3: Control
@onready var winpopup_l_3: Control = $winpopup_L3
@onready var winpopsfx: AudioStreamPlayer2D = $"../winpopup_L3/winpopsfx"
@onready var win_sfx: AudioStreamPlayer2D = $"../winpopup_L3/win_sfx"


const COLS := 5
const ROWS := 4

var cell_width := 105
var cell_height := 88
var initial_positions = {}

# Track initial positions
var initial_knight_cells: Array[Vector2i] = []
var initial_rook_cells: Array[Vector2i] = []

# Track destinations separately
var knight_destinations = [
	Vector2i(3, 0),  
	Vector2i(3, 1),  
	Vector2i(4, 1),
	Vector2i(3, 2),  
	Vector2i(4, 2),  
	Vector2i(4, 3)
]

var rook_destinations = [
	Vector2i(1, 0),
	Vector2i(0, 1),
	Vector2i(1, 1),
	Vector2i(0, 2),
	Vector2i(1, 2),
	Vector2i(0, 3)
]

func _ready():
	# Save each pawn’s starting cell
	for child in get_children():
		if child is Area2D and "current_cell" in child:
			initial_positions[child] = child.current_cell
			if child.is_in_group("Knight"):
				initial_knight_cells.append(child.current_cell)
			elif child.is_in_group("Rook"):
				initial_rook_cells.append(child.current_cell)
	$"../reset_L3".pressed.connect(_on_reset_button_pressed)

func _draw():
	# Optional: draw cell lines to debug grid mapping
	for x in range(COLS):
		for y in range(ROWS):
			var pos = Vector2(x * cell_width, y * cell_height)
			draw_rect(Rect2(pos, Vector2(cell_width, cell_height)), Color(1, 1, 1, 0.1), false)

func _on_reset_button_pressed():
	# Reset each pawn to starting cell
	for child in get_children():
		if child in initial_positions:
			child.current_cell = initial_positions[child]
			child.snap_to_cell(child.current_cell.x, child.current_cell.y)
			child.is_selected = false
			child.modulate = child.default_modulate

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
	
func check_win_condition():
	var knights_ok := true
	var rooks_ok := true

	# Check all pieces
	for child in get_children():
		if child is Area2D and "current_cell" in child:
			if child.is_in_group("Knight"):
				if not (child.current_cell in knight_destinations):
					knights_ok = false
			elif child.is_in_group("Rook"):
				if not (child.current_cell in rook_destinations):
					rooks_ok = false

	# Debug print
	print("Knights OK:", knights_ok, " | Rooks OK:", rooks_ok)

	# Win if ALL knights & rooks are in correct places
	if knights_ok and rooks_ok:
		
		$"../winpopup_L3".show()
		win_sfx.play()
		Gamemanger.unlock_level(level_number + 1)
		



 
#-----------------------------------------------------------
#
#extends Node2D
#@export var winpopup_L3: Control
#const COLS := 5
#const ROWS := 4
#
#var cell_width := 105
#var cell_height := 88
#var current_cell
#var initial_positions = {} 
#
#var pawns_at_destination := []
#
## NEW: Store Knight and Rook starting cells
#var initial_knight_cells: Array[Vector2i] = []
#var initial_rook_cells: Array[Vector2i] = []
#
## Example destination logic you had
#var destination_cells = [
	#Vector2i(3, 0),  
	#Vector2i(3, 1),  
	#Vector2i(4, 1),  
	#Vector2i(3, 2),
	#Vector2i(4, 2),
	#Vector2i(4, 3),
	#Vector2i(1, 0),  
	#Vector2i(0, 1),  
	#Vector2i(1, 1),  
	#Vector2i(0, 2),
	#Vector2i(1, 2),
	#Vector2i(0, 3)  
#]
#
#func _ready():
	## Save each pawn’s starting cell
	#for child in get_children():
		#if child is Area2D and "current_cell" in child:
			#initial_positions[child] = child.current_cell
#
			## NEW: Store starting positions separately
			#if child.is_in_group("Knight"):
				#initial_knight_cells.append(child.current_cell)
			#elif child.is_in_group("Rook"):
				#initial_rook_cells.append(child.current_cell)
#
	#$"../reset_L3".pressed.connect(_on_reset_button_pressed)
#
#
#func _draw():
	## Optional: draw grid lines
	#for x in range(COLS):
		#for y in range(ROWS):
			#var pos = Vector2(x * cell_width, y * cell_height)
			#draw_rect(Rect2(pos, Vector2(cell_width, cell_height)), Color(1, 1, 1, 0.1), false)
#
#
#func _on_reset_button_pressed():
	## Reset each pawn
	#for child in get_children():
		#if child in initial_positions:
			#child.current_cell = initial_positions[child]
			#child.snap_to_cell(child.current_cell.x, child.current_cell.y)
			#child.is_selected = false
			#child.modulate = child.default_modulate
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
#
#
#func check_pawn_destination(pawn: Area2D, cell: Vector2i):
	#if cell in destination_cells:
		#if not pawns_at_destination.has(pawn):
			#pawns_at_destination.append(pawn)
	#else:
		#if pawns_at_destination.has(pawn):
			#pawns_at_destination.erase(pawn)
#
	## Keep your existing 6-pawn popup check
	#if pawns_at_destination.size() >= 12:
		#$"../winpopup_L3".show()
#
#
## NEW: Check Knight ↔ Rook swap condition
#func check_win_condition():
	#var knight_cells: Array[Vector2i] = []
	#var rook_cells: Array[Vector2i] = []
#
	#for child in get_children():
		#if child is Area2D and "current_cell" in child:
			#if child.is_in_group("Knight"):
				#knight_cells.append(child.current_cell)
			#elif child.is_in_group("Rook"):
				#rook_cells.append(child.current_cell)
#
	## If all knights are in rook start positions AND vice versa → WIN
	#if _sets_equal(knight_cells, initial_rook_cells) and _sets_equal(rook_cells, initial_knight_cells):
		#$"../winpopup_L3".show()
#
#
## Helper: compare arrays ignoring order
#func _sets_equal(a: Array, b: Array) -> bool:
	#if a.size() != b.size():
		#return false
	#for item in a:
		#if not b.has(item):
			#return false
	#return true
