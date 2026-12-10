extends Amuleto


func _init() -> void:
	id = "partitura"
	display_name = "La Partitura"
	description = "+3 Mult por cada tipo de jugada distinto que hiciste en la ronda."
	price = 6
	rarity = 1

func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var n := int(ctx.get("distinct_jugadas", 0))
	if n > 0:
		result.add_mult(display_name, 3 * n)
