extends Sprite2D


@onready var board := get_parent()  # Board node is the parent
var current_cell := Vector2i(3, 1)
var is_selected := false
var highlight_color := Color(0, 0.8, 0, 1.5)  # yellowish highlight
var default_modulate := Color(1, 1, 1, 1)   # original color

# NEW: Adjust these values in the Inspector to shift pawn inside the cell
@export var offset_x: float = -10
@export var offset_y: float = -10

func _ready():
	scale = Vector2(0.9, 0.9)
	snap_to_cell(current_cell.x, current_cell.y)

func snap_to_cell(col: int, row: int):
	const CELL_WIDTH = 130
	const CELL_HEIGHT = 115
	position = Vector2(
		col * CELL_WIDTH + CELL_WIDTH / 2 + offset_x,
		row * CELL_HEIGHT + CELL_HEIGHT / 2 + offset_y
	)

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse_pos = get_global_mouse_position()
		var snapped = board.snap_to_grid(mouse_pos)
		var target_cell = Vector2i(snapped.x / 130, snapped.y / 115)

		if is_selected:
			# Try to move if valid and cell is empty
			if is_knight_move(current_cell, target_cell) \
			and not is_forbidden_cell(target_cell) \
			and board.is_cell_empty(target_cell):
				current_cell = target_cell
				snap_to_cell(current_cell.x, current_cell.y)
				is_selected = false
				modulate = default_modulate  # remove highlight
			else:
				is_selected = false
				modulate = default_modulate
		else:
			# Select only if clicking THIS pawn
			if get_rect().has_point(to_local(mouse_pos)):
				is_selected = true
				modulate = highlight_color

func is_knight_move(from: Vector2i, to: Vector2i) -> bool:
	var dx = abs(to.x - from.x)
	var dy = abs(to.y - from.y)
	return (dx == 2 and dy == 1) or (dx == 1 and dy == 2)

func is_forbidden_cell(cell: Vector2i) -> bool:
	return cell.y == 2 and cell.x in [0, 1, 2, 3]

func get_rect() -> Rect2:
	return Rect2(Vector2(-width()/2, -height()/2), Vector2(width(), height()))

func width() -> float:
	return 70  # Adjust according to your sprite size

func height() -> float:
	return 150 # Adjust according to your sprite size
