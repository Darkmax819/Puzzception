extends TextureButton

func _on_pressed() -> void:
	get_tree().change_scene_to_file("res://level_III.tscn") # replace with actual level

func _on_button_down() -> void:
	$AudioStreamPlayer.play()

func _on_mouse_entered() -> void:
	$AudioStreamPlayer2.play()
