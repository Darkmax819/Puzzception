extends Sprite2D

# Constants based on your board layout
const TILE_SIZE = Vector2(128, 128)
const BOARD_ORIGIN = Vector2(100, 100)  # adjust to match your board's top-left pixel

func move_rook_to_tile(tile_coords: Vector2):
	# tile_coords: Vector2(x, y) like (3, 4) for row 3, column 4
	var target_position = BOARD_ORIGIN + (tile_coords * TILE_SIZE)
	$Rook.position = target_position

func _ready():
	var rook = get_node("Rook")  # or use full path like "Board/Rook"
	if rook:
		rook.move_rook_to_tile(Vector2(3, 2))
