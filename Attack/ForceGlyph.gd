class_name ForceGlyph extends Glyph
@export var direction: Vector3
@export var amplitude: float
var force = direction * amplitude
func do_glyph_effect_init():
	if area is HitBoxComponent:
		entity.velocity += force
func do_glyph_effect_process(_delta: float):
	pass
#is AOE all things in range get effect applied 
