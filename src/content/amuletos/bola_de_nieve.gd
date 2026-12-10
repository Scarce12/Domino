extends Amuleto


func _init() -> void:
	id = "bola_de_nieve"
	display_name = "Bola de Nieve"
	description = "Gana x0.2 Mult cada turno que jugás. Se derrite si descartás."
	price = 8
	rarity = 2

func describe() -> String:
	return "%s %s" % [Lang.t(description), Lang.t("(ahora: x%.1f Mult)") % (1.0 + float(state.get("x", 0.0)))]


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	var x := float(state.get("x", 0.0))
	if x > 0.0:
		result.times_mult(display_name, 1.0 + x)


func on_played(_result: PlayResult, _ctx: Dictionary) -> void:
	state["x"] = float(state.get("x", 0.0)) + 0.2


func on_discard(_tiles: Array[Tile], _rs: RoundState) -> void:
	state["x"] = 0.0
