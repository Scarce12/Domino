extends Amuleto
## Si tenés menos de $5, x2.5 Mult.


func _init() -> void:
	id = "a_todo_o_nada"
	display_name = "A Todo o Nada"
	description = "Si tenés menos de $5, x2.5 Mult."
	price = 7
	rarity = 2


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if int(ctx.get("money", 0)) < 5:
		result.times_mult(display_name, 2.5)
