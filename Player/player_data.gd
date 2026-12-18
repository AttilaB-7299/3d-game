extends Node

const SAVE_PATH := "user://player_data.cfg"

var first_person_camera: bool = false


func _ready() -> void:
	load_settings()


func set_first_person_camera(enabled: bool) -> void:
	first_person_camera = enabled
	save_settings()
enum PlayerClass{
	MAGE,
	WARRIOR,
	ROUGE,
	TANK,
	NOTPICKED
}
var base_melee: float = 5.0
var spell_buff: float = 0.0
var damage_buff: float = 0.0
var melee_damage: float = 0.0
var player_class: PlayerClass = PlayerClass.NOTPICKED
#stealth effects enemy sight radius 
var stealth: float = 0.0
var health_buff: float = 0.0
func load_settings() -> void:
	var config := ConfigFile.new()
	var err := config.load(SAVE_PATH)
	if err != OK:
		return
	first_person_camera = config.get_value("camera", "first_person_camera", false)
	player_class = PlayerClass.NOTPICKED#config.get_value("player", "player_class", PlayerClass.NOTPICKED)
	melee_damage = base_melee + config.get_value("melee", "buff", 0)
	spell_buff = config.get_value("spells", "buff", 0)
	health_buff = config.get_value("health", "buff", 0)

func save_settings() -> void:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value("camera", "first_person_camera", first_person_camera)
	config.set_value("player", "player_class", player_class)
	config.set_value("spells", "buff", spell_buff)
	config.set_value("melee", "buff", damage_buff)
	config.set_value("health", "buff", health_buff)
	config.save(SAVE_PATH)
