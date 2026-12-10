extends Amuleto
## +6 Mult si todas las fichas jugadas suman 6 o menos.


func _init() -> void:
	id = "la_chiquita"
	display_name = "La Chiquita"
	description = "+6 Mult si todas las fichas jugadas suman 6 o menos."
	price = 5
	rarity = 0


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	for p in ctx["placements"]:
		if p.tile.pips() > 6:
			return
	result.add_mult(display_name, 6)
