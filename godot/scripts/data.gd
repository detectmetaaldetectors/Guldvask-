extends Node
## Alles wat in het spel te vinden, te kopen en te bezoeken is. Teksten staan in I18n.

const FINDS := {
	"flake":     {"sv": "guldflaga",    "price": 6,   "kind": "gold",  "color": "#f4c84a", "size": [2.6, 3.6]},
	"grain":     {"sv": "guldkorn",     "price": 26,  "kind": "gold",  "color": "#f2bd3a", "size": [4.2, 5.6]},
	"nugget":    {"sv": "guldklimp",    "price": 150, "kind": "gold",  "color": "#efb52c", "size": [8.0, 11.0]},
	"garnet":    {"sv": "granat",       "price": 18,  "kind": "gem",   "color": "#a3192f", "size": [4.5, 6.0]},
	"quartz":    {"sv": "bergkristall", "price": 12,  "kind": "gem",   "color": "#e6f2f7", "size": [4.5, 6.5]},
	"amethyst":  {"sv": "ametist",      "price": 40,  "kind": "gem",   "color": "#8d5bc1", "size": [5.0, 7.0]},
	"copper":    {"sv": "kopparmalm",   "price": 14,  "kind": "ore",   "color": "#c46a35", "size": [5.0, 7.0]},
	"magnetite": {"sv": "magnetit",     "price": 10,  "kind": "ore",   "color": "#3b3d42", "size": [5.0, 7.0]},
	"fossil":    {"sv": "ortocerkalk",  "price": 65,  "kind": "relic", "color": "#a99a86", "size": [8.0, 10.0]},
	"coin":      {"sv": "gammalt öre",  "price": 50,  "kind": "relic", "color": "#b87333", "size": [6.0, 7.0]},
	"bead":      {"sv": "vikingapärla", "price": 130, "kind": "relic", "color": "#2f7fb5", "size": [5.5, 6.5]},
	"meteorite": {"sv": "meteorit",     "price": 320, "kind": "relic", "color": "#55504a", "size": [7.0, 9.0]},
}
const FIND_ORDER := ["flake", "grain", "nugget", "garnet", "quartz", "amethyst", "copper", "magnetite", "fossil", "coin", "bead", "meteorite"]

const LOCATIONS := {
	"adelfors": {
		"region": "Småland", "cost": 0, "scene": "forest", "finds": [3, 4],
		"sand": ["#c9b08a", "#b89c74", "#d8c39d", "#a88b63"],
		"table": {"flake": 60.0, "grain": 14.0, "nugget": 1.4, "garnet": 12.0, "quartz": 10.0, "coin": 2.0, "bead": 0.7},
		"water": ["#3f7f7a", "#244f4c"], "mitten": "mitten-1",
	},
	"falun": {
		"region": "Dalarna", "cost": 450, "scene": "dala", "finds": [3, 5],
		"sand": ["#b9967a", "#a7826a", "#c8a990", "#8f6b55"],
		"table": {"flake": 50.0, "grain": 16.0, "nugget": 2.2, "copper": 14.0, "quartz": 7.0, "fossil": 3.0, "coin": 4.0, "bead": 0.8},
		"water": ["#4a7f8c", "#2a5260"], "mitten": "mitten-2",
	},
	"lannavaara": {
		"region": "Lappland", "cost": 1400, "scene": "fell", "finds": [4, 6],
		"sand": ["#9c958a", "#8a8378", "#b3ada2", "#77706a"],
		"table": {"flake": 44.0, "grain": 24.0, "nugget": 5.5, "amethyst": 6.0, "garnet": 6.0, "quartz": 5.0},
		"water": ["#5a8a99", "#2e5866"], "mitten": "mitten-3",
	},
	"kiruna": {
		"region": "Lappland", "cost": 3500, "scene": "aurora", "finds": [4, 7],
		"sand": ["#8d8f93", "#7a7c80", "#a4a6aa", "#64666b"],
		"table": {"flake": 40.0, "grain": 26.0, "nugget": 9.0, "magnetite": 8.0, "amethyst": 4.0, "meteorite": 1.1},
		"water": ["#3d6c80", "#1f3c4f"], "mitten": "mitten-4",
	},
}
const LOCATION_ORDER := ["adelfors", "falun", "lannavaara", "kiruna"]

const PANS := {
	"tin":    {"price": 0,    "wash": 1.0,  "bonus": 0, "riffles": false},
	"copper": {"price": 250,  "wash": 1.35, "bonus": 1, "riffles": false},
	"riffle": {"price": 800,  "wash": 1.7,  "bonus": 2, "riffles": true},
	"master": {"price": 2200, "wash": 2.2,  "bonus": 3, "riffles": true},
}
const PAN_ORDER := ["tin", "copper", "riffle", "master"]

const TOOLS := {
	"sieve": {"sv": "stort såll", "price": 150},
	"loupe": {"sv": "lupp", "price": 300},
}
const TOOL_ORDER := ["sieve", "loupe"]

const FURNITURE := [
	{"id": "rug", "sv": "trasmatta", "price": 60},
	{"id": "plant", "sv": "pelargon", "price": 45},
	{"id": "curtains", "sv": "gardiner", "price": 80},
	{"id": "chairs", "sv": "stolar", "price": 110},
	{"id": "table", "sv": "bord", "price": 150},
	{"id": "catbed", "sv": "kattkorg", "price": 70},
	{"id": "dalahorse", "sv": "dalahäst", "price": 75},
	{"id": "shelf", "sv": "hylla", "price": 110},
	{"id": "lamp", "sv": "lampa", "price": 95},
	{"id": "painting", "sv": "tavla", "price": 140},
	{"id": "advent", "sv": "adventsstjärna", "price": 120},
	{"id": "bed", "sv": "säng", "price": 240},
	{"id": "books", "sv": "bokhylla", "price": 300},
	{"id": "wallpaper", "sv": "tapet", "price": 380},
	{"id": "stove", "sv": "kakelugn", "price": 650},
	{"id": "clock", "sv": "moraklocka", "price": 900},
]

const MORNING_NOTE_COUNT := 10

## Goudprijs van de dag (alleen voor goud): tussen 80% en 130%, dag 1 altijd 100%.
func gold_rate(day: int) -> float:
	if day <= 1:
		return 1.0
	var x = sin(day * 12.9898 + 4.1414) * 43758.5453
	var r = x - floor(x)
	return round((0.8 + r * 0.5) * 20.0) / 20.0

func price_of(type: String, day: int) -> int:
	var f: Dictionary = FINDS[type]
	if f.kind == "gold":
		return int(round(f.price * gold_rate(day)))
	return int(f.price)

func furniture(id: String) -> Dictionary:
	for f in FURNITURE:
		if f.id == id:
			return f
	return {}

# ---------- Geschilderde plaatjes ----------
var _tex = {}

## Een geschilderd plaatje uit assets/game (zonder .webp), of null als het er niet is.
func art(name: String) -> Texture2D:
	if _tex.has(name):
		return _tex[name]
	var path = "res://assets/game/%s.webp" % name
	var t: Texture2D = load(path) if ResourceLoader.exists(path) else null
	_tex[name] = t
	return t
