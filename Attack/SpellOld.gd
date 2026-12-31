@abstract
class_name SpellOld extends Node3D 

var damage: float
var size: float
var element: String
var form: String
var projectileRange: float
var isAOE: bool
var direction: Vector3
var camera_basis: Basis
var speed: float
var thrown: bool = false
var current_speed: float
@export var velocity := 0
var deceleration: float
var move_direction: Vector3 = Vector3.ZERO
var start_position: Vector3 = Vector3.ZERO
var life_span: float
var timer: Timer



func launch(dir: Vector3) -> void:
	move_direction = dir.normalized()
	current_speed = speed
	start_position = global_position
	thrown = true

func _sendProjectile(delta: float) -> void:
	global_position += move_direction * current_speed * delta
	current_speed = move_toward(current_speed, 0.0, deceleration * delta)

	if life_span <= 0 || projectileRange > 0.0 and global_position.distance_to(start_position) >= projectileRange:
		queue_free()
		return
	if current_speed <= 0.0:
		thrown = false

func _process(delta: float) -> void:
	life_span = timer.time_left
	if thrown:
		_sendProjectile(delta)
