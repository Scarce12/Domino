extends Amuleto
## x1.5 Mult por cada ficha jugada que tenga mejora.


func _init() -> void:
	id = "martillo"
	display_name = "El Martillo"
	description = "x1.5 Mult por cada ficha jugada que tenga mejora."
	price = 8
	rarity = 2


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	if tile.enhancement != Tile.Enhancement.NONE:
		result.times_mult(display_name, 1.5)
