extends Node

# Code adapted from KidsCanCode (Starter Kit Match-3), extended with SFX bus + ambient music

var num_players = 12
var bus = &"SFX"

var available = []
var queue = []

var active_sounds = {}
var _music_player: AudioStreamPlayer = null
var _music_started := false

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus(&"SFX")
	_ensure_bus(&"Music")
	for i in num_players:
		var p = AudioStreamPlayer.new()
		add_child(p)
		available.append(p)
		p.volume_db = -10
		p.finished.connect(_on_stream_finished.bind(p))
		p.bus = bus
	_setup_music()

func _ensure_bus(bus_name: StringName) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var idx := AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, &"Master")

func _setup_music() -> void:
	var path := "res://sounds/lighthouse_theme.mp3"
	if not ResourceLoader.exists(path):
		return
	var stream = load(path)
	if stream == null:
		return
	if "loop" in stream:
		stream.set("loop", true)
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "AmbientMusic"
	_music_player.bus = &"Music"
	_music_player.volume_db = -6.0
	_music_player.stream = stream
	add_child(_music_player)

func _input(event: InputEvent) -> void:
	if _music_started or _music_player == null:
		return
	var pressed := false
	if event is InputEventMouseButton and event.pressed:
		pressed = true
	elif event is InputEventScreenTouch and event.pressed:
		pressed = true
	elif event is InputEventKey and event.pressed and not event.echo:
		pressed = true
	if pressed:
		_music_started = true
		_music_player.play()

func _on_stream_finished(player):
	for path in active_sounds.keys():
		if active_sounds[path].has(player):
			active_sounds[path].erase(player)
			if active_sounds[path].is_empty():
				active_sounds.erase(path)
			break
	available.append(player)

func play(sound_path: String, allow_overlap: bool = false, pitch: float = 1.0, volume: float = 1.0):
	if allow_overlap:
		queue.append({"path": sound_path, "overlap": true, "pitch": pitch, "volume": volume})
	else:
		if not active_sounds.has(sound_path) and not _is_in_queue(sound_path):
			queue.append({"path": sound_path, "overlap": false, "pitch": pitch, "volume": volume})

func _is_in_queue(sound_path: String) -> bool:
	for item in queue:
		if item["path"] == sound_path:
			return true
	return false

func _process(_delta):
	if not queue.is_empty() and not available.is_empty():
		var data = queue.pop_front()
		var sound_path = data["path"]
		var player = available[0]
		available.pop_front()
		
		if not data["overlap"]:
			if not active_sounds.has(sound_path):
				active_sounds[sound_path] = []
			active_sounds[sound_path].append(player)
		
		player.stream = load(sound_path)
		player.pitch_scale = data["pitch"]
		
		player.volume_db = linear_to_db(data["volume"])
		
		player.play()

# Utility for decibels

func linear_to_db(linear: float) -> float:
	if linear > 0:
		return 20.0 * log(linear) / log(10.0)
	return -80.0
