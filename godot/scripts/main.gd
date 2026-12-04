extends Control
## Het hele spel op één scherm: kopbalk, menu, beek, dorp, stuga, rugzak, meldingen en vensters.
## Overgezet uit main.js van de webversie. De schermen worden in code opgebouwd.

const PanScript := preload("res://scripts/pan.gd")
const PaintedScene := preload("res://scripts/painted_scene.gd")
const RoomScene := preload("res://scripts/room_scene.gd")
const TitleScene := preload("res://scripts/title_scene.gd")

const TABS := ["beek", "dorp", "stuga", "rugzak"]
const SHOPS := ["guldsmed", "jarn", "snickare", "station"]
const STEPS := ["sieve", "soak", "shake", "tilt", "reveal"]
const STEP_INDEX := {"sieve": 0, "stones": 0, "soak": 1, "pan": 2, "ready": 3, "reveal": 4}

var tab = "beek"
var shop_tab = "guldsmed"
var S: Dictionary  # kort voor Game.state

# vaste onderdelen
var header_place: VBoxContainer
var help_btn: Button
var clock_chip: Label
var money_chip: Label
var tab_buttons = {}
var badge: Label
var screens = {}
var beek_scene: Control
var loc_row: HBoxContainer
var loc_scroll: ScrollContainer
var pan: Control
var controls: VBoxContainer
var meter_settled: ProgressBar
var meter_sand: ProgressBar
var toasts: VBoxContainer
var modal_layer: Control
var title_layer: Control
var _last_covered = 0
var _motion_on = false
var _base_pitch = null
var _safe_top = 0.0

func _ready() -> void:
	S = Game.state
	theme = UI.build_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_compute_safe_area()
	_build_shell()
	Game.toast.connect(_show_toast)
	I18n.changed.connect(_on_lang_changed)
	render_all()
	_show_title()

func _compute_safe_area() -> void:
	# ruimte voor de statusbalk/inkeping op telefoons
	if not OS.has_feature("mobile"):
		return
	var safe = DisplayServer.get_display_safe_area()
	var screen = DisplayServer.screen_get_size()
	if screen.y > 0:
		_safe_top = safe.position.y * get_viewport_rect().size.y / screen.y

# ================= Opbouw =================
func _build_shell() -> void:
	var bg = ColorRect.new()
	bg.color = UI.PINE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var shell = UI.vbox(0)
	shell.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shell)

	# kopbalk
	var top = UI.panel(UI.PINE, 0, 12, 8)
	top.get_theme_stylebox("panel").content_margin_top = 8 + _safe_top
	var hb = UI.hbox(6)
	top.add_child(hb)
	header_place = UI.vbox(0)
	UI.expand(header_place)
	hb.add_child(header_place)
	help_btn = UI.button("?", "chip", "mini")
	help_btn.custom_minimum_size = Vector2(30, 30)
	help_btn.pressed.connect(open_help)
	hb.add_child(help_btn)
	var cp = UI.panel(Color(1, 1, 1, 0.1), 99, 10, 5)
	clock_chip = UI.label("", 13, UI.CREAM, true)
	clock_chip.autowrap_mode = TextServer.AUTOWRAP_OFF
	cp.add_child(clock_chip)
	cp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(cp)
	var mp = UI.panel(UI.GOLD, 99, 10, 5)
	money_chip = UI.label("", 13, UI.GOLD_TEXT, true)
	money_chip.autowrap_mode = TextServer.AUTOWRAP_OFF
	mp.add_child(money_chip)
	mp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(mp)
	shell.add_child(top)

	# menu met vier grote iconen
	var tabs_panel = UI.panel(UI.PINE, 0, 8, 2)
	tabs_panel.get_theme_stylebox("panel").content_margin_bottom = 8
	var tabs = UI.hbox(6)
	tabs_panel.add_child(tabs)
	for k in TABS:
		var b = Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.icon = Data.art("tab-" + k)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.add_theme_constant_override("icon_max_width", 46)
		b.custom_minimum_size = Vector2(0, 72)
		b.add_theme_font_override("font", UI.font_bold)
		b.add_theme_font_size_override("font_size", 13)
		UI.expand(b)
		b.pressed.connect(func(): show_tab(k))
		tabs.add_child(b)
		tab_buttons[k] = b
		if k == "rugzak":
			badge = UI.label("", 12, UI.GOLD_TEXT, true)
			badge.add_theme_stylebox_override("normal", UI.sb(UI.GOLD, 99, 6, 1))
			badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			badge.autowrap_mode = TextServer.AUTOWRAP_OFF
			badge.set_anchors_preset(Control.PRESET_CENTER_TOP)
			badge.position = Vector2(14, 0)
			b.add_child(badge)
	shell.add_child(tabs_panel)

	# schermen
	var holder = Control.new()
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.clip_contents = true
	shell.add_child(holder)
	for k in TABS:
		var sc: Control
		if k == "beek":
			sc = _build_beek()
		else:
			var scroll = ScrollContainer.new()
			scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			var bgp = Panel.new()
			bgp.add_theme_stylebox_override("panel", UI.sb(UI.CREAM, 0))
			bgp.set_anchors_preset(Control.PRESET_FULL_RECT)
			bgp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var wrap = Control.new()
			wrap.set_anchors_preset(Control.PRESET_FULL_RECT)
			wrap.add_child(bgp)
			wrap.add_child(scroll)
			scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
			var content = UI.vbox(0)
			UI.expand(content)
			scroll.add_child(content)
			wrap.set_meta("content", content)
			wrap.set_meta("scroll", scroll)
			sc = wrap
		sc.set_anchors_preset(Control.PRESET_FULL_RECT)
		holder.add_child(sc)
		screens[k] = sc

	# meldingen, vensters en het beginscherm liggen eroverheen
	toasts = UI.vbox(6)
	toasts.set_anchors_preset(Control.PRESET_TOP_WIDE)
	toasts.offset_top = 140 + _safe_top
	toasts.offset_left = 16
	toasts.offset_right = -16
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toasts)
	modal_layer = Control.new()
	modal_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_layer.visible = false
	add_child(modal_layer)
	title_layer = Control.new()
	title_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(title_layer)

