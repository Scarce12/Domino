class_name TestCase
extends RefCounted
## Base mínima para tests. Los métodos que empiezan con "test_" se ejecutan automáticamente.

var failures: Array[String] = []


func assert_eq(actual, expected, message: String = "") -> void:
	if actual != expected:
		failures.append("esperado %s, obtenido %s. %s" % [expected, actual, message])


func assert_true(condition: bool, message: String = "") -> void:
	if not condition:
		failures.append("se esperaba verdadero. %s" % message)


func assert_false(condition: bool, message: String = "") -> void:
	if condition:
		failures.append("se esperaba falso. %s" % message)
