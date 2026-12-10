extends Amuleto


func _init() -> void:
	id = "termo"
	display_name = "El Termo"
	description = "+80 Fichas y +4 Mult en el último turno de la ronda."
	price = 4
	rarity = 0

func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx.get("is_last_turn", false):
		result.add_chips(display_name, 80)
		result.add_mult(display_name, 4)
