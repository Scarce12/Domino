extends Amuleto
## +12 Fichas por cada descarte que usaste en la ronda.


func _init() -> void:
	id = "la_birome"
	display_name = "La Birome"
	description = "+12 Fichas por cada descarte que usaste en la ronda."
	price = 4
	rarity = 0


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var n := int(ctx.get("discards_used", 0))
	if n > 0:
		result.add_chips(display_name, 12 * n)
