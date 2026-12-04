extends Control
## De goudpan in vijf echte stappen:
## 1 zeven, 2 onderdompelen en klei losmaken, 3 schudden (het goud zakt), 4 kantelen en spoelen
## (water en licht zand stromen over de voorrand), 5 rondjes draaien en het goud opzuigen.
## Overgezet uit pan.js van de webversie; coördinaten in de pan zijn een eenheidscirkel.

signal phase_changed(stage: String)
signal meters_changed(m: Dictionary)
signal lost_find(type: String)
signal covered
signal empty_tap
signal collected(type: String)
signal done(lost: int)

const TAU_ := TAU
# Hoe makkelijk iets meespoelt (1 = licht zand).
const MOBILITY := {"gold_flake": 0.35, "gold_grain": 0.22, "gold_nugget": 0.05, "gem": 0.4, "ore": 0.3, "relic": 0.25}
const BIG_RELICS := ["fossil", "meteorite"]
const BLACK_A := Color("#24211e")
const BLACK_B := Color("#34302b")

var stage = "empty"
var grains: Array = []
var pebbles: Array = []
var finds: Array = []
var sieve_finds: Array = []
var stones: Array = []
var lumps: Array = []
var roots: Array = []
var fx: Array = []
var floaters: Array = []
var time = 0.0
var shake = 0.0
var tilt = 0.0
var touch_tilt = 0.0
var hold_shake = false
var hold_tilt = false
var hold_sieve = false
var hold_knead = false
var sensor_tilt = 0.0
var sensor_shake = 0.0
var spin = 0.0
var swirl_angle = 0.0
var energy = 0.0
var dir = 1.0
var swirl_total = 0.0
var sieve_energy = 0.0
var wob = Vector2.ZERO
var initial_sand = 1
var lost_this_pan = 0
var warned_loss = false
var _kn = 0.0
var _meter_t = 0.0
var _all_btn = false
var _timer_token = {"stones": 0, "soak": 0, "done": 0}
var pointer = null   # {pos, start, moved}

# Instellingen die het hoofdscherm aanlevert
var location: Dictionary = Data.LOCATIONS.adelfors
var loc_key = "adelfors"
var pan_key = "tin"
var has_sieve = false
var has_loupe = false
var night = 0.0

var cx = 0.0
var cy = 0.0
var R = 100.0
var _font: Font

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	_font = get_theme_default_font()
	resized.connect(_on_resized)
	_on_resized()

func _on_resized() -> void:
	cx = size.x / 2.0
	cy = size.y / 2.0 + 6.0
	R = maxf(40.0, minf(size.x * 0.38, size.y * 0.4))

func phase() -> String:
	return stage

func set_stage(s: String) -> void:
	if s == stage:
		return
	stage = s
	phase_changed.emit(s)

func _later(key: String, sec: float, fn: Callable) -> void:
	_timer_token[key] += 1
	var tok: int = _timer_token[key]
	get_tree().create_timer(sec).timeout.connect(func():
		if _timer_token[key] == tok:
			fn.call())

# ---------- hulpjes ----------
static func rnd(a: float, b: float) -> float:
	return a + randf() * (b - a)

static func rnd_int(a: int, b: int) -> int:
	return randi_range(a, b)

static func in_disk(r_max: float) -> Vector2:
	var a = randf() * TAU
	var r = sqrt(randf()) * r_max
	return Vector2(cos(a) * r, sin(a) * r)

static func shape_points(n: int, wobble: float) -> PackedVector2Array:
	var pts = PackedVector2Array()
	for i in n:
		var a = float(i) / n * TAU
		var k = 1.0 - wobble + randf() * wobble * 2.0
		pts.append(Vector2(cos(a) * k, sin(a) * k))
	return pts

static func pick_weighted(table: Dictionary) -> String:
	var total = 0.0
	for k in table:
		total += table[k]
	var r = randf() * total
	for k in table:
		r -= table[k]
		if r <= 0.0:
			return k
	return table.keys()[0]

static func grey(g: int, d1: int, d2: int) -> Color:
	return Color8(g, g - d1, g - d2)

static func shade(c: Color, amt: float) -> Color:
	var d = amt / 255.0
	return Color(clampf(c.r + d, 0, 1), clampf(c.g + d, 0, 1), clampf(c.b + d, 0, 1), c.a)

