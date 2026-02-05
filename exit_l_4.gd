extends TextureButton





func _on_pressed() -> void:
	get_tree().quit()


func _on_mouse_entered() -> void:
	$AudioStreamPlayer2D.play()



func _on_button_down() -> void:
	$AudioStreamPlayer2D2.play()
