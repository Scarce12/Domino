extends Amuleto
## +2 Fichas por cada ficha que ya estaba en la mesa antes del turno.


func _init() -> void:
	id = "el_contador"
	display_name = "El Contador"
	description = "+2 Fichas por cada ficha que ya está en la mesa."
	price = 4


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var on_table: int = (ctx["chain_before"] as Chain).size()
	if on_table > 0:
		result.add_chips(display_name, 2 * on_table)
