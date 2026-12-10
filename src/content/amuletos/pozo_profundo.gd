extends Amuleto
## +2 Fichas por cada ficha que queda en el pozo.


func _init() -> void:
	id = "pozo_profundo"
	display_name = "Pozo Profundo"
	description = "+2 Fichas por cada ficha que queda en el pozo."
	price = 5
	rarity = 0


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var left: int = ctx.get("pozo_size", 0)
	if left > 0:
		result.add_chips(display_name, 2 * left)
