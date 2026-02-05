

extends Area2D

@onready var board := get_parent()  # Board node is the parent
@onready var clicksfx: AudioStreamPlayer2D = $clicksfx
@onready var movestepsfx: AudioStreamPlayer2D = $movestepsfx
@onready var wrongmovesfx: AudioStreamPlayer2D = $wrongmovesfx
@onready var capturequeen: AudioStreamPlayer2D = $capturequeen
@onready var win_sfx: AudioStreamPlayer2D = $"../winpopup_7/win_sfx"

var current_cell := Vector2i(3, 0)
var is_selected := false
var highlight_color := Color(0.6, 0.6, 0, 1.5)  
var default_modulate := Color(1, 1, 1, 1)   

@export var offset_x: float = 13
@export var offset_y: float = -33
@export var level_number: int = 7

func _ready():
	scale = Vector2(0.9, 0.9)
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
			# Check if it's a knight move
			if is_knight_move(current_cell, target_cell) and not is_forbidden_cell(target_cell):
				var piece_at_target = get_piece_at_cell(target_cell)

				if piece_at_target == null and board.is_cell_empty(target_cell):
					# Normal move to empty cell
					current_cell = target_cell
					snap_to_cell(current_cell.x, current_cell.y)
					clicksfx.play()

				elif piece_at_target != null and piece_at_target.name == "queens":
					# ✅ Capturing the Queen
					current_cell = target_cell
					piece_at_target.queue_free()  # remove queen
					snap_to_cell(current_cell.x, current_cell.y)
					capturequeen.play()
					check_win()
					
					#clicksfx.play()

				else:
					# Invalid move
					play_wrong_move()
				
				is_selected = false
				modulate = default_modulate  

			else:
				play_wrong_move()
		else:
			# Select this pawn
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
	if cell.y == 0 and cell.x in [1, 2]:
		return true
	if cell.y == 1 and cell.x in [0, 1, 2]:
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

func check_win():
	# ✅ When knight captures queen
	$"../winpopup_7".show()
	win_sfx.play()
	Gamemanger.unlock_level(level_number + 1)
