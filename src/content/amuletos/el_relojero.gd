extends Amuleto
## Gana x0.1 Mult por cada ronda que ganás.


func _init() -> void:
	id = "el_relojero"
	display_name = "El Relojero"
	description = "Gana x0.1 Mult por cada ronda que ganás."
	price = 8
	rarity = 2


func describe() -> String:
	return "%s %s" % [Lang.t(description), Lang.t("(ahora: x%.1f Mult)") % (1.0 + float(state.get("x", 0.0)))]


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	var x := float(state.get("x", 0.0))
	if x > 0.0:
		result.times_mult(display_name, 1.0 + x)


func cash_out_lines(_rs: RoundState) -> Array[Dictionary]:
	state["x"] = float(state.get("x", 0.0)) + 0.1
	return []
