class_name BallGlyph extends ProjectileGlyph
@export var size: float = 3.0
@export var attack_box_component: AttackBoxComponent
@export var mat_color: Color = Color(1.0, 0.3, 0.0)
@export var light_emission: float = 2.0
@export var emits: bool = true
#vars set in init are default can be changed later 

func do_glyph_effect_init():
	projectileRange = 20.0
	speed = 20.0
	deceleration = 1.0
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
	mat.albedo_color = mat_color
	mat.emission_enabled = true
	mat.emission = mat_color
	mat.emission_energy_multiplier = light_emission
	sphere_mesh.material = mat

	mesh_instance.mesh = sphere_mesh
	attack_box_component.add_child(mesh_instance)
