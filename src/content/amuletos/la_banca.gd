extends Amuleto
## x1 Mult extra por cada $15 que tengas.


func _init() -> void:
	id = "la_banca"
	display_name = "La Banca"
	description = "x1 Mult extra por cada $15 que tengas."
	price = 12
	rarity = 3


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var extra := int(ctx.get("money", 0)) / 15
	if extra > 0:
		result.times_mult(display_name, 1.0 + extra)
