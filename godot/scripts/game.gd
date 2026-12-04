extends Node
## De spelstand: geld, dag, vondsten, meubels. Wordt bewaard in user://save.json.

signal changed            # iets aan de stand is veranderd (geld, tijd, rugzak ...)
signal toast(text: String) # korte melding bovenin (BBCode)

const SAVE_PATH := "user://save.json"

var state = {}

func fresh() -> Dictionary:
	return {
		"kr": 0, "day": 1, "t": 0.03, "loc": "adelfors", "unlocked": ["adelfors"],
		"pan": "tin", "pans": ["tin"], "tools": [], "inv": {}, "seen": {}, "owned": [],
		"stats": {"pans": 0, "earned": 0, "gold": 0},
		"sound": true, "vib": true, "lang": "",
		"intro_done": false, "help_seen": false, "evening_warned": false, "late_warned": false, "motion": false,
	}

func _ready() -> void:
	state = load_state()
	if state.lang != "":
		I18n.lang = state.lang
	Sfx.muted = not state.sound
	Sfx.vibrate = state.vib

func load_state() -> Dictionary:
	var s = fresh()
	if FileAccess.file_exists(SAVE_PATH):
		var f = FileAccess.open(SAVE_PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f else null
		if d is Dictionary:
			for k in d:
				s[k] = d[k]
			var st = fresh().stats
			for k in s.stats:
				st[k] = s.stats[k]
			s.stats = st
	if not Data.LOCATIONS.has(s.loc):
		s.loc = "adelfors"
	if not Data.PANS.has(s.pan):
		s.pan = "tin"
	# JSON maakt van getallen floats: geld en tellers terug naar hele getallen
	s.kr = int(s.kr)
	s.day = int(s.day)
	for k in s.inv.keys():
		s.inv[k] = int(s.inv[k])
	for k in s.stats.keys():
		s.stats[k] = int(s.stats[k])
	return s

func save() -> void:
	state.lang = I18n.lang
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(state))

func reset() -> void:
	var keep_lang: String = I18n.lang
	state = fresh()
	state.lang = keep_lang
	state.intro_done = true
	save()
	changed.emit()

func notify(text: String) -> void:
	toast.emit(text)

# ---------- Hulpjes ----------
func kr(n: int) -> String:
	var s = str(abs(n))
	var sep = "," if I18n.lang == "en" else "."
	if I18n.lang == "sv":
		sep = " "
	var out = ""
	while s.length() > 3:
		out = sep + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out + " kr"

## Klok: de dag loopt van 07:00 tot 22:00 (t = 0..1).
func clock(tt: float) -> String:
	var mins = int(round((7 * 60 + tt * 15 * 60) / 10.0) * 10)
	return "%02d:%02d" % [(mins / 60) % 24, mins % 60]

func night_amount(tt: float) -> float:
	if tt < 0.8:
		return 0.0
	return min(1.0, (tt - 0.8) / 0.18)

static func smooth(a: float, b: float, x: float) -> float:
	var k = clampf((x - a) / (b - a), 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)

## Licht voor de geschilderde plekken: nacht en avondrood.
func light_for(tt: float) -> Dictionary:
	var night = smooth(0.8, 0.95, tt)
	var dusk = smooth(0.6, 0.78, tt) * (1.0 - night * 0.6)
	return {"night": night, "dusk": dusk}

func find_name(k: String) -> String:
	return I18n.plain("find." + k)

func loc_name(k: String) -> String:
	return I18n.plain("loc." + k)

func inv_count() -> int:
	var n = 0
	for k in state.inv:
		n += int(state.inv[k])
	return n

func inv_value() -> int:
	var v = 0
	for k in state.inv:
		v += Data.price_of(k, state.day) * int(state.inv[k])
	return v

func has_tool(k: String) -> bool:
	return state.tools.has(k)

func pay(n: int) -> bool:
	if state.kr < n:
		return false
	state.kr -= n
	return true
