class_name Tile
extends RefCounted
## Una ficha de dominó: dos mitades con valores de 0 a N, y una mejora opcional.

enum Enhancement { NONE, GOLD, GLASS, FIRE, STONE }

var a: int
var b: int
var enhancement: Enhancement = Enhancement.NONE


func _init(p_a: int = 0, p_b: int = 0, p_enhancement: Enhancement = Enhancement.NONE) -> void:
	a = p_a
	b = p_b
	enhancement = p_enhancement


func is_double() -> bool:
	return a == b


## Suma de los puntos de ambas mitades.
func pips() -> int:
	return a + b


func has(value: int) -> bool:
	return a == value or b == value


## Valor de la mitad opuesta a `value`. Asume que has(value) es verdadero.
func other(value: int) -> int:
	return b if a == value else a


func _to_string() -> String:
	return "[%d|%d]" % [a, b]
