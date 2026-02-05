extends TextureButton
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $AudioStreamPlayer2D


func _on_pressed() -> void:
	get_tree().change_scene_to_file("res://menu.tscn")


func _on_button_down() -> void:
	$clicksfx.play()


func _on_mouse_entered() -> void:
	$hover.play()
