extends Control
## De kamer in de stuga (360 x 300 punten), met de meubels die je hebt gekocht.

signal cat_pressed

const W := 360.0
const H := 300.0
# De lege kamer (room-empty) heeft het raam op 119..241 x 46..165 en de plint tot y = 234.
const PANE := Rect2(141, 63, 78, 83)
const FURN_SPOT := {
	"rug": [70, 226, 176, 94], "stove": [2, 86, 104, 156], "books": [242, 138, 82, 106],
	"shelf": [244, 66, 74, 50], "dalahorse": [286, 48, 28, 30], "painting": [250, 8, 58, 48],
	"clock": [304, 88, 54, 156], "curtains": [110, 34, 140, 128], "advent": [166, 52, 28, 40],
	"plant": [194, 120, 28, 34], "table": [104, 190, 104, 86], "bed": [206, 160, 156, 140],
	"catbed": [4, 230, 74, 68],
}
const SKY := [
	[0.0, "#f3a97f", "#fde0c2"], [0.16, "#6db4e4", "#d3ecf8"], [0.72, "#6db4e4", "#d3ecf8"],
	[0.86, "#d9714f", "#f8c07f"], [0.95, "#2b2f63", "#7a5a8a"], [1.01, "#0c1430", "#1f2a52"],
]

var owned: Array = []
var tt = 0.4
var _glow: GradientTexture2D
var _shade: GradientTexture2D

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var g = Gradient.new()
	g.colors = PackedColorArray([Color(1, 0.85, 0.54, 0.55), Color(1, 0.85, 0.54, 0)])
	_glow = GradientTexture2D.new()
	_glow.gradient = g
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.5)
	_glow.fill_to = Vector2(1.0, 0.5)
	var s = Gradient.new()
	s.offsets = PackedFloat32Array([0.0, 0.75, 1.0])
	s.colors = PackedColorArray([Color(0.227, 0.141, 0.063, 0.22), Color(0.227, 0.141, 0.063, 0), Color(0.227, 0.141, 0.063, 0.15)])
	_shade = GradientTexture2D.new()
	_shade.gradient = s
	_shade.fill_from = Vector2(0, 0)
	_shade.fill_to = Vector2(0, 1)

func setup(owned_ids: Array, time_of_day: float) -> void:
	owned = owned_ids
	tt = time_of_day
	queue_redraw()

func _get_minimum_size() -> Vector2:
	return Vector2(0, size.x * H / W)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		update_minimum_size()

static func sky_colors(t: float) -> Array:
	for i in SKY.size() - 1:
		var a: Array = SKY[i]
		var b: Array = SKY[i + 1]
		if t >= a[0] and t <= b[0]:
			var k = (t - a[0]) / (b[0] - a[0])
			return [Color(a[1]).lerp(Color(b[1]), k), Color(a[2]).lerp(Color(b[2]), k)]
	return [Color(SKY[-1][1]), Color(SKY[-1][2])]

func _has(k: String) -> bool:
	return owned.has(k)

func _scale() -> float:
	return size.x / W

## Plaatje in een vak zetten zoals preserveAspectRatio="xMidYMax meet" (onderaan, gecentreerd).
func _sprite(name: String, box: Array, flip := false) -> void:
	var tex = Data.art(name)
	if tex == null:
		return
	var bw: float = box[2]
	var bh: float = box[3]
	var k = minf(bw / tex.get_width(), bh / tex.get_height())
	var w = tex.get_width() * k
	var h = tex.get_height() * k
	var r = Rect2(box[0] + (bw - w) / 2.0, box[1] + bh - h, w, h)
	if flip:
		r = Rect2(Vector2(r.position.x + r.size.x, r.position.y), Vector2(-r.size.x, r.size.y))
	draw_texture_rect(tex, r, false)

func _pine(x: float, y: float, h: float, c: Color) -> void:
	var w = h * 0.42
	draw_rect(Rect2(x - h * 0.03, y - h * 0.12, h * 0.06, h * 0.14), Color("#3b2a1e"))
	for i in 3:
		var top = y - h + i * h * 0.26
		var ww = w * (0.55 + i * 0.25)
		draw_colored_polygon(PackedVector2Array([Vector2(x, top), Vector2(x - ww / 2, top + h * 0.42), Vector2(x + ww / 2, top + h * 0.42)]), c)

