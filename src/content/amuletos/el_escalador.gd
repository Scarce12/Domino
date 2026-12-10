extends Amuleto
## ×3 Mult si la jugada es Escalera.


func _init() -> void:
	id = "el_escalador"
	display_name = "El Escalador"
	description = "Si la jugada es Escalera, ×3 Mult."
	price = 5


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["jugada"] == Scoring.Jugada.ESCALERA:
		result.times_mult(display_name, 3.0)
