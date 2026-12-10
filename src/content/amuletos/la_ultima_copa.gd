extends Amuleto
## ×2 Mult en el último turno de la ronda.


func _init() -> void:
	id = "la_ultima_copa"
	display_name = "La Última Copa"
	description = "En el último turno de la ronda, ×2 Mult."
	price = 5


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx.get("is_last_turn", false):
		result.times_mult(display_name, 2.0)
