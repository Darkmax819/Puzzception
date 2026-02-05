extends TextureButton

@export var level_number: int = 5   # set 1 for level1, 2 for level2, etc.


func _on_pressed() -> void:
	get_tree().change_scene_to_file("res://level_VI.tscn")



func _on_mouse_entered() -> void:
	$AudioStreamPlayer2D.play()


func _on_button_down() -> void:
	$AudioStreamPlayer2D2.play()