# ---------- Stap 0: grind scheppen ----------
func scoop() -> void:
	if stage != "empty":
		return
	var loc = location
	var sand: Array = loc.sand
	grains = []
	for i in 330:
		var p = in_disk(0.82)
		grains.append({"x": p.x, "y": p.y, "z": randf(), "kind": "sand", "c": Color(sand[i % sand.size()]), "s": rnd(1.6, 3.3), "w": 1.0, "k": rnd(0.7, 1.3), "fall": -1.0, "a": 1.0})
	for i in 46:
		var p = in_disk(0.8)
		grains.append({"x": p.x, "y": p.y, "z": randf(), "kind": "black", "c": BLACK_A if i % 2 else BLACK_B, "s": rnd(1.3, 2.1), "w": 0.3, "k": rnd(0.7, 1.3), "fall": -1.0, "a": 1.0})
	initial_sand = 330
	# grote stenen blijven in de zeef liggen
	stones = []
	for i in rnd_int(5, 8):
		var p = in_disk(0.68)
		var g = rnd_int(100, 150)
		stones.append({"x": p.x, "y": p.y, "s": rnd(15, 22) * (R / 150.0), "c": grey(g, 6, 14), "pts": shape_points(10, 0.15), "rot": randf() * TAU, "out": null})
	# middelgrote steentjes vallen door de zeef en moet je later uit de pan tikken
	pebbles = []
	for i in rnd_int(2, 4):
		var p = in_disk(0.7)
		var g = rnd_int(95, 140)
		pebbles.append({"x": p.x, "y": p.y, "z": rnd(0.3, 0.9), "s": rnd(7, 10) * (R / 150.0), "c": grey(g, 8, 16), "pts": shape_points(9, 0.18), "rot": randf() * TAU, "out": null, "w": 0.3, "kind": "pebble", "target": 0.6, "k": 1.0})
	# vondsten
	var fr: Array = loc.finds
	var n: int = rnd_int(fr[0], fr[1]) + int(Data.PANS[pan_key].bonus)
	finds = []
	sieve_finds = []
	var has_gold = false
	for i in n:
		var type = pick_weighted(loc.table)
		if Data.FINDS[type].kind == "gold":
			has_gold = true
		var f = make_find(type)
		if BIG_RELICS.has(type):
			sieve_finds.append(f)
		else:
			finds.append(f)
	if not has_gold:
		finds.append(make_find("flake"))
	# kleiklonten en wortels voor stap 2
	lumps = []
	for i in rnd_int(3, 5):
		var p = in_disk(0.62)
		lumps.append({"x": p.x, "y": p.y, "s": rnd(13, 19) * (R / 150.0), "hp": 3, "pts": shape_points(10, 0.2), "hit": 0.0, "hide": null, "rub": 0.0})
	# soms zit een vondst verstopt in een kleiklont
	if finds.size() > 1 and randf() < 0.6:
		var f0: Dictionary = finds[0]
		f0.in_lump = true
		lumps[0].hide = f0
	roots = []
	for i in rnd_int(1, 2):
		var p = in_disk(0.5)
		roots.append({"x": p.x, "y": p.y, "a": randf() * TAU, "len": rnd(0.35, 0.55), "out": null, "bends": [rnd(-0.4, 0.4), rnd(-0.4, 0.4), rnd(-0.4, 0.4)]})
	lost_this_pan = 0
	warned_loss = false
	shake = 0.0; tilt = 0.0; touch_tilt = 0.0; energy = 0.0; swirl_total = 0.0
	Sfx.scoop()
	splash(Vector2(cx, cy), 14, Color("#b89c74"))
	set_stage("sieve")

func make_find(type: String) -> Dictionary:
	var f: Dictionary = Data.FINDS[type]
	var p = in_disk(0.7)
	var big = type == "nugget" or type == "meteorite"
	var mob: float = MOBILITY.get(f.kind, 0.3)
	if f.kind == "gold":
		mob = MOBILITY.gold_flake if type == "flake" else (MOBILITY.gold_grain if type == "grain" else MOBILITY.gold_nugget)
	var sz: Array = f.size
	return {
		"type": type, "x": p.x, "y": p.y, "z": rnd(0.2, 1.0), "s": rnd(sz[0], sz[1]) * (R / 150.0),
		"rot": randf() * TAU, "pts": shape_points(11 if big else 7, 0.45 if type == "flake" else 0.25),
		"exposure": 0.0, "taken": null, "lost": null, "glint": randf() * TAU, "w": mob, "k": 1.0,
		"target": 0.0 if f.kind == "gold" else (0.35 if f.kind == "gem" else 0.25), "gold": f.kind == "gold",
		"in_lump": false, "kind": "find", "mud": null,
	}

# ---------- Invoer ----------
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			pointer = {"pos": e.position, "start": e.position, "moved": 0.0}
		elif pointer != null:
			var pr = pointer
			pointer = null
			touch_tilt = 0.0  # loslaten: de pan komt weer plat
			if pr.moved < 14.0:
				tap(pr.start)
		accept_event()
	elif e is InputEventMouseMotion and pointer != null:
		_drag(e.position)
		accept_event()

func _drag(p: Vector2) -> void:
	var pr = pointer
	var d: Vector2 = p - pr.pos
	var dist = d.length()
	pr.moved += dist
	if stage == "sieve":
		sieve_energy = minf(2.0, sieve_energy + (dist / R) * 1.3)
	elif stage == "soak":
		# over een kleiklont wrijven maakt hem los
		for l in lumps:
			if l.hp <= 0:
				continue
			if to_screen(l.x, l.y).distance_to(p) < l.s * 1.6:
				l.rub += dist / R
				if l.rub > 0.5:
					l.rub = 0.0
					hit_lump(l)
	elif stage == "pan" or stage == "ready":
		# heen en weer = schudden, omhoog = kantelen (de voorrand gaat het water in)
		if absf(d.x) > absf(d.y) * 1.2:
			shake = minf(1.6, shake + (absf(d.x) / R) * 1.5)
		else:
			touch_tilt = clampf(touch_tilt - (d.y / R) * 1.4, 0.0, 1.0)
	elif stage == "reveal":
		var a0 = atan2(pr.pos.y - cy, pr.pos.x - cx)
		var a1 = atan2(p.y - cy, p.x - cx)
		var da = a1 - a0
		if da > PI: da -= TAU
		if da < -PI: da += TAU
		if Vector2(p.x - cx, p.y - cy).length() > R * 0.15:
			energy = minf(2.0, energy + absf(da) * 0.8)
			if da != 0.0:
				dir = signf(da)
			swirl_total += absf(da)
	pr.pos = p

# Pan-coördinaten naar het scherm, met kanteling en schudden.
func sy() -> float: return 1.0 - tilt * 0.28
func pcx() -> float: return cx + wob.x
func pcy() -> float: return cy + wob.y - tilt * R * 0.1
func to_screen(x: float, y: float) -> Vector2:
	return Vector2(pcx() + x * R, pcy() + y * R * sy())

func _near(list: Array, ok: Callable, min_r: float, fac: float, at: Vector2):
	var best = null
	var bd = INF
	for it in list:
		if not ok.call(it):
			continue
		var dd = to_screen(it.x, it.y).distance_to(at)
		var s: float = it.get("s", 30.0)
		if dd < maxf(min_r, s * fac) and dd < bd:
			bd = dd
			best = it
	return best

