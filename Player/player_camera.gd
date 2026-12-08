extends Node3D

@export var player: Player

@onready var camera: Camera3D = %Camera3D
@onready var target: Marker3D = $"../Marker3D"

#@export var target: Node3D
@export var follow_speed: float = 5.0

@export_group("fov")
@export var default := 75.0
@export var running := 90.0
@export var fov_change_speed := 1
var dazed : bool

func _ready() -> void:
	dazed = false
	camera.fov = default

func _process(delta: float) -> void:
	if not target:
		return
	if dazed:
		global_transform = global_transform.interpolate_with(target.global_transform, follow_speed * delta)
	else:
		global_position = global_position.lerp(target.global_position, follow_speed * delta)
	if (player.state_machine.current_state.state_name == "run"):
		camera.fov = lerp(camera.fov, running, delta * fov_change_speed)
	# if (player.running):
	# 	camera.fov = lerp(camera.fov, running, _delta * fov_change_speed)
	else:
		camera.fov = lerp(camera.fov, default, delta * fov_change_speed)
