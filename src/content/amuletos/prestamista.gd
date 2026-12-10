extends Amuleto


func _init() -> void:
	id = "prestamista"
	display_name = "El Prestamista"
	description = "Al empezar cada ronda, 1 ficha de tu mano se vuelve Dorada. Las Doradas dan +$1 extra."
	price = 6
	rarity = 1

func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	if tile.enhancement == Tile.Enhancement.GOLD:
		result.add_money(display_name, 1)


func on_round_start(rs: RoundState) -> void:
	for t in rs.hand:
		if t.enhancement == Tile.Enhancement.NONE:
			t.enhancement = Tile.Enhancement.GOLD
			return
