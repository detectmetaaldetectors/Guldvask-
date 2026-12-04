extends Control
## Een geschilderde plek (beek of dorp) met licht voor ochtend, avond en nacht,
## verlichte ramen, sterren, noorderlicht en de kat Kanelbulle.

signal cat_pressed

# view: welk stuk van het (900x900) schilderij in de strook past.
# win: verlichte ramen [x, y, r]. cat: [onderkant-midden x, y, hoogte].
const PAINTED := {
	"adelfors": {"img": "loc-adelfors", "view": [0, 0, 900, 280], "win": [[568, 100, 9], [655, 155, 11]], "cat": [628, 252, 64]},
	"falun": {"img": "loc-falun", "view": [0, 0, 900, 330], "win": [[175, 135, 8], [225, 135, 8], [300, 96, 9], [300, 136, 9], [360, 136, 8], [405, 140, 8], [612, 125, 9], [705, 185, 9]], "cat": [668, 306, 62]},
	"lannavaara": {"img": "loc-lannavaara", "view": [0, 30, 900, 340], "win": [[631, 186, 8], [698, 186, 8]], "aurora": true, "sky": 120, "cat": [756, 344, 60]},
	"kiruna": {"img": "loc-kiruna", "view": [0, 60, 900, 340], "win": [[652, 321, 7], [436, 330, 5], [531, 326, 5], [582, 324, 5]], "aurora": true, "sky": 150, "cat": [742, 392, 58]},
	"village": {"img": "loc-village", "view": [0, 170, 900, 300], "win": [[295, 383, 9], [377, 315, 7], [527, 316, 7], [585, 357, 8], [668, 248, 8], [735, 268, 8]]},
}

var key = "adelfors"
var tt = 0.4
var _glow_layer: Control
var _cat: TextureButton
var _glow_tex: GradientTexture2D
static var _shader: Shader

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _shader == null:
		_shader = load("res://shaders/daylight.gdshader")
	material = ShaderMaterial.new()
	material.shader = _shader
	_glow_layer = Control.new()
	_glow_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_glow_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add = CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow_layer.material = add
	_glow_layer.draw.connect(_draw_glows)
	add_child(_glow_layer)
	_cat = TextureButton.new()
	_cat.texture_normal = Data.art("cat")
	_cat.ignore_texture_size = true
	_cat.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	_cat.pressed.connect(func(): cat_pressed.emit())
	add_child(_cat)
	var g = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	g.colors = PackedColorArray([Color("#ffe2a0"), Color(1, 0.722, 0.318, 0.8), Color(1, 0.604, 0.188, 0)])
	_glow_tex = GradientTexture2D.new()
	_glow_tex.gradient = g
	_glow_tex.fill = GradientTexture2D.FILL_RADIAL
	_glow_tex.fill_from = Vector2(0.5, 0.5)
	_glow_tex.fill_to = Vector2(1.0, 0.5)
	_glow_tex.width = 64
	_glow_tex.height = 64
	resized.connect(_layout)

func setup(k: String, time_of_day: float) -> void:
	key = k
	tt = time_of_day
	if not is_node_ready():
		await ready
	var P: Dictionary = PAINTED[key]
	var l = Game.light_for(tt)
	var dawn = 1.0 - Game.smooth(0.03, 0.16, tt)
	material.set_shader_parameter("dawn", dawn)
	material.set_shader_parameter("dusk", l.dusk)
	material.set_shader_parameter("night", l.night)
	_cat.visible = P.has("cat")
	_cat.modulate = Color(1, 1, 1).darkened(l.night * 0.45)
	_layout()
	queue_redraw()
	_glow_layer.queue_redraw()

## Schaal en verschuiving van schilderij-pixels naar het scherm ("cover").
func _fit() -> Array:
	var v: Array = PAINTED[key].view
	var sc = maxf(size.x / v[2], size.y / v[3])
	var off = Vector2((size.x - v[2] * sc) / 2.0 - v[0] * sc, (size.y - v[3] * sc) / 2.0 - v[1] * sc)
	return [sc, off]