func _build_beek() -> Control:
	var v = UI.vbox(0)
	beek_scene = PaintedScene.new()
	beek_scene.custom_minimum_size = Vector2(0, 150)
	beek_scene.cat_pressed.connect(pet_cat)
	v.add_child(beek_scene)
	loc_scroll = ScrollContainer.new()
	loc_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	loc_scroll.custom_minimum_size = Vector2(0, 46)
	loc_row = UI.hbox(8)
	loc_scroll.add_child(UI.margin(loc_row, 10, 8, 10, 6))
	v.add_child(loc_scroll)
	pan = PanScript.new()
	pan.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pan.custom_minimum_size = Vector2(0, 220)
	pan.phase_changed.connect(func(_s): render_controls())
	pan.meters_changed.connect(_update_meters)
	pan.lost_find.connect(func(_t): Game.notify(I18n.t("toast.loss")))
	pan.covered.connect(func():
		if Time.get_ticks_msec() - _last_covered > 2500:
			_last_covered = Time.get_ticks_msec()
			Game.notify(I18n.t("toast.covered")))
	pan.empty_tap.connect(do_scoop)
	pan.collected.connect(_on_collect)
	pan.done.connect(_on_pan_done)
	var pan_wrap = UI.margin(pan, 10, 4, 10, 0)
	pan_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(pan_wrap)
	controls = UI.vbox(8)
	v.add_child(UI.margin(controls, 12, 10, 12, 14))
	return v

# ================= Alles opnieuw tekenen =================
func render_all() -> void:
	_render_tabs()
	render_top()
	render_beek_scene()
	render_controls()
	match tab:
		"dorp": render_dorp()
		"stuga": render_stuga()
		"rugzak": render_rugzak()
	_render_help_btn()
	for k in TABS:
		screens[k].visible = k == tab

func _on_lang_changed() -> void:
	Game.save()
	render_all()

func _render_tabs() -> void:
	for k in TABS:
		var b: Button = tab_buttons[k]
		b.text = I18n.plain("tab." + k)
		var on = k == tab
		var st = UI.sb(Color(1, 1, 1, 0.12) if on else Color(0, 0, 0, 0), 12, 2, 4)
		for s in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			b.add_theme_stylebox_override(s, st)
		var fc = Color.WHITE if on else Color(0.965, 0.937, 0.886, 0.75)
		for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			b.add_theme_color_override(c, fc)
		b.add_theme_color_override("icon_normal_color", Color(1, 1, 1, 1.0 if on else 0.82))
		b.add_theme_color_override("icon_hover_color", Color(1, 1, 1, 1.0 if on else 0.9))
		b.add_theme_color_override("icon_pressed_color", Color.WHITE)

func render_top() -> void:
	for c in header_place.get_children():
		c.queue_free()
	var title = ""
	var sub = ""
	match tab:
		"dorp":
			title = I18n.plain("top.dorp"); sub = I18n.plain("top.dorpSub")
		"stuga":
			title = I18n.plain("top.stuga"); sub = I18n.plain("top.stugaSub")
		"rugzak":
			title = I18n.plain("top.rugzak"); sub = I18n.plain("top.rugzakSub")
		_:
			title = Game.loc_name(S.loc); sub = Data.LOCATIONS[S.loc].region
	var a = UI.label(title, 16, UI.CREAM, true)
	a.autowrap_mode = TextServer.AUTOWRAP_OFF
	a.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	header_place.add_child(a)
	header_place.add_child(UI.label(sub.to_upper(), 11, Color(0.965, 0.937, 0.886, 0.7)))
	var is_night: bool = S.t >= 0.86
	clock_chip.text = "%s %s · %s" % ["🌙" if is_night else "☀️", I18n.plain("clock.day", {"n": S.day}), Game.clock(S.t)]
	money_chip.text = "🪙 " + Game.kr(S.kr)
	var n = Game.inv_count()
	badge.visible = n > 0
	badge.text = "99+" if n > 99 else str(n)

func _render_help_btn() -> void:
	UI.style_button(help_btn, "chip" if S.help_seen else "chip_on", "mini")
	for st in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var box: StyleBoxFlat = help_btn.get_theme_stylebox(st).duplicate()
		box.content_margin_left = 0; box.content_margin_right = 0
		box.content_margin_top = 0; box.content_margin_bottom = 0
		help_btn.add_theme_stylebox_override(st, box)
	help_btn.add_theme_font_size_override("font_size", 16)
	help_btn.tooltip_text = ""

func show_tab(name: String) -> void:
	tab = name
	for k in TABS:
		screens[k].visible = k == name
	_render_tabs()
	match name:
		"beek": render_controls()
		"dorp": render_dorp()
		"stuga": render_stuga()
		"rugzak": render_rugzak()
	render_top()
	if screens[name].has_meta("scroll"):
		screens[name].get_meta("scroll").scroll_vertical = 0

