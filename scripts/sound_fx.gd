extends Node

# Self-contained Procedural 2D & 3D Spatial Audio Synthesizer (Warm, low-pass filtered organic Foley)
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
		# Realistic close-range reference distance & capped near-field gain so close hits never spike loud!
		p3.unit_size = 2.4
		p3.max_db = -4.5
		p3.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(p3)
		pool_3d.append(p3)

	GameState.level_up.connect(func(_lv: int): play_2d("level_up", -6.5))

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
			var base_db := float(ap.get_meta("base_db", -7.5))
			ap.volume_db = base_db + amb_offset
			ap.stream_paused = (ambience_volume <= 0.005)

func play_2d(sfx_id: String, vol_db := -7.0, pitch := 1.0) -> void:
	if is_muted or sfx_volume <= 0.005 or not streams.has(sfx_id) or pool_2d.is_empty():
		return
	var p := pool_2d[idx_2d]
	idx_2d = (idx_2d + 1) % pool_2d.size()
	p.stream = streams[sfx_id]
	p.volume_db = vol_db + linear_to_db(maxf(0.0001, sfx_volume))
	p.pitch_scale = clampf(pitch, 0.55, 1.85)
	p.play()

func play_3d(sfx_id: String, world_pos: Vector3, vol_db := -6.0, pitch := 1.0, max_dist := 42.0) -> void:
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
		wf_p.unit_size = 12.0
		wf_p.max_db = -5.0
		wf_p.max_distance = 115.0
		wf_p.set_meta("base_db", -7.5)
		wf_p.volume_db = -7.5 + amb_off
		wf_p.autoplay = true
		world.add_child(wf_p)
		ambience_players.append(wf_p)
	if streams.has("loop_volcano"):
		var vc_p := AudioStreamPlayer3D.new()
		vc_p.name = "VolcanoSpatialAudio"
		vc_p.stream = streams["loop_volcano"]
		vc_p.position = Vector3(0.0, 22.0, -216.0)
		vc_p.unit_size = 16.0
		vc_p.max_db = -5.5
		vc_p.max_distance = 130.0
		vc_p.set_meta("base_db", -8.0)
		vc_p.volume_db = -8.0 + amb_off
		vc_p.autoplay = true
		world.add_child(vc_p)
		ambience_players.append(vc_p)

