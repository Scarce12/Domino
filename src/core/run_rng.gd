class_name RunRng
extends RefCounted
## Aleatoriedad determinista: un generador independiente por flujo, derivado de la semilla de la run.
## Así, por ejemplo, abrir la tienda no altera el orden del pozo.

var seed_text: String
var _streams: Dictionary = {}


func _init(p_seed_text: String) -> void:
	seed_text = p_seed_text


func stream(stream_name: String) -> RandomNumberGenerator:
	if not _streams.has(stream_name):
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(seed_text + ":" + stream_name)
		_streams[stream_name] = rng
	return _streams[stream_name]


## Estado de todos los flujos (para guardar la partida). Los números se guardan como texto
## porque JSON pierde precisión con enteros de 64 bits.
func save_states() -> Dictionary:
	var out := {}
	for name in _streams:
		out[name] = str((_streams[name] as RandomNumberGenerator).state)
	return out


func load_states(states: Dictionary) -> void:
	for name in states:
		stream(name).state = int(str(states[name]))


## Mezcla in-place (Fisher-Yates) usando el generador dado.
static func shuffle(array: Array, rng: RandomNumberGenerator) -> void:
	for i in range(array.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = array[i]
		array[i] = array[j]
		array[j] = tmp