# ================= Beek =================
func render_beek_scene() -> void:
	var h = clampf(get_viewport_rect().size.y * 0.2, 84, 170)
	beek_scene.custom_minimum_size = Vector2(0, h)
	beek_scene.setup(S.loc, S.t)
	pan.location = Data.LOCATIONS[S.loc]
	pan.loc_key = S.loc
	pan.pan_key = S.pan
	pan.has_sieve = Game.has_tool("sieve")
	pan.has_loupe = Game.has_tool("loupe")
	pan.night = Game.night_amount(S.t)
	for c in loc_row.get_children():
		c.queue_free()
	loc_scroll.visible = S.unlocked.size() > 1
	for k in Data.LOCATION_ORDER:
		if not S.unlocked.has(k):
			continue
		var b = UI.button(Game.loc_name(k), "chip_on" if k == S.loc else "chip", "mini")
		b.autowrap_mode = TextServer.AUTOWRAP_OFF
		b.add_theme_font_size_override("font_size", 13)
		b.pressed.connect(func(): travel(k))
		loc_row.add_child(b)

func travel(k: String) -> void:
	if k == S.loc:
		return
	S.loc = k
	Game.save()
	render_top()
	render_beek_scene()
	Game.notify(I18n.t("toast.welcome", {"name": Game.loc_name(k), "region": Data.LOCATIONS[k].region}))

func pet_cat() -> void:
	Sfx.purr()
	Sfx.buzz(30)
	Game.notify(I18n.t("cat.%d" % randi_range(1, 5)))

func do_scoop() -> void:
	if S.motion:
		_enable_motion()
	pan.scoop()

func _steps() -> HBoxContainer:
	var idx: int = STEP_INDEX.get(pan.stage, -1)
	var row = UI.hbox(4)
	for i in STEPS.size():
		var on = i == idx
		var done = i < idx
		var l = UI.label("%d %s" % [i + 1, I18n.plain("step." + STEPS[i])], 11, UI.GOLD_TEXT if on else (Color("#9fd3a8") if done else Color(0.965, 0.937, 0.886, 0.6)), true)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_stylebox_override("normal", UI.sb(UI.GOLD if on else Color(0, 0, 0, 0.18), 8, 2, 5))
		UI.expand(l)
		row.add_child(l)
	return row

func _hold(b: Button, prop: String) -> Button:
	b.keep_pressed_outside = true
	b.button_down.connect(func(): pan.set(prop, true))
	b.button_up.connect(func(): pan.set(prop, false))
	return b

func _motion_supported() -> bool:
	return OS.has_feature("mobile")

func _motion_button() -> Control:
	var row = CenterContainer.new()
	var b = UI.button(I18n.plain("ctl.motionOn") if S.motion else I18n.plain("ctl.motionOff"), "mini_on" if S.motion else "mini", "mini")
	b.pressed.connect(func():
		if S.motion:
			_disable_motion()
		else:
			_enable_motion()
			Game.notify(I18n.t("toast.motionOn"))
		render_controls())
	row.add_child(b)
	return row

func render_controls() -> void:
	if controls == null:
		return
	for c in controls.get_children():
		c.queue_free()
	pan.hold_shake = false; pan.hold_tilt = false; pan.hold_sieve = false; pan.hold_knead = false
	meter_settled = null
	meter_sand = null
	var st: String = pan.stage
	if st != "empty":
		controls.add_child(_steps())
	match st:
		"empty":
			var late: bool = S.t >= 0.9
			var b = UI.button(I18n.plain("ctl.scoop"), "" if late else "primary", "big")
			b.pressed.connect(do_scoop)
			controls.add_child(b)
			if late:
				var h = UI.button(I18n.plain("ctl.sleepNow"), "primary", "big")
				h.pressed.connect(func(): show_tab("stuga"))
				controls.add_child(h)
			if _motion_supported():
				controls.add_child(_motion_button())
		"sieve":
			controls.add_child(_hold(UI.button(I18n.plain("ctl.sieve"), "swirl", "big"), "hold_sieve"))
		"stones":
			var b = UI.button(I18n.plain("ctl.stones"), "", "big")
			b.pressed.connect(func(): pan.toss_all_stones())
			controls.add_child(b)
		"soak":
			controls.add_child(_hold(UI.button(I18n.plain("ctl.knead"), "swirl", "big"), "hold_knead"))
		"pan":
			var m = UI.hbox(10)
			meter_settled = _meter(m, I18n.plain("ctl.mSettled"), Color("#e0a040"))
			meter_sand = _meter(m, I18n.plain("ctl.mSand"), Color("#d8c39d"))
			controls.add_child(m)
			if S.motion and _motion_supported():
				# met Bewegen aan schud en kantel je met de telefoon zelf: dan geen knoppen
				controls.add_child(_motion_button())
			else:
				var two = UI.hbox(8)
				two.add_child(UI.expand(_hold(UI.button(I18n.plain("ctl.shake"), "swirl", "big"), "hold_shake")))
				two.add_child(UI.expand(_hold(UI.button(I18n.plain("ctl.tilt"), "tilt", "big"), "hold_tilt")))
				controls.add_child(two)
			_update_meters(pan.meters())
		"ready":
			var b = UI.button(I18n.plain("ctl.lift"), "gold", "big")
			b.pressed.connect(func(): pan.lift_pan())
			controls.add_child(b)
		"reveal":
			var b = UI.button(I18n.plain("ctl.takeAll"), "gold", "big")
			b.pressed.connect(func(): pan.take_all())
			controls.add_child(b)

