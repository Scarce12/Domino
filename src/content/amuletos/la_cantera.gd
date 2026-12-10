extends Amuleto


func _init() -> void:
	id = "la_cantera"
	display_name = "La Cantera"
	description = "Al empezar cada ronda, 1 ficha de tu mano se vuelve de Piedra. Las de Piedra dan +40 Fichas extra."
	price = 6
	rarity = 1

func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	if tile.enhancement == Tile.Enhancement.STONE:
		result.add_chips(display_name, 40)


func on_round_start(rs: RoundState) -> void:
	for t in rs.hand:
		if t.enhancement == Tile.Enhancement.NONE:
			t.enhancement = Tile.Enhancement.STONE
			return
