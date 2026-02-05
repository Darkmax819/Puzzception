extends Node

const CELL_WIDTH = 130
const CELL_HEIGHT = 115

@onready var board := $"../Board"  # Adjust if Board node is elsewhere
@onready var pawns := board.get_children()  # All pawns are assumed to be children of the Board

var selected_pawn: Sprite2D = null

func _unhandled_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var click_position = get_viewport().get_mouse_position()

		if selected_pawn:
			var snapped = board.snap_to_grid(click_position)
			if not is_cell_occupied(snapped):
				selected_pawn.global_position = board.to_global(snapped)
			selected_pawn = null
		else:
			select_pawn(click_position)

func select_pawn(pos: Vector2):
	var space_state = get_viewport().get_world_2d().direct_space_state

	var query = PhysicsPointQueryParameters2D.new()
	query.position = pos
	query.collide_with_areas = false
	query.collide_with_bodies = true

	var result = space_state.intersect_point(query)

	if result.size() > 0:
		var clicked = result[0].collider
		if clicked.is_in_group("pawn"):
			selected_pawn = clicked

func is_cell_occupied(snapped: Vector2) -> bool:
	for pawn in pawns:
		if pawn.global_position.distance_to(board.to_global(snapped)) < 10:
			return true
	return false
