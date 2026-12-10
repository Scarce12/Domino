extends Amuleto
## Si repetís la misma jugada que el turno anterior, +12 Mult.


func _init() -> void:
	id = "el_metronomo"
	display_name = "El Metrónomo"
	description = "Si repetís la misma jugada que el turno anterior, +12 Mult."
	price = 6
	rarity = 1


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if int(state.get("last", -1)) == int(ctx["jugada"]):
		result.add_mult(display_name, 12)


func on_played(result: PlayResult, _ctx: Dictionary) -> void:
	state["last"] = result.jugada


func on_round_start(_rs: RoundState) -> void:
	state["last"] = -1
