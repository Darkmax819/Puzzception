#
#
#extends Area2D
#
#@onready var board := get_parent()
#@onready var click_sfx: AudioStreamPlayer = $click_sfx
#@onready var move_sfx_l_3: AudioStreamPlayer = $move_sfxL3
#@onready var wrongmove_l_3: AudioStreamPlayer = $wrongmove_l3
#
##@onready var board_z__l_3: Node2D = $".."
#var current_cell := Vector2i(4, 3)
#var is_selected := false
#var highlight_color := Color(1.9, 0, 1.9, 1)
#var default_modulate := Color(1, 1, 1, 1)
#
## Adjust placement inside the cell
#var offset_x := -9
#var offset_y := -18
#
#func _ready():
	#scale = Vector2(0.9, 1)
	#snap_to_cell(current_cell.x, current_cell.y)
#
#func snap_to_cell(col: int, row: int):
	#const CELL_WIDTH = 105
	#const CELL_HEIGHT = 88
	#position = Vector2(
		#col * CELL_WIDTH + CELL_WIDTH / 2 + offset_x,
		#row * CELL_HEIGHT + CELL_HEIGHT / 2 + offset_y
	#)
	#current_cell = Vector2i(col, row)
	#update_layer()
#
#func update_layer():
	#z_index = int(position.y)
#func _input(event):
	#if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		#var mouse_pos = get_global_mouse_position()
		#var snapped = board.snap_to_grid(mouse_pos)
		#var target_cell = Vector2i(snapped.x / 105, snapped.y / 88)
#
		#if is_selected:
			#if is_rook_move(current_cell, target_cell) \
			#and not is_forbidden_cell(target_cell) \
			#and board.is_cell_empty(target_cell):
				#current_cell = target_cell
				#snap_to_cell(target_cell.x, target_cell.y)
				##board_z__l_3.check_pawn_destination(self, current_cell)
				#board.check_win_condition()
				#is_selected = false
				#move_sfx_l_3.play()
				#modulate = default_modulate
			#else:
				#is_selected = false
				#wrongmove_l_3.play()
				#modulate = Color(1, 0, 1) # red flash
				#await get_tree().create_timer(0.2).timeout
				#modulate = default_modulate
		#else:
			#if get_rect().has_point(to_local(mouse_pos)):
				#is_selected = true
				#click_sfx.play()
				#modulate = highlight_color
#
#func is_rook_move(from: Vector2i, to: Vector2i) -> bool:
	#return (from.x == to.x or from.y == to.y) and from != to
#
#func is_forbidden_cell(cell: Vector2i) -> bool:
	#if cell.y == 0 and cell.x in [0, 2, 4]:
		#return true
	#if cell.y == 3 and cell.x in [1, 2, 3]:
		#return true
	#if cell.y == 1 and cell.x in [2]:
		#return true
	#return false
#
#func get_rect() -> Rect2:
	#return Rect2(Vector2(-width()/2, -height()/2), Vector2(width(), height()))
#
#func width() -> float:
	#return 80
#
#func height() -> float:
	#return 80
#
#
#---------------------------------------------------------------------------------


extends Area2D

@onready var board := get_parent()
@onready var click_sfx: AudioStreamPlayer = $click_sfx
@onready var move_sfx_l_3: AudioStreamPlayer = $move_sfxL3
@onready var wrongmove_l_3: AudioStreamPlayer = $wrongmove_l3

var current_cell := Vector2i(4, 3)
var is_selected := false
var highlight_color := Color(1.9, 0, 1.9, 1)
var default_modulate := Color(1, 1, 1, 1)

# Adjust placement inside the cell
var offset_x := -9
var offset_y := -18

func _ready():
	scale = Vector2(0.9, 1)
	snap_to_cell(current_cell.x, current_cell.y)

func snap_to_cell(col: int, row: int):
	const CELL_WIDTH = 105
	const CELL_HEIGHT = 88
	position = Vector2(
		col * CELL_WIDTH + CELL_WIDTH / 2 + offset_x,
		row * CELL_HEIGHT + CELL_HEIGHT / 2 + offset_y
	)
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
			if is_rook_move(current_cell, target_cell) \
			and not is_forbidden_cell(target_cell) \
			and path_is_clear(current_cell, target_cell) \
			and board.is_cell_empty(target_cell):
				# ✅ valid move
				current_cell = target_cell
				snap_to_cell(target_cell.x, target_cell.y)
				board.check_win_condition()
				is_selected = false
				move_sfx_l_3.play()
				modulate = default_modulate
			else:
				# ❌ invalid move
				is_selected = false
				wrongmove_l_3.play()
				modulate = Color(1, 0, 1) # red flash
				await get_tree().create_timer(0.2).timeout
				modulate = default_modulate
		else:
			if get_rect().has_point(to_local(mouse_pos)):
				is_selected = true
				click_sfx.play()
				modulate = highlight_color

# -----------------------------
# Rook can only move in straight lines
func is_rook_move(from: Vector2i, to: Vector2i) -> bool:
	return (from.x == to.x or from.y == to.y) and from != to

# -----------------------------
# Prevent jumping over other pawns
func path_is_clear(from: Vector2i, to: Vector2i) -> bool:
	if from.x == to.x: # vertical move
		var step = (to.y - from.y) / abs(to.y - from.y)
		for y in range(from.y + step, to.y, step):
			if not board.is_cell_empty(Vector2i(from.x, y)):
				return false
	elif from.y == to.y: # horizontal move
		var step = (to.x - from.x) / abs(to.x - from.x)
		for x in range(from.x + step, to.x, step):
			if not board.is_cell_empty(Vector2i(x, from.y)):
				return false
	return true

# -----------------------------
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
	return 80

func height() -> float:
	return 80
