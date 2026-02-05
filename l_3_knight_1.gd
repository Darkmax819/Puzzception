	
extends Area2D

@onready var board := get_parent()  # Board node is the parent
#@onready var board_z__l_3: Node2D = $".."
@onready var click_l_3: AudioStreamPlayer = $click_l3
@onready var move_l_3: AudioStreamPlayer = $move_l3
@onready var wrongmove_l_3: AudioStreamPlayer = $wrongmove_l3

var current_cell := Vector2i(1, 0)
var is_selected := false
var highlight_color := Color(1.9, 0, 1.9, 1)  # yellowish highlight
var default_modulate := Color(1, 1, 1, 1)   # original color

# NEW: Adjust these values in the Inspector to shift pawn inside the cell
@export var offset_x: float = 1
@export var offset_y: float = -8

func _ready():
	scale = Vector2(0.9, 0.9)
	snap_to_cell(current_cell.x, current_cell.y)

func snap_to_cell(col: int, row: int):
	const CELL_WIDTH = 105
	const CELL_HEIGHT = 88
	
	position = Vector2(
		col * CELL_WIDTH + CELL_WIDTH / 2 + offset_x,
		row * CELL_HEIGHT + CELL_HEIGHT / 2 + offset_y
	)
	get_parent().check_win_condition()
	current_cell = Vector2i(col, row)
	update_layer() 
	
	
func update_layer():
	z_index = int(position.y)
func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse_pos = get_global_mouse_position()
		var snapped = board.snap_to_grid(mouse_pos)
		var target_cell = Vector2i(snapped.x / 105, snapped.y / 88)

		if is_selected:
			# Try to move if valid and cell is empty
			if is_knight_move(current_cell, target_cell) \
			and not is_forbidden_cell(target_cell) \
			and board.is_cell_empty(target_cell):
				current_cell = target_cell
				snap_to_cell(current_cell.x, current_cell.y)
				#board_z__l_3.check_pawn_destination(self, current_cell)
				board.check_win_condition()
				move_l_3.play()
				is_selected = false
				
				modulate = default_modulate  # remove highlight
			else:
				is_selected = false
				wrongmove_l_3.play()
				modulate = Color(1, 0, 1) # red flash
				await get_tree().create_timer(0.2).timeout
				modulate = default_modulate
		else:
			# Select only if clicking THIS pawn
			if get_rect().has_point(to_local(mouse_pos)):
				is_selected = true
				click_l_3.play()
				modulate = highlight_color

func is_knight_move(from: Vector2i, to: Vector2i) -> bool:
	var dx = abs(to.x - from.x)
	var dy = abs(to.y - from.y)
	return (dx == 2 and dy == 1) or (dx == 1 and dy == 2)



func is_forbidden_cell(cell: Vector2i) -> bool:
	if cell.y == 0 and cell.x in [0, 2, 4]:
		return true
	if cell.y == 3 and cell.x in [1, 2, 3]:
		return true
	if cell.y == 1 and cell.x in [2]:
		return true
	return false

func get_rect() -> Rect2:
	return Rect2(Vector2(-width()/2, -height()/2), Vector2(width(), height()))

func width() -> float:
	return 70  # Adjust according to your sprite size

func height() -> float:
	return 70 # Adjust according to your sprite size