func _map(p: Vector2) -> Vector2:
	var f = _fit()
	return p * f[0] + f[1]

func _layout() -> void:
	if _cat == null or not PAINTED[key].has("cat"):
		return
	var c: Array = PAINTED[key].cat
	var f = _fit()
	var h: float = c[2] * f[0]
	var w = h * 150.0 / 256.0
	var bottom = _map(Vector2(c[0], c[1]))
	_cat.position = bottom - Vector2(w / 2.0, h)
	_cat.size = Vector2(w, h)

func _draw() -> void:
	var tex = Data.art(PAINTED[key].img)
	if tex == null:
		draw_rect(Rect2(Vector2.ZERO, size), Color("#6db4e4"))
		return
	var f = _fit()
	draw_texture_rect(tex, Rect2(f[1], Vector2(900, 900) * f[0]), false)

func _draw_glows() -> void:
	var P: Dictionary = PAINTED[key]
	var l = Game.light_for(tt)
	var f = _fit()
	var sc: float = f[0]
	if l.night > 0.01:
		var v: Array = P.view
		if P.has("sky"):
			var rng = RandomNumberGenerator.new()
			rng.seed = key.length() * 31 + 7
			for i in 45:
				var p = _map(Vector2(v[0] + rng.randf() * v[2], v[1] + rng.randf() * (P.sky - v[1])))
				var r = (1.0 + rng.randf() * 1.6) * sc
				var a: float = l.night * (0.35 + rng.randf() * 0.6)
				_glow_layer.draw_circle(p, maxf(0.6, r), Color(a, a, a))
		if P.get("aurora", false):
			_draw_aurora(v, l.night * 0.75)
	var lit = maxf(l.night, l.dusk * 0.6)
	if lit > 0.05:
		for wv in P.win:
			var c = _map(Vector2(wv[0], wv[1]))
			var r: float = wv[2] * sc
			_glow_layer.draw_texture_rect(_glow_tex, Rect2(c - Vector2(r, r) * 2.0, Vector2(r, r) * 4.0), false, Color(lit * 0.85, lit * 0.85, lit * 0.85))
			_glow_layer.draw_rect(Rect2(c - Vector2(r, r) * 0.6, Vector2(r, r) * 1.2), Color(1, 0.84, 0.48).darkened(1.0 - lit * 0.9))

## Zacht noorderlicht: een golvende band, groen in het midden en paars aan de rand.
func _draw_aurora(v: Array, alpha: float) -> void:
	if alpha <= 0.0:
		return
	var n = 40
	for i in n:
		var u0 = float(i) / n
		var u1 = float(i + 1) / n
		var pts = PackedVector2Array()
		var cols = PackedColorArray()
		for u in [u0, u1]:
			var x: float = v[0] - 20.0 + u * (v[2] + 40.0)
			var mid: float = v[1] + 70.0 + sin(u * 5.2 + 0.6) * 38.0 + sin(u * 11.0) * 10.0
			var top = _map(Vector2(x, mid - 55.0))
			var cen = _map(Vector2(x, mid))
			var bot = _map(Vector2(x, mid + 45.0))
			pts.append_array([top, cen, bot])
		var g = Color(0.36 * alpha, 0.94 * alpha, 0.63 * alpha) * 0.55
		var p = Color(0.61 * alpha, 0.49 * alpha, 1.0 * alpha) * 0.3
		# twee vierhoeken: boven (zwart -> groen) en onder (groen -> paars-zwart)
		_glow_layer.draw_polygon(PackedVector2Array([pts[0], pts[3], pts[4], pts[1]]), PackedColorArray([Color.BLACK, Color.BLACK, g, g]))
		_glow_layer.draw_polygon(PackedVector2Array([pts[1], pts[4], pts[5], pts[2]]), PackedColorArray([g, g, p * 0.0, p * 0.0]))
