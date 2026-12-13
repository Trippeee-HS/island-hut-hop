# Dźwięki i muzyka. Efekty grają z małej puli odtwarzaczy, z lekką zmianą wysokości,
# żeby powtarzane uderzenia nie brzmiały identycznie.
extends Node

const NAMES := ["chop", "stone", "leaves", "pickup", "deliver", "place", "stage", "complete",
	"upgrade", "splash", "swim", "click", "item_done", "fanfare", "saw", "dig"]
const POOL := 8

var sound_volume := 0.8   # 0..1
var music_volume := 0.5   # 0..1

var _streams := {}
var _players := []
var _next := 0
var _music: AudioStreamPlayer


func _ready() -> void:
	for n in NAMES:
		_streams[n] = load("res://sounds/%s.wav" % n)
	for i in POOL:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	_music.stream = load("res://sounds/music.wav")
	_music.finished.connect(_music.play)   # pętla
	add_child(_music)
	apply_volumes()
	_music.play()


func play(sound_name: String, pitch_spread := 0.08, volume := 1.0, pitch := 1.0) -> void:
	if sound_volume <= 0.001 or not _streams.has(sound_name):
		return
	var p: AudioStreamPlayer = _players[_next]
	_next = (_next + 1) % POOL
	p.stream = _streams[sound_name]
	p.pitch_scale = pitch * (1.0 + randf_range(-pitch_spread, pitch_spread))
	p.volume_db = linear_to_db(maxf(sound_volume * volume, 0.0001))
	p.play()


func apply_volumes() -> void:
	if _music == null:
		return
	_music.volume_db = linear_to_db(maxf(music_volume, 0.0001))
	_music.stream_paused = music_volume <= 0.001
