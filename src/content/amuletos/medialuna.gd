extends Amuleto


func _init() -> void:
	id = "medialuna"
	display_name = "Medialuna"
	description = "+6 Mult en el primer turno de cada ronda."
	price = 4
	rarity = 0

func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if int(ctx.get("turn_number", 0)) == 0:
		result.add_mult(display_name, 6)
