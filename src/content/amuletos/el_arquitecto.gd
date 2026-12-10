extends Amuleto
## Si la mesa queda con 10 fichas o más, +10 Mult.


func _init() -> void:
	id = "el_arquitecto"
	display_name = "El Arquitecto"
	description = "Si la mesa queda con 10 fichas o más, +10 Mult."
	price = 6
	rarity = 1


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	if result.chain_after and result.chain_after.size() >= 10:
		result.add_mult(display_name, 10)
