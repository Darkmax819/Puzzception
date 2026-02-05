extends Control

func _ready():
	Gamemanger.load_progress()
	for i in range(1, 9):
		var button = get_node("level_%dmenu" % i)
		if i <= Gamemanger.unlocked_levels:
			button.disabled = false
			button.modulate = Color(1, 1, 1)
		else:
			button.disabled = true
			button.modulate = Color(0.5, 0.5, 0.5)
		if button.has_node("Stars"):
			var stars = Gamemanger.level_stars.get(i, 0)
			var star_container = button.get_node("Stars")
			for j in range(3):
					var star_icon = star_container.get_child(j)
					star_icon.texture = load("res://ui/star_filled.png") if j < stars else load("res://ui/star_empty.png")
			

func _on_reset_button_pressed():
	Gamemanger.reset_progress()
	get_tree().reload_current_scene()  # refresh the menu UI


#------------------------------------------------------

#extends Control
#
#func _ready():
	#Gamemanger.load_progress()
	#for i in range(1, 8): # since you have 6 levels
		#var button = get_node("level_%dmenu" % i)
		#if i <= Gamemanger.unlocked_levels:
			#button.disabled = false
			#button.modulate = Color(1, 1, 1)  # unlocked
		#else:
			#button.disabled = true
			#button.modulate = Color(0.5, 0.5, 0.5)  # locked
#
		## Only if your buttons have a Stars container
		#if button.has_node("Stars"):
			#var stars = Gamemanger.get_stars(i)
			#var star_container = button.get_node("Stars")
			#for j in range(3):
				#var star_icon = star_container.get_child(j)
				#if j < stars:
					#star_icon.texture = load("res://ui/star_filled.png")
				#else:
					#star_icon.texture = load("res://ui/star_empty.png")
#
#func _on_reset_button_pressed():
	#Gamemanger.reset_progress()
	#get_tree().reload_current_scene()
