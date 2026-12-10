extends Amuleto
## +30 Fichas si alguna ficha jugada suma 10 o más.


func _init() -> void:
	id = "la_grandota"
	display_name = "La Grandota"
	description = "+30 Fichas si alguna ficha jugada suma 10 o más."
	price = 4
	rarity = 0


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	for p in ctx["placements"]:
		if p.tile.pips() >= 10:
			result.add_chips(display_name, 30)
			return
