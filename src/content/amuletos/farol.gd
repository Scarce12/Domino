extends Amuleto


func _init() -> void:
	id = "farol"
	display_name = "El Farol"
	description = "+1 Mult por cada ficha que te queda en la mano."
	price = 5
	rarity = 0

func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var h := int(ctx.get("hand_left", 0))
	if h > 0:
		result.add_mult(display_name, h)
