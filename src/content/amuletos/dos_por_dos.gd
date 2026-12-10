extends Amuleto
## +10 Fichas por cada mitad con un 2.


func _init() -> void:
	id = "dos_por_dos"
	display_name = "Dos por Dos"
	description = "+10 Fichas por cada mitad con un 2."
	price = 4
	rarity = 0


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	var n := int(tile.a == 2) + int(tile.b == 2)
	if n > 0:
		result.add_chips(display_name, 10 * n)
