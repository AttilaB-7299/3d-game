extends Control


# Called when the node enters the scene tree for the first time.
#func _ready() -> void:
#	pass # Replace with function body.
#
#
## Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if PlayerData.player_class != null && PlayerData.player_class != PlayerData.PlayerClass.NOTPICKED:
		get_tree().change_scene_to_file("res://UI/Menu/MainMenu/main_menu.tscn")
	pass
	
func _on_tank_pressed() -> void:
	PlayerData.player_class = PlayerData.PlayerClass.TANK
	PlayerData.health_buff = 5.0
	PlayerData.damage_buff = 0.0
	PlayerData.spell_buff = 0.0
	PlayerData.stealth = 0.0
	PlayerData.save_settings()
func _on_rouge_pressed() -> void:
	PlayerData.player_class = PlayerData.PlayerClass.ROUGE
	PlayerData.damage_buff = 0.0
	PlayerData.spell_buff = 0.0
	PlayerData.stealth = 2.0
	PlayerData.health_buff = 0.0	
	PlayerData.save_settings()
func _on_warrior_pressed() -> void:
	PlayerData.player_class = PlayerData.PlayerClass.WARRIOR
	PlayerData.damage_buff = 6.0
	PlayerData.spell_buff = 0.0
	PlayerData.stealth = 0.0
	PlayerData.health_buff = 0.0
	PlayerData.save_settings()
func _on_mage_pressed() -> void:
	PlayerData.player_class = PlayerData.PlayerClass.MAGE
	PlayerData.spell_buff = 6.0
	PlayerData.damage_buff = 0.0
	PlayerData.stealth = 0.0
	PlayerData.health_buff = 0.0
	PlayerData.save_settings()
