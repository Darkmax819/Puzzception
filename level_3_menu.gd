extends TextureButton

@export var level_number: int = 1  


func _on_pressed() -> void:
	get_tree().change_scene_to_file("res://level_III.tscn")



func _on_mouse_entered() -> void:
	$AudioStreamPlayer2D.play()



func _on_button_down() -> void:
	$AudioStreamPlayer2D2.play()