func tap(at: Vector2) -> void:
	if stage == "empty":
		if at.distance_to(Vector2(cx, cy)) < R * 1.1:
			empty_tap.emit()
		return
	if stage == "stones" or stage == "sieve":
		# een bijzondere vondst ziet eruit als een modderige steen tot je hem oppakt
		if stage == "stones":
			var f = _near(sieve_finds, func(s): return s.taken == null, 26, 2.2, at)
			if f != null:
				take(f, I18n.plain("pan.notStone"))
				check_stones()
				return
		var s = _near(stones, func(q): return q.out == null, 26, 1.4, at)
		if s != null and stage == "stones":
			toss(s)
			check_stones()
		return
	if stage == "soak":
		var r = _near(roots, func(q): return q.out == null, 34, 1.0, at)
		if r != null:
			pull_root(r)
			return
		var l = _near(lumps, func(q): return q.hp > 0, 26, 1.6, at)
		if l != null:
			hit_lump(l)
		return
	if stage == "pan" or stage == "ready":
		# onder water en zand kun je niets pakken, alleen kiezels eruit pikken
		var p = _near(pebbles, func(q): return q.out == null, 26, 1.8, at)
		if p != null:
			toss(p)
		return
	if stage == "reveal":
		var f = _near(finds, func(q): return q.taken == null and q.lost == null and q.exposure > 0.7, 28, 2.4, at)
		if f != null:
			take(f)
			return
		var hidden = _near(finds, func(q): return q.taken == null and q.lost == null, 30, 2.4, at)
		if hidden != null:
			covered.emit()

func toss(s: Dictionary) -> void:
	var p = to_screen(s.x, s.y)
	var ang = atan2(p.y - cy, p.x - cx) + rnd(-0.4, 0.4)
	s.out = {"x": p.x, "y": p.y, "vx": cos(ang) * 420.0, "vy": sin(ang) * 420.0 - 240.0, "t": 0.0}
	Sfx.thud()
	Sfx.buzz(8)

func toss_all_stones() -> void:
	for f in sieve_finds:
		if f.taken == null:
			take(f)
	for s in stones:
		if s.out == null:
			toss(s)
	check_stones()

func check_stones() -> void:
	if stage != "stones":
		return
	for s in stones:
		if s.out == null: return
	for f in sieve_finds:
		if f.taken == null: return
	_later("stones", 0.5, fill_pan)

func fill_pan() -> void:
	# het gezeefde grind gaat de pan in, onder water
	for g in grains:
		var p = in_disk(0.8)
		g.x = p.x; g.y = p.y; g.fall = -1.0; g.a = 1.0
	splash(Vector2(cx, cy), 22, Color("#9fc7d6"))
	Sfx.scoop()
	set_stage("soak")

func hit_lump(l: Dictionary) -> void:
	if l.hp <= 0:
		return
	l.hp -= 1
	l.hit = 0.25
	splash(to_screen(l.x, l.y), 8, Color("#7a5a3a"))
	Sfx.thud()
	Sfx.buzz(6)
	if l.hp <= 0:
		# de klei valt uit elkaar in zand
		for i in 14:
			grains.append({"x": l.x + rnd(-0.06, 0.06), "y": l.y + rnd(-0.06, 0.06), "z": randf(), "kind": "sand", "c": Color("#8f6e4c"), "s": rnd(1.6, 3.0), "w": 1.0, "k": rnd(0.7, 1.3), "fall": -1.0, "a": 1.0})
		initial_sand += 14
		if l.hide != null:
			var h: Dictionary = l.hide
			h.in_lump = false; h.x = l.x; h.y = l.y; h.z = 0.9
	check_soak()

func pull_root(r: Dictionary) -> void:
	var p = to_screen(r.x, r.y)
	r.out = {"x": p.x, "y": p.y, "vx": rnd(-150, 150), "vy": -380.0, "t": 0.0}
	Sfx.thud()
	check_soak()

func knead_step() -> void:
	for l in lumps:
		if l.hp > 0:
			hit_lump(l)
			return
	for r in roots:
		if r.out == null:
			pull_root(r)
			return

func check_soak() -> void:
	if stage != "soak":
		return
	for l in lumps:
		if l.hp > 0: return
	for r in roots:
		if r.out == null: return
	_later("soak", 0.4, func(): set_stage("pan"))

func lift_pan() -> void:
	if stage != "ready":
		return
	# het laatste lichte zand is weg; alleen zwart zand en een lepel water blijven
	for g in grains:
		if g.kind == "sand":
			g.fade_out = true
		elif g.kind == "black":
			var p = in_disk(0.45)
			g.x = p.x; g.y = p.y; g.z = 1.0
	for f in finds:
		if f.taken != null or f.lost != null:
			continue
		var p = in_disk(0.4)
		f.x = p.x; f.y = p.y; f.z = 0.5; f.exposure = 0.0
		# het zware zwarte zand ligt bovenop het goud; je moet het eerst opzij draaien
		for i in 14:
			grains.append({"x": p.x + rnd(-0.07, 0.07), "y": p.y + rnd(-0.07, 0.07), "z": 1.0, "kind": "black", "c": BLACK_A if i % 2 else BLACK_B, "s": rnd(1.6, 2.6), "w": 0.3, "k": rnd(0.6, 1.1), "fall": -1.0, "a": 1.0})
	tilt = 0.0; touch_tilt = 0.0; shake = 0.0
	swirl_total = 0.0
	set_stage("reveal")

func take(f: Dictionary, prefix := "") -> void:
	var p = to_screen(f.x, f.y)
	f.taken = {"x": p.x, "y": p.y, "t": 0.0}
	var info: Dictionary = Data.FINDS[f.type]
	var rare: bool = f.type == "nugget" or info.price >= 100
	Sfx.plink("rare" if rare else ("gold" if info.kind == "gold" else "gem"))
	Sfx.buzz(40 if info.price >= 100 else 12)
	floaters.append({"x": p.x, "y": p.y - 10, "text": "%s+ %s" % [prefix, Game.find_name(f.type)], "t": 0.0, "rare": info.price >= 100, "lost": false})
	collected.emit(f.type)
	check_done()

