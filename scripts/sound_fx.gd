extends Node

# Self-contained Procedural 2D & 3D Spatial Audio Synthesizer (Zero external WAV files required!)
const MIX_RATE := 22050
const POOL_2D_COUNT := 6
const POOL_3D_COUNT := 10

var streams: Dictionary = {}
var pool_2d: Array[AudioStreamPlayer] = []
var pool_3d: Array[AudioStreamPlayer3D] = []
var idx_2d := 0
var idx_3d := 0
var is_muted := false
var master_volume := 1.0
var sfx_volume := 1.0
var ambience_volume := 1.0
var ambience_players: Array[AudioStreamPlayer3D] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_synthesize_sound_library()
	for _i in range(POOL_2D_COUNT):
		var p2 := AudioStreamPlayer.new()
		add_child(p2)
		pool_2d.append(p2)
	for _j in range(POOL_3D_COUNT):
		var p3 := AudioStreamPlayer3D.new()
		p3.unit_size = 7.5
		p3.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(p3)
		pool_3d.append(p3)

	GameState.level_up.connect(func(_lv: int): play_2d("level_up", -3.5))

func toggle_mute() -> bool:
	is_muted = not is_muted
	AudioServer.set_bus_mute(0, is_muted)
	return is_muted

func set_volumes(master_v: float, sfx_v: float, amb_v: float) -> void:
	master_volume = clampf(master_v, 0.0, 1.5)
	sfx_volume = clampf(sfx_v, 0.0, 1.5)
	ambience_volume = clampf(amb_v, 0.0, 1.5)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.0001, master_volume)))
	var amb_offset := linear_to_db(maxf(0.0001, ambience_volume))
	for ap in ambience_players:
		if is_instance_valid(ap):
			var base_db := float(ap.get_meta("base_db", -6.0))
			ap.volume_db = base_db + amb_offset
			ap.stream_paused = (ambience_volume <= 0.005)

func play_2d(sfx_id: String, vol_db := -5.0, pitch := 1.0) -> void:
	if is_muted or sfx_volume <= 0.005 or not streams.has(sfx_id) or pool_2d.is_empty():
		return
	var p := pool_2d[idx_2d]
	idx_2d = (idx_2d + 1) % pool_2d.size()
	p.stream = streams[sfx_id]
	p.volume_db = vol_db + linear_to_db(maxf(0.0001, sfx_volume))
	p.pitch_scale = clampf(pitch, 0.55, 1.85)
	p.play()

func play_3d(sfx_id: String, world_pos: Vector3, vol_db := -2.0, pitch := 1.0, max_dist := 48.0) -> void:
	if is_muted or sfx_volume <= 0.005 or not streams.has(sfx_id) or pool_3d.is_empty():
		return
	var p := pool_3d[idx_3d]
	idx_3d = (idx_3d + 1) % pool_3d.size()
	p.stream = streams[sfx_id]
	p.global_position = world_pos
	p.volume_db = vol_db + linear_to_db(maxf(0.0001, sfx_volume))
	p.max_distance = max_dist
	p.pitch_scale = clampf(pitch, 0.50, 1.85)
	p.play()

func attach_world_ambience(world: Node3D) -> void:
	if not is_instance_valid(world):
		return
	ambience_players.clear()
	var amb_off := linear_to_db(maxf(0.0001, ambience_volume))
	if streams.has("loop_waterfall"):
		var wf_p := AudioStreamPlayer3D.new()
		wf_p.name = "WaterfallSpatialAudio"
		wf_p.stream = streams["loop_waterfall"]
		wf_p.position = Vector3(88.0, 4.5, -9.8)
		wf_p.unit_size = 14.0
		wf_p.max_distance = 115.0
		wf_p.set_meta("base_db", -5.5)
		wf_p.volume_db = -5.5 + amb_off
		wf_p.autoplay = true
		world.add_child(wf_p)
		ambience_players.append(wf_p)
	if streams.has("loop_volcano"):
		var vc_p := AudioStreamPlayer3D.new()
		vc_p.name = "VolcanoSpatialAudio"
		vc_p.stream = streams["loop_volcano"]
		vc_p.position = Vector3(0.0, 22.0, -216.0)
		vc_p.unit_size = 18.0
		vc_p.max_distance = 130.0
		vc_p.set_meta("base_db", -6.5)
		vc_p.volume_db = -6.5 + amb_off
		vc_p.autoplay = true
		world.add_child(vc_p)
		ambience_players.append(vc_p)

