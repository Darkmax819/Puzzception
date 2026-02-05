extends Control
func _on_next_level_pressed():
	get_tree().change_scene_to_file("res://NextLevel.tscn") # replace with actual level

func _on_retry_pressed():
	get_tree().reload_current_scene()

func _on_exit_pressed():
	get_tree().quit()
