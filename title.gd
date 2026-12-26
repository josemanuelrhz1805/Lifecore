extends Control
# Pantalla de carga y menú principal
const Art = preload("res://art.gd")
var t = 0.0
var progress = 0.0
var step = "Sembrando semillas..."
var ready_menu = false
var worker: Thread
var box: VBoxContainer
var music: AudioStreamPlayer

func _ready():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = TEXTURE_FILTER_NEAREST
	G.load_opt()
	if G.opt.full:
		get_window().mode = Window.MODE_FULLSCREEN
	music = AudioStreamPlayer.new()
	add_child(music)
	preload_all()

func preload_all():
	var start = Time.get_ticks_msec()
	if G.tex.is_empty():
		G.tex = Art.textures()
	progress = 0.25
	step = "Despertando a los animales..."
	await get_tree().process_frame
	if G.menu_track == null:
		worker = Thread.new()
		worker.start(func():
			G.menu_track = compose(true)
			progress = 0.65
			step = "Afinando la música..."
			G.first_track = compose(false))
		while worker.is_alive():
			await get_tree().process_frame
		worker.wait_to_finish()
	progress = 0.9
	step = "Abriendo la isla..."
	ResourceLoader.load("res://main.tscn")
	while Time.get_ticks_msec() - start < 2500:
		await get_tree().process_frame
	progress = 1.0
	G.menu_track.loop_mode = AudioStreamWAV.LOOP_FORWARD
	G.menu_track.loop_end = G.menu_track.data.size() / 2
	music.stream = G.menu_track
	music.volume_db = G.opt.music
	music.play()
	ready_menu = true
	build()

# música de cajita (menú) o piano suave (juego)
static func compose(menu) -> AudioStreamWAV:
	var rate = 22050
	var total = rate * 32
	var buf = PackedFloat32Array()
	buf.resize(total)
	var notes = []
	var chords = [[53, 57, 60], [48, 52, 55], [50, 53, 57], [46, 50, 53]] if menu else [[48, 52, 55], [45, 48, 52], [41, 45, 48], [43, 47, 50]]
	for c in 8:
		var ch = chords[c % 4]
		for j in 8 if menu else 4:
			notes.append([c * 4.0 + j * (0.5 if menu else 1.0), ch[[0, 1, 2, 1][j % 4]] + (24 if menu else 12), 0.09])
		notes.append([c * 4.0, ch[0], 0.16])
		notes.append([c * 4.0 + 2.0, ch[(c * 2) % 3] + 24, 0.15])
	for note in notes:
		var w = TAU * 440.0 * pow(2.0, (note[1] - 69) / 12.0) / rate
		var from = int(note[0] * rate)
		for i in int(2.6 * rate):
			var s = float(i) / rate
			var env = min(s * 50.0, 1.0) * exp(-s * 1.6) * min((2.6 - s) * 3.0, 1.0)
			buf[(from + i) % total] += (sin(w * i) + (0.3 * sin(w * 4 * i) * exp(-s * 6.0) if menu else 0.2 * sin(w * 2 * i))) * env * note[2]
	var data = PackedByteArray()
	data.resize(total * 2)
	for i in total:
		data.encode_s16(i * 2, int(clamp(buf[i], -1.0, 1.0) * 28000))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

func style(color, border):
	var s = StyleBoxFlat.new()
	s.bg_color = Color(color)
	s.border_color = Color(border)
	s.set_border_width_all(3)
	s.border_width_bottom = 6
	s.set_corner_radius_all(14)
	s.set_content_margin_all(10)
	return s

func btn(text, action, enabled = true):
	var b = Button.new()
	b.text = text
	b.disabled = not enabled
	b.custom_minimum_size = Vector2(440, 54)
	b.add_theme_font_size_override("font_size", 21)
	b.add_theme_stylebox_override("normal", style("1f4a3c", "8fe08a"))
	b.add_theme_stylebox_override("hover", style("2d6a50", "fff08a"))
	b.add_theme_stylebox_override("pressed", style("173a2f", "fff08a"))
	b.add_theme_stylebox_override("disabled", style("24302f", "54605c"))
	b.pressed.connect(action)
	box.add_child(b)
	return b

func build(page = "main", extra = 0):
	if box != null:
		box.queue_free()
	box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	box.position = Vector2(420, 250)
	if page == "main":
		btn("Nueva partida", build.bind("new"))
		btn("Cargar partida", build.bind("load"))
		var unlocked = G.opt.ends.size() >= 3
		btn("Modo infinito" if unlocked else "Modo infinito (finales %d/3)" % G.opt.ends.size(), play.bind(1, true), unlocked)
		btn("Opciones", build.bind("opt"))
		if not OS.has_feature("mobile"):
			btn("Salir", func(): get_tree().quit())
		return
	if page == "new" or page == "load":
		for n in [1, 2, 3]:
			var d = G.read(G.path(n))
			var info = "vacía" if d.is_empty() else "capítulo %d de 10 · finales %d/3" % [min(d.get("stage", 0) + 1, 10), d.get("ends", []).size()]
			if page == "load":
				btn("Ranura %d: %s" % [n, info], play.bind(n, false), not d.is_empty())
			elif extra == n:
				btn("¿Borrar ranura %d? Pulsa otra vez" % n, new_slot.bind(n))
			else:
				btn("Ranura %d: %s" % [n, info], new_slot.bind(n) if d.is_empty() else build.bind("new", n))
	else:
		for o in [["Alta", -2.0], ["Media", -8.0], ["Baja", -16.0], ["Apagada", -80.0]]:
			btn("Música: %s%s" % [o[0], "  ✔" if G.opt.music == o[1] else ""], set_opt.bind("music", o[1]))
		btn("Efectos: %s" % ("Sí" if G.opt.sfx else "No"), set_opt.bind("sfx", not G.opt.sfx))
		if not OS.has_feature("mobile"):
			btn("Pantalla: %s" % ("Completa" if G.opt.full else "Ventana"), set_opt.bind("full", not G.opt.full))
	btn("Volver", build)