func take_all() -> void:
	if stage != "reveal":
		return
	var open = finds.filter(func(f): return f.taken == null and f.lost == null and f.exposure > 0.7)
	if open.is_empty():
		covered.emit()
		return
	for f in open:
		take(f)

func check_done() -> void:
	if stage != "reveal":
		return
	for f in finds:
		if f.taken == null and f.lost == null:
			return
	_later("done", 0.75, func():
		grains = []; pebbles = []; finds = []; stones = []; lumps = []; roots = []
		set_stage("empty")
		done.emit(lost_this_pan))

func splash(at: Vector2, n: int, c: Color) -> void:
	for i in n:
		var a = randf() * TAU
		var v = rnd(40, 160)
		fx.append({"x": at.x, "y": at.y, "vx": cos(a) * v, "vy": sin(a) * v - 60.0, "life": rnd(0.4, 0.8), "t": 0.0, "c": c, "s": rnd(1.5, 3.5)})

## Meters voor het scherm: hoe goed het goud gezakt is en hoeveel licht zand er nog is.
func meters() -> Dictionary:
	var zsum = 0.0
	var gn = 0
	for f in finds:
		if f.gold and f.taken == null and f.lost == null and not f.in_lump:
			zsum += f.z
			gn += 1
	var settled = 1.0 - zsum / gn if gn > 0 else 1.0
	var sand = 0
	for g in grains:
		if g.kind == "sand":
			sand += 1
	return {"settled": clampf(settled, 0, 1), "sand": clampf(float(sand) / maxf(1, initial_sand), 0, 1), "tilt": tilt}

# ---------- Natuurkunde ----------
func _process(dt: float) -> void:
	if not is_visible_in_tree():
		Sfx.set_swirl(0)
		return
	dt = minf(dt, 0.05)
	_update(dt)
	queue_redraw()

func _move(p: Dictionary, is_find: bool, S: float, f: float, wash: float, strat: float, dt: float) -> bool:
	var target: float = 1.0 if p.kind == "sand" else (0.15 if p.kind == "black" else p.get("target", 0.5))
	if S > 0.02:
		p.z += (target - p.z) * minf(1.0, S * dt * strat * (1.2 if p.kind == "sand" else 1.5))
		p.x += (randf() - 0.5) * S * 0.012
		p.y += (randf() - 0.5) * S * 0.012
	if f > 0.0:
		var mob: float = p.get("w", 1.0) * (0.12 + 0.88 * p.z * p.z) * p.get("k", 1.0)
		p.y -= f * mob * wash * dt
		p.x += (randf() - 0.5) * f * 0.01
		# wegspoelen van de bovenlaag woelt alles een beetje om
		var mix_to = 0.45 if p.kind == "sand" else 0.4
		p.z += (mix_to - p.z) * f * dt * (0.35 if is_find else 0.7)
	var r2: float = p.x * p.x + p.y * p.y
	if r2 > 0.92 * 0.92:
		if f > 0.05 and p.y < -0.3:
			return true  # over de voorrand weggespoeld
		var r = sqrt(r2)
		p.x *= 0.92 / r
		p.y *= 0.92 / r
	return false