func _meter(parent: Container, text: String, fill: Color) -> ProgressBar:
	var v = UI.vbox(3)
	UI.expand(v)
	v.add_child(UI.label(text, 11, Color(0.965, 0.937, 0.886, 0.8), true))
	var p = ProgressBar.new()
	p.show_percentage = false
	p.max_value = 1.0
	p.step = 0.001
	p.custom_minimum_size = Vector2(0, 8)
	p.add_theme_stylebox_override("background", UI.sb(Color(0, 0, 0, 0.25), 99))
	p.add_theme_stylebox_override("fill", UI.sb(fill, 99))
	p.set_meta("fill", fill)
	v.add_child(p)
	parent.add_child(v)
	return p

func _update_meters(m: Dictionary) -> void:
	if meter_settled and is_instance_valid(meter_settled):
		meter_settled.value = m.settled
		var good: bool = m.settled >= 0.7
		meter_settled.add_theme_stylebox_override("fill", UI.sb(Color("#6fcf7f") if good else Color("#e0a040"), 99))
	if meter_sand and is_instance_valid(meter_sand):
		meter_sand.value = m.sand

func _on_collect(type: String) -> void:
	S.inv[type] = int(S.inv.get(type, 0)) + 1
	if Data.FINDS[type].kind == "gold":
		S.stats.gold += 1
	if not S.seen.has(type):
		S.seen[type] = true
		Game.notify(I18n.t("toast.newFind", {"name": Game.find_name(type) + _sv_tag(Data.FINDS[type].sv)}))
	Game.save()
	render_top()

func _on_pan_done(_lost: int) -> void:
	S.stats.pans += 1
	S.t = minf(1.0, S.t + 0.065)
	if S.t >= 0.84 and not S.evening_warned:
		S.evening_warned = true
		Game.notify(I18n.t("toast.evening"))
	elif S.t >= 1.0 and not S.late_warned:
		S.late_warned = true
		Game.notify(I18n.t("toast.late"))
	Game.save()
	render_top()
	render_beek_scene()
	render_controls()

func _sv_tag(sv: String) -> String:
	return "" if I18n.lang == "sv" else " [i]%s[/i]" % sv

# ---------- Schudden en kantelen met de telefoon ----------
func _enable_motion() -> void:
	_motion_on = true
	_base_pitch = null
	if not S.motion:
		S.motion = true
		Game.save()

func _disable_motion() -> void:
	_motion_on = false
	pan.sensor_tilt = 0.0
	S.motion = false
	Game.save()

func _process(_dt: float) -> void:
	if not _motion_on or not _motion_supported():
		return
	var acc = Input.get_accelerometer()
	var grav = Input.get_gravity()
	var lin = acc - grav
	var mag = lin.length()
	if mag > 3.0:
		pan.sensor_shake += minf(0.5, (mag - 3.0) * 0.04)
	if grav.length() > 1.0:
		# hoek van de telefoon voor- of achterover; de bovenkant voorover = de voorrand van de pan in het water
		var pitch = rad_to_deg(atan2(grav.z, -grav.y))
		if _base_pitch == null:
			_base_pitch = pitch
		pan.sensor_tilt = clampf((pitch - _base_pitch - 8.0) / 25.0, 0.0, 1.0)

# ================= Dorp =================
func _clear(name: String) -> VBoxContainer:
	var content: VBoxContainer = screens[name].get_meta("content")
	for c in content.get_children():
		c.queue_free()
	return content

func _shopkeep(img: String, who: String, says: String) -> Control:
	var row = UI.hbox(12)
	row.add_child(UI.icon(Data.art(img), 52))
	var r = UI.rich("[b]%s:[/b] “%s”" % [who, says], 14)
	UI.expand(r)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(r)
	return row

func _row(icon_tex: Texture2D, icon_px: float, bb: String, right: Control) -> PanelContainer:
	var p = UI.panel(Color.WHITE, 14, 12, 10)
	var h = UI.hbox(10)
	if icon_tex:
		h.add_child(UI.icon(icon_tex, icon_px))
	var r = UI.rich(bb, 14)
	UI.expand(r)
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(r)
	if right:
		right.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(right)
	p.add_child(h)
	return p

func _tag(text: String) -> Label:
	var l = UI.label(text, 12, UI.PINE, true)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.add_theme_stylebox_override("normal", UI.sb(UI.CREAM_2, 99, 10, 5))
	return l

func _price_btn(price: int, cb: Callable, text := "") -> Button:
	var b = UI.button(text if text != "" else Game.kr(price), "primary" if S.kr >= price else "", "small")
	b.autowrap_mode = TextServer.AUTOWRAP_OFF
	b.custom_minimum_size = Vector2(78, 0)
	b.disabled = S.kr < price
	b.pressed.connect(cb)
	return b

func render_dorp() -> void:
	var content = _clear("dorp")
	var scene = PaintedScene.new()
	scene.custom_minimum_size = Vector2(0, clampf(get_viewport_rect().size.y * 0.18, 90, 150))
	content.add_child(scene)
	scene.setup("village", S.t)
	var seg = UI.panel(UI.PINE, 0, 8, 8)
	var sh = UI.hbox(4)
	seg.add_child(sh)
	for k in SHOPS:
		var b = UI.button(I18n.plain("shop." + k), "seg_on" if k == shop_tab else "seg", "small")
		b.autowrap_mode = TextServer.AUTOWRAP_OFF
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		UI.expand(b)
		b.pressed.connect(func():
			shop_tab = k
			render_dorp()
			screens.dorp.get_meta("scroll").scroll_vertical = 0)
		sh.add_child(b)
	content.add_child(seg)
	var body = UI.vbox(8)
	content.add_child(UI.margin(body, 14, 14, 14, 24))
	match shop_tab:
		"guldsmed": _shop_guldsmed(body)
		"jarn": _shop_jarn(body)
		"snickare": _shop_snickare(body)
		_: _shop_station(body)

