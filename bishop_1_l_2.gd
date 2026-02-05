#extends Area2D
#
#@onready var board := get_parent()  # Board node is the parent
#@onready var clicksfx: AudioStreamPlayer2D = $clicksfx
#@onready var movesfx: AudioStreamPlayer2D = $movesfx
#@onready var wrongmovesfx: AudioStreamPlayer2D = $wrongmovesfx
#
#var current_cell := Vector2i(0, 1)
#var is_selected := false
#var highlight_color := Color(1.5, 0.8, 0, 1.5) # green color
#var default_modulate := Color(1, 1, 1, 1)   # normal color
#
## Adjustable offsets for pawn's position inside the cell
#var offset_x := -10
#var offset_y := -8
#
#func _ready():
	#scale = Vector2(1, 1)
	#snap_to_cell(current_cell.x, current_cell.y)
#
#func snap_to_cell(col: int, row: int):
	#const CELL_WIDTH = 114
	#const CELL_HEIGHT = 80
	#position = Vector2(
		#col * CELL_WIDTH + CELL_WIDTH / 2 + offset_x,
		#row * CELL_HEIGHT + CELL_HEIGHT / 2 + offset_y
	#)
	#update_layer()
#
#func update_layer():
	#z_index = int(position.y)
#func _input(event):
	#if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		#var mouse_pos = get_global_mouse_position()
		#var snapped = board.snap_to_grid(mouse_pos)
		#var target_cell = Vector2i(snapped.x / 114, snapped.y / 80)
#
		#if is_selected:
			## Bishop movement check
			#if is_bishop_move(current_cell, target_cell) \
			#and not is_forbidden_cell(target_cell) \
			#and board.is_cell_empty(target_cell):
				#current_cell = target_cell
				#snap_to_cell(target_cell.x, target_cell.y)
				#is_selected = false
				#movesfx.play()
				#modulate = default_modulate
			#else:
				#is_selected = false
				#wrongmovesfx.play()
				#modulate = Color(1, 0, 0) # red flash
				#await get_tree().create_timer(0.2).timeout
				#modulate = default_modulate
		#else:
			#if get_rect().has_point(to_local(mouse_pos)):
				#is_selected = true
				#clicksfx.play()
				#modulate = highlight_color
#
#func is_bishop_move(from: Vector2i, to: Vector2i) -> bool:
	#var dx = abs(to.x - from.x)
	#var dy = abs(to.y - from.y)
	#return dx == dy and dx > 0  # move along diagonals
#
#func is_forbidden_cell(cell: Vector2i) -> bool:
	## Existing restriction: 5th row (y=4), columns 0,1,2
	#if cell.y == 4 and cell.x in [0, 1, 2]:
		#return true
	#
	## New restriction: 1st row (y=0), columns 2,3,4
	#if cell.y == 0 and cell.x in [1, 2, 3]:
		#return true
#
	#return false
#
#
#func get_rect() -> Rect2:
	#return Rect2(Vector2(-width()/2, -height()/2), Vector2(width(), height()))
#
#func width() -> float:
	#return 70
#
#func height() -> float:
	#return 100
	#
#-----------------------------------------------------------------------------------------------------

extends Area2D

@onready var board := get_parent()  # Board node is the parent
@onready var clicksfx: AudioStreamPlayer2D = $clicksfx
@onready var movesfx: AudioStreamPlayer2D = $movesfx
@onready var wrongmovesfx: AudioStreamPlayer2D = $wrongmovesfx

var current_cell := Vector2i(0, 1)
var is_selected := false
var highlight_color := Color(1.5, 0.8, 0, 1.5) # green color
var default_modulate := Color(1, 1, 1, 1)   # normal color

# Adjustable offsets for pawn's position inside the cell
var offset_x := -10
var offset_y := -8

func _ready():
	scale = Vector2(1, 1)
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
		var snapped = board.snap_to_grid(mouse_pos)
		var target_cell = Vector2i(snapped.x / 114, snapped.y / 80)

		if is_selected:
			# Bishop movement check with path blocking
			if is_bishop_move(current_cell, target_cell) \
			and not is_forbidden_cell(target_cell) \
			and is_path_clear(current_cell, target_cell) \
			and board.is_cell_empty(target_cell):
				current_cell = target_cell
				snap_to_cell(target_cell.x, target_cell.y)
				is_selected = false
				movesfx.play()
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

func is_bishop_move(from: Vector2i, to: Vector2i) -> bool:
	var dx = abs(to.x - from.x)
	var dy = abs(to.y - from.y)
	return dx == dy and dx > 0  # move along diagonals

# NEW: bishop cannot jump over pawns
func is_path_clear(from: Vector2i, to: Vector2i) -> bool:
	var dx = sign(to.x - from.x)
	var dy = sign(to.y - from.y)

	# Step diagonally until reaching target
	var x = from.x + dx
	var y = from.y + dy
	while x != to.x and y != to.y:
		if not board.is_cell_empty(Vector2i(x, y)):
			return false
		x += dx
		y += dy
	return true

func is_forbidden_cell(cell: Vector2i) -> bool:
	# Restriction: 5th row (y=4), columns 0,1,2
	if cell.y == 4 and cell.x in [0, 1, 2]:
		return true
	# Restriction: 1st row (y=0), columns 1,2,3
	if cell.y == 0 and cell.x in [1, 2, 3]:
		return true
	return false

func get_rect() -> Rect2:
	return Rect2(Vector2(-width()/2, -height()/2), Vector2(width(), height()))

func width() -> float:
	return 70

func height() -> float:
	return 100
