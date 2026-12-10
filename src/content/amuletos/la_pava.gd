extends Amuleto


func _init() -> void:
	id = "la_pava"
	display_name = "La Pava"
	description = "Al empezar cada ronda, 1 ficha de tu mano se vuelve de Fuego. Las de Fuego dan +4 Mult extra."
	price = 6
	rarity = 1

func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	if tile.enhancement == Tile.Enhancement.FIRE:
		result.add_mult(display_name, 4)


func on_round_start(rs: RoundState) -> void:
	for t in rs.hand:
		if t.enhancement == Tile.Enhancement.NONE:
			t.enhancement = Tile.Enhancement.FIRE
			return
