extends Amuleto


func _init() -> void:
	id = "cenicero"
	display_name = "El Cenicero"
	description = "+2 Mult por cada descarte que te queda."
	price = 5
	rarity = 0

func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var d := int(ctx.get("discards_left", 0))
	if d > 0:
		result.add_mult(display_name, 2 * d)
