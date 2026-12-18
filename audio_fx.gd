extends Node
class_name CombatAudio

# Pre-baked procedural AudioStreamWAV effects (100% compatible with Godot Web without threads).
const SAMPLE_RATE := 22050
var streams := {}
var players: Array[AudioStreamPlayer] = []
var pool_idx := 0

func _ready():
	for i in 12:
		var p = AudioStreamPlayer.new()
		p.volume_db = -6.0
		add_child(p)
		players.append(p)
	streams["swing"] = _make_whoosh(0.14, 520.0, 180.0, 0.35)
	streams["hit_light"] = _make_impact(0.13, 210.0, 65.0, 0.55)
	streams["hit_heavy"] = _make_impact(0.24, 150.0, 38.0, 0.85)
	streams["guard"] = _make_tone(0.11, 880.0, 620.0, 0.45, true)
	streams["guard_break"] = _make_impact(0.32, 620.0, 90.0, 0.85)
	streams["rasengan"] = _make_rasengan(0.52)
	streams["kunai"] = _make_whoosh(0.10, 1400.0, 520.0, 0.32)
	streams["sub"] = _make_sub(0.22)
	streams["dash"] = _make_whoosh(0.18, 860.0, 220.0, 0.42)
	streams["charge"] = _make_tone(0.22, 240.0, 360.0, 0.25, false)
	streams["land"] = _make_impact(0.11, 110.0, 42.0, 0.38)
	streams["lock"] = _make_tone(0.08, 920.0, 1280.0, 0.28, false)
	streams["knockdown"] = _make_impact(0.28, 120.0, 32.0, 0.75)

func play_sfx(id: String, pitch := 1.0, vol_db := -5.0):
	if not streams.has(id) or players.is_empty(): return
	if OS.has_feature("headless") or DisplayServer.get_name() == "headless": return
	var p = players[pool_idx % players.size()]
	pool_idx += 1
	p.stream = streams[id]
	p.pitch_scale = pitch
	p.volume_db = vol_db
	p.play()

func _pack_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data = PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		var v = int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, v)
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav

func _make_whoosh(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n = int(dur * SAMPLE_RATE)
	var out = PackedFloat32Array()
	out.resize(n)
	var phase = 0.0
	var rng = RandomNumberGenerator.new()
	rng.seed = int(f0 * 17.0)
	for i in n:
		var t = float(i) / float(n)
		var env = sin(t * PI) * (1.0 - t * 0.4)
		var freq = lerpf(f0, f1, t)
		phase += TAU * freq / SAMPLE_RATE
		var noise = rng.randf_range(-1.0, 1.0) * 0.45
		out[i] = (sin(phase) * 0.55 + noise) * env * amp
	return _pack_wav(out)

func _make_impact(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n = int(dur * SAMPLE_RATE)
	var out = PackedFloat32Array()
	out.resize(n)
	var phase = 0.0
	var rng = RandomNumberGenerator.new()
	rng.seed = int(f0 * 31.0)
	for i in n:
		var t = float(i) / float(n)
		var env = exp(-t * 7.5)
		var freq = lerpf(f0, f1, minf(1.0, t * 2.5))
		phase += TAU * freq / SAMPLE_RATE
		var crack = rng.randf_range(-1.0, 1.0) * exp(-t * 18.0) * 0.65
		out[i] = clampf((sin(phase) * 0.8 + crack) * env * amp, -1.0, 1.0)
	return _pack_wav(out)

func _make_tone(dur: float, f0: float, f1: float, amp: float, metallic: bool) -> AudioStreamWAV:
	var n = int(dur * SAMPLE_RATE)
	var out = PackedFloat32Array()
	out.resize(n)
	var p1 = 0.0
	var p2 = 0.0
	for i in n:
		var t = float(i) / float(n)
		var env = exp(-t * (9.0 if metallic else 5.0)) * minf(1.0, t * 35.0)
		var f = lerpf(f0, f1, t)
		p1 += TAU * f / SAMPLE_RATE
		p2 += TAU * (f * 2.41) / SAMPLE_RATE
		var s = sin(p1) * 0.7 + (sin(p2) * 0.35 if metallic else 0.0)
		out[i] = s * env * amp
	return _pack_wav(out)

func _make_rasengan(dur: float) -> AudioStreamWAV:
	var n = int(dur * SAMPLE_RATE)
	var out = PackedFloat32Array()
	out.resize(n)
	var p1 = 0.0
	var p2 = 0.0
	var rng = RandomNumberGenerator.new()
	rng.seed = 777
	for i in n:
		var t = float(i) / float(n)
		var env = sin(t * PI) * 0.85
		p1 += TAU * lerpf(260.0, 540.0, t) / SAMPLE_RATE
		p2 += TAU * lerpf(130.0, 290.0, t) / SAMPLE_RATE
		var wind = rng.randf_range(-1.0, 1.0) * 0.35
		out[i] = (sin(p1) * 0.4 + sin(p2) * 0.35 + wind) * env * 0.65
	return _pack_wav(out)

func _make_sub(dur: float) -> AudioStreamWAV:
	var n = int(dur * SAMPLE_RATE)
	var out = PackedFloat32Array()
	out.resize(n)
	var phase = 0.0
	var rng = RandomNumberGenerator.new()
	rng.seed = 404
	for i in n:
		var t = float(i) / float(n)
		# Smoke puff + hollow wooden log knock
		var puff = rng.randf_range(-1.0, 1.0) * exp(-t * 11.0) * 0.55
		phase += TAU * lerpf(320.0, 140.0, t) / SAMPLE_RATE
		var wood = sin(phase) * exp(-absf(t - 0.18) * 28.0) * 0.65
		out[i] = clampf((puff + wood) * 0.75, -1.0, 1.0)
	return _pack_wav(out)
