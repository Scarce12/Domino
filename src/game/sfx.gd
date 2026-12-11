extends Node
## Autoload "Sfx": efectos de sonido (con variación de tono) y música en loop.

const SOUNDS := [
	"boom", "button", "buy", "capo", "chips", "clack1", "clack2", "clack3", "deal", "debuff", "error",
	"estampita", "hover", "lose", "money", "mult", "pack", "pick", "shuffle", "total", "unpick", "win", "xmult",
]
const POOL_SIZE := 12
## Sílabas de balbuceo de los Capos (tools/gen_voices.py): voz_<timbre>_<vocal>.
const VOICE_TIMBRES := ["voz", "zumbido", "susurro"]
const VOICE_VOWELS := ["a", "e", "i", "o", "u", "m"]

var _streams: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer
var _music_a: AudioStreamPlayer
var _music_b: AudioStreamPlayer
var _track := ""
var _music_bus := -1
var _sfx_bus := -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music_bus = _ensure_bus("Music")
	_sfx_bus = _ensure_bus("SFX")
	for name in SOUNDS:
		var path := "res://assets/sfx/%s.wav" % name
		if ResourceLoader.exists(path):
			_streams[name] = load(path)
	for timbre in VOICE_TIMBRES:
		for v in VOICE_VOWELS:
			var vpath := "res://assets/sfx/voz_%s_%s.wav" % [timbre, v]
			if ResourceLoader.exists(vpath):
				_streams["voz_%s_%s" % [timbre, v]] = load(vpath)
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool.append(p)
	_music_a = AudioStreamPlayer.new()
	_music_a.bus = "Music"
	add_child(_music_a)
	_music_b = AudioStreamPlayer.new()
	_music_b.bus = "Music"
	add_child(_music_b)
	_music = _music_a


func _ensure_bus(bus_name: String) -> int:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		AudioServer.add_bus()
		idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, "Master")
	return idx


func set_volumes(master: float, music: float, sfx: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master, 0.0001)))
	if _music_bus >= 0:
		AudioServer.set_bus_volume_db(_music_bus, linear_to_db(maxf(music, 0.0001)))
	if _sfx_bus >= 0:
		AudioServer.set_bus_volume_db(_sfx_bus, linear_to_db(maxf(sfx, 0.0001)))


## Reproduce un efecto. `pitch` se multiplica por una pequeña variación aleatoria.
func play(name: String, pitch: float = 1.0, volume_db: float = 0.0, variation: float = 0.05) -> void:
	if name == "clack":
		name = "clack%d" % randi_range(1, 3)
	if not _streams.has(name):
		return
	var p := _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = _streams[name]
	p.pitch_scale = maxf(0.1, pitch * (1.0 + randf_range(-variation, variation)))
	p.volume_db = volume_db
	p.play()


## Una sílaba de balbuceo (la voz "sin palabras" de los Capos). `vowel` vacío = al azar.
func voice(timbre: String, pitch: float, vowel: String = "", volume_db: float = -4.0) -> void:
	if vowel == "":
		vowel = VOICE_VOWELS[randi_range(0, VOICE_VOWELS.size() - 2)]
	play("voz_%s_%s" % [timbre, vowel], pitch, volume_db, 0.08)


func _exit_tree() -> void:
	for p in [_music_a, _music_b]:
		p.stop()
		p.stream = null


## Toca un tema en loop ("bar", "menu", "shop", "capo") con un fundido cruzado desde el anterior.
func play_music(track: String = "bar") -> void:
	if track == _track and _music.playing:
		return
	# Ogg en el juego (pesa la mitad, clave para el APK); el .wav es la fuente que genera tools/gen_audio.py
	var path := "res://assets/music/%s_loop.ogg" % track
	if not ResourceLoader.exists(path):
		return
	_track = track
	var stream: AudioStreamOggVorbis = load(path)
	stream.loop = true
	var old := _music
	_music = _music_b if old == _music_a else _music_a
	_music.stream = stream
	_music.volume_db = -40.0
	_music.play()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_music, "volume_db", 0.0, 0.8)
	if old.playing:
		tw.tween_property(old, "volume_db", -40.0, 0.8)
		tw.chain().tween_callback(old.stop)


## Baja los agudos de la música (por ejemplo en la tienda o en menús).
func music_muffled(muffled: bool) -> void:
	if _music_bus < 0:
		return
	if AudioServer.get_bus_effect_count(_music_bus) == 0:
		var lp := AudioEffectLowPassFilter.new()
		lp.cutoff_hz = 900
		AudioServer.add_bus_effect(_music_bus, lp)
	AudioServer.set_bus_effect_enabled(_music_bus, 0, muffled)
