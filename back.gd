extends TextureButton

func _on_pressed() -> void:
	get_tree().change_scene_to_file("res://menu.tscn")



func _on_mouse_entered() -> void:
	$backsfx.play()


func _on_button_down() -> void:
	$backsfx2.play()
