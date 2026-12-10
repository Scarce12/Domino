extends Amuleto


func _init() -> void:
	id = "el_sereno"
	display_name = "El Sereno"
	description = "Si no descartaste en la ronda, +8 Mult."
	price = 6
	rarity = 1

func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if int(ctx.get("discards_used", 0)) == 0:
		result.add_mult(display_name, 8)
