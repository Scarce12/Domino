extends Amuleto
## Si todas las fichas jugadas son dobles, x2 Mult.


func _init() -> void:
	id = "doble_o_nada"
	display_name = "Doble o Nada"
	description = "Si todas las fichas jugadas son dobles, x2 Mult."
	price = 8
	rarity = 2


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	for p in ctx["placements"]:
		if not p.tile.is_double():
			return
	result.times_mult(display_name, 2.0)
