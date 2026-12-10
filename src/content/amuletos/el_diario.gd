extends Amuleto


func _init() -> void:
	id = "el_diario"
	display_name = "El Diario"
	description = "+2 Fichas por cada ficha de tu colección."
	price = 6
	rarity = 1

func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var n := int(ctx.get("collection_size", 0))
	if n > 0:
		result.add_chips(display_name, 2 * n)
