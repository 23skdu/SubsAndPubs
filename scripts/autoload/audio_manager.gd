extends Node

var music_player: AudioStreamPlayer = null

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Master"
	add_child(music_player)

func play_music(path: String, loop: bool = true) -> void:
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
	var stream: AudioStream = load(path) as AudioStream
	if stream == null:
		return
	var p: AudioStreamPlayer = AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = -8.0
	add_child(p)
	p.play()
	p.finished.connect(func(): p.queue_free())
	if music_player:
		music_player.stop()
