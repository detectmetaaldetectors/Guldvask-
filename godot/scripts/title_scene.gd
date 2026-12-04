extends Control
## Beginscherm: geschilderde beek met twinkelend goud en glinsterend water, daaronder
## het houten paneel met taal, de speelknop en een korte zin.

signal play_pressed

const W := 896.0
const H := 736.0
# Twinkelende sterretjes op het goud in de pan en langs het gouden spoor bij het logo
const SPARKLES := [[428, 336, 16, 0.0], [470, 362, 10, 0.9], [362, 384, 9, 1.7], [410, 398, 7, 2.3], [568, 538, 13, 0.5], [668, 562, 11, 1.4], [612, 548, 7, 2.1]]
# Glinsteringen op het water
const GLINTS := [[118, 420, 26], [232, 470, 20], [620, 470, 24], [560, 298, 18], [690, 420, 22], [330, 300, 16]]

var returning = false
var _art: Control
var _pic: TextureRect
var _fx: Control
var _time = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg = ColorRect.new()
	bg.color = Color("#172e1e")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(v)
	_art = Control.new()
	_art.clip_contents = true
	_art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_art.size_flags_stretch_ratio = 0.9
	v.add_child(_art)
	_pic = TextureRect.new()
	_pic.texture = load("res://assets/title-scene.webp")
	_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pic.stretch_mode = TextureRect.STRETCH_SCALE
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_art.add_child(_pic)
	_fx = Control.new()
	_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.draw.connect(_draw_art)
	_art.add_child(_fx)
	var lower = Control.new()
	lower.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lower.size_flags_stretch_ratio = 1.0
	lower.clip_contents = true
	v.add_child(lower)
	var panel = TextureRect.new()
	panel.texture = load("res://assets/title-panel.webp")
	panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	panel.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	lower.add_child(panel)
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	lower.add_child(center)
	var body = UI.vbox(14)
	body.custom_minimum_size = Vector2(minf(330, get_viewport_rect().size.x - 60), 0)
	center.add_child(body)
	var sub = UI.label(I18n.plain("title.sub"), 19, Color("#f3e6c4"), true)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.35))
	sub.add_theme_constant_override("shadow_offset_y", 2)
	body.add_child(sub)
	var langs = UI.hbox(8)
	for l in I18n.LANGS:
		var on: bool = l.code == I18n.lang
		var b = UI.button(l.label, "gold" if on else "mini", "small")
		b.autowrap_mode = TextServer.AUTOWRAP_OFF
		UI.expand(b)
		b.pressed.connect(func():
			I18n.set_lang(l.code)
			Game.save()
			_rebuild())
		langs.add_child(b)
	body.add_child(langs)
	var play = UI.button(I18n.plain("title.continue") if returning else I18n.plain("title.play"), "primary", "big")
	play.add_theme_font_size_override("font_size", 21)
	play.pressed.connect(func(): play_pressed.emit())
	body.add_child(play)
	var tag = UI.label(I18n.plain("title.tagline"), 14, Color(0.91, 0.86, 0.75, 0.9))
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(tag)
	var foot = UI.label(I18n.plain("title.foot"), 12, Color(0.953, 0.902, 0.769, 0.6))
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	foot.offset_top = -30
	foot.offset_bottom = -10
	lower.add_child(foot)

func _rebuild() -> void:
	for c in get_children():
		c.queue_free()
	_ready()

func _process(dt: float) -> void:
	_time += dt
	if _art and _pic:
		var f = _fit()
		_pic.position = f[1]
		_pic.size = Vector2(W, H) * f[0]
		_fx.queue_redraw()

## Plaatje onderaan uitgelijnd en schermvullend ("xMidYMax slice").
func _fit() -> Array:
	var sc = maxf(_art.size.x / W, _art.size.y / H)
	var off = Vector2((_art.size.x - W * sc) / 2.0, _art.size.y - H * sc)
	return [sc, off]

func _draw_art() -> void:
	var f = _fit()
	var sc: float = f[0]
	var off: Vector2 = f[1]
	for i in GLINTS.size():
		var g: Array = GLINTS[i]
		var a = 0.5 + 0.5 * sin(_time * 1.6 + i * 0.73 * 2.4)
		var pts = PackedVector2Array()
		for k in 20:
			var ang = k / 20.0 * TAU
			pts.append(off + Vector2(g[0] + cos(ang) * g[2], g[1] + sin(ang) * g[2] * 0.16) * sc)
		_fx.draw_colored_polygon(pts, Color(1, 1, 1, 0.28 * a))
	for s in SPARKLES:
		var k = 0.5 + 0.5 * sin(_time * 2.4 + s[3] * 2.0)
		var r: float = s[2] * (0.55 + 0.45 * k) * sc
		var c = off + Vector2(s[0], s[1]) * sc
		var pts = PackedVector2Array()
		for j in 8:
			var ang = j / 8.0 * TAU - PI / 2
			var rr = r if j % 2 == 0 else r * 0.22
			pts.append(c + Vector2(cos(ang), sin(ang)) * rr)
		_fx.draw_colored_polygon(pts, Color(1, 0.97, 0.82, 0.55 + 0.45 * k))
