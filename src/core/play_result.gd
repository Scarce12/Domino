class_name PlayResult
extends RefCounted
## Resultado de evaluar un turno. Incluye el desglose paso a paso para que la interfaz lo anime.

var valid: bool = false
var error: String = ""
var jugada: int = -1  # Scoring.Jugada
var chips: float = 0.0
var mult: float = 0.0
var money: int = 0
var total: int = 0
## Cadena resultante si la jugada se confirma.
var chain_after: Chain
## Contexto con el que se evaluó (para los ganchos on_played).
var ctx: Dictionary = {}
## Cada paso: { "source": String, "kind": "chips"|"mult"|"xmult"|"money"|"debuff"|"retrigger",
##              "amount": float, "chips": float, "mult": float, "tile": int }
## (chips/mult = valores acumulados tras el paso; tile = índice de la ficha en la jugada, o -1)
var steps: Array[Dictionary] = []
## Índice (en placements) de la ficha que se está puntuando, o -1. Se copia a cada paso como "tile".
var current_tile: int = -1


func add_chips(source: String, amount: float) -> void:
	chips += amount
	_log(source, "chips", amount)


func add_mult(source: String, amount: float) -> void:
	mult += amount
	_log(source, "mult", amount)


func times_mult(source: String, factor: float) -> void:
	mult *= factor
	_log(source, "xmult", factor)


func add_money(source: String, amount: int) -> void:
	money += amount
	_log(source, "money", amount)


func mark(source: String, kind: String) -> void:
	_log(source, kind, 0.0)


func _log(source: String, kind: String, amount: float) -> void:
	steps.append({"source": source, "kind": kind, "amount": amount, "chips": chips, "mult": mult,
			"tile": current_tile})


static func invalid(message: String) -> PlayResult:
	var r := PlayResult.new()
	r.valid = false
	r.error = message
	return r
