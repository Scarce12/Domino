extends Amuleto
## +$2 cada vez que jugás un Palo.


func _init() -> void:
	id = "el_recaudador"
	display_name = "El Recaudador"
	description = "+$2 cada vez que jugás un Palo."
	price = 6
	rarity = 1


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["jugada"] == Scoring.Jugada.PALO:
		result.add_money(display_name, 2)
