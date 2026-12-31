class_name ProjectileGlyph extends Glyph
@export var projectileRange: float
var direction: Vector3
@export var speed: float
var thrown: bool = false
var current_speed: float
@export var deceleration: float = 1.0
var move_direction: Vector3 = Vector3.ZERO
var start_position: Vector3 = Vector3.ZERO
var global_position: Vector3 = Vector3.ZERO

func do_glyph_effect_init():
	pass
func do_glyph_effect_process(delta: float):
	if thrown:
		_sendProjectile(delta)
	pass

func launch(dir: Vector3) -> void:
	move_direction = dir.normalized()
	current_speed = speed
	start_position = spell.global_position
	thrown = true

func _sendProjectile(delta: float) -> void:
	spell.global_position += move_direction * current_speed * delta
	current_speed = move_toward(current_speed, 0.0, deceleration * delta)

	if projectileRange > 0.0 and spell.global_position.distance_to(start_position) >= projectileRange:
		queue_free()
		return
	if current_speed <= 0.0:
		thrown = false