func set_opt(key, value):
	G.opt[key] = value
	G.save_opt()
	music.volume_db = G.opt.music
	if key == "full":
		get_window().mode = Window.MODE_FULLSCREEN if value else Window.MODE_MAXIMIZED
	build("opt")

func new_slot(n):
	DirAccess.remove_absolute(G.path(n))
	play(n, false)

func play(n, inf):
	G.slot = n
	G.infinite = inf
	G.save_opt()
	get_tree().change_scene_to_file("res://main.tscn")

func _process(delta):
	t += delta
	queue_redraw()

func sprite(k, x, y, s):
	if k < G.tex.size():
		draw_texture_rect(G.tex[k], Rect2(x - s / 2.0, y - s, s, s), false)

func _draw():
	for k in 18:
		draw_rect(Rect2(0, k * 30, 1280, 31), Color("5fb8ee").lerp(Color("ffe6b8"), k / 17.0))
	draw_circle(Vector2(1080, 130), 62 + sin(t) * 3, Color(1, 0.95, 0.6, 0.35))
	draw_circle(Vector2(1080, 130), 46, Color("ffe36b"))
	for k in 5:
		var c = Vector2(fmod(k * 320.0 + t * 14, 1500.0) - 140, 70 + k * 37 % 90)
		draw_rect(Rect2(c, Vector2(120, 26)), Color(1, 1, 1, 0.7))
		draw_rect(Rect2(c + Vector2(26, -18), Vector2(64, 18)), Color(1, 1, 1, 0.7))
	for layer in [[430.0, 70.0, "8fcf9a", 0.006], [500.0, 55.0, "63b86a", 0.009], [580.0, 35.0, "46994f", 0.013]]:
		var pts = PackedVector2Array([Vector2(0, 720)])
		for x in range(0, 1321, 40):
			pts.append(Vector2(x, layer[0] + sin(x * layer[3] + layer[0]) * layer[1]))
		pts.append(Vector2(1280, 720))
		draw_colored_polygon(pts, Color(layer[2]))
	draw_rect(Rect2(0, 650, 1280, 70), Color("2f9ac4"))
	for k in 16:
		draw_rect(Rect2(fmod(k * 90.0 + t * 25, 1280.0), 665 + k % 3 * 16, 30, 3), Color(1, 1, 1, 0.4))
	if G.tex.is_empty():
		return
	for p in [[60, 600, 190], [190, 570, 130], [1210, 610, 200], [1070, 565, 140], [320, 540, 90], [950, 540, 90]]:
		sprite(4, p[0], p[1], p[2])
	for k in 14:
		sprite([0, 2, 3, 1][k % 4], 40 + k * 93, 645 - (k % 3) * 8, 52)
	var hop = abs(sin(t * 3))
	sprite(6, 230, 640 - hop * 22, 90)
	sprite(8, 340, 642, 100)
	sprite(9, 1000, 640, 130)
	sprite(10, fmod(t * 14, 1400.0) - 60, 650, 74)
	sprite(7, 880, 648 - max(0.0, sin(t * 2)) * 30, 70)
	sprite(11, 130, 646, 110)
	sprite(5, 260 + sin(t * 0.7) * 90, 330 + sin(t * 4) * 12, 54)
	sprite(5, 1020 + cos(t * 0.5) * 100, 380 + cos(t * 4) * 12, 44)
	sprite(13, 1150, 430, 76)
	var f = ThemeDB.fallback_font
	draw_string_outline(f, Vector2(0, 150), "LIFECORE", HORIZONTAL_ALIGNMENT_CENTER, 1280, 110, 22, Color("1d4a34"))
	draw_string(f, Vector2(0, 150), "LIFECORE", HORIZONTAL_ALIGNMENT_CENTER, 1280, 110, Color("fff6c8"))
	draw_string_outline(f, Vector2(0, 200), "Devuelve la vida a las islas", HORIZONTAL_ALIGNMENT_CENTER, 1280, 28, 8, Color("1d4a34"))
	draw_string(f, Vector2(0, 200), "Devuelve la vida a las islas", HORIZONTAL_ALIGNMENT_CENTER, 1280, 28, Color.WHITE)
	if not ready_menu:
		draw_rect(Rect2(0, 230, 1280, 490), Color(0.04, 0.12, 0.1, 0.72))
		sprite(4, 640, 470, 60 + progress * 180)
		draw_rect(Rect2(390, 510, 500, 30), Color("0d241c"))
		draw_rect(Rect2(395, 515, 490 * progress, 20), Color("8fe08a"))
		draw_string(f, Vector2(0, 580), "%s  %d%%" % [step, progress * 100], HORIZONTAL_ALIGNMENT_CENTER, 1280, 24, Color.WHITE)
