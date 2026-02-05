extends TextureButton


func _on_pressed() -> void:
	Gamemanger.reset_progress()
	get_tree().reload_current_scene()  # refresh the menu UI


func _on_mouse_entered() -> void:
	$backsfx.play()


func _on_button_down() -> void:
	$backsfx2.play()
