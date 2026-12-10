extends Amuleto
## +16 Fichas por cada mitad con un 6.


func _init() -> void:
	id = "seis_pesado"
	display_name = "Seis Pesado"
	description = "+16 Fichas por cada mitad con un 6."
	price = 4
	rarity = 0


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	var sixes := int(tile.a == 6) + int(tile.b == 6)
	if sixes > 0:
		result.add_chips(display_name, 16 * sixes)