func _shop_guldsmed(body: VBoxContainer) -> void:
	var has_any = Game.inv_count() > 0
	body.add_child(_shopkeep("shop-astrid", I18n.plain("shop.astrid"), I18n.plain("shop.astridHas" if has_any else "shop.astridEmpty")))
	var rate = Data.gold_rate(S.day)
	var pct = int(round(rate * 100))
	var mood = "shop.rateUp" if rate >= 1.1 else ("shop.rateDown" if rate <= 0.9 else "shop.rateEven")
	var arrow = "▲" if rate > 1 else ("▼" if rate < 1 else "●")
	var col = "#2f8a45" if rate > 1 else ("#b2402f" if rate < 1 else "#7b6f60")
	var rp = UI.panel(Color.WHITE, 14, 14, 12)
	var rv = UI.vbox(2)
	var rh = UI.hbox()
	rh.add_child(UI.expand(UI.label(I18n.plain("shop.rate"), 14, UI.INK, true)))
	var rate_l = UI.rich("[b][color=%s]%s %d%%[/color][/b]" % [col, arrow, pct], 18)
	rate_l.autowrap_mode = TextServer.AUTOWRAP_OFF
	rh.add_child(rate_l)
	rv.add_child(rh)
	rv.add_child(UI.label(I18n.plain(mood), 12, UI.MUTED))
	rp.add_child(rv)
	body.add_child(rp)
	if not has_any:
		return
	for k in Data.FIND_ORDER:
		if not S.inv.has(k):
			continue
		var n = int(S.inv[k])
		var p = Data.price_of(k, S.day)
		var b = UI.button("%s\n%s" % [I18n.plain("shop.sell"), Game.kr(n * p)], "", "small")
		b.autowrap_mode = TextServer.AUTOWRAP_OFF
		b.custom_minimum_size = Vector2(78, 0)
		b.pressed.connect(func(): _sell([k]))
		body.add_child(_row(Data.art("find-" + k), 34, "[b]%s[/b][color=#7b6f60]%s[/color]\n[color=#7b6f60][font_size=12]%d × %s[/font_size][/color]" % [Game.find_name(k), _sv_tag(Data.FINDS[k].sv), n, Game.kr(p)], b))
	var all = UI.button(I18n.plain("shop.sellAll", {"amount": Game.kr(Game.inv_value())}), "primary", "wide")
	all.pressed.connect(func(): _sell(S.inv.keys()))
	body.add_child(all)

func _shop_jarn(body: VBoxContainer) -> void:
	body.add_child(_shopkeep("shop-sven", I18n.plain("shop.sven"), I18n.plain("shop.svenSays")))
	body.add_child(UI.h3(I18n.plain("shop.pans")))
	for k in Data.PAN_ORDER:
		var p: Dictionary = Data.PANS[k]
		var own: bool = S.pans.has(k)
		var right: Control
		if S.pan == k:
			right = _tag(I18n.plain("shop.inUse"))
		elif own:
			var b = UI.button(I18n.plain("shop.use"), "", "small")
			b.pressed.connect(func():
				S.pan = k
				Game.notify(I18n.t("toast.usePan", {"name": I18n.plain("pan." + k)}))
				_after_shop())
			right = b
		else:
			right = _price_btn(p.price, func():
				if Game.pay(p.price):
					S.pans.append(k)
					S.pan = k
					Game.notify(I18n.t("toast.boughtPan", {"name": I18n.plain("pan." + k)}))
					Sfx.chime()
					_after_shop())
		var bonus = ""
		if p.bonus > 0:
			bonus = " (%s)" % (I18n.plain("shop.bonus1") if p.bonus == 1 else I18n.plain("shop.bonusN", {"n": p.bonus}))
		body.add_child(_row(Data.art("pan-" + k), 40, "[b]%s[/b]\n[color=#7b6f60][font_size=12]%s%s[/font_size][/color]" % [I18n.plain("pan." + k), I18n.plain("pdesc." + k), bonus], right))
	body.add_child(UI.h3(I18n.plain("shop.tools")))
	for k in Data.TOOL_ORDER:
		var tl: Dictionary = Data.TOOLS[k]
		var right: Control
		if Game.has_tool(k):
			right = _tag(I18n.plain("shop.have"))
		else:
			right = _price_btn(tl.price, func():
				if Game.pay(tl.price):
					S.tools.append(k)
					Game.notify(I18n.t("toast.boughtTool", {"name": I18n.plain("tool." + k)}))
					Sfx.chime()
					_after_shop())
		body.add_child(_row(Data.art("tool-" + k), 40, "[b]%s[/b][color=#7b6f60]%s[/color]\n[color=#7b6f60][font_size=12]%s[/font_size][/color]" % [I18n.plain("tool." + k), _sv_tag(tl.sv), I18n.plain("tdesc." + k)], right))

func _shop_snickare(body: VBoxContainer) -> void:
	body.add_child(_shopkeep("shop-lars", I18n.plain("shop.lars"), I18n.plain("shop.larsSays")))
	for f in Data.FURNITURE:
		var id: String = f.id
		var right: Control
		if S.owned.has(id):
			right = _tag(I18n.plain("shop.inStuga"))
		else:
			right = _price_btn(f.price, func():
				if Game.pay(f.price):
					S.owned.append(id)
					Sfx.chime()
					Sfx.buzz(15)
					Game.notify(I18n.t("toast.furn", {"name": I18n.plain("furn." + id)}))
					if S.owned.size() == Data.FURNITURE.size():
						get_tree().create_timer(0.9).timeout.connect(func(): Game.notify(I18n.t("toast.allDone")))
					_after_shop())
		body.add_child(_row(Data.art("furn-" + id), 40, "[b]%s[/b][color=#7b6f60]%s[/color]" % [I18n.plain("furn." + id), _sv_tag(f.sv)], right))

