extends Amuleto


func _init() -> void:
	id = "la_escoba"
	display_name = "La Escoba"
	description = "Si las fichas jugadas suman exactamente 15 puntos, +15 Mult."
	price = 5
	rarity = 0

func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var total := 0
	for p in ctx["placements"]:
		total += p.tile.pips()
	if total == 15:
		result.add_mult(display_name, 15)
