extends Amuleto
## +5 Mult si después de jugar te quedan 2 fichas o menos en la mano.


func _init() -> void:
	id = "el_trasnochado"
	display_name = "El Trasnochado"
	description = "+5 Mult si después de jugar te quedan 2 fichas o menos en la mano."
	price = 5
	rarity = 0


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if int(ctx.get("hand_left", 99)) <= 2:
		result.add_mult(display_name, 5)
