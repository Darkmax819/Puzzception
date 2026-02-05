extends Control


func _on_next_level():
	get_tree().change_scene_to_file("res://level_III.tscn")

func _on_retry():
	get_tree().reload_current_scene()
	
