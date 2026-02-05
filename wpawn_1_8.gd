extends Area2D


@onready var boardlevel_2 := get_parent()
@onready var clicksfx: AudioStreamPlayer2D = $clicksfx
@onready var movesfx: AudioStreamPlayer2D = $movesfx
@onready var wrongmovesfx: AudioStreamPlayer2D = $wrongmovesfx

var current_cell := Vector2i(0, 4)
var is_selected := false
var highlight_color := Color(0, 0.5, 0.5, 1)
var default_modulate := Color(1, 1, 1, 1)

# Adjust placement inside the cell
var offset_x := -4
var offset_y := -20

func _ready():
	scale = Vector2(1, 1)
	snap_to_cell(current_cell.x, current_cell.y)

func snap_to_cell(col: int, row: int):
	const CELL_WIDTH = 80
	const CELL_HEIGHT = 70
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
		var target_cell = Vector2i(snapped.x / 80, snapped.y / 70)

		if is_selected:
			if is_pawn_move(current_cell, target_cell) \
			and not is_forbidden_cell(target_cell) \
			and boardlevel_2.is_cell_empty(target_cell):
				current_cell = target_cell
				snap_to_cell(target_cell.x, target_cell.y)
				is_selected = false
				movesfx.play()
				modulate = default_modulate
			else:
				is_selected = false
				wrongmovesfx.play()
				modulate = Color(0.4, 0, 0) # red flash
				await get_tree().create_timer(0.2).timeout
				modulate = default_modulate
		else:
			if get_rect().has_point(to_local(mouse_pos)):
				is_selected = true
				clicksfx.play()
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
	if cell.y == 0 and cell.x in [0, 1, 2, 3]:
		return true
	if cell.y == 1 and cell.x in [0, 1, 2, 3]:
		return true
	if cell.y == 5 and cell.x in [0, 1, 2]:
		return true
	return false
	
	# Pawn must not move into first row, cols 2–4
	if cell.y == 1 and cell.x in [0, 1, 2]:
		return true

	return false

func get_rect() -> Rect2:
	return Rect2(Vector2(-width()/2, -height()/2), Vector2(width(), height()))

func width() -> float:
	return 50

func height() -> float:
	return 80
