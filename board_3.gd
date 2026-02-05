extends Sprite2D

var  CELL_WIDTH
var  CELL_HEIGHT
func to_grid(pos: Vector2) -> Vector2i:
	return Vector2i(pos.x / CELL_WIDTH, pos.y / CELL_HEIGHT)

func to_pixel(grid_pos: Vector2i) -> Vector2:
	return Vector2(grid_pos.x * CELL_WIDTH, grid_pos.y * CELL_HEIGHT)
