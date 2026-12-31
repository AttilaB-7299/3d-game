extends Control

# func _ready() -> void:
# 	pass
#
#
# func _process(delta: float) -> void:
# 	pass

func _on_play_button_pressed() -> void:
	if PlayerData.player_class != null && PlayerData.player_class != PlayerData.PlayerClass.NOTPICKED:
		get_tree().change_scene_to_file("res://Test/thisworld.tscn")
		print_debug("PLAYER CLASS IS "+ str(PlayerData.PlayerClass.keys()[PlayerData.player_class]))
	else:
		get_tree().change_scene_to_file("res://UI/Class/ClassPicker.tscn")
func _on_quit_button_pressed() -> void:
	PlayerData.save_settings()
	get_tree().quit()
