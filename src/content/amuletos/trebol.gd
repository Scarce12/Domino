extends Amuleto
## Si la jugada es Trío, +10 Mult.


func _init() -> void:
	id = "trebol"
	display_name = "Trébol"
	description = "Si la jugada es Trío, +10 Mult."
	price = 5
	rarity = 0


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["jugada"] == Scoring.Jugada.TRIO:
		result.add_mult(display_name, 10)
