extends Area2D

@onready var board := get_parent()
@onready var click_sfx: AudioStreamPlayer2D = $click_sfx
#@onready var move_sfx: AudioStreamPlayer2D = $move_sfx
@onready var wrongmove_sfx: AudioStreamPlayer2D = $wrongmove_sfx


var current_cell := Vector2i(0, 0)
var is_selected := false
var highlight_color := Color(1, 0, 1, 2)
var default_modulate := Color(1, 1, 1, 1)

# Adjust placement inside the cell
var offset_x := 1
var offset_y := -40

func _ready():
	scale = Vector2(1, 1)
	snap_to_cell(current_cell.x, current_cell.y)

func snap_to_cell(col: int, row: int):
	const CELL_WIDTH = 95
	const CELL_HEIGHT = 92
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
		var snapped = board.snap_to_grid(mouse_pos)
		var target_cell = Vector2i(snapped.x / 95, snapped.y / 92)

		if is_selected:
			# Must be valid rook move + clear path + target cell empty
			if is_queen_move(current_cell, target_cell) \
			and not is_forbidden_cell(target_cell) \
			and is_path_clear(current_cell, target_cell) \
			and board.is_cell_empty(target_cell):

				current_cell = target_cell
				snap_to_cell(target_cell.x, target_cell.y)
				is_selected = false
				#move_sfx.play()
				modulate = default_modulate
			else:
				# Wrong move
				is_selected = false
				wrongmove_sfx.play()
				modulate = Color(0.4, 0, 0) # red flash
				await get_tree().create_timer(0.2).timeout
				modulate = default_modulate
		else:
			if get_rect().has_point(to_local(mouse_pos)):
				is_selected = true
				click_sfx.play()
				modulate = highlight_color

func is_queen_move(from: Vector2i, to: Vector2i) -> bool:
	var dx = abs(to.x - from.x)
	var dy = abs(to.y - from.y)
	return (dx == 0 or dy == 0 or dx == dy) and from != to


# NEW: rook path blocking
func is_path_clear(from: Vector2i, to: Vector2i) -> bool:
	if from.x == to.x: # vertical move
		var step = sign(to.y - from.y)
		for y in range(from.y + step, to.y, step):
			if not board.is_cell_empty(Vector2i(from.x, y)):
				return false
	elif from.y == to.y: # horizontal move
		var step = sign(to.x - from.x)
		for x in range(from.x + step, to.x, step):
			if not board.is_cell_empty(Vector2i(x, from.y)):
				return false
	return true

func is_forbidden_cell(cell: Vector2i) -> bool:
	if cell.y == 0 and cell.x in [1, 2, 3]:
		return true
	if cell.y == 1 and cell.x in [0, 1, 2, 3]:
		return true
	if cell.y == 2 and cell.x in [0, 1, 2, 3]:
		return true
	if cell.y == 3 and cell.x in [0, 1, 2, 3]:
		return true
	if cell.y == 4 and cell.x in [0, 1, 2, 3]:
		return true
	return false

func get_rect() -> Rect2:
	return Rect2(Vector2(-width()/2, -height()/2), Vector2(width(), height()))

func width() -> float:
	return 80

func height() -> float:
	return 80


#extends Area2D
#
#var current_cell: Vector2i = Vector2i(0, 0)
## Adjust placement inside the cell
#var offset_x := 1
#var offset_y := -40
#
#func snap_to_cell(col: int, row: int):
	#const CELL_WIDTH = 95  # adjust to your grid
	#const CELL_HEIGHT = 92
	#position = Vector2(
		#col * CELL_WIDTH + CELL_WIDTH / 2,
		#row * CELL_HEIGHT + CELL_HEIGHT / 2
	#)
	#current_cell = Vector2i(col, row)
