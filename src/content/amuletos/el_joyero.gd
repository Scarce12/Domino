extends Amuleto


func _init() -> void:
	id = "el_joyero"
	display_name = "El Joyero"
	description = "Al empezar cada ronda, 1 ficha de tu mano se vuelve de Cristal. Las de Cristal dan x1.25 Mult extra."
	price = 7
	rarity = 1

func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	if tile.enhancement == Tile.Enhancement.GLASS:
		result.times_mult(display_name, 1.25)


func on_round_start(rs: RoundState) -> void:
	for t in rs.hand:
		if t.enhancement == Tile.Enhancement.NONE:
			t.enhancement = Tile.Enhancement.GLASS
			return
