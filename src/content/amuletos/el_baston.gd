extends Amuleto
## Si la jugada es Palo, x2 Mult.


func _init() -> void:
	id = "el_baston"
	display_name = "El Bastón"
	description = "Si la jugada es Palo, x2 Mult."
	price = 6
	rarity = 1


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["jugada"] == Scoring.Jugada.PALO:
		result.times_mult(display_name, 2.0)
