class_name Fireball extends Spell
var cooldown_time = 1.0
var target: Node3D
@onready var cooldown: Timer = $Cooldown
@onready var cooldown_ring: Control = $CooldownRing
@onready var attack_box_component: AttackBoxComponent = $AttackBoxComponent
#func _process(delta: float) -> void:
#	life_span = timer.time_left
#	if thrown:
#		_sendProjectile(delta)
func _ready() -> void:
	timer = $Timer
	size = 3.0
	element = "Fire"
	form = "Ball"
	projectileRange = 100.0
	isAOE = false
	speed = 40.0
	deceleration = 1.0
	attack_box_component.attack_damage = 1 + PlayerData.spell_buff
	attack_box_component.set_collision_layer_value(4, true)
	attack_box_component.set_collision_layer_value(5, true)
	attack_box_component.set_collision_mask_value(4, true)
	attack_box_component.set_collision_mask_value(5, true)
	attack_box_component.set_collision_mask_value(1, true) 
	attack_box_component.set_collision_mask_value(1, true)
		
	if target != null:
		global_position = target.global_position

	if not timer.timeout.is_connected(_on_timer_timeout):
		timer.timeout.connect(_on_timer_timeout)
	makeBall()

	
func makeBall():
	var collision_shape := CollisionShape3D.new()
	var sphere_shape := SphereShape3D.new()
	sphere_shape.radius = size / 2.0
	collision_shape.shape = sphere_shape
	attack_box_component.add_child(collision_shape)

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
	attack_box_component.add_child(mesh_instance)

func time_left() -> float:
	return timer.time_left

func _on_timer_timeout() -> void:
	#print("REMOVED")
	queue_free()
