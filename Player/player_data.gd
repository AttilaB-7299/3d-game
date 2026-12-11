extends Node

const SAVE_PATH := "user://player_data.cfg"

var first_person_camera: bool = false


func _ready() -> void:
	load_settings()


func set_first_person_camera(enabled: bool) -> void:
	first_person_camera = enabled
	save_settings()


func load_settings() -> void:
	var config := ConfigFile.new()
	var err := config.load(SAVE_PATH)
	if err != OK:
		return
	first_person_camera = config.get_value("camera", "first_person_camera", false)


func save_settings() -> void:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value("camera", "first_person_camera", first_person_camera)
	config.save(SAVE_PATH)
