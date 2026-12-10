extends Amuleto
## Si la jugada es Escalera o Palo, x1.5 Mult.


func _init() -> void:
	id = "el_cazador"
	display_name = "El Cazador"
	description = "Si la jugada es Escalera o Palo, x1.5 Mult."
	price = 6
	rarity = 1


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["jugada"] == Scoring.Jugada.ESCALERA or ctx["jugada"] == Scoring.Jugada.PALO:
		result.times_mult(display_name, 1.5)
