
extends Area2D

@onready var board := get_parent()  # Board node is the parent
@onready var win_popup = get_tree().root.get_node("main/winpopup")
@onready var click_sfx: AudioStreamPlayer2D = $click_sfx
@onready var move_sfx: AudioStreamPlayer2D = $move_sfx
@onready var worngmove_sfx: AudioStreamPlayer2D = $worngmove_sfx
@onready var win_sfx_1: AudioStreamPlayer2D = $"../winpopup/win_sfx1"


var current_cell := Vector2i(0, 0)
var destination_cell: Vector2i = Vector2i(5, 2) # target cell
var is_selected := false
var highlight_color := Color(2, 2, 1, 1.5)  # yellowish highlight
var default_modulate := Color(1, 1, 1, 1)   # original color

# NEW: Adjust these values in the Inspector to shift pawn inside the cell
@export var offset_x: float = -10
@export var offset_y: float = -20.0
@export var level_number: int = 3
func _ready():
	scale = Vector2(0.8, 0.8)
	snap_to_cell(current_cell.x, current_cell.y)

func snap_to_cell(col: int, row: int):
	const CELL_WIDTH = 130
	const CELL_HEIGHT = 115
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
		var target_cell = Vector2i(snapped.x / 130, snapped.y / 115)

		if is_selected:
			# Try to move if valid and cell is empty
			if is_knight_move(current_cell, target_cell) \
			and not is_forbidden_cell(target_cell) \
			and board.is_cell_empty(target_cell):
				current_cell = target_cell
				snap_to_cell(current_cell.x, current_cell.y)
				check_win()
				click_sfx.play()
				is_selected = false
				modulate = default_modulate  # remove highlight
			else:
				is_selected = false
				worngmove_sfx.play()
				modulate = Color(1, 0, 0) # red flash
				await get_tree().create_timer(0.2).timeout
				modulate = default_modulate
				
		else:
			# Select only if clicking THIS pawn
			if get_rect().has_point(to_local(mouse_pos)):
				is_selected = true
				move_sfx.play()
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


func check_win():
	if current_cell == destination_cell:
		$"../winpopup".show()
		win_sfx_1.play()
		Gamemanger.unlock_level(level_number + 1)
		
