class_name RunModifier
extends Amuleto
## Efecto invisible que dura toda la run: lo usan los Pactos, los Juegos iniciales y las Apuestas.
## Es un Amuleto oculto (no ocupa lugar ni se ve en la barra) para reusar todos sus ganchos.

var hand: int = 0
var discards: int = 0
var turns: int = 0
var tiles: int = 0
var mult: int = 0
var xmult: float = 1.0
var interest: int = 0
## Positivo = más barato; negativo = más caro.
var discount: int = 0
## Plata extra (o menos) al ganar cada ronda.
var reward: int = 0
## Factor sobre los objetivos de los rivales.
var target: float = 1.0
var amuleto_slots: int = 0
var consumable_slots: int = 0


func _init(p_name: String = "", data: Dictionary = {}) -> void:
	hidden = true
	id = "_mod"
	display_name = p_name
	for k in data:
		if k in self:
			set(k, data[k])


func modify_round(rs: RoundState) -> void:
	rs.hand_size = maxi(3, rs.hand_size + hand)
	rs.discards_left = maxi(0, rs.discards_left + discards)
	rs.turns_left = maxi(1, rs.turns_left + turns)
	rs.max_tiles = maxi(1, rs.max_tiles + tiles)


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	if mult != 0:
		result.add_mult(display_name, mult)
	if xmult != 1.0:
		result.times_mult(display_name, xmult)


func cash_out_lines(_rs: RoundState) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	if reward != 0:
		lines.append({"label": display_name, "amount": reward})
	return lines


func interest_cap_bonus() -> int:
	return interest


func price_discount() -> int:
	return discount