func _shop_station(body: VBoxContainer) -> void:
	body.add_child(_shopkeep("shop-station", I18n.plain("shop.stationName"), I18n.plain("shop.stationSays")))
	for k in Data.LOCATION_ORDER:
		var l: Dictionary = Data.LOCATIONS[k]
		var open: bool = S.unlocked.has(k)
		var card = UI.panel(Color.WHITE, 14, 0)
		var v = UI.vbox(0)
		card.add_child(v)
		var mini = PaintedScene.new()
		mini.custom_minimum_size = Vector2(0, 96)
		v.add_child(mini)
		mini.setup(k, 0.4)
		var cb = UI.vbox(6)
		cb.add_child(UI.rich("[b]%s[/b]  [color=#7b6f60][font_size=12]%s[/font_size][/color]" % [Game.loc_name(k), l.region], 15))
		cb.add_child(UI.label(I18n.plain("blurb." + k), 13, UI.MUTED))
		var right: Control
		if S.loc == k:
			right = _tag(I18n.plain("shop.here"))
		elif open:
			var b = UI.button(I18n.plain("shop.go"), "primary", "small")
			b.pressed.connect(func():
				travel(k)
				_after_shop())
			right = b
		else:
			right = _price_btn(l.cost, func():
				if Game.pay(l.cost):
					S.unlocked.append(k)
					Sfx.chime()
					travel(k)
					_after_shop(), I18n.plain("shop.ticket", {"amount": Game.kr(l.cost)}))
		right.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		cb.add_child(right)
		v.add_child(UI.margin(cb, 12, 10, 12, 12))
		body.add_child(card)

func _after_shop() -> void:
	var scroll: ScrollContainer = screens.dorp.get_meta("scroll")
	var keep = scroll.scroll_vertical
	Game.save()
	render_top()
	render_dorp()
	render_beek_scene()
	await get_tree().process_frame
	scroll.scroll_vertical = keep

func _sell(keys: Array) -> void:
	var total = 0
	for k in keys:
		var n = int(S.inv.get(k, 0))
		total += n * Data.price_of(k, S.day)
		S.inv.erase(k)
	if total == 0:
		return
	S.kr += total
	S.stats.earned += total
	Sfx.coins()
	Sfx.buzz(15)
	Game.notify(I18n.t("toast.sold", {"amount": Game.kr(total)}))
	_after_shop()

# ================= Stuga =================
func render_stuga() -> void:
	var content = _clear("stuga")
	var room = RoomScene.new()
	room.cat_pressed.connect(pet_cat)
	content.add_child(room)
	room.setup(S.owned, S.t)
	var n: int = S.owned.size()
	var total = Data.FURNITURE.size()
	var msg = "stuga.m0" if n == 0 else ("stuga.m1" if n < 6 else ("stuga.m2" if n < 12 else ("stuga.m3" if n < total else "stuga.m4")))
	var body = UI.vbox(8)
	var mys = UI.hbox()
	mys.add_child(UI.expand(UI.rich("[b]%s[/b]" % I18n.t("stuga.mys"), 15, UI.PINE)))
	var cnt = UI.label("%d/%d" % [n, total], 15, UI.PINE, true)
	cnt.autowrap_mode = TextServer.AUTOWRAP_OFF
	mys.add_child(cnt)
	body.add_child(mys)
	var bar = ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = total
	bar.value = n
	bar.custom_minimum_size = Vector2(0, 12)
	bar.add_theme_stylebox_override("background", UI.sb(UI.CREAM_2, 99))
	bar.add_theme_stylebox_override("fill", UI.sb(UI.GOLD, 99))
	body.add_child(bar)
	body.add_child(UI.rich(I18n.t(msg), 14, UI.MUTED))
	var sleep_b = UI.button(I18n.plain("stuga.sleep"), "primary", "wide")
	sleep_b.pressed.connect(sleep)
	body.add_child(sleep_b)
	if n < total:
		var shop = UI.button(I18n.plain("stuga.shop"), "", "wide")
		shop.pressed.connect(func():
			shop_tab = "snickare"
			show_tab("dorp"))
		body.add_child(shop)
	content.add_child(UI.margin(body, 14, 14, 14, 24))

func sleep() -> void:
	S.day += 1
	S.t = 0.03
	S.evening_warned = false
	S.late_warned = false
	var note = I18n.t("note.%d" % ((S.day * 7) % Data.MORNING_NOTE_COUNT))
	var rate = Data.gold_rate(S.day)
	Game.save()
	var v = UI.vbox(10)
	v.add_child(UI.label("🌙 ✨", 34, UI.INK))
	v.get_child(0).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var h = UI.label(I18n.plain("sleep.day", {"n": S.day}), 22, UI.PINE, true)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(h)
	v.add_child(UI.rich(note, 15, UI.INK, true))
	var arrow = "▲" if rate > 1 else ("▼" if rate < 1 else "●")
	v.add_child(UI.rich("[color=#7b6f60]%s: [b]%s %d%%[/b][/color]" % [I18n.plain("shop.rate"), arrow, int(round(rate * 100))], 14, UI.MUTED, true))
	var ok = UI.button(I18n.plain("sleep.ok"), "primary", "wide")
	ok.pressed.connect(close_modal)
	v.add_child(ok)
	open_modal(v)
	Sfx.chime()
	render_top()
	render_stuga()
	render_beek_scene()
	render_controls()

