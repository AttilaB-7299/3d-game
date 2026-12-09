class_name DamageZone
extends Area3D

@export var damage: float #= 3.0
@export var attack_cooldown: float = 0.0

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)

func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		return

	if body is Enemy:
		var enemy := body as Enemy
		enemy.deal_damage(damage)

func _on_area_entered(area: Area3D) -> void:
	pass
	#if area.get_parent() and area.get_parent() is Player:
		#return
#
	#if area is HitBoxComponent:
		#area.deal_damage(damage)
