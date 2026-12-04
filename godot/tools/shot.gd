extends SceneTree
## Testscript: speelt het spel automatisch door en maakt schermafbeeldingen.
## Draai (met beeldscherm): godot --path . -s tools/shot.gd -- <uitvoermap> [taal]

var out := "/tmp"
var main: Control

func _initialize() -> void:
	_start()

func _start() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	await process_frame
	var game = root.get_node("Game")
	if args.size() > 1:
		root.get_node("I18n").lang = args[1]
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.json"))
	game.state = game.fresh()
	game.state.kr = 3000
	game.state.inv = {"flake": 4, "grain": 2, "nugget": 1, "garnet": 1}
	game.state.seen = {"flake": true, "grain": true, "nugget": true, "garnet": true, "quartz": true}
	game.state.owned = ["rug", "chairs", "table", "catbed", "dalahorse", "shelf", "lamp", "bed", "books", "stove", "clock", "curtains", "plant"]
	game.state.unlocked = ["adelfors", "falun", "lannavaara", "kiruna"]
	game.state.t = 0.35
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_run()

func shot(name: String, frames := 12) -> void:
	for i in frames:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png("%s/%s.png" % [out, name])
	print("shot ", name)

func _run() -> void:
	await shot("01-title", 30)
	main._on_play()
	await shot("02-letter", 40)
	main.close_modal()
	await shot("03-beek")
	var pan = main.pan
	pan.scoop()
	await shot("04-sieve", 20)
	for g in pan.grains:
		g.fall = 1.0
	pan.set_stage("stones")
	await shot("05-stones", 20)
	pan.toss_all_stones()
	await shot("06-soak", 50)
	for l in pan.lumps:
		l.hp = 0
	for r in pan.roots:
		r.out = {"x": 0.0, "y": 0.0, "vx": 0.0, "vy": 0.0, "t": 9.0}
	pan.check_soak()
	await shot("07-pan", 40)
	pan.hold_tilt = true
	await shot("08-tilt", 25)
	pan.hold_tilt = false
	for g in pan.grains:
		if g.kind == "sand":
			g.x = 5.0
	pan.grains = pan.grains.filter(func(g): return g.kind != "sand")
	for p in pan.pebbles:
		p.out = {"x": 0.0, "y": 0.0, "vx": 0.0, "vy": 0.0, "t": 9.0}
	await shot("09-ready", 25)
	pan.lift_pan()
	pan.energy = 2.0
	for i in 60:
		pan.energy = 2.0
		pan.swirl_total += 0.1
		await process_frame
	await shot("10-reveal", 5)
	main.show_tab("dorp")
	await shot("11-dorp")
	for k in ["jarn", "snickare", "station"]:
		main.shop_tab = k
		main.render_dorp()
		await shot("12-shop-" + k)
	main.show_tab("stuga")
	await shot("13-stuga")
	main.show_tab("rugzak")
	await shot("14-rugzak")
	main.open_help()
	await shot("15-help", 20)
	main.close_modal()
	root.get_node("Game").state.t = 0.95
	main.show_tab("beek")
	main.render_all()
	await shot("16-beek-nacht")
	main.travel("kiruna")
	await shot("17-kiruna-nacht")
	quit()