# ================= Rugzak =================
func _lang_picker() -> HBoxContainer:
	var row = UI.hbox(8)
	for l in I18n.LANGS:
		var on: bool = l.code == I18n.lang
		var b = UI.button(l.label, "lang_on" if on else "lang", "small")
		b.autowrap_mode = TextServer.AUTOWRAP_OFF
		UI.expand(b)
		b.pressed.connect(func(): I18n.set_lang(l.code))
		row.add_child(b)
	return row

func _grid() -> GridContainer:
	var g = GridContainer.new()
	var w = get_viewport_rect().size.x - 28
	g.columns = maxi(3, int((w + 8) / 100.0))
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	return g

func _cell(bg: Color, children: Array) -> PanelContainer:
	var p = UI.panel(bg, 14, 6, 10)
	UI.expand(p)
	var v = UI.vbox(2)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	for c in children:
		if c is Label:
			c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if c is TextureRect:
			c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(c)
	p.add_child(v)
	return p

func render_rugzak() -> void:
	var content = _clear("rugzak")
	var body = UI.vbox(8)
	content.add_child(UI.margin(body, 14, 8, 14, 24))
	body.add_child(UI.h3(I18n.plain("bag.pouch")))
	var items = Data.FIND_ORDER.filter(func(k): return S.inv.has(k))
	if items.is_empty():
		body.add_child(UI.label(I18n.plain("bag.empty"), 14, UI.MUTED))
	else:
		var g = _grid()
		for k in items:
			g.add_child(_cell(Color.WHITE, [UI.icon(Data.art("find-" + k), 38), UI.label("%d×" % int(S.inv[k]), 14, UI.INK, true), UI.label(Game.find_name(k), 12, UI.INK)]))
		body.add_child(g)
		body.add_child(UI.rich(I18n.t("bag.value", {"amount": Game.kr(Game.inv_value())}), 14, UI.MUTED))
	var found = Data.FIND_ORDER.filter(func(k): return S.seen.has(k)).size()
	body.add_child(UI.h3(I18n.plain("bag.collection"), "%d/%d" % [found, Data.FIND_ORDER.size()]))
	var cg = _grid()
	for k in Data.FIND_ORDER:
		if S.seen.has(k):
			var kids = [UI.icon(Data.art("find-" + k), 38), UI.label(Game.find_name(k), 12, UI.INK)]
			if I18n.lang != "sv":
				var sv = UI.label(Data.FINDS[k].sv, 11, UI.MUTED)
				sv.add_theme_font_override("font", UI.font_italic)
				kids.append(sv)
			cg.add_child(_cell(Color.WHITE, kids))
		else:
			cg.add_child(_cell(UI.CREAM_2, [UI.label("?", 24, UI.MUTED, true), UI.label(I18n.plain("bag.unknown"), 12, UI.MUTED)]))
	body.add_child(cg)
	body.add_child(UI.h3(I18n.plain("bag.days")))
	var stats = UI.panel(Color.WHITE, 14, 14, 4)
	var sv2 = UI.vbox(0)
	for pair in [["bag.sDays", str(S.day)], ["bag.sPans", str(S.stats.pans)], ["bag.sGold", str(S.stats.gold)], ["bag.sEarned", Game.kr(S.stats.earned)]]:
		var r = UI.hbox()
		r.custom_minimum_size = Vector2(0, 40)
		var a = UI.label(I18n.plain(pair[0]), 14)
		a.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(UI.expand(a))
		var b = UI.label(pair[1], 14, UI.INK, true)
		b.autowrap_mode = TextServer.AUTOWRAP_OFF
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(b)
		sv2.add_child(r)
	stats.add_child(sv2)
	body.add_child(stats)
	body.add_child(UI.h3(I18n.plain("bag.settings")))
	var hb = UI.button("❓ " + str(I18n.help_data().get("title", "Help")), "", "wide")
	hb.pressed.connect(open_help)
	body.add_child(hb)
	body.add_child(UI.label(I18n.plain("bag.language"), 13, UI.MUTED, true))
	body.add_child(_lang_picker())
	var snd = UI.button(I18n.plain("bag.soundOn") if S.sound else I18n.plain("bag.soundOff"), "", "wide")
	snd.pressed.connect(func():
		S.sound = not S.sound
		Sfx.muted = not S.sound
		Game.save()
		render_rugzak())
	body.add_child(snd)
	if OS.has_feature("mobile"):
		var vb = UI.button(I18n.plain("bag.vibOn") if S.vib else I18n.plain("bag.vibOff"), "", "wide")
		vb.pressed.connect(func():
			S.vib = not S.vib
			Sfx.vibrate = S.vib
			Sfx.buzz(20)
			Game.save()
			render_rugzak())
		body.add_child(vb)
	var rs = UI.button(I18n.plain("bag.reset"), "danger", "wide")
	rs.pressed.connect(_ask_reset)
	body.add_child(rs)
	var ver = UI.label("Lilla Guldbäcken · Godot " + Engine.get_version_info().string.split(".stable")[0], 12, UI.MUTED)
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(ver)

func _ask_reset() -> void:
	var v = UI.vbox(10)
	v.add_child(UI.label(I18n.plain("reset.title"), 20, UI.PINE, true))
	v.add_child(UI.label(I18n.plain("reset.text"), 15))
	var row = UI.hbox(8)
	var no = UI.button(I18n.plain("reset.no"), "", "wide")
	no.pressed.connect(close_modal)
	var yes = UI.button(I18n.plain("reset.yes"), "danger", "wide")
	yes.pressed.connect(func():
		Game.reset()
		S = Game.state
		pan.stage = "empty"
		pan.grains = []; pan.finds = []; pan.stones = []; pan.pebbles = []; pan.lumps = []; pan.roots = []
		close_modal()
		show_tab("beek")
		render_all())
	row.add_child(UI.expand(no))
	row.add_child(UI.expand(yes))
	v.add_child(row)
	open_modal(v)

