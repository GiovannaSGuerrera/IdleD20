extends Node
## Original synthesized cues. No external samples.

const RATE := 22050
const CUES := {
	"attack": [145.0, 62.0, 0.10],
	"magic": [330.0, 660.0, 0.22],
	"hit": [93.0, 46.0, 0.13],
	"heal": [392.0, 587.0, 0.22],
	"victory": [392.0, 784.0, 0.47],
	"defeat": [220.0, 98.0, 0.44],
	"ui": [520.0, 650.0, 0.08],
}
var streams := {}
var players: Array[AudioStreamPlayer] = []
var ambience := AudioStreamPlayer.new()
var level := 0.55
var effects_level := 0.8
var ambience_level := 0.5

func _ready() -> void:
	for cue in CUES:
		var params: Array = CUES[cue]
		streams[cue] = _synthesize(params[0], params[1], params[2])
	for index in 3:
		var player := AudioStreamPlayer.new()
		add_child(player)
		players.append(player)
	add_child(ambience)
	ambience.stream = _synthesize(55.0, 55.0, 4.0, true)
	if DisplayServer.get_name() != "headless":
		ambience.play()
	set_level(level)

func set_level(value: float) -> void:
	level = clampf(value, 0.0, 1.0)
	ambience.volume_db = linear_to_db(maxf(level * ambience_level * 0.12, 0.00001))

func _process(_delta: float) -> void:
	ambience.stream_paused = level <= 0.0 or ambience_level <= 0.0 or get_window().mode == Window.MODE_MINIMIZED

func cue(key: String) -> void:
	if DisplayServer.get_name() == "headless" or level <= 0.0 or effects_level <= 0.0 or get_window().mode == Window.MODE_MINIMIZED:
		return
	for player in players:
		if not player.playing:
			player.stream = streams[key]
			player.volume_db = linear_to_db(level * effects_level * (0.65 if key == "hit" else 1.0))
			player.play()
			return

func battle_round(events: Array[Dictionary]) -> void:
	var primary := "attack"
	var landed := false
	for event in events:
		if event.action == "heal":
			primary = "heal"
		elif event.action != "attack" and primary != "heal":
			primary = "magic"
		if event.has("roll") and event.amount > 0:
			landed = true
	if not events.is_empty():
		cue(primary)
		if landed:
			cue("hit")

func _synthesize(start: float, finish: float, duration: float, loop := false) -> AudioStreamWAV:
	var frames := int(duration * RATE)
	var pcm := PackedByteArray()
	pcm.resize(frames * 2)
	var phase := 0.0
	for i in frames:
		var t := float(i) / frames
		var envelope := minf(t * 38.0, 1.0) * pow(1.0 - t, 2)
		if loop:
			envelope = 0.45 + 0.25 * cos(TAU * t)
		phase += TAU * lerpf(start, finish, t) / RATE
		var sample := (sin(phase) + sin(phase * 2.0) * 0.24) * envelope
		pcm.encode_s16(i * 2, int(sample * 6800.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = pcm
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = frames
	return stream
