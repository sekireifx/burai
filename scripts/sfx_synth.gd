extends RefCounted
class_name BuraiSfx

const RATE := 22050

static func build(kind: String) -> AudioStreamWAV:
	var durations := {"foot":0.075, "cloth":0.13, "wood":0.20, "steel":0.27}
	var length := int(float(durations.get(kind, 0.12)) * RATE)
	var bytes := PackedByteArray()
	bytes.resize(length * 2)
	for i in range(length):
		var t := float(i) / RATE
		var envelope := exp(-t * (35.0 if kind == "steel" else 48.0))
		var grain := sin(float(i) * 12.9898) * sin(float(i) * 78.233)
		var sample := 0.0
		match kind:
			"foot":
				sample = (sin(TAU * 72.0 * t) * 0.50 + sin(TAU * 39.0 * t) * 0.22 + grain * 0.15) * envelope
			"cloth":
				sample = (sin(TAU * 210.0 * t) * 0.08 + grain * 0.40) * envelope
			"wood":
				sample = (sin(TAU * 420.0 * t) * 0.55 + sin(TAU * 970.0 * t) * 0.24 + grain * 0.19) * envelope
			"steel":
				sample = (sin(TAU * 840.0 * t) * 0.24 + sin(TAU * 1380.0 * t) * 0.18 + sin(TAU * 2310.0 * t) * 0.12 + grain * 0.16) * envelope
		var value := clampi(roundi(sample * 32767.0), -32767, 32767)
		bytes[i * 2] = value & 0xff
		bytes[i * 2 + 1] = (value >> 8) & 0xff
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = bytes
	return stream
