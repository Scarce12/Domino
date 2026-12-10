extends Amuleto


func _init() -> void:
	id = "el_puente"
	display_name = "El Puente"
	description = "Si la jugada es Doble Doble, x3 Mult."
	price = 8
	rarity = 2

func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["jugada"] == Scoring.Jugada.DOBLE_DOBLE:
		result.times_mult(display_name, 3.0)
