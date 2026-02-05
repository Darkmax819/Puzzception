extends TextureButton



func _on_pressed() -> void:
	get_tree().reload_current_scene()



func _on_mouse_entered() -> void:
	$AudioStreamPlayer.play()



func _on_button_down() -> void:
	$AudioStreamPlayer2.play()