func _update(dt: float) -> void:
	time += dt
	var st = stage
	var s_shake = sensor_shake
	sensor_shake = 0.0
	if st == "sieve":
		if hold_sieve:
			sieve_energy = minf(1.4, sieve_energy + dt * 3.0)
		sieve_energy = minf(2.0, sieve_energy + s_shake)
		sieve_energy *= exp(-dt * 2.5)
		var E = sieve_energy
		var speed = (2.2 if has_sieve else 1.2) * E
		var fallen = 0
		for g in grains:
			if g.fall < 0.0 and randf() < speed * dt * 0.9:
				g.fall = 0.0
			if g.fall >= 0.0:
				g.fall += dt
				fallen += 1
			else:
				g.x += (randf() - 0.5) * E * 0.01
				g.y += (randf() - 0.5) * E * 0.01
		wob = Vector2(sin(time * 28.0) * minf(5.0, E * 4.0), 0)
		if float(fallen) / grains.size() > 0.93:
			for g in grains:
				if g.fall < 0.0:
					g.fall = 0.0
			set_stage("stones")
	elif st == "soak":
		wob = Vector2.ZERO
		if hold_knead:
			_kn += dt
			if _kn > 0.28:
				_kn = 0.0
				knead_step()
		for l in lumps:
			l.hit = maxf(0.0, l.hit - dt)
	elif st == "pan" or st == "ready":
		if hold_shake:
			shake = minf(1.3, shake + dt * 3.5)
		shake = minf(1.6, shake + s_shake)
		shake *= exp(-dt * 2.6)
		var S = shake
		var target = maxf(touch_tilt, maxf(1.0 if hold_tilt else 0.0, sensor_tilt))
		tilt += (target - tilt) * minf(1.0, dt * 6.0)
		var f = clampf((tilt - 0.25) / 0.75, 0.0, 1.0)
		wob = Vector2(sin(time * 32.0) * minf(7.0, S * 5.0), 0)
		var pan: Dictionary = Data.PANS[pan_key]
		var wash: float = 0.55 * pan.wash
		var strat = 0.65 * (1.2 if pan.riffles else 1.0)
		var keep: Array = []
		for g in grains:
			if _move(g, false, S, f, wash, strat, dt):
				if randf() < 0.3:
					var p = to_screen(g.x, g.y)
					fx.append({"x": p.x, "y": p.y, "vx": rnd(-40, 40), "vy": -rnd(60, 140), "life": 0.6, "t": 0.0, "c": g.c, "s": g.s})
				continue
			keep.append(g)
		grains = keep
		for p in pebbles:
			if p.out != null:
				continue
			if _move(p, true, S, f, wash, strat, dt):
				var q = to_screen(p.x, p.y)
				p.out = {"x": q.x, "y": q.y, "vx": rnd(-60, 60), "vy": -200.0, "t": 0.0}
		for fd in finds:
			if fd.taken != null or fd.lost != null or fd.in_lump:
				continue
			if _move(fd, true, S, f, wash, strat, dt):
				var q = to_screen(fd.x, fd.y)
				fd.lost = {"x": q.x, "y": q.y, "t": 0.0}
				lost_this_pan += 1
				floaters.append({"x": q.x, "y": q.y + 10, "text": I18n.plain("pan.lost", {"name": Game.find_name(fd.type)}), "t": 0.0, "lost": true, "rare": false})
				if not warned_loss:
					warned_loss = true
					lost_find.emit(fd.type)
		# water stroomt over de voorrand
		if f > 0.1 and randf() < f * 0.9:
			var a = -PI / 2 + rnd(-0.7, 0.7)
			var q = to_screen(cos(a), sin(a))
			fx.append({"x": q.x, "y": q.y, "vx": cos(a) * 30.0, "vy": -rnd(40, 110), "life": rnd(0.4, 0.7), "t": 0.0, "c": Color(0.784, 0.92, 0.96, 0.8), "s": rnd(2, 4)})
		Sfx.set_swirl(minf(1.0, S * 0.7 + f))
		var m = meters()
		var ready = m.sand < 0.12 and pebbles.all(func(p): return p.out != null)
		if ready and st == "pan":
			set_stage("ready")
		elif not ready and st == "ready":
			set_stage("pan")
	elif st == "reveal":
		energy *= exp(-dt * 1.8)
		energy = minf(2.0, energy + s_shake * 0.5)
		var E = energy
		spin += (dir * E * 3.0 - spin) * minf(1.0, dt * 5.0)
		swirl_angle += spin * dt
		wob = Vector2(cos(swirl_angle * 1.3), sin(swirl_angle * 1.3)) * minf(5.0, E * 3.0)
		var keep2: Array = []
		for g in grains:
			if g.get("fade_out", false):
				g.a -= dt * 1.6
				if g.a > 0.0:
					keep2.append(g)
				continue
			var r = Vector2(g.x, g.y).length()
			var th = atan2(g.y, g.x) + spin * dt * (0.4 + 0.6 * r)
			var nr = minf(0.9, r + E * dt * 0.22 * g.k)
			g.x = cos(th) * nr
			g.y = sin(th) * nr
			keep2.append(g)
		grains = keep2
		for fd in finds:
			if fd.taken != null or fd.lost != null:
				continue
			var r = Vector2(fd.x, fd.y).length()
			var th = atan2(fd.y, fd.x) + spin * dt * 0.2
			var nr = maxf(0.08, r - E * dt * 0.03)
			fd.x = cos(th) * nr
			fd.y = sin(th) * nr
		Sfx.set_swirl(minf(0.6, E * 0.5))
		if swirl_total > 2.5 and not _all_btn:
			_all_btn = true
			phase_changed.emit("reveal")
	else:
		wob = Vector2.ZERO
		Sfx.set_swirl(0)
	if st != "reveal":
		_all_btn = false
	if st != "pan" and st != "ready":
		tilt += (0.0 - tilt) * minf(1.0, dt * 6.0)

	# hoeveel ligt er nog bovenop elke vondst?
	if st == "reveal":
		var gpos: Array = []
		for g in grains:
			if not g.get("fade_out", false):
				gpos.append(to_screen(g.x, g.y))
		for fd in finds:
			if fd.taken != null or fd.lost != null or fd.in_lump:
				continue
			var fp = to_screen(fd.x, fd.y)
			var rr: float = (fd.s + 8.0) * (fd.s + 8.0)
			var cover = 0
			for gp in gpos:
				if fp.distance_squared_to(gp) < rr:
					cover += 1
			var tt = 1.0 if cover == 0 else (0.5 if cover <= 2 else 0.0)
			fd.exposure += (tt - fd.exposure) * minf(1.0, dt * 4.0)

	for list in [stones, pebbles, roots]:
		for p in list:
			if p.out == null:
				continue
			p.out.t += dt
			p.out.x += p.out.vx * dt
			p.out.y += p.out.vy * dt
			p.out.vy += 900.0 * dt
	pebbles = pebbles.filter(func(p): return p.out == null or p.out.t < 1.2)
	for fd in finds:
		if fd.taken != null: fd.taken.t += dt
		if fd.lost != null: fd.lost.t += dt
	for fd in sieve_finds:
		if fd.taken != null: fd.taken.t += dt
	for e in fx:
		e.t += dt
		e.x += e.vx * dt
		e.y += e.vy * dt
		e.vy += 300.0 * dt
	fx = fx.filter(func(e): return e.t < e.life)
	for fl in floaters:
		fl.t += dt
	floaters = floaters.filter(func(fl): return fl.t < 1.6)
	_meter_t += dt
	if _meter_t > 0.25:
		_meter_t = 0.0
		meters_changed.emit(meters())

# ---------- Tekenen ----------
func _ellipse(c: Vector2, rx: float, ry: float, segs := 56, rot := 0.0) -> PackedVector2Array:
	var pts = PackedVector2Array()
	for i in segs:
		var a = float(i) / segs * TAU
		var v = Vector2(cos(a) * rx, sin(a) * ry)
		if rot != 0.0:
			v = v.rotated(rot)
		pts.append(c + v)
	return pts

func _arc(c: Vector2, rx: float, ry: float, a0: float, a1: float, segs := 24) -> PackedVector2Array:
	var pts = PackedVector2Array()
	for i in segs + 1:
		var a = lerpf(a0, a1, float(i) / segs)
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts

func _poly(pts: PackedVector2Array, s: float, at: Vector2, rot := 0.0, off := Vector2.ZERO) -> PackedVector2Array:
	var out = PackedVector2Array()
	for p in pts:
		out.append(at + ((p * s) + off).rotated(rot))
	return out

