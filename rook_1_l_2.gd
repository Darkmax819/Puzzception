
extends Area2D

@onready var boardlevel_2 := get_parent()
@onready var wrongmovesfx: AudioStreamPlayer2D = $wrongmovesfx
@onready var movestepsfx: AudioStreamPlayer2D = $movestepsfx
@onready var clicksfx: AudioStreamPlayer2D = $clicksfx
@onready var win_sfx: AudioStreamPlayer2D = $"../../winpopl2/win_sfx"

@export var level_number: int = 5
var current_cell := Vector2i(0, 0)
var is_selected := false
var highlight_color := Color(2, 0.8, 0, 1.5)
var default_modulate := Color(1, 1, 1, 1)
var destination_cell: Vector2i = Vector2i(3, 4)

# Adjust placement inside the cell
var offset_x := -4
var offset_y := -13

func _ready():
	scale = Vector2(0.9, 1)
	snap_to_cell(current_cell.x, current_cell.y)

func snap_to_cell(col: int, row: int):
	const CELL_WIDTH = 114
	const CELL_HEIGHT = 80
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
		var target_cell = Vector2i(snapped.x / 114, snapped.y / 80)

		if is_selected:
			# rook: straight line, not forbidden, path clear, target empty
			if is_rook_move(current_cell, target_cell) \
			and not is_forbidden_cell(target_cell) \
			and is_path_clear(current_cell, target_cell) \
			and boardlevel_2.is_cell_empty(target_cell):

				current_cell = target_cell
				snap_to_cell(target_cell.x, target_cell.y)
				check_win()
				is_selected = false
				movestepsfx.play()
				modulate = default_modulate
			else:
				is_selected = false
				wrongmovesfx.play()
				modulate = Color(1, 0, 0) # red flash
				await get_tree().create_timer(0.2).timeout
				modulate = default_modulate
		else:
			if get_rect().has_point(to_local(mouse_pos)):
				is_selected = true
				clicksfx.play()
				modulate = highlight_color

func is_rook_move(from: Vector2i, to: Vector2i) -> bool:
	return (from.x == to.x or from.y == to.y) and from != to

# NEW: rook cannot jump over other pawns
func is_path_clear(from: Vector2i, to: Vector2i) -> bool:
	if from.x == to.x:  # vertical move
		var step = sign(to.y - from.y)
		for y in range(from.y + step, to.y, step):
			if not boardlevel_2.is_cell_empty(Vector2i(from.x, y)):
				return false
	elif from.y == to.y:  # horizontal move
		var step = sign(to.x - from.x)
		for x in range(from.x + step, to.x, step):
			if not boardlevel_2.is_cell_empty(Vector2i(x, from.y)):
				return false
	return true

func is_forbidden_cell(cell: Vector2i) -> bool:
	# Existing restriction: 5th row (y=4), columns 0,1,2
	if cell.y == 4 and cell.x in [0, 1, 2]:
		return true
	# New restriction: 1st row (y=0), columns 1,2,3
	if cell.y == 0 and cell.x in [1, 2, 3]:
		return true
	return false

func check_win():
	if current_cell == destination_cell:
		$"../../winpopl2".show()
		win_sfx.play()
		Gamemanger.unlock_level(level_number + 1)

func get_rect() -> Rect2:
	return Rect2(Vector2(-width()/2, -height()/2), Vector2(width(), height()))

func width() -> float:
	return 70

func height() -> float:
	return 100
