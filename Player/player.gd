extends CharacterBody3D
class_name Player

@onready var health_component: HealthComponent = $HealthComponent
@onready var hitbox_component: HitBoxComponent = $HitBoxComponent
@onready var attackbox_component: AttackBoxComponent = $AttackBoxComponent

@onready var state_machine: StateMachine = $StateMachine

@onready var blockbench_export: Node3D = $blockbench_export
@onready var dev_controls: Node = $DevControls
@onready var pivot: Node3D = $Camera

#@onready var pivot: Node3D = $PlayerCamera
@export var sens = 0.5
@onready var hotbar = $HotBar
@onready var health_bar = $HealthBar

@onready var hiddenInv: Inventory = $HiddenInv
@onready var hotbarInv: Inventory = $HotbarInv

@onready var spawn_point: Marker3D = $SpawnPoint

@export var item_pickup_cooldown := 0.2
#@onready var fireball: Attack = $Fireball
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
func _ready() -> void:
	attackbox_component.enabled = false
	add_to_group("player")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event):
	if state_machine.current_state.state_name == "inventory":
		return
	#if event is InputEventMouseMotion:
		#rotate_y(deg_to_rad(-event.relative.x * sens))
		#pivot.rotate_x(deg_to_rad(-event.relative.y * sens))
		#pivot.rotation.x = clamp(pivot.rotation.x, deg_to_rad(-90), deg_to_rad(45))
	if Input.is_action_just_pressed("ability 1"):
		#var fireball = null
		#for i in get_tree().current_scene.get_children():
			#if i is Fireball:
				#fireball = i
				#break
		var fireball = get_node_or_null("Fireball")
		var mouse_pos = get_viewport().get_mouse_position()
		var aim_dir = REALCamera.project_ray_normal(mouse_pos)
		
		if fireball == null:
			fireball = FIREBALL_SCENE.instantiate()
			get_tree().current_scene.add_child(fireball)
			fireball.global_position =  spawn_point.global_position#+ Vector3(0, 1, 0).rotated(Vector3.UP, deg_to_rad(pivot.rotation.y))#REALCamera.global_position + (aim_dir * 1.0)

		fireball.launch(aim_dir)
		fireball.timer.start()
func _physics_process(_delta: float) -> void:	
	if not is_inside_tree():
		return

	if Input.is_action_just_pressed("pause game"):
		# close inventory
		if state_machine.current_state.state_name == "inventory":
			state_machine.change_state("idle")

		get_tree().current_scene.add_child(pause_menu.instantiate())
		get_tree().paused = true
	dev_controls._physics_process(_delta)
	move_and_slide()
	#printerr(fireball.timer.time_left)


# This function should be called in a State
func _handle_horazontal_movement(move_speed: float):
	var input_dir: Vector2 = Input.get_vector("move left", "move right", "move forward", "move back")	
	# Calculate movement direction using Camera's horizontal rotation
	var cam_yaw: float = pivot.rotation.y if pivot else 0.0
	var direction: Vector3 = (Basis(Vector3.UP, cam_yaw) * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		# Smoothly turn the player to face the direction they are walking
		var target_angle: float = atan2(-direction.x, -direction.z)
		var dt: float = get_physics_process_delta_time()
		rotation.y = lerp_angle(rotation.y, target_angle, 12.0 * dt)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)

## This function should be called in a State
func _handle_gravity(delta: float, grav_mult):
	velocity += get_gravity() * delta * grav_mult
	pass


## adds item to inventory if there is space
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
	

func _on_health_component_die():
	get_tree().call_deferred("reload_current_scene")


func _on_hit_box_area_entered(area: Area3D):
	print_debug("Area Entered")
	if area is Item:
		if can_pickup_item: # GOD HELP ME
			attempt_pickup_item(area)
			can_pickup_item = false
