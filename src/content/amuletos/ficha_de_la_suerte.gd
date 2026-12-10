extends Amuleto
## +4 Mult por cada doble jugado.


func _init() -> void:
	id = "ficha_de_la_suerte"
	display_name = "Ficha de la Suerte"
	description = "+4 Mult por cada doble jugado."
	price = 4
	rarity = 0


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	if tile.is_double():
		result.add_mult(display_name, 4)
