@abstract 
class_name Glyph extends Node

@export var area: Area3D
var entity: Node3D
@export var spell: Spell
var element: GlyphElements = GlyphElements.NONELEMENTAL
var node_2d: Node2D
func _ready() -> void:
	area.connect("area_entered" , func(area_entered: Area3D):
		do_glyph_effect_init()
		if area is HitBoxComponent:
			entity = area_entered.get_parent_node_3d()
	)
func get_element():
	return element
@abstract
func do_glyph_effect_init()
@abstract
func do_glyph_effect_process(delta: float)
func _process(delta: float) -> void:
	do_glyph_effect_process(delta)
enum GlyphElements {
	FIRE,
	WATER,
	EARTH,
	WIND,
	LIGHTNING,
	LIGHT,
	TIME,
	GRAVITY,
	NONELEMENTAL
}
