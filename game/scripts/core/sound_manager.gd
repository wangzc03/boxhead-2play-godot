# @GeneratedBy:AI
extends Node

const POOL_SIZE := 24

# Exact volume levels from CSound.as
const SOUND_DEFS := {
	"hit_floor": ["creature_hitfloor.mp3", 1.0],
	"player_scream_1": ["creature_player_scream_1.mp3", 0.7],
	"player_scream_2": ["creature_player_scream_2.mp3", 0.7],
	"zombie_amb_1": ["creature_zombie_ambience_1.mp3", 0.4],
	"zombie_amb_2": ["creature_zombie_ambience_2.mp3", 0.4],
	"zombie_amb_3": ["creature_zombie_ambience_3.mp3", 0.4],
	"zombie_amb_4": ["creature_zombie_ambience_4.mp3", 0.4],
	"zombie_attack": ["creature_zombie_attack.mp3", 1.0],
	"zombie_hit": ["creature_zombie_hit.mp3", 0.3],
	"explosion": ["effect_explosion.mp3", 1.0],
	"barrel_place": ["object_barrel_place.mp3", 1.0],
	"mine_detonate": ["object_mine_detonate.mp3", 1.0],
	"pickup": ["object_pickup.mp3", 1.0],
	"grenade_bounce": ["shot_grenade_bounce.mp3", 0.4],
	"hit_wall_1": ["shot_hitwall_1.mp3", 1.0],
	"hit_wall_2": ["shot_hitwall_2.mp3", 1.0],
	"hit_wall_3": ["shot_hitwall_3.mp3", 1.0],
	"shot_rocket_fire": ["shot_rocket_fire.mp3", 1.0],
	"mine_place": ["weapon_mine_place.mp3", 1.0],
	"pistol_fire": ["weapon_pistol_fire.mp3", 1.0],
	"railgun_fire": ["weapon_railgun_fire.mp3", 1.0],
	"rocket_fire": ["weapon_rocket_fire.mp3", 1.0],
	"shotgun_fire": ["weapon_shotgun_fire.mp3", 1.0],
	"uzi_fire": ["weapon_uzi_fire.mp3", 1.0],
	"world_end": ["world_end.mp3", 1.0],
	"click": ["world_end.mp3", 1.0],
	"click2": ["click.mp3", 1.0],
	"intro_174": ["intro_174.mp3", 1.0],
	"intro_175": ["intro_175.mp3", 1.0],
	"intro_184": ["intro_184.mp3", 1.0],
	"intro_192": ["intro_192.mp3", 1.0],
	"intro_193": ["intro_193.mp3", 1.0],
}

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _ambience_players: Array[AudioStreamPlayer] = []
var _next_idx: int = 0


# @GeneratedBy:AI
func _ready() -> void:
	for key in SOUND_DEFS.keys():
		var file_name: String = SOUND_DEFS[key][0]
		var path := "res://assets/audio/" + file_name
		var stream: AudioStream = null
		if ResourceLoader.exists(path):
			stream = load(path)
		if stream == null:
			var abs_p := ProjectSettings.globalize_path(path)
			if FileAccess.file_exists(abs_p):
				var bytes := FileAccess.get_file_as_bytes(abs_p)
				var mp3 := AudioStreamMP3.new()
				mp3.data = bytes
				stream = mp3
		if stream != null:
			_streams[key] = stream

	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

	for i in range(3):
		var ap := AudioStreamPlayer.new()
		add_child(ap)
		_ambience_players.append(ap)


# @GeneratedBy:AI
func play_sfx(key: String, vol_scale: float = 1.0) -> void:
	if not SaveData.sound_active:
		return
	if not _streams.has(key):
		return
	var base_vol: float = float(SOUND_DEFS[key][1]) * clampf(vol_scale, 0.0, 1.0)
	if base_vol <= 0.001:
		return
	var p: AudioStreamPlayer = _players[_next_idx]
	_next_idx = (_next_idx + 1) % POOL_SIZE
	p.stream = _streams[key]
	p.volume_db = linear_to_db(base_vol)
	p.play()


# @GeneratedBy:AI
func play_zombie_ambience(sample_idx: int, max_channels: int, vol_ratio: float) -> void:
	if not SaveData.sound_active:
		return
	var active := 0
	for ap in _ambience_players:
		if ap.playing:
			active += 1
	if active >= max_channels:
		return
	var key := "zombie_amb_%d" % ((sample_idx % 4) + 1)
	if not _streams.has(key):
		return
	for ap in _ambience_players:
		if not ap.playing:
			ap.stream = _streams[key]
			ap.volume_db = linear_to_db(clampf(0.4 * vol_ratio, 0.05, 0.6))
			ap.play()
			return


# @GeneratedBy:AI
func stop_ambience() -> void:
	for ap in _ambience_players:
		ap.stop()


# @GeneratedBy:AI
func stop_all() -> void:
	for p in _players:
		p.stop()
	stop_ambience()