func _make_wav(samples: PackedFloat32Array, loop_mode := AudioStreamWAV.LOOP_DISABLED) -> AudioStreamWAV:
	var n := samples.size()
	var bytes := PackedByteArray()
	bytes.resize(n * 2)
	for i in range(n):
		var s := clampi(int(samples[i] * 32760.0), -32767, 32767)
		bytes.encode_s16(i * 2, s)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.loop_mode = loop_mode
	if loop_mode != AudioStreamWAV.LOOP_DISABLED:
		wav.loop_begin = 0
		wav.loop_end = n
	wav.data = bytes
	return wav

func _synthesize_sound_library() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 90210

	# 1. Wood Chop (Resonant timber thud + crisp bark crack)
	var n_wc := int(MIX_RATE * 0.19)
	var s_wc := PackedFloat32Array(); s_wc.resize(n_wc)
	for i in range(n_wc):
		var t := float(i) / MIX_RATE
		var thud := sin(TAU * (145.0 - t * 280.0) * t) * exp(-t * 28.0) * 0.72
		var crack := rng.randf_range(-1.0, 1.0) * exp(-t * 48.0) * 0.48
		s_wc[i] = thud + crack
	streams["wood_chop"] = _make_wav(s_wc)

	# 2. Stone Mine (Heavy rock thump + flint grit)
	var n_sm := int(MIX_RATE * 0.20)
	var s_sm := PackedFloat32Array(); s_sm.resize(n_sm)
	for i in range(n_sm):
		var t := float(i) / MIX_RATE
		var rock := sin(TAU * 112.0 * t) * exp(-t * 24.0) * 0.58 + sin(TAU * 420.0 * t) * exp(-t * 40.0) * 0.25
		var grit := rng.randf_range(-1.0, 1.0) * exp(-t * 34.0) * 0.45
		s_sm[i] = rock + grit
	streams["stone_mine"] = _make_wav(s_sm)

	# 3. Metal / Crystal Clink (Harmonic iron-crystal pick ring!)
	var n_mc := int(MIX_RATE * 0.30)
	var s_mc := PackedFloat32Array(); s_mc.resize(n_mc)
	for i in range(n_mc):
		var t := float(i) / MIX_RATE
		var ring := (sin(TAU * 1180.0 * t) * 0.42 + sin(TAU * 1795.0 * t) * 0.32 + sin(TAU * 2640.0 * t) * 0.20) * exp(-t * 13.5)
		var spark := rng.randf_range(-1.0, 1.0) * exp(-t * 60.0) * 0.40
		s_mc[i] = ring + spark
	streams["metal_clink"] = _make_wav(s_mc)

	# 4. Bush Rustle (Soft Band-Limited Foliage Gather Swish)
	var n_br := int(MIX_RATE * 0.22)
	var s_br := PackedFloat32Array(); s_br.resize(n_br)
	var prev_lp := 0.0
	for i in range(n_br):
		var t := float(i) / MIX_RATE
		var env := sin(clampf(t / 0.22, 0.0, 1.0) * PI) * 0.55
		var raw := rng.randf_range(-1.0, 1.0)
		prev_lp = lerpf(prev_lp, raw, 0.34)
		s_br[i] = (raw - prev_lp * 0.55) * env
	streams["bush_rustle"] = _make_wav(s_br)

	# 5. Spear Thrust / Melee Swing Whoosh
	var n_sp := int(MIX_RATE * 0.18)
	var s_sp := PackedFloat32Array(); s_sp.resize(n_sp)
	var lp_sp := 0.0
	for i in range(n_sp):
		var t := float(i) / MIX_RATE
		var env := sin(clampf(t / 0.18, 0.0, 1.0) * PI)
		lp_sp = lerpf(lp_sp, rng.randf_range(-1.0, 1.0), 0.22 + env * 0.25)
		s_sp[i] = lp_sp * env * 0.65
	streams["spear_thrust"] = _make_wav(s_sp)

	# 6. Bow Twang & Arrow Release
	var n_bw := int(MIX_RATE * 0.26)
	var s_bw := PackedFloat32Array(); s_bw.resize(n_bw)
	for i in range(n_bw):
		var t := float(i) / MIX_RATE
		var str_vib := (sin(TAU * 138.0 * t) + 0.5 * sin(TAU * 276.0 * t)) * exp(-t * 15.0) * 0.45
		var zip := rng.randf_range(-1.0, 1.0) * exp(-t * 32.0) * 0.35
		s_bw[i] = str_vib + zip
	streams["bow_twang"] = _make_wav(s_bw)

	# 7. Longneck Rifle Crack
	var n_rf := int(MIX_RATE * 0.34)
	var s_rf := PackedFloat32Array(); s_rf.resize(n_rf)
	var lp_rf := 0.0
	for i in range(n_rf):
		var t := float(i) / MIX_RATE
		var bang := sin(TAU * (190.0 - t * 240.0) * t) * exp(-t * 20.0) * 0.65
		lp_rf = lerpf(lp_rf, rng.randf_range(-1.0, 1.0), 0.42)
		s_rf[i] = clampf(bang + lp_rf * exp(-t * 16.0) * 0.70, -0.98, 0.98)
	streams["rifle_crack"] = _make_wav(s_rf)

	# 8. Hit Flesh / Combat Strike
	var n_hf := int(MIX_RATE * 0.16)
	var s_hf := PackedFloat32Array(); s_hf.resize(n_hf)
	for i in range(n_hf):
		var t := float(i) / MIX_RATE
		s_hf[i] = sin(TAU * (98.0 - t * 140.0) * t) * exp(-t * 26.0) * 0.68 + rng.randf_range(-1.0, 1.0) * exp(-t * 45.0) * 0.30
	streams["hit_flesh"] = _make_wav(s_hf)

	# 9. Torpor Knockout Chime & Heavy Drop
	var n_ko := int(MIX_RATE * 0.48)
	var s_ko := PackedFloat32Array(); s_ko.resize(n_ko)
	for i in range(n_ko):
		var t := float(i) / MIX_RATE
		var f := lerpf(620.0, 240.0, clampf(t / 0.42, 0.0, 1.0))
		s_ko[i] = sin(TAU * f * t) * exp(-t * 5.8) * 0.55 + sin(TAU * 72.0 * t) * exp(-t * 11.0) * 0.38
	streams["torpor_ko"] = _make_wav(s_ko)

	# 10. Taming Complete / Milestone Harmonic Fanfare
	var n_tm := int(MIX_RATE * 0.62)
	var s_tm := PackedFloat32Array(); s_tm.resize(n_tm)
	var notes_tm := [392.0, 493.88, 587.33, 783.99]
	for i in range(n_tm):
		var t := float(i) / MIX_RATE
		var n_idx := clampi(int(t / 0.13), 0, 3)
		var local_t := t - float(n_idx) * 0.13
		var fq: float = notes_tm[n_idx]
		s_tm[i] = (sin(TAU * fq * t) * 0.45 + sin(TAU * fq * 2.0 * t) * 0.16) * exp(-local_t * 6.5)
	streams["tame_chime"] = _make_wav(s_tm)

	# 11. Level Up Warm Chord
	var n_lv := int(MIX_RATE * 0.56)
	var s_lv := PackedFloat32Array(); s_lv.resize(n_lv)
	for i in range(n_lv):
		var t := float(i) / MIX_RATE
		var env := exp(-t * 4.2)
		s_lv[i] = (sin(TAU * 440.0 * t) + sin(TAU * 554.37 * t) * 0.8 + sin(TAU * 659.25 * t) * 0.8) * 0.24 * env
	streams["level_up"] = _make_wav(s_lv)

	# 12. 3D Spatial Predator Warning Growl / Roar (Raptors, Tyrannus, Spinosaurus!)
	var n_gr := int(MIX_RATE * 0.68)
	var s_gr := PackedFloat32Array(); s_gr.resize(n_gr)
	var lp_gr := 0.0
	for i in range(n_gr):
		var t := float(i) / MIX_RATE
		var env := sin(clampf(t / 0.68, 0.0, 1.0) * PI)
		var f0 := 78.0 + sin(t * 19.0) * 12.0 - t * 22.0
		var saw := fmod(t * f0, 1.0) * 2.0 - 1.0
		lp_gr = lerpf(lp_gr, rng.randf_range(-1.0, 1.0), 0.18)
		s_gr[i] = (saw * 0.46 + sin(TAU * f0 * 1.5 * t) * 0.28 + lp_gr * 0.42) * env * 0.85
	streams["predator_growl"] = _make_wav(s_gr)

	# 13. Water Splash & UI Click
	var n_sw := int(MIX_RATE * 0.28)
	var s_sw := PackedFloat32Array(); s_sw.resize(n_sw)
	var lp_sw := 0.0
	for i in range(n_sw):
		var t := float(i) / MIX_RATE
		lp_sw = lerpf(lp_sw, rng.randf_range(-1.0, 1.0), 0.16)
		s_sw[i] = lp_sw * exp(-t * 10.5) * 0.72
	streams["splash_swim"] = _make_wav(s_sw)

	var n_ui := int(MIX_RATE * 0.045)
	var s_ui := PackedFloat32Array(); s_ui.resize(n_ui)
	for i in range(n_ui):
		var t := float(i) / MIX_RATE
		s_ui[i] = sin(TAU * 880.0 * t) * exp(-t * 75.0) * 0.35
	streams["ui_click"] = _make_wav(s_ui)

	# 14. Seamless 3D Waterfall Roar & Mount Ignis Volcano Rumble Loops (1.5s crossfaded seamless buffers!)
	var n_loop := int(MIX_RATE * 1.5)
	var s_wf := PackedFloat32Array(); s_wf.resize(n_loop)
	var s_vc := PackedFloat32Array(); s_vc.resize(n_loop)
	var lp_w1 := 0.0
	var lp_v1 := 0.0
	for i in range(n_loop):
		var raw_w := rng.randf_range(-1.0, 1.0)
		lp_w1 = lerpf(lp_w1, raw_w, 0.24)
		s_wf[i] = lp_w1 * 0.42
		var t_v := float(i) / float(n_loop)
		lp_v1 = lerpf(lp_v1, rng.randf_range(-1.0, 1.0), 0.045)
		s_vc[i] = lp_v1 * 0.62 + sin(TAU * 36.0 * t_v * 1.5) * 0.16
	# Crossfade last 1500 samples with start for click-free seamless looping
	for cf in range(1500):
		var a := float(cf) / 1500.0
		var tail_i := n_loop - 1500 + cf
		s_wf[tail_i] = lerpf(s_wf[tail_i], s_wf[cf], a)
		s_vc[tail_i] = lerpf(s_vc[tail_i], s_vc[cf], a)
	streams["loop_waterfall"] = _make_wav(s_wf, AudioStreamWAV.LOOP_FORWARD)
	streams["loop_volcano"] = _make_wav(s_vc, AudioStreamWAV.LOOP_FORWARD)
