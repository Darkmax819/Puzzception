extends AudioStreamPlayer2D
@onready var winpopsfx: AudioStreamPlayer2D = $"."



func _on_draw() -> void:
	winpopsfx.play()
