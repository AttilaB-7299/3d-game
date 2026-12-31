class_name Spell extends Node3D

@onready var cooldown: Timer = $Cooldown
@onready var cooldown_ring: Control = $CooldownRing
@onready var attack_box_component: AttackBoxComponent = $AttackBoxComponent

#@export var cooldown_time = 1.0
#var target: Node3D
@export var damage: float = 0.0
var timer: Timer
@export var timerMaxTime: float
@export var size: float
@export var projectileRange: float
@export var speed: float
@export var deceleration: float
@export var attackBox: AttackBoxComponent
var target: Node3D
var caster: Node3D
var attack_damage = damage + PlayerData.spell_buff
@export var form_glyph: Glyph
var modifer_glyphs = Array[Glyph]
@export var element_glyph: Glyph
var element = element_glyph.get_element()
var shape: String
func _ready() -> void:
	timer = Timer.new()
	timer.wait_time = timerMaxTime
	if not timer.timeout.is_connected(_on_timer_timeout):
		timer.timeout.connect(_on_timer_timeout)
		
func time_left() -> float:
	return timer.time_left
	
func _on_timer_timeout() -> void:
	queue_free()
