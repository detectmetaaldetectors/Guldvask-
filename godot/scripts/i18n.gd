extends Node
## Alle teksten in drie talen (uit data/i18n.json, gemaakt uit de webversie).
## Opmaak is BBCode: gebruik t() in een RichTextLabel en plain() in een gewoon Label.

signal changed

const LANGS := [
	{"code": "nl", "label": "Nederlands", "flag": "🇳🇱"},
	{"code": "sv", "label": "Svenska", "flag": "🇸🇪"},
	{"code": "en", "label": "English", "flag": "🇬🇧"},
]

var lang = "nl"
var _s = {}
var help = {}
var _tag = RegEx.new()

func _ready() -> void:
	_s = _load_json("res://data/i18n.json")
	help = _load_json("res://data/help.json")
	_tag.compile("\\[/?[a-z_]+(=[^\\]]*)?\\]")
	var os_lang = OS.get_locale_language()
	lang = os_lang if _s.has(os_lang) else "nl"

func _load_json(path: String) -> Dictionary:
	var f = FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("Kan %s niet openen" % path)
		return {}
	var d = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}

func set_lang(code: String) -> void:
	if code == lang or not _s.has(code):
		return
	lang = code
	changed.emit()

## Tekst met BBCode, met {naam}-variabelen ingevuld.
func t(key: String, vars: Dictionary = {}) -> String:
	var table: Dictionary = _s.get(lang, {})
	var s: String = table.get(key, _s.get("nl", {}).get(key, key))
	for k in vars:
		s = s.replace("{%s}" % k, str(vars[k]))
	return s

## Dezelfde tekst zonder opmaak, voor knoppen en labels.
func plain(key: String, vars: Dictionary = {}) -> String:
	return strip(t(key, vars))

func strip(s: String) -> String:
	return _tag.sub(s, "", true)

func help_data() -> Dictionary:
	return help.get(lang, help.get("nl", {}))
