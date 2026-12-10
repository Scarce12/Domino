extends Amuleto


func _init() -> void:
	id = "rey_de_la_mesa"
	display_name = "El Rey de la Mesa"
	description = "x1 Mult por cada amuleto que tengas (este incluido)."
	price = 13
	rarity = 3

func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var n := int(ctx.get("amuleto_count", 1))
	if n > 1:
		result.times_mult(display_name, float(n))
