extends Node2D


#const TILE_SIZE = Vector2(142, 115)
const GRID_COLS = 6
const GRID_ROWS = 3
const CELL_WIDTH = 135
const CELL_HEIGHT = 120
const ORIGIN = Vector2(0, 0)  # top-left of board image

func _draw():
	for x in range(GRID_COLS + 1):
		var from = ORIGIN + Vector2(x * CELL_WIDTH, 0)
		var to = ORIGIN + Vector2(x * CELL_WIDTH, GRID_ROWS * CELL_HEIGHT)
		draw_line(from, to, Color(1, 1, 1), 2)

	for y in range(GRID_ROWS + 1):
		var from = ORIGIN + Vector2(0, y * CELL_HEIGHT)
		var to = ORIGIN + Vector2(GRID_COLS * CELL_WIDTH, y * CELL_HEIGHT)
		draw_line(from, to, Color(1, 1, 1), 2)
