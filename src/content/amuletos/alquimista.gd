extends Amuleto


func _init() -> void:
	id = "alquimista"
	display_name = "El Alquimista"
	description = "Cada ficha sin mejora que jugás gana una mejora para siempre."
	price = 13
	rarity = 3

const CYCLE := [Tile.Enhancement.GOLD, Tile.Enhancement.FIRE, Tile.Enhancement.GLASS, Tile.Enhancement.STONE]


func on_played(_result: PlayResult, ctx: Dictionary) -> void:
	var k := int(state.get("k", 0))
	for p in ctx["placements"]:
		if p.tile.enhancement == Tile.Enhancement.NONE:
			p.tile.enhancement = CYCLE[k % CYCLE.size()]
			k += 1
	state["k"] = k
