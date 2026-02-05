extends Area2D

@onready var boardlevel_2 := get_parent()
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D
@onready var audio_stream_player_2d_2: AudioStreamPlayer2D = $AudioStreamPlayer2D2


var current_cell := Vector2i(3, 3)
var is_selected := false
var highlight_color := Color(0, 0.8, 0, 1.5)
var default_modulate := Color(1, 1, 1, 1)

# Adjust placement inside the cell
var offset_x := -15
var offset_y := -30

var is_queen := false

func _ready():
	scale = Vector2(1, 1)
	snap_to_cell(current_cell.x, current_cell.y)

func snap_to_cell(col: int, row: int):
	const CELL_WIDTH = 117
	const CELL_HEIGHT = 107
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
		var target_cell = Vector2i(snapped.x / 117, snapped.y / 107)

		if is_selected:
			if is_pawn_move(current_cell, target_cell) \
			and not is_forbidden_cell(target_cell) \
			and boardlevel_2.is_cell_empty(target_cell):
				current_cell = target_cell
				check_promotion()
				#boardlevel_2.check_win_condition()
				snap_to_cell(target_cell.x, target_cell.y)
				is_selected = false
				audio_stream_player_2d_2.play()
				modulate = default_modulate
			else:
				is_selected = false
				
				modulate = Color(1, 0, 0) # red flash
				await get_tree().create_timer(0.2).timeout
				modulate = default_modulate
		else:
			if get_rect().has_point(to_local(mouse_pos)):
				is_selected = true
				audio_stream_player_2d.play()
				modulate = highlight_color

# Pawn can only move forward (1 step) OR capture diagonally (1 step left/right forward)
func is_pawn_move(from: Vector2i, to: Vector2i) -> bool:
	var dx = to.x - from.x
	var dy = to.y - from.y
	
	# Assuming pawn moves UP the board (decreasing y)
	# Forward move
	if dx == 0 and dy == -1:
		return true
	
	# Capture diagonally
	#if abs(dx) == 1 and dy == -1:
		#return true

	return false

func check_promotion():
	if current_cell in boardlevel_2.promotion_cells:
		# Free the current cell (so Queen can take it)
		current_cell = Vector2i(-1, -1)  

		# Hide this Pawn
		self.hide()
		set_process_input(false) # Disable selection/movement for this pawn
		$queenentry.play()
		# Show the Queen instead
		var queen = $"../queen_l4" 
		 # Make sure Queen node is sibling in scene tree
		queen.show()
		
		queen.current_cell = boardlevel_2.promotion_cells[0]  # Or = target_cell from move
		queen.snap_to_cell(queen.current_cell.x, queen.current_cell.y)

func reset_promotion():
	is_queen = false
	$".".visible = true
	$"../queen_l4".visible = false
	set_process_input(true)


func is_forbidden_cell(cell: Vector2i) -> bool:
	return cell.y == 3 and cell.x in [1, 2]

func get_rect() -> Rect2:
	return Rect2(Vector2(-width()/2, -height()/2), Vector2(width(), height()))

func width() -> float:
	return 70

func height() -> float:
	return 100
