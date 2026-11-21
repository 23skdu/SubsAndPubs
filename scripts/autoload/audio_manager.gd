extends Node

var music_player: AudioStreamPlayer = null
var sfx_player: AudioStreamPlayer = null

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Master"
	add_child(music_player)
	sfx_player = AudioStreamPlayer.new()
	sfx_player.bus = "Master"
	sfx_player.volume_db = -8.0
	add_child(sfx_player)

func _exit_tree() -> void:
	if music_player:
		music_player.stop()
		music_player.stream = null
	if sfx_player:
		sfx_player.stop()
		sfx_player.stream = null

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
	sfx_player.stream = stream
	sfx_player.play()
