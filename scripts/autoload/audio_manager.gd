extends Node

var music_player: AudioStreamPlayer = null
var sfx_player: AudioStreamPlayer = null
var music_volume: float = 1.0
var sfx_volume: float = 0.8

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Master"
	add_child(music_player)
	sfx_player = AudioStreamPlayer.new()
	sfx_player.bus = "Master"
	sfx_player.volume_db = -8.0
	add_child(sfx_player)
	_apply_volumes()

func _exit_tree() -> void:
	if music_player:
		music_player.stop()
		music_player.stream = null
	if sfx_player:
		sfx_player.stop()
		sfx_player.stream = null

func _apply_volumes() -> void:
	if music_player:
		music_player.volume_db = linear_to_db(music_volume)
	if sfx_player:
		sfx_player.volume_db = linear_to_db(sfx_volume) - 8.0

func set_music_volume(v: float) -> void:
	music_volume = clampf(v, 0.0, 1.0)
	_apply_volumes()

func set_sfx_volume(v: float) -> void:
	sfx_volume = clampf(v, 0.0, 1.0)
	_apply_volumes()

func play_music(path: String, loop: bool = true) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var stream: AudioStream = load(path) as AudioStream
	if stream == null:
		push_warning("AudioManager: could not load %s" % path)
		return
	if stream is AudioStreamWAV:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD if loop else AudioStreamWAV.LOOP_DISABLED
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = loop
	music_player.stream = stream
	music_player.play()

func play_sfx(path: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var stream: AudioStream = load(path) as AudioStream
	if stream == null:
		return
	# duck music briefly
	if music_player and music_player.playing:
		music_player.volume_db -= 6.0
		_restore_music_volume()
	sfx_player.stream = stream
	sfx_player.play()

func _restore_music_volume() -> void:
	await get_tree().create_timer(0.2).timeout
	if music_player:
		music_player.volume_db = linear_to_db(music_volume)
