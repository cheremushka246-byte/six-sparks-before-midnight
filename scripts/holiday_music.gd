extends Node

const SAMPLE_RATE := 22050.0
const BEAT := 0.27
const MELODY: Array[float] = [
	523.25, 659.25, 783.99, 659.25,
	587.33, 698.46, 880.0, 698.46,
	523.25, 587.33, 659.25, 783.99,
	698.46, 659.25, 587.33, 523.25
]
const BASS: Array[float] = [130.81, 174.61, 196.0, 174.61]

var player: AudioStreamPlayer
var playback: AudioStreamGeneratorPlayback
var music_time := 0.0


func _ready() -> void:
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = SAMPLE_RATE
	generator.buffer_length = 0.5

	player = AudioStreamPlayer.new()
	player.stream = generator
	player.volume_db = -17.0
	add_child(player)
	player.play()
	playback = player.get_stream_playback() as AudioStreamGeneratorPlayback


func _process(_delta: float) -> void:
	if playback == null:
		return

	var frames := playback.get_frames_available()
	for _index in range(frames):
		var note_index := int(music_time / BEAT) % MELODY.size()
		var beat_time := fposmod(music_time, BEAT)
		var bass_index := int(note_index / 4) % BASS.size()
		var melody_hz := MELODY[note_index]
		var bass_hz := BASS[bass_index]

		var attack := minf(1.0, beat_time * 45.0)
		var release := minf(1.0, (BEAT - beat_time) * 18.0)
		var envelope := attack * release

		var melody := sin(TAU * melody_hz * music_time)
		melody += sin(TAU * melody_hz * 2.0 * music_time) * 0.22
		var bass := sin(TAU * bass_hz * music_time) * 0.28
		var sample := (melody * 0.12 + bass * 0.07) * envelope

		playback.push_frame(Vector2(sample, sample))
		music_time += 1.0 / SAMPLE_RATE
