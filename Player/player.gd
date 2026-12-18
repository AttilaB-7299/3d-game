extends CharacterBody3D
class_name Player

@onready var health_component: HealthComponent = $HealthComponent
@onready var hitbox_component: HitBoxComponent = $HitBoxComponent
@onready var attackbox_component: AttackBoxComponent = $AttackBoxComponent
@onready var state_machine: StateMachine = $StateMachine

@onready var blockbench_export: Node3D = $blockbench_export
@onready var dev_controls: Node = $DevControls
@onready var pivot: Node3D = $Camera

@export var sens = 0.5
@export var pitch_sensitivity: float = 0.0025
@export var min_pitch_deg: float = -45.0
@export var max_pitch_deg: float = 25.0

@onready var hotbar = $HotBar
@onready var health_bar = $HealthBar

@onready var hiddenInv: Inventory = $HiddenInv
@onready var hotbarInv: Inventory = $HotbarInv

@onready var spawn_point: Marker3D = $SpawnPoint

@export var item_pickup_cooldown := 0.2
const FIREBALL_SCENE: PackedScene = preload("res://Attack/Fireball.tscn")

var pivotx
var pivoty
var can_pickup_item := true:
	set(val):
		if val == false:
			can_pickup_item = false
			await get_tree().create_timer(item_pickup_cooldown).timeout
			can_pickup_item = true
		else:
			can_pickup_item = true

const pause_menu = preload("res://UI/Menu/pause_menu.tscn")

var mouseSensitivity := 0.1
var rotation_x := 0.0
var rotation_y := 0.0
@onready var REALCamera = $Camera/SpringArm3D/Camera3D
@onready var camera_pitch_pivot: Node3D = $Camera/SpringArm3D
func _ready() -> void:
	attackbox_component.enabled = false
	attackbox_component.attack_damage = PlayerData.melee_damage
	health_component.max_health = 20 + PlayerData.health_buff
	health_component.current_health = health_component.max_health
	add_to_group("player")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event):
	if state_machine.current_state.state_name == "inventory":
		return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		#only apply pitch to spring arm in third-person mode
		var camera_node: Node3D = pivot
		if camera_node and camera_node.first_person_mode == false:
			var pitch_delta: float = -event.relative.y * pitch_sensitivity
			var min_rad: float = deg_to_rad(min_pitch_deg)
			var max_rad: float = deg_to_rad(max_pitch_deg)
			camera_pitch_pivot.rotation.x = clamp(camera_pitch_pivot.rotation.x + pitch_delta, min_rad, max_rad)

	if Input.is_action_just_pressed("ability 1"):
		var screen_center: Vector2 = get_viewport().get_visible_rect().size / 2.0
		var aim_dir: Vector3 = REALCamera.project_ray_normal(screen_center)

		var fireball = null
		for i in get_tree().current_scene.get_children():
			if i is Fireball:
				fireball = i
				#break
				
		#if fireball == null || fireball.life_span == 0:
		if fireball == null || fireball.cooldown.time_left == 0:
			fireball = FIREBALL_SCENE.instantiate()
			fireball.target = spawn_point
			get_tree().current_scene.add_child(fireball)
			fireball.global_position = spawn_point.global_position
			fireball.launch(aim_dir)
			fireball.timer.start()
			fireball.cooldown.start()
			pass

func _physics_process(_delta: float) -> void:
	if not is_inside_tree():
		return

	if Input.is_action_just_pressed("pause game"):
		if state_machine.current_state.state_name == "inventory":
			state_machine.change_state("idle")

		get_tree().current_scene.add_child(pause_menu.instantiate())
		get_tree().paused = true
	#dev_controls._physics_process(_delta)
	move_and_slide()

func _handle_horazontal_movement(move_speed: float):
	var input_dir: Vector2 = Input.get_vector("move left", "move right", "move forward", "move back")
	var cam_yaw: float = pivot.rotation.y if pivot else 0.0
	var direction: Vector3 = (Basis(Vector3.UP, cam_yaw) * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		var target_angle: float = atan2(-direction.x, -direction.z)
		var dt: float = get_physics_process_delta_time()
		rotation.y = lerp_angle(rotation.y, target_angle, 12.0 * dt)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)

func _handle_gravity(delta: float, grav_mult):
	velocity += get_gravity() * delta * grav_mult

func attempt_pickup_item(item: Item) -> bool:
	print_debug("ATTEMPT")
	if hotbarInv.attempt_add_item(item):
		await item.handle_transition(self)
		return true
	if hiddenInv.attempt_add_item(item):
		await item.handle_transition(self)
		return true

	print_debug("INVENTORY FULL")
	return false
func set_model_visibility(model: Node3D, model_visible: bool):
	model.visible = model_visible
func set_visibility(model_visible: bool):
	set_model_visibility(blockbench_export, model_visible)
	pass
func _on_health_component_die():
	get_tree().call_deferred("reload_current_scene")

func _on_hit_box_area_entered(area: Area3D):
	#print_debug("Area Entered")
	if area is Item:
		if can_pickup_item:
			attempt_pickup_item(area)
			can_pickup_item = false
