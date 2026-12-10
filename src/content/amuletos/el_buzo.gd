extends Amuleto
## +4 Mult por cada 5 fichas que quedan en el pozo.


func _init() -> void:
	id = "el_buzo"
	display_name = "El Buzo"
	description = "+4 Mult por cada 5 fichas que quedan en el pozo."
	price = 6
	rarity = 1


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var n := int(ctx.get("pozo_size", 0)) / 5
	if n > 0:
		result.add_mult(display_name, 4 * n)
