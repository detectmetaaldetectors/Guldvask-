extends SceneTree
## Test met nagebootste muis/vinger: tik op de lege pan, veeg over de zeef, schud en kantel.
var main: Control

func _initialize() -> void:
	_go()

func _go() -> void:
	await process_frame
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 20: await process_frame
	main._on_play()
	main.close_modal()
	for i in 30: await process_frame
	var pan = main.pan
	var c: Vector2 = pan.get_global_rect().get_center()
	await _tap(c)
	print("na tik: ", pan.stage)
	for k in 6:
		await _drag(c + Vector2(-60, 0), c + Vector2(60, 0))
		await _drag(c + Vector2(60, 0), c + Vector2(-60, 0))
	for i in 60: await process_frame
	print("na vegen over zeef: ", pan.stage)
	pan.toss_all_stones()
	for i in 50: await process_frame
	print("na stenen: ", pan.stage)
	for l in pan.lumps:
		for h in 3:
			await _tap(pan.get_global_rect().position + pan.to_screen(l.x, l.y))
	for r in pan.roots:
		await _tap(pan.get_global_rect().position + pan.to_screen(r.x, r.y))
	for i in 40: await process_frame
	print("na klei: ", pan.stage)
	for k in 8:
		await _drag(c + Vector2(-70, 0), c + Vector2(70, 0))
		await _drag(c + Vector2(70, 0), c + Vector2(-70, 0))
	print("schudden, goud gezakt: %.2f" % pan.meters().settled)
	await _drag(c + Vector2(0, 60), c + Vector2(0, -60), false)
	for i in 30: await process_frame
	print("omhoog vegen en vasthouden, kanteling: %.2f" % pan.tilt)
	_release(c + Vector2(0, -60))
	quit()

func _btn(pos: Vector2, pressed: bool) -> void:
	var e = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = pos
	e.global_position = pos
	root.push_input(e)

func _release(pos: Vector2) -> void:
	_btn(pos, false)

func _tap(pos: Vector2) -> void:
	_btn(pos, true)
	await process_frame
	_btn(pos, false)
	await process_frame

func _drag(a: Vector2, b: Vector2, release := true) -> void:
	_btn(a, true)
	await process_frame
	for i in 8:
		var m = InputEventMouseMotion.new()
		var p = a.lerp(b, (i + 1) / 8.0)
		m.position = p
		m.global_position = p
		m.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(m)
		await process_frame
	if release:
		_btn(b, false)
		await process_frame
