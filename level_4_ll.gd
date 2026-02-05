extends Control

@onready var popup_text = $PopupText
@onready var show_button = $ShowButton

func _ready():
	show_button.pressed.connect(_on_button_pressed)



func _on_button_pressed():
	# Make the text visible
	$ShowButton/popupsfx.play()
	popup_text.visible = true

	# Optional: animate or hide after 2 seconds
	popup_text.modulate = Color(1, 1, 1, 0) # transparent
	popup_text.visible = true
	popup_text.create_tween().tween_property(popup_text, "modulate:a", 1.0, 0.5)

	# Hide again after a delay
	await get_tree().create_timer(10.0).timeout
	popup_text.visible = false
