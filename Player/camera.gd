extends Node3D

@export var target: Node3D
@export var camera_distance: float = 7.5
@export var follow_speed: float = 12.0
@export var vertical_lag_speed: float = 8.0
@export var mouse_sensitivity: float = 0.0025
@export var fixed_pitch_degrees: float = -30.0
@export var player: Player
@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D
var _yaw: float = 0.0
@export_group("fov")
@export var default := 75.0
@export var running := 90.0
@export var fov_change_speed := 1
func _ready() -> void:
	top_level = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	camera.make_current()
	spring_arm.spring_length = camera_distance
	spring_arm.collision_mask = 0
	spring_arm.rotation.x = deg_to_rad(fixed_pitch_degrees)
	
	if not target and get_parent():
		target = get_parent().get_node_or_null("Marker3D")
	
	if target:
		global_position = target.global_position
		var player_body := target.get_parent() as CollisionObject3D
		if player_body:
			spring_arm.add_excluded_object(player_body.get_rid())
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_yaw -= event.relative.x * mouse_sensitivity

func _physics_process(delta: float) -> void:
	if not target:
		return

	var target_pos: Vector3 = target.global_position
	var h_weight: float = 1.0 - exp(-follow_speed * delta)
	var v_weight: float = 1.0 - exp(-vertical_lag_speed * delta)

	global_position.x = lerpf(global_position.x, target_pos.x, h_weight)
	global_position.z = lerpf(global_position.z, target_pos.z, h_weight)
	global_position.y = lerpf(global_position.y, target_pos.y, v_weight)

	global_rotation.y = _yaw
