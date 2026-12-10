extends Amuleto
## Si jugás todas las fichas del lado izquierdo, +8 Mult.


func _init() -> void:
	id = "la_brujula"
	display_name = "La Brújula"
	description = "Si jugás todas las fichas del lado izquierdo, +8 Mult."
	price = 5
	rarity = 1


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["chain_before"].is_empty():
		return
	for p in ctx["placements"]:
		if p.side != Chain.Side.LEFT:
			return
	result.add_mult(display_name, 8)
