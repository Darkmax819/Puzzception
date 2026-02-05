extends TextureButton



func _on_pressed() -> void:
	get_tree().change_scene_to_file("res://menu.tscn")


func _on_retry_l_3_pressed() -> void:
	get_tree().change_scene_to_file("res://level3.tscn")




func _on_mouse_entered() -> void:
	$AudioStreamPlayer2D.play()


func _on_button_down() -> void:
	$AudioStreamPlayer2D2.play()
