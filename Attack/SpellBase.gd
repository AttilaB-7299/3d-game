class_name Spell extends Node3D

@onready var cooldown: Timer = $Cooldown
@onready var cooldown_ring: Control = $CooldownRing
@onready var attack_box_component: AttackBoxComponent = $AttackBoxComponent

@export var cooldown_time = 1.0
var target: Node3D
@export var damage: float
var timer: Timer
@export var timerMaxTime: float
@export var size: float
@export var element: SpellElement
@export var form: SpellForm
@export var projectileRange: float
@export var speed: float
@export var deceleration: float
@export var attackBox: AttackBoxComponent
var attack_damage = damage + PlayerData.spell_buff
func _ready() -> void:
	timer = Timer.new()
	#if target != null:
	#	global_position = target.global_position
	timer.wait_time = timerMaxTime
	if not timer.timeout.is_connected(_on_timer_timeout):
		timer.timeout.connect(_on_timer_timeout)
	#timer.start()
	#handle_form()
#func handle_form():
#	match form:
#		SpellForm.BALL:
#			makeBall()
#			pass
#		SpellForm.SPIKE:
#			pass
#		SpellForm.AOE:
#			pass
#		SpellForm.SELF:
#			pass
#		SpellForm.BEAM:
#			pass
#		SpellForm.TARGET:
#			pass
#		SpellForm.CREATE:
#			pass
#		SpellForm.DESTROY:
#			pass
#	pass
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
	queue_free()
enum SpellForm {
	SHOT,
	AOE,
	SELF,
	BEAM,
	ENEMY,
	CREATE,
	DESTROY,
	WORLD
}
enum SpellElement {
	FIRE,
	ICE,
	EARTH,
	WATER,
	WIND,
	LIGHTNING,
	GRAVITY,
	TIME,
	HOLY
}