func _draw() -> void:
	var w = size.x
	var h = size.y
	var water: Array = location.get("water", ["#3f7f8f", "#24505c"])
	var top = Color(water[0])
	var bot = Color(water[1])
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(0, h)]), PackedColorArray([top, top, bot, bot]))
	# kiezels op de bodem van de beek
	for i in 40:
		var x = fmod(i * 97.3, w)
		var y = fmod(i * 61.7 + (i % 3) * 23.0, h)
		var c = Color("#2b4e4f") if i % 2 else Color("#5c7a6f")
		c.a = 0.35
		draw_colored_polygon(_ellipse(Vector2(x, y), 6 + (i % 5) * 3, 4 + (i % 4) * 2, 16, float(i)), c)
	# stroming
	var wc = Color("#d8f1f5"); wc.a = 0.18
	for i in 14:
		var yb = fmod(i * 53.0 + time * 22.0, h + 40.0) - 20.0
		var line = PackedVector2Array()
		var x = -10.0
		while x <= w + 10.0:
			line.append(Vector2(x, yb + sin(x * 0.03 + time * 1.5 + i) * 4.0))
			x += 12.0
		draw_polyline(line, wc, 2.0, true)

	if stage == "sieve" or stage == "stones":
		_draw_sieve()
	else:
		_draw_pan()

	# vliegende stenen, wortels, spatjes
	for s in stones + pebbles:
		if s.out == null:
			continue
		draw_colored_polygon(_poly(s.pts, s.s, Vector2(s.out.x, s.out.y), s.rot + s.out.t * 8.0), s.c)
	for r in roots:
		if r.out != null:
			_draw_root(r, Vector2(r.out.x, r.out.y), r.out.t * 6.0)
	for e in fx:
		var c: Color = e.c
		c.a *= 1.0 - e.t / e.life
		draw_circle(Vector2(e.x, e.y), e.s, c)

	# gepakte vondsten vliegen naar je flesje
	for fd in finds + sieve_finds:
		if fd.taken == null:
			continue
		var k = minf(1.0, fd.taken.t / 0.6)
		if k >= 1.0:
			continue
		var ee = 1.0 - pow(1.0 - k, 3)
		var x: float = fd.taken.x + (w - 34.0 - fd.taken.x) * ee
		var y: float = fd.taken.y + (20.0 - fd.taken.y) * ee - sin(k * PI) * 40.0
		_draw_find(fd, Vector2(x, y), 1.0 + (1.0 - k) * 0.6, 1.0 - k * 0.5)
	# weggespoelde vondsten drijven weg
	for fd in finds:
		if fd.lost == null or fd.lost.t > 1.2:
			continue
		_draw_find(fd, Vector2(fd.lost.x + sin(fd.lost.t * 6.0) * 6.0, fd.lost.y - fd.lost.t * 60.0), 1.0, 1.0 - fd.lost.t / 1.2)

	for fl in floaters:
		var k: float = fl.t / 1.6
		var fs = 18 if fl.rare else 15
		var tw = _font.get_string_size(fl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var half = minf(w / 2.0 - 4.0, tw / 2.0 + 6.0)
		var fxp = clampf(fl.x, half, w - half) - tw / 2.0
		var pos = Vector2(fxp, fl.y - k * 40.0)
		var oc = Color(30 / 255.0, 25 / 255.0, 15 / 255.0, 0.8 * (1.0 - k))
		draw_string_outline(_font, pos, fl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, oc)
		var c = Color("#cfe3ea") if fl.lost else (Color("#ffe17a") if fl.rare else Color("#fff6d8"))
		c.a = 1.0 - k
		draw_string(_font, pos, fl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)

	if night > 0.0:
		draw_rect(Rect2(0, 0, w, h), Color(15 / 255.0, 25 / 255.0, 60 / 255.0, night * 0.38))
	if stage == "empty":
		var txt = I18n.plain("pan.empty")
		var tw2 = _font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		draw_string(_font, Vector2(cx - tw2 / 2.0, cy + 5.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1, 0.6))

func _draw_sieve() -> void:
	var x = pcx()
	var y = pcy()
	# emmer eronder
	draw_colored_polygon(_ellipse(Vector2(x + 8, y + 14), R * 1.08, R * 1.05), Color(0, 0, 0, 0.3))
	draw_circle(Vector2(x, y + 6), R, Color("#5d6b73"))
	draw_circle(Vector2(x, y + 6), R * 0.92, Color("#26333a"))
	var img = Data.art("sieve-top")
	if img:
		# geschilderde zeef: houten ring met gaas, de gaatjes zijn doorzichtig
		draw_texture_rect(img, Rect2(x - R * 1.18, y - R * 1.18, R * 2.36, R * 2.36), false)
	else:
		draw_arc(Vector2(x, y), R * 0.97, 0, TAU, 64, Color("#b07d48"), R * 0.1)
	# grind (vallend grind krimpt en verdwijnt door het gaas)
	for g in grains:
		var k: float = 1.0 if g.fall < 0.0 else 1.0 - g.fall / 0.35
		if k <= 0.0:
			continue
		var p = to_screen(g.x, g.y)
		if Vector2(p.x - x, p.y - y).length() > R * 0.92:
			continue
		var c: Color = g.c
		c.a = k
		var s: float = g.s * k
		draw_rect(Rect2(p.x - s / 2.0, p.y - s / 2.0 + (1.0 - k) * 6.0, s, s), c)
	for s in stones:
		if s.out == null:
			_draw_stone(s, to_screen(s.x, s.y))
	# een bijzondere vondst in de zeef zit onder de modder en lijkt op een steen
	for fd in sieve_finds:
		if fd.taken != null:
			continue
		if fd.mud == null:
			fd.mud = {"pts": shape_points(10, 0.15), "rot": randf() * TAU, "s": fd.s * 1.5, "c": Color("#86705a")}
		_draw_stone(fd.mud, to_screen(fd.x, fd.y))

func _draw_stone(s: Dictionary, at: Vector2) -> void:
	draw_colored_polygon(_poly(s.pts, s.s, at, s.rot, Vector2(2, 3)), Color(0, 0, 0, 0.25))
	draw_colored_polygon(_poly(s.pts, s.s, at, s.rot), s.c)
	var hl = _ellipse(Vector2(-s.s * 0.3, -s.s * 0.35), s.s * 0.35, s.s * 0.2, 16, -0.5)
	for i in hl.size():
		hl[i] = at + hl[i].rotated(s.rot)
	draw_colored_polygon(hl, Color(1, 1, 1, 0.18))

func _draw_root(r: Dictionary, at: Vector2, rot := 0.0) -> void:
	var L: float = r.len * R
	var a: float = r.a + rot
	var pts = PackedVector2Array([Vector2(-L / 2, 0)])
	for i in 3:
		pts.append(Vector2(-L / 2 + (i + 1) * L / 4, r.bends[i] * 14.0))
	pts.append(Vector2(L / 2, 0))
	for i in pts.size():
		pts[i] = at + pts[i].rotated(a)
	var col = Color("#5b3d22")
	draw_polyline(pts, col, 3.0, true)
	draw_line(at, at + Vector2(L * 0.15, 12).rotated(a), col, 1.5, true)
	draw_line(at + Vector2(-L * 0.2, 0).rotated(a), at + Vector2(-L * 0.3, -10).rotated(a), col, 1.5, true)

func _draw_pan() -> void:
	var x = pcx()
	var y = pcy()
	var s_y = sy()
	var T = tilt
	var st = stage
	draw_colored_polygon(_ellipse(Vector2(x + 6, y + 12 + T * R * 0.15), R * 1.12, R * 1.1 * s_y), Color(0, 0, 0, 0.28))
	var img = Data.art("pan-" + pan_key)
	if img:
		# geschilderde pan, platgedrukt als hij gekanteld wordt
		draw_set_transform(Vector2(x, y), 0.0, Vector2(1, s_y))
		draw_texture_rect(img, Rect2(-R * 1.12, -R * 1.12, R * 2.24, R * 2.24), false)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_colored_polygon(_ellipse(Vector2(x, y), R * 1.1, R * 1.1 * s_y), Color("#4a4f55"))
		draw_colored_polygon(_ellipse(Vector2(x, y), R, R * s_y), Color("#5b6066"))

	# Vondsten blijven onzichtbaar onder water en zand; pas als de pan is opgetild en het
	# zwarte zand opzij is gedraaid komen ze tevoorschijn.
	if st == "reveal":
		for fd in finds:
			if fd.taken != null or fd.lost != null or fd.exposure < 0.3:
				continue
			_draw_find(fd, to_screen(fd.x, fd.y), 1.0, clampf((fd.exposure - 0.3) / 0.4, 0, 1))
	var items: Array = grains.duplicate()
	for p in pebbles:
		if p.out == null:
			items.append(p)
	if st != "reveal":
		items.sort_custom(func(a, b): return a.z < b.z)
	for it in items:
		var p = to_screen(it.x, it.y)
		if it.has("pts"):
			_draw_stone(it, p)
		else:
			var c: Color = it.c
			if st != "reveal":
				c = shade(c, -round((1.0 - it.z) * 45.0 / 5.0) * 5.0)
			c.a = maxf(0.0, it.a)
			draw_rect(Rect2(p.x - it.s / 2.0, p.y - it.s * s_y / 2.0, it.s, it.s * s_y), c)

	# glinsters
	if st == "reveal":
		for fd in finds:
			if fd.taken != null or fd.lost != null:
				continue
			# met de loep zie je een vonkje zodra het zwarte zand een beetje opzij ligt
			if not (fd.exposure > 0.7 or (has_loupe and fd.exposure > 0.35)):
				continue
			var p = to_screen(fd.x, fd.y)
			var tw = (sin(time * 4.0 + fd.glint) + 1.0) / 2.0
			var strength = 0.9 if fd.exposure > 0.7 else 0.4
			_star(p + Vector2(fd.s * 0.4, -fd.s * 0.4), (4.0 + fd.s * 0.9) * (0.5 + tw * 0.7), Color(1, 250 / 255.0, 220 / 255.0, strength * (0.4 + tw * 0.6)))

	# klei en wortels
	if st == "soak":
		for l in lumps:
			if l.hp <= 0:
				continue
			var lp = to_screen(l.x, l.y)
			var sc: float = (0.55 + 0.15 * l.hp) * (1.0 + l.hit * 0.6)
			draw_colored_polygon(_poly(l.pts, l.s * sc, lp, 0.0, Vector2(2, 3)), Color(0, 0, 0, 0.25))
			draw_colored_polygon(_poly(l.pts, l.s * sc, lp), Color("#7c5a3c"))
			draw_colored_polygon(_ellipse(lp + Vector2(-l.s * 0.25 * sc, -l.s * 0.3 * sc), l.s * 0.35 * sc, l.s * 0.2 * sc, 16, -0.4), Color("#946d4a"))
			for i in 3 - l.hp:
				draw_line(lp + Vector2(-l.s * 0.4 * sc, (i - 1) * 4.0), lp + Vector2(l.s * 0.3 * sc, (i - 1) * 4.0 + 3.0), Color("#4f3622"), 1.5, true)
		for r in roots:
			if r.out == null:
				_draw_root(r, to_screen(r.x, r.y))

	# water in de pan
	if st != "empty":
		var clay = 0.0
		if st == "soak":
			var left = 0
			for l in lumps:
				if l.hp > 0: left += 1
			clay = float(left) / maxf(1, lumps.size())
		var wa = 0.1 if st == "reveal" else 0.26
		var wcol = Color(120 / 255.0, 90 / 255.0, 60 / 255.0, 0.25 + clay * 0.3) if clay > 0 else Color(110 / 255.0, 170 / 255.0, 190 / 255.0, wa)
		draw_colored_polygon(_ellipse(Vector2(x, y), R * 0.99, R * 0.99 * s_y), wcol)
		# bij kantelen stroomt het water naar de voorrand (boven) en over de rand
		if T > 0.05:
			var top_y = y - R * s_y
			var line_y = top_y + R * 2.0 * s_y * (0.75 - T * 0.55)
			var bands = 14
			var ca = Color(80 / 255.0, 150 / 255.0, 180 / 255.0, 0.25 + T * 0.4)
			for b in bands:
				var y0 = lerpf(top_y, line_y, float(b) / bands)
				var y1 = lerpf(top_y, line_y, float(b + 1) / bands)
				var hw0 = _chord(y0, x, y, R * 0.99, R * 0.99 * s_y)
				var hw1 = _chord(y1, x, y, R * 0.99, R * 0.99 * s_y)
				var c0 = ca; c0.a *= 1.0 - float(b) / bands
				var c1 = ca; c1.a *= 1.0 - float(b + 1) / bands
				if hw0 <= 0.0 and hw1 <= 0.0:
					continue
				draw_polygon(PackedVector2Array([Vector2(x - hw0, y0), Vector2(x + hw0, y0), Vector2(x + hw1, y1), Vector2(x - hw1, y1)]), PackedColorArray([c0, c0, c1, c1]))
			var span = maxf(20.0, line_y - top_y)
			for i in 4:
				var yy = line_y - fmod(time * 60.0 * (0.5 + T) + i * 18.0, span)
				var hw = _chord(yy, x, y, R * 0.99, R * 0.99 * s_y)
				if hw <= 0.0:
					continue
				var xw = minf(R * 0.7, hw)
				var curve = PackedVector2Array()
				for j in 11:
					var u = float(j) / 10.0
					curve.append(Vector2(x - xw + 2.0 * xw * u, yy - 6.0 * 4.0 * u * (1.0 - u) * 0.5))
				draw_polyline(curve, Color(230 / 255.0, 248 / 255.0, 1, 0.2 + T * 0.4), 2.0, true)
		for i in 3:
			var a = swirl_angle + time * 0.3 + i * 2.1
			var rr = R * (0.55 + i * 0.15)
			draw_polyline(_arc(Vector2(x, y), rr, rr * s_y, a, a + 0.9, 14), Color(235 / 255.0, 250 / 255.0, 1, 0.25), 3.0, true)
	# de voorrand in het beekwater
	if T > 0.05:
		var c = Color("#cdeef7"); c.a = minf(0.7, T * 0.8)
		draw_polyline(_arc(Vector2(x, y), R * 1.12, R * 1.12 * s_y, PI * 1.2, PI * 1.8, 24), c, 3.0, true)

	_draw_mitten(Vector2(x - R * 1.08, y + R * 0.12 * s_y), -1.0)
	_draw_mitten(Vector2(x + R * 1.08, y + R * 0.12 * s_y), 1.0)

## Halve breedte van een ellips op hoogte yy (0 als yy buiten de ellips valt).
func _chord(yy: float, ex: float, ey: float, rx: float, ry: float) -> float:
	var k = (yy - ey) / ry
	if absf(k) >= 1.0:
		return 0.0
	return rx * sqrt(1.0 - k * k)

func _draw_mitten(at: Vector2, side: float) -> void:
	var img = Data.art(location.get("mitten", "mitten-1"))
	if img == null:
		return
	var s = R / 150.0
	# De tekening is een linkerwant (rugzijde). Spiegelen langs de as vingers→boord maakt er een
	# rechterwant van: vingers en boord blijven waar ze zijn, de duim wisselt van kant.
	# Links spiegelt de schaal (-1) hem weer naar een linkerwant.
	const AX := 0.88
	var tr = Transform2D(0.0, at)
	tr = tr * Transform2D(0.0, Vector2(side * s, s), 0.0, Vector2.ZERO)
	tr = tr * Transform2D(-tilt * 0.3 * side, Vector2.ZERO)
	tr = tr * Transform2D(AX, Vector2.ZERO) * Transform2D(0.0, Vector2(1, -1), 0.0, Vector2.ZERO) * Transform2D(-AX, Vector2.ZERO)
	var hh = 100.0
	var ww = img.get_width() / float(img.get_height()) * hh
	draw_set_transform_matrix(tr)
	draw_colored_polygon(_ellipse(Vector2(10, 12), ww * 0.42, hh * 0.44, 28, -0.5), Color(0, 0, 0, 0.2))
	draw_texture_rect(img, Rect2(-ww / 2.0 + 4.0, -hh / 2.0 + 2.0, ww, hh), false)
	draw_set_transform(Vector2.ZERO)

func _draw_find(f: Dictionary, at: Vector2, scale_k: float, alpha := 1.0) -> void:
	var s: float = f.s * scale_k
	var img = Data.art("find-" + f.type)
	if img == null:
		return
	# geschilderde vondst; even groot als de oude getekende versie
	var k: float = (2.9 if f.type == "fossil" else 2.3) * s / maxf(img.get_width(), img.get_height())
	var ww = img.get_width() * k
	var hh = img.get_height() * k
	draw_set_transform(at, f.rot, Vector2.ONE)
	draw_texture_rect(img, Rect2(-ww / 2.0, -hh / 2.0, ww, hh), false, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)

func _star(at: Vector2, r: float, c: Color) -> void:
	# vier punten met holle zijden (zoals de quadraticCurveTo-ster in de webversie)
	var pts = PackedVector2Array()
	var corners = [Vector2(0, -r), Vector2(r, 0), Vector2(0, r), Vector2(-r, 0)]
	for i in 4:
		var a: Vector2 = corners[i]
		var b: Vector2 = corners[(i + 1) % 4]
		for j in 6:
			var u = float(j) / 6.0
			# kwadratische bezier met het midden als controlepunt
			pts.append(at + a * (1.0 - u) * (1.0 - u) + b * u * u)
	draw_colored_polygon(pts, c)
