extends Area2D

@onready var boardlevel_2 := get_parent()
@onready var win_sfx: AudioStreamPlayer2D = $"../winpopup1/win_sfx"
@onready var click_sfx: AudioStreamPlayer2D = $click_sfx
@onready var move_sfx: AudioStreamPlayer2D = $move_sfx
@onready var worngmove_sfx: AudioStreamPlayer2D = $worngmove_sfx


var current_cell := Vector2i(0, 1)
var destination_cell: Vector2i = Vector2i(0, 0)
var is_selected := false
var highlight_color := Color(0, 0.8, 0, 1.5)
var default_modulate := Color(1, 1, 1, 1)

# Adjust placement inside the cell
var offset_x := -1
var offset_y := -45

func _ready():
	scale = Vector2(1, 1)
	snap_to_cell(current_cell.x, current_cell.y)

func snap_to_cell(col: int, row: int):
	const CELL_WIDTH = 158
	const CELL_HEIGHT = 154
	position = Vector2(
		col * CELL_WIDTH + CELL_WIDTH / 2 + offset_x,
		row * CELL_HEIGHT + CELL_HEIGHT / 2 + offset_y
	)
	update_layer()

func update_layer():
	z_index = int(position.y)

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse_pos = get_global_mouse_position()
		var snapped = boardlevel_2.snap_to_grid(mouse_pos)
		var target_cell = Vector2i(snapped.x / 158, snapped.y / 154)

		if is_selected:
			if is_pawn_move(current_cell, target_cell) \
			and not is_forbidden_cell(target_cell) \
			and boardlevel_2.is_cell_empty(target_cell):
				current_cell = target_cell
				snap_to_cell(target_cell.x, target_cell.y)
				check_win()
				is_selected = false
				click_sfx.play()
				modulate = default_modulate
			else:
				is_selected = false
				worngmove_sfx.play()
				modulate = Color(1, 0, 0) # red flash
				await get_tree().create_timer(0.2).timeout
				modulate = default_modulate
		else:
			if get_rect().has_point(to_local(mouse_pos)):
				is_selected = true
				move_sfx.play()
				modulate = highlight_color

# Pawn can only move forward (1 step) OR capture diagonally (1 step left/right forward)
func is_pawn_move(from: Vector2i, to: Vector2i) -> bool:
	var dx = to.x - from.x
	var dy = to.y - from.y
	
	# Assuming pawn moves UP the board (decreasing y)
	# Forward move
	if dx == 0 and dy == -1:
		return true
	
	## Capture diagonally
	#if abs(dx) == 1 and dy == -1:
		#return true

	return false

# Forbidden cells for pawn
func is_forbidden_cell(cell: Vector2i) -> bool:
	# Already forbidden cells (row 4, cols 0–2)
	if cell.y == 0 and cell.x in [1, 2, 3]:
		return true
	if cell.y == 1 and cell.x in [0, 1, 2, 3]:
		return true
	return false

func get_rect() -> Rect2:
	return Rect2(Vector2(-width()/2, -height()/2), Vector2(width(), height()))

func check_win():
	if current_cell == destination_cell:
		$"../winpopup1".show()
		win_sfx.play()

func width() -> float:
	return 100

func height() -> float:
	return 150
