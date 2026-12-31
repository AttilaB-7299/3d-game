extends Node3D

@export var target: Node3D
@export var camera_distance: float = 15
@export var follow_speed: float = 12.0
@export var vertical_lag_speed: float = 8.0
@export var mouse_sensitivity: float = 0.0025
@export var fixed_pitch_degrees: float = -30.0
@export var player: Player
@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D
# @onready var camera_pitch_pivot: Node3D = $SpringArm3D

@export var sens = 0.5
@export var pitch_sensitivity: float = 0.0025
@export var min_pitch_deg: float = -45.0
@export var max_pitch_deg: float = 25.0

@export_group("First Person")
@export var first_person_offset: Vector3 = Vector3(0, 1.7, 0)
@export var first_person_fov: float = 90.0

@export_group("FOV")
@export var default := 75.0
@export var running := 90.0
@export var fov_change_speed := 1

var _yaw: float = 0.0
var _pitch: float = 0.0
var _third_person_pitch: float = 0.0
var first_person_mode: bool = false


func _ready() -> void:
	top_level = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	camera.make_current()
	spring_arm.spring_length = camera_distance
	spring_arm.collision_mask = 0
	_third_person_pitch = deg_to_rad(fixed_pitch_degrees)
	spring_arm.rotation.x = _third_person_pitch
	camera.rotation.x = 0.0

	if not target and get_parent():
		target = get_parent().get_node_or_null("Marker3D")

	if target:
		global_position = target.global_position
		var player_body := target.get_parent() as CollisionObject3D
		if player_body:
			spring_arm.add_excluded_object(player_body.get_rid())

	first_person_mode = PlayerData.first_person_camera
	_apply_camera_mode(false)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if first_person_mode:
			_yaw -= event.screen_relative.x * mouse_sensitivity
			_pitch = clamp(_pitch - event.screen_relative.y * mouse_sensitivity, deg_to_rad(-90), deg_to_rad(90))
			camera.rotation.x = _pitch
		else:
			_yaw -= event.screen_relative.x * mouse_sensitivity
			var pitch_delta: float = -event.relative.y * pitch_sensitivity
			var min_rad: float = deg_to_rad(min_pitch_deg)
			var max_rad: float = deg_to_rad(max_pitch_deg)
			spring_arm.rotation.x = clamp(spring_arm.rotation.x + pitch_delta, min_rad, max_rad)

	if Input.is_action_just_pressed("toggle_camera"):
		toggle_camera()


func toggle_camera() -> void:
	first_person_mode = not first_person_mode
	PlayerData.set_first_person_camera(first_person_mode)
	_apply_camera_mode(true)


func _apply_camera_mode(snap_to_target: bool) -> void:
	if first_person_mode:
		spring_arm.spring_length = 0.0
		spring_arm.rotation.x = 0.0
		camera.fov = first_person_fov
		_pitch = 0.0
		camera.rotation.x = 0.0
	else:
		spring_arm.spring_length = camera_distance
		spring_arm.rotation.x = _third_person_pitch
		camera.fov = default
		camera.rotation.x = 0.0
		if snap_to_target and target:
			global_position = target.global_position
	_update_model_visibility()


func _update_model_visibility() -> void:
	if not player:
		return
	var model = player.get_node_or_null("blockbench_export")
	if model:
		player.set_model_visibility(model, not first_person_mode)
		#player.set_visibility(not first_person_mode)
		#model.visible = not first_person_mode


func _physics_process(delta: float) -> void:
	if not target:
		return

	var target_pos: Vector3 = target.global_position
	var h_weight: float = 1.0 - exp(-follow_speed * delta)
	var v_weight: float = 1.0 - exp(-vertical_lag_speed * delta)

	if first_person_mode:
		global_position.x = lerpf(global_position.x, target_pos.x + first_person_offset.x, h_weight)
		global_position.y = lerpf(global_position.y, target_pos.y + first_person_offset.y, v_weight)
		global_position.z = lerpf(global_position.z, target_pos.z + first_person_offset.z, h_weight)
		global_rotation.y = _yaw
	else:
		global_position.x = lerpf(global_position.x, target_pos.x, h_weight)
		global_position.z = lerpf(global_position.z, target_pos.z, h_weight)
		global_position.y = lerpf(global_position.y, target_pos.y, v_weight)
		global_rotation.y = _yaw