func _make_wav(samples: PackedFloat32Array, loop_mode := AudioStreamWAV.LOOP_DISABLED) -> AudioStreamWAV:
	var n := samples.size()
	var bytes := PackedByteArray()
	bytes.resize(n * 2)
	var fade_in := 64 if loop_mode == AudioStreamWAV.LOOP_DISABLED else 0
	var fade_out := 96 if loop_mode == AudioStreamWAV.LOOP_DISABLED else 0
	for i in range(n):
		var v := samples[i]
		if fade_in > 0 and i < fade_in:
			v *= float(i) / float(fade_in)
		if fade_out > 0 and i > n - fade_out:
			v *= float(n - 1 - i) / float(fade_out)
		# Gentle soft saturation so peaks stay round and click-free
		v = v / (1.0 + absf(v) * 0.45)
		var s := clampi(int(v * 30000.0), -32767, 32767)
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
	var dt := 1.0 / float(MIX_RATE)

	# 1. Wood Chop (Warm, damped timber knock — proper phase integration + 2-pole low-passed wood transient)
	var n_wc := int(MIX_RATE * 0.145)
	var s_wc := PackedFloat32Array(); s_wc.resize(n_wc)
	var ph_wc := 0.0
	var lp_wc1 := 0.0
	var lp_wc2 := 0.0
	for i in range(n_wc):
		var t := float(i) * dt
		var freq := lerpf(132.0, 68.0, clampf(t / 0.055, 0.0, 1.0))
		ph_wc += TAU * freq * dt
		var body := sin(ph_wc) * exp(-t * 34.0) * 0.34
		var wood_res := (sin(TAU * 248.0 * t) * 0.14 + sin(TAU * 386.0 * t) * 0.07) * exp(-t * 52.0)
		lp_wc1 = lerpf(lp_wc1, rng.randf_range(-1.0, 1.0), 0.19)
		lp_wc2 = lerpf(lp_wc2, lp_wc1, 0.22)
		var bark := lp_wc2 * exp(-t * 68.0) * 0.22
		s_wc[i] = body + wood_res + bark
	streams["wood_chop"] = _make_wav(s_wc)

	# 2. Stone Mine (Grounded, dull mineral knock + soft low-passed pebble crumble)
	var n_sm := int(MIX_RATE * 0.14)
	var s_sm := PackedFloat32Array(); s_sm.resize(n_sm)
	var ph_sm := 0.0
	var lp_sm1 := 0.0
	var lp_sm2 := 0.0
	for i in range(n_sm):
		var t := float(i) * dt
		var freq := lerpf(114.0, 62.0, clampf(t / 0.045, 0.0, 1.0))
		ph_sm += TAU * freq * dt
		var thud := sin(ph_sm) * exp(-t * 38.0) * 0.30
		var clack := (sin(TAU * 315.0 * t) * 0.13 + sin(TAU * 510.0 * t) * 0.06) * exp(-t * 58.0)
		lp_sm1 = lerpf(lp_sm1, rng.randf_range(-1.0, 1.0), 0.22)
		lp_sm2 = lerpf(lp_sm2, lp_sm1, 0.24)
		var grit := lp_sm2 * exp(-t * 56.0) * 0.19
		s_sm[i] = thud + clack + grit
	streams["stone_mine"] = _make_wav(s_sm)

	# 3. Metal / Crystal Clink (Muted pick-on-ore tap with gentle, fast-damped iron overtone — no piercing high ring)
	var n_mc := int(MIX_RATE * 0.18)
	var s_mc := PackedFloat32Array(); s_mc.resize(n_mc)
	var ph_mc := 0.0
	var lp_mc := 0.0
	for i in range(n_mc):
		var t := float(i) * dt
		ph_mc += TAU * lerpf(126.0, 74.0, clampf(t / 0.04, 0.0, 1.0)) * dt
		var rock_base := sin(ph_mc) * exp(-t * 36.0) * 0.24
		var chime := (sin(TAU * 560.0 * t) * 0.13 + sin(TAU * 845.0 * t) * 0.07) * exp(-t * 24.0)
		lp_mc = lerpf(lp_mc, rng.randf_range(-1.0, 1.0), 0.20)
		s_mc[i] = rock_base + chime + lp_mc * exp(-t * 64.0) * 0.14
	streams["metal_clink"] = _make_wav(s_mc)

	# 4. Bush Rustle (Quiet, warm organic leaf brush + subtle soft berry pluck — zero high-freq white-noise static)
	var n_br := int(MIX_RATE * 0.19)
	var s_br := PackedFloat32Array(); s_br.resize(n_br)
	var lp_br_hi := 0.0
	var lp_br_lo := 0.0
	var ph_pluck := 0.0
	for i in range(n_br):
		var t := float(i) * dt
		var raw := rng.randf_range(-1.0, 1.0)
		# Smooth warm band-pass between ~220 Hz and ~950 Hz for soft leafy movement
		lp_br_hi = lerpf(lp_br_hi, raw, 0.20)
		lp_br_lo = lerpf(lp_br_lo, lp_br_hi, 0.055)
		var leaf_band := lp_br_hi - lp_br_lo
		# Two gentle staggered leaf-brush swells
		var sw1 := exp(-pow((t - 0.042) / 0.032, 2.0))
		var sw2 := exp(-pow((t - 0.108) / 0.042, 2.0)) * 0.72
		# Tiny muffled stem pluck around t=0.05s
		var tp := maxf(0.0, t - 0.048)
		var pluck := 0.0
		if t >= 0.048 and t <= 0.095:
			ph_pluck += TAU * lerpf(260.0, 145.0, clampf(tp / 0.03, 0.0, 1.0)) * dt
			pluck = sin(ph_pluck) * exp(-tp * 95.0) * 0.11
		s_br[i] = leaf_band * (sw1 + sw2) * 0.26 + pluck
	streams["bush_rustle"] = _make_wav(s_br)

	# 5. Spear Thrust / Melee Swing Whoosh (Quiet, soft low-frequency air swoosh)
	var n_sp := int(MIX_RATE * 0.15)
	var s_sp := PackedFloat32Array(); s_sp.resize(n_sp)
	var lp_sp1 := 0.0
	var lp_sp2 := 0.0
	for i in range(n_sp):
		var t := float(i) * dt
		var env := sin(clampf(t / 0.15, 0.0, 1.0) * PI)
		lp_sp1 = lerpf(lp_sp1, rng.randf_range(-1.0, 1.0), 0.10 + env * 0.08)
		lp_sp2 = lerpf(lp_sp2, lp_sp1, 0.16)
		s_sp[i] = lp_sp2 * env * 0.26
	streams["spear_thrust"] = _make_wav(s_sp)

	# 6. Bow Twang & Arrow Release (Short damped wooden limb thump + soft feathered arrow air swish)
	var n_bw := int(MIX_RATE * 0.18)
	var s_bw := PackedFloat32Array(); s_bw.resize(n_bw)
	var ph_bw := 0.0
	var lp_bw1 := 0.0
	var lp_bw2 := 0.0
	for i in range(n_bw):
		var t := float(i) * dt
		var limb_f := lerpf(152.0, 88.0, clampf(t / 0.065, 0.0, 1.0))
		ph_bw += TAU * limb_f * dt
		var limb := (sin(ph_bw) * 0.24 + sin(ph_bw * 2.0) * 0.07) * exp(-t * 32.0)
		var fletch_env := exp(-pow((t - 0.028) / 0.028, 2.0))
		lp_bw1 = lerpf(lp_bw1, rng.randf_range(-1.0, 1.0), 0.18)
		lp_bw2 = lerpf(lp_bw2, lp_bw1, 0.20)
		s_bw[i] = limb + lp_bw2 * fletch_env * 0.20
	streams["bow_twang"] = _make_wav(s_bw)

	# 7. Longneck Dart Rifle (Damped pneumatic dart thump — punchy yet comfortable on the ears)
	var n_rf := int(MIX_RATE * 0.22)
	var s_rf := PackedFloat32Array(); s_rf.resize(n_rf)
	var ph_rf := 0.0
	var lp_rf1 := 0.0
	var lp_rf2 := 0.0
	for i in range(n_rf):
		var t := float(i) * dt
		ph_rf += TAU * lerpf(158.0, 54.0, clampf(t / 0.07, 0.0, 1.0)) * dt
		var punch := sin(ph_rf) * exp(-t * 28.0) * 0.34
		lp_rf1 = lerpf(lp_rf1, rng.randf_range(-1.0, 1.0), 0.20)
		lp_rf2 = lerpf(lp_rf2, lp_rf1, 0.22)
		s_rf[i] = punch + lp_rf2 * exp(-t * 30.0) * 0.24
	streams["rifle_crack"] = _make_wav(s_rf)

	# 8. Hit Flesh / Combat Strike (Soft, muted low-frequency body thud — no harsh static snap)
	var n_hf := int(MIX_RATE * 0.13)
	var s_hf := PackedFloat32Array(); s_hf.resize(n_hf)
	var ph_hf := 0.0
	var lp_hf1 := 0.0
	var lp_hf2 := 0.0
	for i in range(n_hf):
		var t := float(i) * dt
		ph_hf += TAU * lerpf(94.0, 46.0, clampf(t / 0.06, 0.0, 1.0)) * dt
		var thump := sin(ph_hf) * exp(-t * 34.0) * 0.34
		lp_hf1 = lerpf(lp_hf1, rng.randf_range(-1.0, 1.0), 0.12)
		lp_hf2 = lerpf(lp_hf2, lp_hf1, 0.15)
		s_hf[i] = thump + lp_hf2 * exp(-t * 50.0) * 0.14
	streams["hit_flesh"] = _make_wav(s_hf)

	# 9. Torpor Knockout Chime & Heavy Drop
	var n_ko := int(MIX_RATE * 0.44)
	var s_ko := PackedFloat32Array(); s_ko.resize(n_ko)
	var ph_ko := 0.0
	for i in range(n_ko):
		var t := float(i) * dt
		var f := lerpf(460.0, 210.0, clampf(t / 0.38, 0.0, 1.0))
		ph_ko += TAU * f * dt
		s_ko[i] = sin(ph_ko) * exp(-t * 6.5) * 0.30 + sin(TAU * 66.0 * t) * exp(-t * 12.0) * 0.24
	streams["torpor_ko"] = _make_wav(s_ko)

	# 10. Taming Complete / Milestone Harmonic Fanfare
	var n_tm := int(MIX_RATE * 0.58)
	var s_tm := PackedFloat32Array(); s_tm.resize(n_tm)
	var notes_tm := [392.0, 493.88, 587.33, 783.99]
	for i in range(n_tm):
		var t := float(i) * dt
		var n_idx := clampi(int(t / 0.13), 0, 3)
		var local_t := t - float(n_idx) * 0.13
		var fq: float = notes_tm[n_idx]
		var note_env := sin(minf(1.0, local_t / 0.012) * (PI * 0.5)) * exp(-local_t * 7.2)
		s_tm[i] = (sin(TAU * fq * t) * 0.28 + sin(TAU * fq * 2.0 * t) * 0.08) * note_env
	streams["tame_chime"] = _make_wav(s_tm)

	# 11. Level Up Warm Chord
	var n_lv := int(MIX_RATE * 0.54)
	var s_lv := PackedFloat32Array(); s_lv.resize(n_lv)
	for i in range(n_lv):
		var t := float(i) * dt
		var env := sin(minf(1.0, t / 0.02) * (PI * 0.5)) * exp(-t * 4.5)
		s_lv[i] = (sin(TAU * 440.0 * t) + sin(TAU * 554.37 * t) * 0.75 + sin(TAU * 659.25 * t) * 0.75) * 0.16 * env
	streams["level_up"] = _make_wav(s_lv)

	# 12. 3D Spatial Predator Warning Growl (Deep low-passed guttural chest rumble — no harsh sawtooth buzz)
	var n_gr := int(MIX_RATE * 0.62)
	var s_gr := PackedFloat32Array(); s_gr.resize(n_gr)
	var ph_gr := 0.0
	var lp_gr1 := 0.0
	var lp_gr2 := 0.0
	for i in range(n_gr):
		var t := float(i) * dt
		var env := sin(clampf(t / 0.62, 0.0, 1.0) * PI)
		var f0 := 68.0 + sin(t * 21.0) * 7.0 - t * 16.0
		ph_gr += TAU * f0 * dt
		var vocal := sin(ph_gr) * 0.24 + sin(ph_gr * 2.0) * 0.12 + sin(ph_gr * 3.0) * 0.05
		lp_gr1 = lerpf(lp_gr1, rng.randf_range(-1.0, 1.0), 0.09)
		lp_gr2 = lerpf(lp_gr2, lp_gr1, 0.12)
		var breath := lp_gr2 * (0.65 + 0.35 * sin(ph_gr))
		s_gr[i] = (vocal + breath * 0.24) * env * 0.80
	streams["predator_growl"] = _make_wav(s_gr)

	# 13. Water Splash, Item Pickup, Eat & Soft UI Click
	var n_sw := int(MIX_RATE * 0.26)
	var s_sw := PackedFloat32Array(); s_sw.resize(n_sw)
	var lp_sw1 := 0.0
	var lp_sw2 := 0.0
	for i in range(n_sw):
		var t := float(i) * dt
		lp_sw1 = lerpf(lp_sw1, rng.randf_range(-1.0, 1.0), 0.14)
		lp_sw2 = lerpf(lp_sw2, lp_sw1, 0.18)
		s_sw[i] = lp_sw2 * exp(-t * 12.0) * 0.38
	streams["splash_swim"] = _make_wav(s_sw)

	var n_pk := int(MIX_RATE * 0.09)
	var s_pk := PackedFloat32Array(); s_pk.resize(n_pk)
	var ph_pk := 0.0
	for i in range(n_pk):
		var t := float(i) * dt
		ph_pk += TAU * lerpf(240.0, 360.0, clampf(t / 0.07, 0.0, 1.0)) * dt
		s_pk[i] = sin(ph_pk) * exp(-t * 42.0) * 0.22
	streams["pickup"] = _make_wav(s_pk)

	var n_et := int(MIX_RATE * 0.14)
	var s_et := PackedFloat32Array(); s_et.resize(n_et)
	var lp_et := 0.0
	for i in range(n_et):
		var t := float(i) * dt
		lp_et = lerpf(lp_et, rng.randf_range(-1.0, 1.0), 0.14)
		var bite_env := exp(-pow((t - 0.03) / 0.02, 2.0)) + exp(-pow((t - 0.09) / 0.022, 2.0)) * 0.65
		s_et[i] = lp_et * bite_env * 0.22
	streams["eat"] = _make_wav(s_et)

	var n_ui := int(MIX_RATE * 0.038)
	var s_ui := PackedFloat32Array(); s_ui.resize(n_ui)
	for i in range(n_ui):
		var t := float(i) * dt
		s_ui[i] = sin(TAU * 620.0 * t) * exp(-t * 95.0) * 0.20
	streams["ui_click"] = _make_wav(s_ui)

	# 14. Seamless 3D Waterfall Roar & Mount Ignis Volcano Rumble Loops (1.5s crossfaded seamless buffers!)
	var n_loop := int(MIX_RATE * 1.5)
	var s_wf := PackedFloat32Array(); s_wf.resize(n_loop)
	var s_vc := PackedFloat32Array(); s_vc.resize(n_loop)
	var lp_w1 := 0.0
	var lp_w2 := 0.0
	var lp_v1 := 0.0
	for i in range(n_loop):
		lp_w1 = lerpf(lp_w1, rng.randf_range(-1.0, 1.0), 0.18)
		lp_w2 = lerpf(lp_w2, lp_w1, 0.22)
		s_wf[i] = lp_w2 * 0.30
		var t_v := float(i) / float(n_loop)
		lp_v1 = lerpf(lp_v1, rng.randf_range(-1.0, 1.0), 0.042)
		s_vc[i] = lp_v1 * 0.44 + sin(TAU * 36.0 * t_v * 1.5) * 0.11
	for cf in range(1500):
		var a := float(cf) / 1500.0
		var tail_i := n_loop - 1500 + cf
		s_wf[tail_i] = lerpf(s_wf[tail_i], s_wf[cf], a)
		s_vc[tail_i] = lerpf(s_vc[tail_i], s_vc[cf], a)
	streams["loop_waterfall"] = _make_wav(s_wf, AudioStreamWAV.LOOP_FORWARD)
	streams["loop_volcano"] = _make_wav(s_vc, AudioStreamWAV.LOOP_FORWARD)
