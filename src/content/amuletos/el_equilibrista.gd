extends Amuleto
## Si los extremos de la mesa quedan con números seguidos (como 3 y 4), +10 Mult.


func _init() -> void:
	id = "el_equilibrista"
	display_name = "El Equilibrista"
	description = "Si los extremos de la mesa quedan con números seguidos (como 3 y 4), +10 Mult."
	price = 6
	rarity = 1


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	var c: Chain = result.chain_after
	if c and c.size() >= 2 and absi(c.left_end - c.right_end) == 1:
		result.add_mult(display_name, 10)
