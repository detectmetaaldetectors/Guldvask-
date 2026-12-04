extends Node
## Geluidjes (gemaakt met tools_sfx.py, nagemaakt van de webversie) en trillen.

var muted = false:
	set(v):
		muted = v
		AudioServer.set_bus_mute(0, v)
var vibrate = true

var _streams = {}
var _pool: Array[AudioStreamPlayer] = []
var _water: AudioStreamPlayer
var _water_target = 0.0

func _ready() -> void:
	for n in ["plink_gold", "plink_gem", "plink_rare", "coins", "chime", "thud", "scoop", "purr"]:
		_streams[n] = load("res://assets/sfx/%s.wav" % n)
	for i in 8:
		var p = AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	_water = AudioStreamPlayer.new()
	var w: AudioStreamWAV = load("res://assets/sfx/water_loop.wav")
	if w:
		w = w.duplicate()
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = w.get_length() * w.mix_rate
		_water.stream = w
	_water.volume_db = -80.0
	add_child(_water)

func play(name: String, pitch := 1.0) -> void:
	if muted or not _streams.has(name):
		return
	for p in _pool:
		if not p.playing:
			p.stream = _streams[name]
			p.pitch_scale = pitch
			p.play()
			return

func plink(kind: String) -> void:
	match kind:
		"rare": play("plink_rare")
		"gold": play("plink_gold", randf_range(0.94, 1.08))
		_: play("plink_gem", randf_range(0.92, 1.1))

func thud() -> void: play("thud")
func scoop() -> void: play("scoop")
func coins() -> void: play("coins")
func chime() -> void: play("chime")
func purr() -> void: play("purr")

## Hoe hard het water klotst in de pan (0..1).
func set_swirl(amount: float) -> void:
	_water_target = minf(0.55, amount * 0.45)

func _process(delta: float) -> void:
	if _water.stream == null:
		return
	var cur = db_to_linear(_water.volume_db) if _water.playing else 0.0
	cur = lerpf(cur, _water_target, minf(1.0, delta * 12.0))
	if cur > 0.003:
		if not _water.playing:
			_water.play()
		_water.volume_db = linear_to_db(cur)
	elif _water.playing:
		_water.stop()

## Korte tril-feedback (alleen op telefoons).
func buzz(ms: int) -> void:
	if vibrate and OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)
