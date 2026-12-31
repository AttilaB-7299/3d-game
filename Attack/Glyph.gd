@abstract 
class_name Glyph extends Node2D

@export var area: Area3D
var entity: Node3D
func _ready() -> void:
	area.connect("area_entered" , func(area_entered: Area3D):
		do_glyph_effect_init()
		if area is HitBoxComponent:
			entity = area_entered.get_parent_node_3d()
		#	entity.velocity += direction
	)
@abstract
func do_glyph_effect_init()
@abstract
func do_glyph_effect_process(delta: float)
func _process(delta: float) -> void:
	do_glyph_effect_process(delta)
