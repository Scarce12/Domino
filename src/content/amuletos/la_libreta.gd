extends Amuleto
## +1 Mult por cada 2 fichas que ya están en la mesa.


func _init() -> void:
	id = "la_libreta"
	display_name = "La Libreta"
	description = "+1 Mult por cada 2 fichas que ya están en la mesa."
	price = 5
	rarity = 0


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var n: int = ctx["chain_before"].size() / 2
	if n > 0:
		result.add_mult(display_name, n)