func _draw() -> void:
	var s = _scale()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(s, s))
	var night = Game.night_amount(tt)
	var warm = _has("lamp") or _has("advent") or _has("stove")
	# uitzicht door het raam (achter de doorzichtige ruitjes van de geschilderde kamer)
	var sc = sky_colors(tt)
	var p = PANE
	draw_polygon(PackedVector2Array([p.position, Vector2(p.end.x, p.position.y), p.end, Vector2(p.position.x, p.end.y)]), PackedColorArray([sc[0], sc[0], sc[1], sc[1]]))
	if night > 0.0:
		var rng = RandomNumberGenerator.new()
		rng.seed = 5
		for i in 10:
			draw_circle(Vector2(p.position.x + rng.randf() * p.size.x, p.position.y + rng.randf() * p.size.y * 0.55), 0.5 + rng.randf() * 0.9, Color(1, 1, 1, night * (0.4 + rng.randf() * 0.6)))
	var hill = PackedVector2Array()
	for i in 13:
		var u = float(i) / 12.0
		hill.append(Vector2(p.position.x + u * p.size.x, p.end.y - 16 - sin(u * PI) * 9.0 + sin(u * 9.0) * 2.0))
	hill.append(p.end)
	hill.append(Vector2(p.position.x, p.end.y + 10))
	draw_colored_polygon(hill, Color("#3b6a4a"))
	_pine(p.position.x + 16, p.end.y - 2, 26, Color("#24503a"))
	_pine(p.position.x + 62, p.end.y, 22, Color("#2b583b"))
	var room = Data.art("room-empty")
	if room:
		draw_texture_rect(room, Rect2(0, 0, W, H), false)
	if _has("wallpaper"):
		# behang overal op de muur behalve in het raam
		var paper = Data.art("wallpaper")
		for r in [Rect2(0, 0, W, 46), Rect2(0, 46, 119, 119), Rect2(241, 46, W - 241, 119), Rect2(0, 165, W, 56)]:
			_tile(paper, r, 96.0)
		draw_texture_rect(_shade, Rect2(0, 0, W, 221), false)
	if _has("advent"):
		draw_texture_rect(_glow, Rect2(180 - 26, 74 - 26, 52, 52), false)
	# aan de muur en tegen de muur, van achter naar voor
	for k in ["curtains", "advent", "plant", "painting", "stove", "books", "shelf", "dalahorse", "clock"]:
		if _has(k):
			_sprite("furn-" + k, FURN_SPOT[k])
	if _has("rug"):
		var rug = Data.art("furn-rug")
		var b: Array = FURN_SPOT.rug
		if rug:
			draw_texture_rect(rug, Rect2(b[0], b[1], b[2], b[3]), false)
	if _has("lamp"):
		var lp = Vector2(156, 202) if _has("table") else Vector2(118, 272)
		draw_texture_rect(_glow, Rect2(lp.x - 44, lp.y - 20 - 44, 88, 88), false)
		if not _has("table"):
			_sprite("furn-lamp", [lp.x - 12, lp.y - 38, 24, 38])
	if _has("chairs"):
		_sprite("furn-chairs", [72, 204, 50, 78])
	if _has("table"):
		_sprite("furn-table", FURN_SPOT.table)
		if _has("lamp"):
			_sprite("furn-lamp", [144, 164, 24, 38])
	if _has("chairs"):
		_sprite("furn-chairs", [190, 204, 50, 78], true)
	if _has("bed"):
		_sprite("furn-bed", FURN_SPOT.bed)
	if _has("catbed"):
		_sprite("furn-catbed", FURN_SPOT.catbed)
	else:
		_ellipse(Vector2(56, 290), 18, 4, Color(0, 0, 0, 0.25))
		_sprite("cat", [38, 238, 36, 54])
	if night > 0.0:
		draw_rect(Rect2(0, 0, W, H), Color(0.043, 0.071, 0.22, night * (0.2 if warm else 0.4)))
		if warm:
			draw_rect(Rect2(0, 0, W, H), Color(1, 0.7, 0.28, night * 0.08))
	draw_set_transform(Vector2.ZERO)

func _tile(tex: Texture2D, r: Rect2, cell: float) -> void:
	if tex == null:
		return
	var y = 0.0
	while y < r.end.y:
		var x = 0.0
		while x < r.end.x:
			var cellr = Rect2(x, y, cell, cell)
			var inter = cellr.intersection(r)
			if inter.has_area():
				var src = Rect2((inter.position - cellr.position) / cell * tex.get_width(), inter.size / cell * tex.get_width())
				draw_texture_rect_region(tex, inter, src)
			x += cell
		y += cell

func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts = PackedVector2Array()
	for i in 24:
		var a = i / 24.0 * TAU
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = e.position / _scale()
		if p.distance_to(Vector2(52, 262)) < 40:
			cat_pressed.emit()
			accept_event()
