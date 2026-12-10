extends Amuleto
## +1 Mult por cada $4 que tengas.


func _init() -> void:
	id = "billetera_flaca"
	display_name = "Billetera Flaca"
	description = "+1 Mult por cada $4 que tengas."
	price = 6
	rarity = 1


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var bonus: int = int(ctx.get("money", 0)) / 4
	if bonus > 0:
		result.add_mult(display_name, bonus)
