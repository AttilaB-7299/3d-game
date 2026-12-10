class_name Fireball
extends Attack

@onready var timer: Timer = $Timer
@onready var attack: DamageZone = $BasicAttack
var cooldown_time = 1.0
var target: Node3D
func _process(delta: float) -> void:
	life_span = timer.time_left
	print("COOLDOWN TIME LEFT IS " + str(cooldown.time_left))
	if thrown:
		_sendProjectile(delta)
func _ready() -> void:
	cooldown = $Cooldown
	damage = 1.0
	size = 3.0
	element = "Fire"
	form = "Ball"
	projectileRange = 100.0
	isAOE = false
	speed = 40.0
	deceleration = 1.0

	attack.set_collision_layer_value(4, true)
	attack.set_collision_layer_value(5, true)
	attack.set_collision_mask_value(4, true)
	attack.set_collision_mask_value(5, true)
	attack.set_collision_mask_value(1, true) 
	attack.set_collision_mask_value(1, true)
	
	attack.damage = damage
	#cooldown.wait_time = cooldown_time
	timer.wait_time = 10.0
	
	if target != null:
		global_position = target.global_position

	if not timer.timeout.is_connected(_on_timer_timeout):
		timer.timeout.connect(_on_timer_timeout)
	makeBall()
	#timer.start()
	#cooldown.start()

	
func makeBall():
	var collision_shape := CollisionShape3D.new()
	var sphere_shape := SphereShape3D.new()
	sphere_shape.radius = size / 2.0
	collision_shape.shape = sphere_shape
	attack.add_child(collision_shape)

	var mesh_instance := MeshInstance3D.new()
	var sphere_mesh := SphereMesh.new()
	sphere_mesh.radius = size / 2.0
	sphere_mesh.height = size

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.3, 0.0)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.2, 0.0)
	mat.emission_energy_multiplier = 2.0
	sphere_mesh.material = mat

	mesh_instance.mesh = sphere_mesh
	attack.add_child(mesh_instance)

func time_left() -> float:
	return timer.time_left

func _on_timer_timeout() -> void:
	#print("REMOVED")
	queue_free()
