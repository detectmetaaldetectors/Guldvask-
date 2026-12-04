class_name UI
## Kleuren, lettertypen en kant-en-klare knoppen in de stijl van de webversie.

const PINE := Color("#1d3b2f")
const PINE_2 := Color("#27503f")
const PINE_3 := Color("#335f4c")
const CREAM := Color("#f6efe2")
const CREAM_2 := Color("#ebe1cd")
const INK := Color("#2b241c")
const MUTED := Color("#7b6f60")
const FALU := Color("#9b2a22")
const GOLD := Color("#e9b63c")
const GOLD_TEXT := Color("#3a2a08")
const BLUE := Color("#2d5f8a")
const TILT := Color("#3a7f6a")
const HILITE := Color("#ffd76a")

static var font_regular: Font
static var font_bold: Font
static var font_italic: Font
static var theme: Theme

static func build_theme() -> Theme:
	var emoji = SystemFont.new()
	emoji.font_names = PackedStringArray(["Segoe UI Emoji", "Apple Color Emoji", "Noto Color Emoji", "Noto Emoji"])
	var base = SystemFont.new()
	base.font_names = PackedStringArray(["Segoe UI", "Roboto", "Noto Sans", "DejaVu Sans", "sans-serif"])
	var f700: FontFile = load("res://assets/fonts/nunito-latin-700-normal.woff2")
	var f800: FontFile = load("res://assets/fonts/nunito-latin-800-normal.woff2")
	f700.fallbacks = [emoji, base]
	f800.fallbacks = [emoji, base]
	font_regular = f700
	font_bold = f800
	var it = FontVariation.new()
	it.base_font = f700
	it.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.22, 1), Vector2.ZERO)
	font_italic = it
	theme = Theme.new()
	theme.default_font = f700
	theme.default_font_size = 15
	theme.set_color("font_color", "Label", INK)
	theme.set_color("default_color", "RichTextLabel", INK)
	theme.set_font("bold_font", "RichTextLabel", f800)
	theme.set_font("italics_font", "RichTextLabel", it)
	theme.set_font("mono_font", "RichTextLabel", f800)
	theme.set_font("normal_font", "RichTextLabel", f700)
	theme.set_stylebox("normal", "RichTextLabel", StyleBoxEmpty.new())
	theme.set_stylebox("focus", "RichTextLabel", StyleBoxEmpty.new())
	# scrollbalken dun en onopvallend
	var grab = sb(Color(0, 0, 0, 0.18), 99)
	theme.set_stylebox("grabber", "VScrollBar", grab)
	theme.set_stylebox("grabber_highlight", "VScrollBar", grab)
	theme.set_stylebox("grabber_pressed", "VScrollBar", grab)
	theme.set_stylebox("scroll", "VScrollBar", StyleBoxEmpty.new())
	theme.set_stylebox("scroll", "HScrollBar", StyleBoxEmpty.new())
	theme.set_stylebox("grabber", "HScrollBar", StyleBoxEmpty.new())
	return theme

## Een stylebox met kleur, afgeronde hoeken en binnenruimte (links/rechts, boven/onder).
static func sb(bg: Color, radius := 14, px := 0, py := -1, shadow := 0.0) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.content_margin_left = px
	s.content_margin_right = px
	s.content_margin_top = px if py < 0 else py
	s.content_margin_bottom = px if py < 0 else py
	s.anti_aliasing = true
	if shadow > 0.0:
		s.shadow_color = Color(0, 0, 0, shadow)
		s.shadow_size = 0
		s.shadow_offset = Vector2(0, 3)
		s.expand_margin_bottom = 0
		s.border_width_bottom = 3
		s.border_color = bg.darkened(0.25)
	return s

const KINDS := {
	"": [Color("#fffaf0"), Color("#2b241c")],
	"primary": [Color("#9b2a22"), Color.WHITE],
	"gold": [Color("#e9b63c"), Color("#3a2a08")],
	"swirl": [Color("#2d5f8a"), Color.WHITE],
	"tilt": [Color("#3a7f6a"), Color.WHITE],
	"danger": [Color("#f1d4cf"), Color("#8a1f17")],
	"mini": [Color(0, 0, 0, 0.2), Color("#f6efe2")],
	"mini_on": [Color("#e9b63c"), Color("#3a2a08")],
	"seg": [Color(0, 0, 0, 0), Color(0.965, 0.937, 0.886, 0.85)],
	"seg_on": [Color("#f6efe2"), Color("#1d3b2f")],
	"chip": [Color(0, 0, 0, 0.2), Color("#f6efe2")],
	"chip_on": [Color("#e9b63c"), Color("#3a2a08")],
	"lang": [Color.WHITE, Color("#2b241c")],
	"lang_on": [Color("#27503f"), Color.WHITE],
}

