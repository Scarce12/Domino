extends Amuleto
## Si la jugada es Escalera, x4 Mult.


func _init() -> void:
	id = "el_escalador"
	display_name = "El Escalador"
	description = "Si la jugada es Escalera, x4 Mult."
	price = 7
	rarity = 1


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["jugada"] == Scoring.Jugada.ESCALERA:
		result.times_mult(display_name, 4.0)
