extends Amuleto
## Si la jugada es Suelta, +60 Fichas.


func _init() -> void:
	id = "la_picada"
	display_name = "La Picada"
	description = "Si la jugada es Suelta, +60 Fichas."
	price = 4
	rarity = 0


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["jugada"] == Scoring.Jugada.SUELTA:
		result.add_chips(display_name, 60)
