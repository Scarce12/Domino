extends Amuleto
## +3 Fichas por cada ficha que ya está en la mesa.


func _init() -> void:
	id = "el_contador"
	display_name = "El Contador"
	description = "+3 Fichas por cada ficha que ya está en la mesa."
	price = 4
	rarity = 0


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var on_table: int = (ctx["chain_before"] as Chain).size()
	if on_table > 0:
		result.add_chips(display_name, 3 * on_table)
