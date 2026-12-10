extends Amuleto


func _init() -> void:
	id = "luna_sola"
	display_name = "Luna Sola"
	description = "+4 Mult por cada turno que te queda (incluido este)."
	price = 4
	rarity = 0

func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var turns := int(ctx.get("turns_left", 1))
	if turns > 0:
		result.add_mult(display_name, 4 * turns)
