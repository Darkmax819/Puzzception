

extends Area2D

@onready var board := get_parent()
@onready var clicksfx: AudioStreamPlayer2D = $clicksfx
@onready var movestepsfx: AudioStreamPlayer2D = $movestepsfx
@onready var wrongmovesfx: AudioStreamPlayer2D = $wrongmovesfx
@onready var capturesfx: AudioStreamPlayer2D = $capturesfx
@onready var win_sfx: AudioStreamPlayer2D = $"../winpop_8/win_sfx"

var current_cell := Vector2i(3, 5)
var is_selected := false
var highlight_color := Color(0.9, 0.8, 0, 1.5)
var default_modulate := Color(1, 1, 1, 1)

@export var offset_x: float = -4
@export var offset_y: float = -23
@export var level_number: int = 8

# --- Track captures ---
var captured_pawns := 0
const TOTAL_PAWNS := 4  # how many pawns must be captured to win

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
		var snapped = board.snap_to_grid(mouse_pos)
		var target_cell = Vector2i(snapped.x / 80, snapped.y / 70)

		if is_selected:
			if is_knight_move(current_cell, target_cell) and not is_forbidden_cell(target_cell):
				var piece_at_target = get_piece_at_cell(target_cell)

				if piece_at_target == null and board.is_cell_empty(target_cell):
					# --- Move normally ---
					current_cell = target_cell
					snap_to_cell(current_cell.x, current_cell.y)
					clicksfx.play()

				elif piece_at_target != null and is_target_pawn(piece_at_target):
					board.mark_pawn_captured(piece_at_target.name)
					piece_at_target.queue_free()
					current_cell = target_cell
					piece_at_target.queue_free()
					captured_pawns += 1
					snap_to_cell(current_cell.x, current_cell.y)
					clicksfx.play()
					capturesfx.play()
					check_win()

				else:
					play_wrong_move()
				
				is_selected = false
				modulate = default_modulate
			else:
				play_wrong_move()
		else:
			# Select this knight
			if get_rect().has_point(to_local(mouse_pos)):
				is_selected = true
				movestepsfx.play()
				modulate = highlight_color

func play_wrong_move():
	is_selected = false
	wrongmovesfx.play()
	modulate = Color(0.4, 0, 0)
	await get_tree().create_timer(0.2).timeout
	modulate = default_modulate

func is_knight_move(from: Vector2i, to: Vector2i) -> bool:
	var dx = abs(to.x - from.x)
	var dy = abs(to.y - from.y)
	return (dx == 2 and dy == 1) or (dx == 1 and dy == 2)

func is_forbidden_cell(cell: Vector2i) -> bool:
	if cell.y == 1 and cell.x in [0, 1, 2, 3]:
		return true
	if cell.y == 5 and cell.x in [0, 1, 2]:
		return true
	return false

func get_rect() -> Rect2:
	return Rect2(Vector2(-width()/2, -height()/2), Vector2(width(), height()))

func width() -> float:
	return 70

func height() -> float:
	return 110

func get_piece_at_cell(cell: Vector2i) -> Area2D:
	for child in board.get_children():
		if child is Area2D and "current_cell" in child and child.current_cell == cell:
			return child
	return null

# --- Check if target is one of the pawns the knight can capture ---
func is_target_pawn(piece: Area2D) -> bool:
	# You can name your pawn nodes like "pawn1", "pawn2", etc.
	return piece.name.begins_with("pawn")

# 💥 Flash + sound before removing the pawn
func capture_pawn(pawn: Area2D) -> void:
	if capturesfx:
		capturesfx.play()
	
	# Flash red for 0.2s before removal
	pawn.modulate = Color(1, 0, 0)
	await get_tree().create_timer(0.2).timeout
	pawn.queue_free()
	
# --- Trigger win after capturing all pawns ---
func check_win():
	if captured_pawns >= TOTAL_PAWNS:
		$"../winpop_8".show()
		win_sfx.play()
		Gamemanger.unlock_level(level_number + 1)
