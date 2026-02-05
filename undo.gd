extends TextureButton


func _on_pressed() -> void:
	$"../Board".undo_last_move()
