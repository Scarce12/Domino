extends Amuleto
## Si jugás 2 fichas o más y todas suman lo mismo, x2 Mult.


func _init() -> void:
	id = "las_mellizas"
	display_name = "Las Mellizas"
	description = "Si jugás 2 fichas o más y todas suman lo mismo, x2 Mult."
	price = 7
	rarity = 1


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var ps: Array = ctx["placements"]
	if ps.size() < 2:
		return
	for p in ps:
		if p.tile.pips() != ps[0].tile.pips():
			return
	result.times_mult(display_name, 2.0)
