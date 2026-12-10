extends Amuleto
## Si la jugada es Escalera, x3 Mult.


func _init() -> void:
	id = "el_escalador"
	display_name = "El Escalador"
	description = "Si la jugada es Escalera, x3 Mult."
	price = 8
	rarity = 2


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["jugada"] == Scoring.Jugada.ESCALERA:
		result.times_mult(display_name, 3.0)
