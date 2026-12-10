extends Amuleto
## +50 Fichas en el primer turno de cada ronda.


func _init() -> void:
	id = "el_madrugador"
	display_name = "El Madrugador"
	description = "+50 Fichas en el primer turno de cada ronda."
	price = 4
	rarity = 0


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if int(ctx.get("turn_number", 0)) == 0:
		result.add_chips(display_name, 50)
