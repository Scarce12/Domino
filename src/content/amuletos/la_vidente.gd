extends Amuleto
## Si jugás la cantidad máxima de fichas por turno, x2 Mult.


func _init() -> void:
	id = "la_vidente"
	display_name = "La Vidente"
	description = "Si jugás la cantidad máxima de fichas por turno, x2 Mult."
	price = 9
	rarity = 2


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["placements"].size() >= int(ctx.get("max_tiles", 3)):
		result.times_mult(display_name, 2.0)
