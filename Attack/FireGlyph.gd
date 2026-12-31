class_name FireGlyph extends Glyph

#@export var direction: Vector3
#@export var amplitude: float
#var force = direction * amplitude
#3 by default but can be changed with amp glyphs 
var damage: float = 3.0
func do_glyph_effect_init():
	spell.damage += damage
	spell.element = GlyphElements.FIRE
func do_glyph_effect_process(_delta: float):
	pass
#is AOE all things in range get effect applied 
