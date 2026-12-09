extends Node

const EFFECT_PATHS := {
	"rifle": "res://Assets/Audio/rifle_shot.wav",
	"impact": "res://Assets/Audio/zombie_impact.wav",
	"collapse": "res://Assets/Audio/building_collapse.wav",
}
const EFFECT_GAINS := {"rifle": -11.0, "impact": -15.0, "collapse": -9.0}
const EFFECT_SPACING_MS := {"rifle": 65, "impact": 55, "collapse": 140}

var master_volume_percent := 75.0
var _music := AudioStreamPlayer.new()
var _effects: Dictionary[String, AudioStreamPlayer] = {}
var _next_play_ms: Dictionary[String, int] = {}

@onready var _menu_theme: AudioStreamOggVorbis = load("res://Assets/Audio/menu_theme.ogg")
@onready var _raid_theme: AudioStreamOggVorbis = load("res://Assets/Audio/raid_theme.ogg")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music.volume_db = -13.0
	add_child(_music)
	for cue in EFFECT_PATHS:
		var player := AudioStreamPlayer.new()
		player.stream = load(EFFECT_PATHS[cue])
		player.volume_db = EFFECT_GAINS[cue]
		player.max_polyphony = 3
		add_child(player)
		_effects[cue] = player
		_next_play_ms[cue] = 0
	set_master_volume(master_volume_percent)

func _exit_tree() -> void:
	_music.stop()
	for player in _effects.values():
		player.stop()

func set_master_volume(percent: float) -> void:
	master_volume_percent = clampf(percent, 0.0, 100.0)
	var master_bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(master_bus, master_volume_percent == 0.0)
	AudioServer.set_bus_volume_db(master_bus, linear_to_db(maxf(master_volume_percent, 0.1) / 100.0))

func play_menu_music() -> void:
	_play_music(_menu_theme)

func play_raid_music() -> void:
	_play_music(_raid_theme)

func _play_music(theme: AudioStreamOggVorbis) -> void:
	if _music.playing and _music.stream == theme:
		return
	theme.loop = true
	_music.stop()
	_music.stream = theme
	_music.play()

func play_effect(cue: String) -> void:
	var now := Time.get_ticks_msec()
	if now < _next_play_ms[cue]:
		return
	_next_play_ms[cue] = now + EFFECT_SPACING_MS[cue]
	_effects[cue].play()
