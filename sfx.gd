extends RefCounted
class_name Sfx

# Builds short tones in code, so there are no audio files to ship.
const RATE := 22050

# A tone that slides from one pitch to another and fades out
static func tone(from_hz: float, to_hz: float, seconds: float, volume: float = 0.3) -> AudioStreamWAV:
	var count: int = maxi(1, int(RATE * seconds))
	var data: PackedByteArray = PackedByteArray()
	data.resize(count * 2)           # 16-bit samples, 2 bytes each
	var phase: float = 0.0
	for i in range(count):
		var t: float = float(i) / float(count)
		phase += TAU * lerpf(from_hz, to_hz, t) / float(RATE)
		var env: float = minf(1.0, t * 25.0) * (1.0 - t)   # quick attack, smooth fade
		var sample: float = sin(phase) * env * volume
		data.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))

	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	return stream

# A short rising/falling multi-note chime for milestones and pickups
static func arpeggio(freqs: Array, step_seconds: float, volume: float = 0.26) -> AudioStreamWAV:
	var step_count: int = maxi(1, int(RATE * step_seconds))
	var total: int = step_count * maxi(1, freqs.size())
	var data: PackedByteArray = PackedByteArray()
	data.resize(total * 2)
	var phase: float = 0.0
	for n in range(freqs.size()):
		var hz: float = float(freqs[n])
		var offset: int = n * step_count
		for i in range(step_count):
			var t: float = float(i) / float(step_count)
			phase += TAU * hz / float(RATE)
			var env: float = minf(1.0, t * 18.0) * (1.0 - t * 0.85)
			var sample: float = sin(phase) * env * volume
			data.encode_s16((offset + i) * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))

	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	return stream