## Knop. kind: zie KINDS. size: "big", "wide", "small", "mini" of "".
static func button(text: String, kind := "", size := "") -> Button:
	var b = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	# alleen brede knoppen mogen over twee regels; smalle knoppen houden hun tekst op één regel
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if size in ["big", "wide"] else TextServer.AUTOWRAP_OFF
	style_button(b, kind, size)
	return b

static func style_button(b: Button, kind := "", size := "") -> void:
	var cols: Array = KINDS.get(kind, KINDS[""])
	var bg: Color = cols[0]
	var fg: Color = cols[1]
	var radius = 12
	var px = 14
	var py = 10
	var fs = 15
	match size:
		"big":
			radius = 16; px = 14; py = 15; fs = 18
		"wide":
			px = 12; py = 12; fs = 15
		"small":
			radius = 10; px = 10; py = 7; fs = 13
		"mini":
			radius = 99; px = 12; py = 6; fs = 12
	var flat = kind in ["mini", "mini_on", "seg", "seg_on", "chip", "chip_on"]
	var n = sb(bg, radius, px, py, 0.0 if flat else 0.18)
	var h = n.duplicate()
	h.bg_color = bg.lightened(0.06) if bg.a > 0.5 else bg
	var p = n.duplicate()
	p.bg_color = bg.darkened(0.1) if bg.a > 0.5 else Color(bg.r, bg.g, bg.b, bg.a + 0.1)
	p.border_width_bottom = 0
	p.content_margin_top = py + (0 if flat else 2)
	var d = n.duplicate()
	d.bg_color = Color(bg.r, bg.g, bg.b, bg.a * 0.45)
	d.border_color = Color(d.border_color.r, d.border_color.g, d.border_color.b, 0.2)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("hover_pressed", p)
	b.add_theme_stylebox_override("disabled", d)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, fg)
	b.add_theme_color_override("font_disabled_color", Color(fg.r, fg.g, fg.b, 0.5))
	b.add_theme_font_override("font", font_bold)
	b.add_theme_font_size_override("font_size", fs)

static func label(text: String, size := 15, color := INK, bold := false) -> Label:
	var l = Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if bold:
		l.add_theme_font_override("font", font_bold)
	return l

static func rich(bbcode: String, size := 15, color := INK, center := false) -> RichTextLabel:
	var r = RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_size_override("bold_font_size", size)
	r.add_theme_font_size_override("italics_font_size", size)
	r.add_theme_font_size_override("mono_font_size", size)
	r.add_theme_color_override("default_color", color)
	r.text = ("[center]%s[/center]" % bbcode) if center else bbcode
	return r

static func panel(bg: Color, radius := 14, px := 12, py := -1) -> PanelContainer:
	var p = PanelContainer.new()
	p.add_theme_stylebox_override("panel", sb(bg, radius, px, py))
	return p

static func vbox(sep := 8) -> VBoxContainer:
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

static func hbox(sep := 8) -> HBoxContainer:
	var h = HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

static func margin(child: Control, l := 14, t := 14, r := 14, b := 14) -> MarginContainer:
	var m = MarginContainer.new()
	m.add_theme_constant_override("margin_left", l)
	m.add_theme_constant_override("margin_top", t)
	m.add_theme_constant_override("margin_right", r)
	m.add_theme_constant_override("margin_bottom", b)
	m.add_child(child)
	return m

static func icon(tex: Texture2D, px: float) -> TextureRect:
	var t = TextureRect.new()
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(px, px)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

static func expand(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c

static func h3(text: String, small := "") -> RichTextLabel:
	var s = "[b]%s[/b]" % text
	if small != "":
		s += "  [color=#7b6f60][font_size=14]%s[/font_size][/color]" % small
	return rich(s, 16, PINE)
