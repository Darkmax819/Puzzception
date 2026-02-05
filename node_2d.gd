#extends Node2D
#
###extends Sprite2D
###
###func _ready():
	#### Scale the knight down slightly so it fits better in the grid cell
	###scale = Vector2(0.9, 0.9)
###
	##### Optional: snap to a cell at the start (e.g., column 5, row 2)
	###snap_to_cell(0.9, 0.9)
###
###func snap_to_cell(col: int, row: int):
	###const CELL_WIDTH = 100
	###const CELL_HEIGHT = 100
	###position = Vector2(
		###col * CELL_WIDTH + CELL_WIDTH / 2,
		###row * CELL_HEIGHT + CELL_HEIGHT / 2
	###)
###
###@onready var board := get_parent()  # assumes Board is the parent node
###func _input(event):
	###if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		###var target = board.snap_to_grid(get_global_mouse_position())
		###global_position = board.to_global(target)
##
###extends Sprite2D
###
###func _ready():
	#### Scale the knight down slightly so it fits better in the grid cell
	###scale = Vector2(0.9, 0.9)
###
	##### Optional: snap to a cell at the start (e.g., column 5, row 2)
	###snap_to_cell(0.9, 0.9)
###
###func snap_to_cell(col: int, row: int):
	###const CELL_WIDTH = 100
	###const CELL_HEIGHT = 100
	###position = Vector2(
		###col * CELL_WIDTH + CELL_WIDTH / 2,
		###row * CELL_HEIGHT + CELL_HEIGHT / 2
	###)
###
###@onready var board := get_parent()  # assumes Board is the parent node
###var current_cell := Vector2(0, 0)
###
###func _input(event):
	###if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		###var snapped = board.snap_to_grid(get_global_mouse_position())
		###var target_cell = Vector2i(snapped.x / 100, snapped.y / 100)
		###if is_knight_move(current_cell, target_cell):
			###global_position = board.to_global(snapped)
			###current_cell = target_cell
###
###func is_knight_move(from: Vector2, to: Vector2) -> bool:
	###var dx = abs(to.x - from.x)
	###var dy = abs(to.y - from.y)
	###return (dx == 2 and dy == 1) or (dx == 1 and dy == 2)
	###
	###
##
#extends Node2D
#
#func _ready():
	## Scale the knight down slightly so it fits better in the grid cell
	#scale = Vector2(0.8, 0.8)
#
	## Optional: snap to a cell at the start (e.g., column 5, row 2)
	##snap_to_cell(0.9, 0.9)
#
#func snap_to_cell(col: int, row: int):
	#const CELL_WIDTH = 125
	#const CELL_HEIGHT = 100
	#position = Vector2(
		#col * CELL_WIDTH + CELL_WIDTH / 2,
		#row * CELL_HEIGHT + CELL_HEIGHT / 2
	#)
#
#@onready var board := get_parent()  # assumes Board is the parent node
#var current_cell := Vector2(0, 0)
#
#func _input(event):
	#if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		#var snapped = board.snap_to_grid(get_global_mouse_position())
		#var target_cell = Vector2i(snapped.x / 125, snapped.y / 100)
		#
		#if is_knight_move(current_cell, target_cell) and not is_forbidden_cell(target_cell):
			#global_position = board.to_global(snapped)
			#current_cell = target_cell
#
#func is_knight_move(from: Vector2, to: Vector2) -> bool:
	#var dx = abs(to.x - from.x)
	#var dy = abs(to.y - from.y)
	#return (dx == 2 and dy == 1) or (dx == 1 and dy == 2)
#
#func is_forbidden_cell(cell: Vector2i) -> bool:
	## Block 3rd row (index 2), columns 0–3
	#return cell.y == 2 and cell.x in [0, 1, 2, 3]
#
	#
##extends Sprite2D
##
##const CELL_WIDTH = 125
##const CELL_HEIGHT = 100
##
##@onready var board := get_parent()  # Assumes Board is the parent node
##var current_cell := Vector2(0, 0)
##
##func _ready():
	##scale = Vector2(0.8, 0.8)
##
##func snap_to_cell(col: int, row: int):
	##position = Vector2(
		##col * CELL_WIDTH + CELL_WIDTH / 2,
		##row * CELL_HEIGHT + CELL_HEIGHT / 2
	##)
##
##func _input(event):
	##if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		##if get_rect().has_point(to_local(event.position)):
			##var snapped = board.snap_to_grid(get_global_mouse_position())
			##var target_cell = Vector2i(snapped.x / CELL_WIDTH, snapped.y / CELL_HEIGHT)
##
			##if is_knight_move(current_cell, target_cell) and not is_forbidden_cell(target_cell) and not is_cell_blocked(target_cell):
				##global_position = board.to_global(snapped)
				##current_cell = target_cell
##
##func is_knight_move(from: Vector2, to: Vector2) -> bool:
	##var dx = abs(to.x - from.x)
	##var dy = abs(to.y - from.y)
	##return (dx == 2 and dy == 1) or (dx == 1 and dy == 2)
##
##func is_forbidden_cell(cell: Vector2i) -> bool:
	### Block 3rd row (index 2), columns 0–3
	##return cell.y == 2 and cell.x in [0, 1, 2, 3]
##
##func is_cell_blocked(cell: Vector2i) -> bool:
	##var cell_center = Vector2(
		##cell.x * CELL_WIDTH + CELL_WIDTH / 2,
		##cell.y * CELL_HEIGHT + CELL_HEIGHT / 2
	##)
	##var space_state = get_world_2d().direct_space_state
	##var result = space_state.intersect_point(cell_center, 1, [self], collision_mask = 1)
	##return result.size() > 0