# ================= Help =================
func open_help() -> void:
	var H = I18n.help_data()
	var v = UI.vbox(8)
	v.add_child(UI.label("❓ " + str(H.get("title", "Help")), 22, UI.PINE, true))
	v.add_child(UI.label(str(H.get("intro", "")), 14, UI.MUTED))
	var first = true
	for sec in H.get("sections", []):
		var card = UI.panel(Color.WHITE, 14, 0)
		var cv = UI.vbox(0)
		card.add_child(cv)
		var head = Button.new()
		head.focus_mode = Control.FOCUS_NONE
		head.alignment = HORIZONTAL_ALIGNMENT_LEFT
		head.add_theme_font_override("font", UI.font_bold)
		head.add_theme_font_size_override("font_size", 16)
		for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			head.add_theme_color_override(c, UI.PINE)
		var hs = UI.sb(Color(0, 0, 0, 0), 14, 14, 13)
		for s in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			head.add_theme_stylebox_override(s, hs)
		var body = UI.rich(str(sec.body), 15, UI.INK)
		body.add_theme_constant_override("line_separation", 3)
		var bm = UI.margin(body, 14, 4, 14, 12)
		bm.visible = first
		var title = "%s  %s" % [sec.icon, sec.title]
		head.text = ("▾  " if first else "▸  ") + title
		head.pressed.connect(func():
			bm.visible = not bm.visible
			head.text = ("▾  " if bm.visible else "▸  ") + title)
		cv.add_child(head)
		cv.add_child(bm)
		v.add_child(card)
		first = false
	var close = UI.button(str(H.get("close", "OK")), "primary", "wide")
	close.pressed.connect(close_modal)
	v.add_child(close)
	open_modal(v, true)
	if not S.help_seen:
		S.help_seen = true
		Game.save()
		_render_help_btn()

# ================= Meldingen en vensters =================
func _show_toast(text: String) -> void:
	var p = UI.panel(Color(0.08, 0.15, 0.12, 0.94), 14, 14, 10)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t = text.replace("[b]", "[color=#ffd76a][b]").replace("[/b]", "[/b][/color]")
	var r = UI.rich(t, 14, UI.CREAM, true)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(r)
	toasts.add_child(p)
	while toasts.get_child_count() > 3:
		toasts.get_child(0).free()
	p.modulate.a = 0.0
	var tw = create_tween()
	tw.tween_property(p, "modulate:a", 1.0, 0.2)
	tw.tween_interval(3.0)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func():
		if is_instance_valid(p):
			p.queue_free())

func open_modal(content: Control, tall := false) -> void:
	for c in modal_layer.get_children():
		c.queue_free()
	var dim = ColorRect.new()
	dim.color = Color(0.04, 0.08, 0.06, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			close_modal())
	modal_layer.add_child(dim)
	var sheet = UI.panel(UI.CREAM, 20, 18, 18)
	var scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	sheet.add_child(scroll)
	var vp = get_viewport_rect().size
	var m = 12.0
	modal_layer.add_child(sheet)
	sheet.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	sheet.offset_left = m
	sheet.offset_right = -m
	sheet.offset_bottom = -m
	modal_layer.visible = true
	await get_tree().process_frame
	if not is_instance_valid(content):
		return
	var max_h = vp.y - m * 2 - _safe_top
	var want = content.get_combined_minimum_size().y + 36
	var h = max_h if tall else minf(max_h * 0.85, want)
	sheet.offset_top = -m - h
	scroll.custom_minimum_size = Vector2(0, h - 36)

func close_modal() -> void:
	modal_layer.visible = false
	for c in modal_layer.get_children():
		c.queue_free()

# ================= Beginscherm =================
func _show_title() -> void:
	var t = TitleScene.new()
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.returning = S.stats.pans > 0 or S.kr > 0
	t.play_pressed.connect(_on_play)
	title_layer.add_child(t)

func _on_play() -> void:
	var t = title_layer.get_child(0)
	var tw = create_tween()
	tw.tween_property(t, "modulate:a", 0.0, 0.45)
	tw.tween_callback(func():
		t.queue_free()
		title_layer.visible = false)
	if not S.intro_done:
		S.intro_done = true
		Game.save()
		_show_letter()

func _show_letter() -> void:
	var paper = PanelContainer.new()
	var tex = Data.art("paper")
	if tex:
		var st = StyleBoxTexture.new()
		st.texture = tex
		st.content_margin_left = 18; st.content_margin_right = 18
		st.content_margin_top = 14; st.content_margin_bottom = 14
		paper.add_theme_stylebox_override("panel", st)
	else:
		paper.add_theme_stylebox_override("panel", UI.sb(Color("#fffaf0"), 12, 16))
	var lv = UI.vbox(8)
	lv.add_child(UI.label(I18n.plain("letter.from"), 13, UI.MUTED, true))
	for k in ["letter.p1", "letter.p2", "letter.p3", "letter.p4"]:
		var l = UI.rich(I18n.t(k), 15, UI.INK)
		lv.add_child(l)
	var sign = UI.label(I18n.plain("letter.sign"), 16, UI.INK)
	sign.add_theme_font_override("font", UI.font_italic)
	sign.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lv.add_child(sign)
	paper.add_child(lv)
	var v = UI.vbox(12)
	v.add_child(paper)
	var go = UI.button(I18n.plain("letter.go"), "primary", "wide")
	go.pressed.connect(close_modal)
	v.add_child(go)
	open_modal(v)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		Game.save()
