extends Amuleto
## +$1 por cada doble jugado.


func _init() -> void:
	id = "plata_dulce"
	display_name = "Plata Dulce"
	description = "+$1 por cada doble jugado."
	price = 5
	rarity = 0


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	if tile.is_double():
		result.add_money(display_name, 1)
