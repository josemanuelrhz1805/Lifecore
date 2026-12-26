extends Node2D

const D = preload("res://data.gd")
const Art = preload("res://art.gd")
const GOALS = [["Primera planta",0,1],["Primer animal",5,1],["Primera automatización",10,1],["Bosque: 10 árboles",4,10],["Jardín: 25 flores",2,25],["Gran pradera: 50 hierbas",0,50]]
var tex = []
var done = []
var evo = 0
var total = 0.0
var evo_b: Button
var toast = ""
var toast_t = 0.0
var SAVE = "user://lifecore4.save"
var res = [0.0, 0.0, 0.0, 0.0, 0.0]
var lv = []
var buttons = []
var sparks = []
var born = {}
var time = 0.0
var save_t = 0.0
var center = Vector2.ZERO
var zoom = 1.0
var top: HFlowContainer
var cards = []
var event = -1
var event_t = 40.0
var auto_t = 0.0
var panel: TabContainer
var notice: AcceptDialog

func _ready():
	lv.resize(D.ITEMS.size())
	lv.fill(0)
	SAVE = G.path(G.slot, G.infinite)
	if G.infinite:
		intro_seen = true
	tex = G.tex if not G.tex.is_empty() else Art.textures()
	var ui = CanvasLayer.new()
	add_child(ui)
	top = HFlowContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(top)
	for k in 5:
		var card = PanelContainer.new()
		card.add_theme_stylebox_override("panel", box("0d1b24dd", ["f2b705", "2e9bd6", "4fae45", "9a623a", "a66cf0"][k]))
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l = Label.new()
		l.add_theme_color_override("font_color", Color("f2fff6"))
		l.add_theme_font_size_override("font_size", 16)
		l.custom_minimum_size = Vector2(122, 0)
		l.clip_text = true
		card.add_child(l)
		top.add_child(card)
		cards.append(l)
	panel = TabContainer.new()
	panel.theme = make_theme()
	ui.add_child(panel)
	var lists = []
	for name_tab in D.TABS:
		var scroll = ScrollContainer.new()
		scroll.name = {"Vegetación": "Plantas", "Animales": "Fauna"}.get(name_tab, name_tab)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		panel.add_child(scroll)
		var box = VBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(box)
		lists.append(box)
	for i in D.ITEMS.size():
		var b = Button.new()
		b.custom_minimum_size = Vector2(0, 86)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.pressed.connect(buy_many.bind(i))
		var ic = sprite_of(i)
		if ic >= 0:
			b.icon = tex[ic]
			b.add_theme_constant_override("icon_max_width", 56)
			b.expand_icon = true
		lists[D.ITEMS[i].t].add_child(b)
		buttons.append(b)
	var evo_box = VBoxContainer.new()
	evo_box.name = "Evo"
	panel.add_child(evo_box)
	evo_b = Button.new()
	evo_b.custom_minimum_size = Vector2(0, 380)
	evo_b.pressed.connect(evolve)
	evo_b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	evo_box.add_child(evo_b)
	notice = AcceptDialog.new()
	notice.title = "LIFECORE"
	ui.add_child(notice)
	get_viewport().size_changed.connect(layout)
	layout()
	setup_world()
	setup_story()
	setup_cinema()
	setup_hints()
	setup_extras()
	setup_hud()
	set_sfx(G.opt.sfx)
	music.volume_db = G.opt.music
	next_track = G.first_track
	G.first_track = null
	setup_order()
	setup_trips()
	Engine.max_fps = 60
	new_goal()
	load_game()
	paint_island()
	start_story()
	if stage > muts.size() and stage < LAST:
		offer_mutations()

func layout():
	var s = get_viewport_rect().size
	var w = s.x - 500
	panel.position = Vector2(w, 104)
	panel.size = Vector2(496, s.y - 166)
	top.position = Vector2(8, 8)
	top.size = Vector2(w - 12, 70)
	center = Vector2(w / 2, s.y * 0.48)
	zoom = min(w / 780.0, s.y / 720.0)

func box(color, border):
	var s = StyleBoxFlat.new()
	s.bg_color = Color(color)
	s.border_color = Color(border)
	s.set_border_width_all(3)
	s.border_width_bottom = 6
	s.set_corner_radius_all(16)
	s.set_content_margin_all(10)
	return s

func make_theme():
	var t = Theme.new()
	for st in [["normal", "1d3a44", "3f8f86"], ["hover", "27505a", "7df2c8"], ["pressed", "142b33", "ffe14d"], ["disabled", "17252e", "2b3f48"]]:
		t.set_stylebox(st[0], "Button", box(st[1], st[2]))
	for n in ["font_color", "font_hover_color", "font_pressed_color"]:
		t.set_color(n, "Button", Color("f2fff6"))
	t.set_color("font_disabled_color", "Button", Color("7e969c"))
	t.set_font_size("font_size", "Button", 17)
	t.set_stylebox("panel", "TabContainer", box("0d1b24ee", "3f8f86"))
	t.set_stylebox("tab_selected", "TabContainer", box("2f7f72", "ffe14d"))
	t.set_stylebox("tab_unselected", "TabContainer", box("0d1b24", "24414a"))
	for st in ["tab_selected", "tab_unselected"]:
		var sb = t.get_stylebox(st, "TabContainer")
		sb.content_margin_left = 3
		sb.content_margin_right = 3
	t.set_font_size("font_size", "TabContainer", 13)
	t.set_constant("side_margin", "TabContainer", 0)
	return t

func gain_evo():
	return 1 + int(sqrt(total / 2000000.0)) if stage >= 10 or (G.infinite and total >= 2000000.0) else 0

func evolve():
	if gain_evo() < 1:
		return
	evo += gain_evo()
	total = 0.0
	res = [0.0, 0.0, 0.0, 0.0, 0.0]
	lv.fill(0)
	rest = 0.0
	births.clear()
	trip = {}
	bio = 0
	opened = [0]
	fruit = null
	event = -1
	event_t = 40.0
	order = {}
	tip_now = ""
	choice.visible = false
	for b in choice.get_children():
		b.queue_free()
	panel.current_tab = 0
	stage = 0
	ending = ""
	muts.clear()
	seed_run = randi() % 9999
	new_goal()
	paint_island()
	born.clear()
	burst(center, Color("fff08a"), 250)
	save_game()

func rates():
	var r = [0.5, 0.0, 0.0, 0.0, 0.0]
	for i in D.ITEMS.size():
		var item = D.ITEMS[i]
		for k in item.p:
			var v = item.p[k] * lv[i]
			if item.t == 0:
				v *= pow(1.25, lv[15]) * pow(1.5, lv[21])
				if i == 2:
					v *= 1.0 + lv[5] * 0.25
			elif item.t == 1:
				v *= pow(1.5, lv[16]) * pow(1.5, lv[22]) * birth_mult()
			r[k] += v
	r[0] *= pow(1.5, lv[14]) * pow(2.0, lv[23])
	if event == 0:
		r[1] *= 3.0
	elif event == 1:
		r[0] *= 3.0
	elif event == 2:
		for k in 5:
			r[k] *= 1.5
	elif event == 3:
		r[4] *= 3.0
	elif event == 4:
		r[2] *= 3.0
	for k in 5:
		r[k] *= pow(1.2, lv[24])
	r[1] *= pow(1.5, lv[12])
	r[2] *= pow(1.5, lv[13])
	for k in 5:
		r[k] *= BIOMES[bio][3][k] * mut(k) * bio_mult()
		r[k] *= (1.0 + evo * 0.25) * (1.0 + done.size() * 0.05) * (1.0 + relics * 0.12)
	return r

func cost(i):
	var out = {}
	for k in D.ITEMS[i].c:
		out[k] = ceil(D.ITEMS[i].c[k] * 2.0 * mut(6) * (0.75 if bio == 7 else 1.0) * pow(D.ITEMS[i].g + (0.07 if D.ITEMS[i].t < 2 else 0.0), lv[i]))
	return out

func can_buy(i):
	var item = D.ITEMS[i]
	if item.has("max") and lv[i] >= item.max:
		return false
	if item.has("req") and lv[item.req] == 0:
		return false
	var c = cost(i)
	for k in c:
		if res[k] < c[k]:
			return false
	return true

func buy(i):
	if not can_buy(i):
		return
	var c = cost(i)
	for k in c:
		res[k] -= c[k]
	lv[i] += 1
	ding(1.0)
	born[i] = time
	burst(center, Color("fff08a"), 40)

func _unhandled_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		tap_island(event.position)

func burst(p, c, n):
	for i in min(n, 300 - sparks.size()):
		var v = Vector2.from_angle(randf() * TAU) * randf_range(40, 220)
		sparks.append({"p": p, "v": v, "c": c, "l": randf_range(0.4, 1.0)})

func _process(delta):
	ui_t += delta
	var refresh = ui_t >= 0.1
	if refresh:
		ui_t = 0.0
	time += delta
	var r = rates()
	for k in 5:
		res[k] += r[k] * delta
		cards[k].text = "● %s\n%s\n+%s/s" % [D.RES[k], fmt(res[k]), fmt(r[k])]
	update_events(delta)
	if not story.visible:
		rest += delta
	auto_t += delta * lv[25]
	while auto_t >= 1.0:
		auto_t -= 1.0
		var gained = (1 + lv[8] * 2) * pow(1.5, lv[14]) * (1.0 + evo * 0.25)
		res[0] += gained
		total += gained
		born["seed"] = time
	total += r[0] * delta
	toast_t -= delta
	for g in GOALS.size():
		if not g in done and lv[GOALS[g][1]] >= GOALS[g][2]:
			done.append(g)
			toast = "Logro: " + GOALS[g][0] + " (+5%)"
			toast_t = 3.0
			burst(center, Color("ffe14d"), 90)
	if refresh:
		evo_b.text = evo_text()
	evo_b.disabled = gain_evo() < 1
	for i in (D.ITEMS.size() if refresh else 0):
		var item = D.ITEMS[i]
		var parts = []
		var c = cost(i)
		for k in c:
			parts.append(fmt(c[k]) + " " + D.RES[k])
		var price = ", ".join(parts)
		if item.has("max") and lv[i] >= item.max:
			price = "Al máximo"
		elif item.has("req") and lv[item.req] == 0:
			price = "Necesita: " + D.ITEMS[item.req].n
		buttons[i].text = "%s (nv %d)\n%s\n%s" % [item.n, lv[i], item.d, price]
		buttons[i].disabled = not can_buy(i)
	for s in sparks:
		s.p += s.v * delta
		s.v.y += 120 * delta
		s.l -= delta
	sparks = sparks.filter(func(s): return s.l > 0)
	save_t += delta
	if save_t > 5:
		save_game()
	if refresh:
		update_world()
		update_order()
		update_trips()
	update_story()
	update_hints(delta)
	update_life(delta)
	update_hud()
	update_toast()
	queue_redraw()

# posicion fija para cada planta, en espiral sobre la isla

func fmt(v):
	var units = ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"]
	var i = 0
	while v >= 1000 and i < 11:
		v /= 1000.0
		i += 1
	return "%.1f%s" % [v, units[i]]

func save_game():
	save_t = 0.0
	var f = FileAccess.open(SAVE, FileAccess.WRITE)
	if f:
		f.store_var({"res": res, "lv": lv, "bio": bio, "ending": ending, "ends": ends, "intro": intro_seen, "births": births, "rest": rest, "order": order, "orders": orders_done, "relics": relics, "trip": trip, "tips": tips_on, "seen": seen, "vol": music.volume_db, "stage": stage, "muts": muts, "goal": goal, "seed": seed_run, "opened": opened, "evo": evo, "done": done, "total": total, "when": Time.get_unix_time_from_system()})

func load_game():
	if not FileAccess.file_exists(SAVE):
		return
	var d = FileAccess.open(SAVE, FileAccess.READ).get_var()
	res = d.res
	lv = d.lv
	bio = d.get("bio", 0)
	stage = 0 if G.infinite else d.stage
	ending = d.get("ending", "")
	ends = d.get("ends", [])
	intro_seen = d.get("intro", false)
	births = d.get("births", {})
	rest = d.get("rest", 0.0)
	order = d.get("order", {})
	orders_done = d.get("orders", 0)
	relics = d.get("relics", 0)
	trip = d.get("trip", {})
	tips_on = d.get("tips", true)
	seen = d.get("seen", [])
	muts = d.muts
	goal = d.goal
	seed_run = d.seed
	opened = d.get("opened", [0])
	while lv.size() < D.ITEMS.size():
		lv.append(0)
	evo = d.get("evo", 0)
	done = d.get("done", [])
	total = d.get("total", 0.0)
	var away = min(Time.get_unix_time_from_system() - d.when, 3600.0 * (2 + lv[17] * 2))
	if away < 60:
		return
	event = -1
	var r = rates()
	var msg = "¡Tu ecosistema ha seguido creciendo!\n"
	for k in 5:
		res[k] += r[k] * away
		msg += "\n%s: +%s" % [D.RES[k], fmt(r[k] * away)]
	notice.dialog_text = msg
	away_msg = true

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_GO_BACK_REQUEST:
		save_game()

# nombre, coste en energia, texto, multiplicadores por recurso, arena, hierba clara, hierba oscura, agua honda, agua clara, tinte
const BIOMES = [
	["Bosque templado", 0, "Equilibrado", [1,1,1,1,1], "f6dd98", "8fd455", "3f9a46", "12466e", "2596b8", "ffffff"],
	["Selva tropical", 20000, "Biomasa x3, agua x1,5", [1,1.5,1,3,1], "e9c87c", "3fbf5a", "0f6b45", "0b4a55", "17a58c", "c8ffd0"],
	["Desierto", 150000, "Energía x3, agua x0,5", [3,0.5,1,1,1], "ffe0a0", "eeb765", "c4813f", "1d5a86", "3fb6c4", "ffe2b0"],
	["Tundra", 1000000, "Esencia x4, energía x0,7", [0.7,1,1,1,4], "cfdbe8", "ffffff", "a9c6de", "0e2c52", "3d78a8", "c4e4ff"],
	["Océano", 10000000, "Agua x4, nutrientes x2", [1,4,2,1,1], "e8e0c0", "4fd0b0", "1f7f8a", "061c3c", "1666a0", "c8f4ff"],
	["Volcánico", 100000000, "Energía x2, biomasa x3", [2,0.7,1,3,1], "6a555c", "8a776c", "b4472a", "30101c", "8a2f2a", "ffc4b0"],
	["Pantano", 1000000000, "Agua x3, biomasa x2", [1,3,1,2,1], "9a8a62", "6f9a4a", "3f5f35", "10261c", "3a5f42", "c8d8a0"],
	["Montaña", 100000000000, "Energía x2,5", [2.5,1,1,1,1], "c9c0b0", "a9b59a", "62705f", "17304f", "4a7ca8", "dde6f0"],
	["Cristal", 10000000000000, "Esencia x6", [1.5,1,1,1,6], "e6d0ff", "a8e6f0", "7a6ad0", "1a1248", "5a4ac0", "e0d0ff"],
	["Cielo", 500000000000000, "Todo x2,5", [2.5,2.5,2.5,2.5,2.5], "ffffff", "d8f5a0", "8ac87a", "5aa8e8", "bfe6ff", "ffffff"]]
const FACTS = ["Sujeta el suelo y alimenta a los conejos.", "Guarda agua como una esponja.", "Atraen a las abejas.", "Refugio y fruto para muchos.", "El corazón del bosque.", "Polinizan las flores.", "Comen hierba y abonan la tierra.", "Indican agua limpia.", "Regulan a los pequeños roedores.", "Dispersan semillas al moverse.", "Viven muchísimos años."]
var bio = 0
var opened = [0]
var island: ImageTexture
var water: ShaderMaterial
var bio_buttons = []
var wiki: VBoxContainer
var player: AudioStreamPlayer

func setup_world():
	var layer = CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	var rect = ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh = Shader.new()
	sh.code = """shader_type canvas_item;
uniform vec4 deep : source_color;
uniform vec4 light : source_color;
void fragment(){
	vec2 px = floor(UV * vec2(320.0, 180.0));
	vec3 col = mix(light.rgb, deep.rgb, floor(clamp(distance(UV, vec2(0.33, 0.56)) * 1.4, 0.0, 1.0) * 6.0) / 6.0);
	float row = floor(px.y / 9.0);
	float x = mod(px.x + row * 23.0 + floor(TIME * 4.0), 47.0);
	if (mod(px.y, 9.0) < 1.0 && x < 7.0) col += 0.09;
	COLOR = vec4(col, 1.0);
}"""
	water = ShaderMaterial.new()
	water.shader = sh
	rect.material = water
	layer.add_child(rect)
	for pair in [["Biomas", "bio"], ["Guía", "wiki"]]:
		var scroll = ScrollContainer.new()
		scroll.name = pair[0]
		var v = VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(v)
		panel.add_child(scroll)
		if pair[1] == "wiki":
			wiki = v
		else:
			for i in BIOMES.size():
				var b = Button.new()
				b.custom_minimum_size = Vector2(0, 90)
				b.pressed.connect(pick_biome.bind(i))
				b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				v.add_child(b)
				bio_buttons.append(b)
	player = AudioStreamPlayer.new()
	player.max_polyphony = 1
	player.volume_db = -14
	var data = PackedByteArray()
	data.resize(8000)
	for i in 4000:
		var t = i / 22050.0
		data.encode_s16(i * 2, int(sin(TAU * (660.0 if t < 0.06 else 990.0) * t) * exp(-t * 22.0) * 20000))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	wav.data = data
	player.stream = wav
	add_child(player)
	paint_island()

func pick_biome(i):
	if not i in opened:
		if res[0] < BIOMES[i][1]:
			return
		res[0] -= BIOMES[i][1]
		opened.append(i)
	bio = i
	paint_island()
	burst(center, Color.WHITE, 150)
	ding(0.6)

func ding(pitch):
	player.pitch_scale = pitch
	player.play()

func blot(img, cx, cy, rx, ry, color):
	for y in range(cy - ry, cy + ry + 1):
		for x in range(cx - rx, cx + rx + 1):
			if Vector2(float(x - cx) / (rx + 0.4), float(y - cy) / (ry + 0.4)).length() <= 1.0:
				img.set_pixel(x, y, color)

func pine(img, x, y, leaf):
	blot(img, x + 2, y + 1, 6, 2, Color(0, 0, 0, 1).lerp(leaf, 0.55))
	img.fill_rect(Rect2i(x - 1, y - 3, 3, 4), Color("6b4429"))
	for level in 3:
		for row in 5:
			var half = row + 3 - level
			var yy = y - 7 - level * 4 + row - 2
			img.fill_rect(Rect2i(x - half, yy, half * 2 + 1, 1), leaf.darkened(0.3))
			img.fill_rect(Rect2i(x - half, yy, half, 1), leaf.darkened(0.08))

func land(x, y, noise):
	var d = Vector2((x - 100) / 84.0, (y - 66) / 49.0)
	return d.length() + noise.get_noise_2d(x, y) * 0.09

func paint_island():
	var b = BIOMES[bio]
	water.set_shader_parameter("deep", Color(b[7]))
	water.set_shader_parameter("light", Color(b[8]))
	var noise = FastNoiseLite.new()
	noise.seed = bio + seed_run
	noise.frequency = 0.035
	var rng = RandomNumberGenerator.new()
	rng.seed = bio + seed_run
	var sand = Color(b[4])
	var grass = Color(b[5])
	var leaf = Color(b[6])
	var img = Image.create_empty(200, 140, false, Image.FORMAT_RGBA8)
	for y in 140:
		for x in 200:
			var d = land(x, y, noise)
			if d < 0.84:
				img.set_pixel(x, y, grass.lightened(0.07) if land(x + 14, y + 20, noise) < 0.8 else grass)
			elif d < 0.88:
				img.set_pixel(x, y, grass.darkened(0.22))
			elif d < 1.0:
				img.set_pixel(x, y, sand if d < 0.96 else sand.lightened(0.25))
			else:
				var depth = 0
				for k in range(1, 15):
					if land(x, y - k, noise) < 1.0:
						depth = k
						break
				if depth > 0:
					var rock = Color("a8714a") if depth < 5 else (Color("8a5a40") if depth < 10 else Color("684236"))
					if (x + int(noise.get_noise_2d(x * 4, 0) * 9)) % 9 == 0:
						rock = rock.darkened(0.2)
					img.set_pixel(x, y, rock)
				elif land(x, y - 17, noise) < 1.0:
					img.set_pixel(x, y, Color(0.9, 1, 1, 0.9))
				elif d < 1.16:
					img.set_pixel(x, y, Color(0.6, 0.95, 0.95, 0.35))
	# claro central, estanque y camino
	blot(img, 100, 70, 19, 10, grass.darkened(0.1))
	blot(img, 100, 70, 16, 8, sand.darkened(0.08))
	blot(img, 136, 82, 17, 10, sand)
	blot(img, 136, 82, 14, 8, Color(b[8]).darkened(0.15))
	blot(img, 135, 81, 11, 5, Color(b[8]).lightened(0.15))
	img.fill_rect(Rect2i(128, 79, 7, 1), Color.WHITE)
	blot(img, 142, 85, 3, 1, leaf)
	for i in 7:
		blot(img, 97 - i * 3 + i % 2 * 3, 83 + i * 4, 2, 1, sand.lightened(0.15))
	# matas, flores y piedras
	for i in 260:
		var x = rng.randi_range(20, 180)
		var y = rng.randi_range(20, 110)
		if land(x, y, noise) > 0.78 or img.get_pixel(x, y).g < 0.3 or Vector2(x - 136, (y - 82) * 1.6).length() < 22 or Vector2(x - 100, (y - 70) * 1.8).length() < 22:
			continue
		if i % 9 == 0:
			img.set_pixel(x, y, [Color.WHITE, Color("ffd83d"), Color("ff7ab6")][i % 3])
			img.set_pixel(x, y + 1, leaf)
		elif i % 31 == 0:
			blot(img, x, y, 3, 2, Color("7d8796"))
			blot(img, x - 1, y - 1, 2, 1, Color("b7c0cc"))
		else:
			for off in [Vector2i(0, 0), Vector2i(1, 1), Vector2i(2, 0)]:
				img.set_pixel(x + off.x, y + off.y, leaf if i % 2 else grass.lightened(0.2))
	# arboleda del fondo
	if bio != 2:
		for spot_tree in [[44, 45], [56, 36], [69, 31], [50, 55], [34, 62], [150, 42], [162, 54], [137, 34], [170, 66], [82, 26]]:
			pine(img, spot_tree[0], spot_tree[1], leaf)
	island = ImageTexture.create_from_image(img)

func update_world():
	for i in BIOMES.size():
		var b = BIOMES[i]
		var state = "Estás aquí" if i == bio else ("Viajar" if i in opened else fmt(b[1]) + " Energía")
		bio_buttons[i].text = "%s · %s\n%s\n%s" % [b[0], state, b[2], MECH[i]]
		bio_buttons[i].disabled = i == bio or (not i in opened and res[0] < b[1])
	update_guide()

func _draw():
	var s = get_viewport_rect().size
	draw_set_transform(center, 0.0, Vector2(zoom, zoom))
	draw_texture_rect(island, Rect2(-400, -272 + round(sin(time) * 1.5) * 2, 800, 560), false)
	var things = [[Vector2(0, 6), -1, 0]]
	for kind in [0, 1, 2, 3, 4, 26]:
		for n in min(lv[kind], CAPS[kind]):
			things.append([spot(n * 5 + kind if kind < 5 else 70 + n), kind, n])
	for kind in [5, 6, 7, 18, 19, 20, 27, 28]:
		for n in min(lv[kind], 2):
			var a = time * (0.3 + n * 0.07) + n * 2.1 + kind
			var p = Vector2(cos(a) * (100 + (kind * 37 + n * 61) % 130), sin(a * 1.3) * (45 + (kind * 23 + n * 31) % 65))
			p.y -= abs(sin(time * 4.0 + n + kind)) * 14
			things.append([p, kind, n])
	things.sort_custom(func(a, b): return a[0].y < b[0].y)
	var tint = Color(BIOMES[bio][9])
	for t in things:
		var kind = t[1]
		var p = t[0]
		var size = 120.0 + min(evo, 10) * 8
		var i = 4
		if kind >= 0:
			i = sprite_of(kind)
			size = [48, 48, 56, 60, 96, 48, 56, 52, 60, 68, 56, 0, 56, 52, 64][i]
			if (kind < 5 or kind == 26) and born.has(kind) and t[2] == min(lv[kind], CAPS.get(kind, 2)) - 1:
				size *= clamp((time - born[kind]) * 2.0, 0.1, 1.0)
		else:
			size *= 1.0 + max(0.0, 0.4 - (time - born.get("seed", -9.0)))
			size *= 0.6 + min(stage, 10) * 0.07
		draw_set_transform(center + p * zoom, 0.0, Vector2(zoom, zoom * 0.35))
		draw_circle(Vector2.ZERO, size * 0.3, Color(0, 0.08, 0.05, 0.3))
		var sway = sin(time * 2.0 + p.x) * 0.04 if kind < 5 or kind == 26 else 0.0
		draw_set_transform(center + p * zoom, sway, Vector2(zoom, zoom))
		draw_texture_rect(tex[i], Rect2(-size / 2, -size * 0.93, size, size), false, tint if kind < 5 or kind == 26 else Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	for i in 24:
		var q = Vector2(fmod(i * 173.0 + time * 14, s.x), fmod(i * 97.0 + sin(time + i) * 30, s.y))
		draw_circle(q, 2.5, Color(1, 1, 0.7, 0.35 + 0.3 * sin(time * 3 + i)))
	for p in sparks:
		draw_rect(Rect2(p.p, Vector2.ONE * 9.0 * p.l), p.c)
	draw_event(s)
	if event == 0 or event == 1:
		for i in 50:
			var drop = Vector2(fmod(i * 131.0 + time * 40, s.x), fmod(i * 67.0 + time * (600 if event == 0 else 90), s.y))
			if event == 0:
				draw_line(drop, drop + Vector2(-4, 18), Color(0.85, 0.95, 1, 0.7), 2.0)
			else:
				draw_circle(drop, 6, Color("ff9ccb"))
	if fruit != null:
		draw_circle(fruit, 26 + sin(time * 6) * 4, Color(1, 0.9, 0.3, 0.4))
		draw_circle(fruit, 14, Color("ffd83d"))

const MUTS = [["Sol eterno\nEnergía x1,8",0,1.8],["Raíces hondas\nAgua x2",1,2.0],["Tierra fértil\nNutrientes x2",2,2.0],["Madera viva\nBiomasa x2",3,2.0],["Alma antigua\nEsencia x3",4,3.0],["Manos de jardinero\nToque x8",5,8.0],["Semillas fuertes\nTodo cuesta -20%",6,0.8]]
var stage = 0
var muts = []
var goal = []
var OFFER = [97886.0, 43899144280572.0, 533097493557120.0, 465029462221579.0, 978314556756120.0, 1237802533294384.0, 1542525747362869.0, 1566117053915962.0, 2704761065689144.0, 3777012633715930.0]
var seed_run = randi() % 9999
var goal_b: Button
var choice: VBoxContainer

func mut(kind):
	var m = 1.0
	for i in muts:
		if MUTS[i][1] == kind:
			m *= MUTS[i][2]
	return m

func setup_story():
	var ui = panel.get_parent()
	goal_b = Button.new()
	goal_b.add_theme_stylebox_override("disabled", box("0d1b24", "ffe14d"))
	goal_b.add_theme_color_override("font_disabled_color", Color("f2fff6"))
	goal_b.pressed.connect(awaken)
	ui.add_child(goal_b)
	choice = VBoxContainer.new()
	choice.visible = false
	ui.add_child(choice)

func new_goal():
	var pool = [[0,1],[2,0,26],[3,5,6],[4,7,18,27],[19,20,28]][stage % 5]
	goal = [pool.pick_random(), [10,12,10,8,8,18,20,16,16,14][min(stage, 9)] + max(0, stage - 9), OFFER[min(stage, 9)] * pow(1.6, max(0, stage - 9))]

func awaken():
	if G.infinite or stage >= LAST or rest < rest_need() or lv[goal[0]] < goal[1] or res[0] < goal[2]:
		return
	res[0] -= goal[2]
	stage += 1
	rest = 0.0
	ding(0.5)
	burst(center, Color("fff08a"), 300)
	if stage < LAST:
		new_goal()
		if not G.infinite:
			story.play(StoryScene.CH[stage])
	else:
		story.play(StoryScene.CH[LAST], final_choice)
		save_game()
		return
		toast = "¡El Árbol Ancestral ha despertado! Ya puedes evolucionar"
		toast_t = 8.0
	offer_mutations()

func offer_mutations():
	if muts.size() >= 14:
		return
	var opts = range(MUTS.size())
	opts.shuffle()
	for i in opts.slice(0, 3):
		var b = Button.new()
		b.text = "Elige: " + MUTS[i][0]
		b.custom_minimum_size = Vector2(340, 90)
		b.pressed.connect(take.bind(i))
		choice.add_child(b)
	choice.visible = true
	guard_choice()
	save_game()

func take(i):
	muts.append(i)
	choice.visible = false
	for b in choice.get_children():
		b.queue_free()
	save_game()

func update_story():
	var s = get_viewport_rect().size
	goal_b.position = Vector2(12, s.y - 146)
	goal_b.size = Vector2(s.x - 524, 138)
	goal_b.text = ""
	choice.position = center - Vector2(170, 150)
	if goal_labels.is_empty():
		for k in 4:
			var l = Label.new()
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			l.clip_text = true
			l.add_theme_font_size_override("font_size", 18 if k == 0 else 15)
			goal_b.add_child(l)
			goal_labels.append(l)
	var w = goal_b.size.x
	goal_labels[0].position = Vector2(16, 8)
	goal_labels[0].size = Vector2(w - 32, 28)
	for k in 3:
		goal_labels[k + 1].position = Vector2(16, 40 + k * 29)
		goal_labels[k + 1].size = Vector2(340, 24)
		bars[k].position = Vector2(370, 46 + k * 29)
		bars[k].size = Vector2(w - 388, 12)
	var rows = []
	var ready = false
	if G.infinite:
		var done_parts = completion()
		var sum = 0.0
		for p in done_parts:
			sum += p[1]
		goal_labels[0].text = "MODO INFINITO · Completado al %d%%" % floor(sum / done_parts.size() * 100.0)
		var pending = done_parts.filter(func(p): return p[1] < 1.0)
		for k in 3:
			rows.append(["%s: %d%%" % [pending[k][0], floor(pending[k][1] * 100)], pending[k][1] * 100] if k < pending.size() else [])
	elif stage >= LAST:
		goal_labels[0].text = "El Árbol está despierto · Finales vistos: %d/3. Ve a Evolución." % ends.size()
		rows = [[], [], []]
	else:
		var need = rest_need()
		var wait_s = int(ceil(max(0.0, need - rest)))
		ready = wait_s == 0 and lv[goal[0]] >= goal[1] and res[0] >= goal[2] and not choice.visible
		goal_labels[0].text = "¡PULSA AQUÍ! Despertar %d de 10" % (stage + 1) if ready else "OBJETIVO · Despertar %d de 10" % (stage + 1)
		rows = [["%s: nivel %d de %d" % [D.ITEMS[goal[0]].n, min(lv[goal[0]], goal[1]), goal[1]], 100.0 * lv[goal[0]] / goal[1]],
			["Energía: %s de %s" % [fmt(min(res[0], goal[2])), fmt(goal[2])], 100.0 * res[0] / goal[2]],
			["El Árbol ha descansado" if wait_s == 0 else "El Árbol descansa: %d:%02d" % [wait_s / 60, wait_s % 60], 100.0 * rest / need]]
	for k in 3:
		var on = rows[k].size() > 0
		bars[k].visible = on
		goal_labels[k + 1].visible = on
		if on:
			goal_labels[k + 1].text = rows[k][0]
			bars[k].value = rows[k][1]
	goal_b.disabled = not ready
	goal_b.modulate = Color(1.4, 1.3, 0.7) if ready and int(time * 3) % 2 == 0 else Color.WHITE

const StoryScene = preload("res://story.gd")
var story: Control
var ending = ""
var ends = []
var intro_seen = false
var last_ding = 0.0

func setup_cinema():
	var layer = CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	story = StoryScene.new()
	story.tex = tex
	layer.add_child(story)

func start_story():
	if G.infinite:
		return
	if not intro_seen and not G.infinite:
		intro_seen = true
		story.play(StoryScene.CH[0])
	elif stage >= LAST and ending == "":
		final_choice()

func final_choice():
	var opts = [["guardian", "Ponerle límites al Árbol"], ["corona", "Aceptar su bosque sin fin"]]
	var species = 0
	for i in [0, 1, 2, 3, 4, 5, 6, 7, 18, 19, 20, 26, 27, 28]:
		species += int(lv[i] > 0)
	if species == SPECIES.size():
		opts.append(["raiz", "Unir a todas las especies"])
	for o in opts:
		var b = Button.new()
		b.text = o[1]
		b.custom_minimum_size = Vector2(340, 90)
		b.pressed.connect(finish.bind(o[0]))
		choice.add_child(b)
	choice.visible = true
	guard_choice()

func finish(id):
	ending = id
	if not id in ends:
		ends.append(id)
	if not id in G.opt.ends:
		G.opt.ends.append(id)
		G.save_opt()
	for b in choice.get_children():
		b.queue_free()
	choice.visible = false
	story.play(StoryScene.END[id])
	save_game()

var tuto_b: Button

func setup_hints():
	goal_b.theme = panel.theme
	tuto_b = Button.new()
	tuto_b.theme = panel.theme
	tuto_b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tuto_b.pressed.connect(close_tip)
	panel.get_parent().add_child(tuto_b)
	for b in buttons + [goal_b]:
		b.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE if OS.has_feature("mobile") else BaseButton.ACTION_MODE_BUTTON_PRESS

func update_hints(delta):
	update_tips()

func tap_island(pos):
	var v = (1 + lv[8] * 2) * pow(1.5, lv[14]) * (1.0 + evo * 0.25) * mut(5) * (5.0 if bio == 2 else 1.0)
	calm = 0.0
	catch_event(pos)
	if fruit != null and pos.distance_to(fruit) < 45:
		fruit = null
		v += rates()[0] * 30
		ding(2.0)
		burst(pos, Color("ffd83d"), 60)
	res[0] += v
	total += v
	if time - born.get("seed", -9.0) > 0.3:
		born["seed"] = time
	if time - last_ding > 0.08:
		last_ding = time
		tap_player.play()
	burst(pos, Color("b6ff6a"), 8)

func guard_choice():
	var list = choice.get_children()
	for b in list:
		b.theme = panel.theme
		b.disabled = true
	await get_tree().create_timer(0.6).timeout
	for b in list:
		if is_instance_valid(b):
			b.disabled = false

const MECH = ["Armonía: +2% por especie", "Frutos dorados: tócalos", "Toques x5", "Calma: sin tocar 10 s, x1,5", "Mareas: de x0,5 a x2", "Erupciones periódicas", "Crías más rápidas", "Todo cuesta -25%", "Expediciones a mitad de tiempo", "La cima del mundo"]
var births = {}
var birth_t = 90.0
var bio_t = 30.0
var fruit = null
var calm = 0.0
var music: AudioStreamPlayer
var wipe = 0

func bio_mult():
	if bio == 0:
		var n = 0
		for i in [0, 1, 2, 3, 4, 5, 6, 7, 18, 19, 20, 26, 27, 28]:
			n += int(lv[i] > 0)
		return 1.0 + n * 0.02
	if bio == 3 and calm > 10.0:
		return 1.5
	if bio == 4:
		return 1.25 + 0.75 * sin(time * TAU / 40.0)
	return 1.0

func birth_mult():
	var n = 0
	for k in births:
		n += births[k]
	return 1.0 + n * 0.1

func update_life(delta):
	calm += delta
	birth_t -= delta
	if birth_t <= 0:
		birth_t = 30.0 if bio == 6 else 90.0
		var parents = [5, 6, 7, 18, 19, 20, 27, 28].filter(func(i): return lv[i] >= 2 and births.get(i, 0) < 3)
		if parents.size() > 0:
			var i = parents.pick_random()
			births[i] = births.get(i, 0) + 1
			toast = "¡Nueva cría de %s! Animales +10%%" % D.ITEMS[i].n
			toast_t = 4.0
	bio_t -= delta
	if bio_t <= 0:
		bio_t = 30.0
		var r = rates()
		if bio == 1:
			fruit = center + Vector2(randf_range(-150, 150), randf_range(-60, 80)) * zoom
		elif bio == 5:
			res[0] += r[0] * 8
			res[3] += r[3] * 8
			toast = "¡Erupción! Ceniza fértil"
			toast_t = 4.0
			burst(center, Color("ff6a2a"), 200)
	if bio != 1:
		fruit = null
	queue_redraw()

func setup_extras():
	music = AudioStreamPlayer.new()
	music.volume_db = -8
	add_child(music)
	var ui = panel.get_parent()

func new_game():
	wipe += 1
	if wipe < 2:
		toast = "Pulsa otra vez para borrar todo"
		toast_t = 3.0
		return
	DirAccess.remove_absolute(SAVE)
	get_tree().reload_current_scene()

# ---- reparto de la vegetacion: puntos separados, lejos del arbol y del estanque ----
var spots = []
var spots_seed = -1

func spot(n):
	if spots_seed != seed_run:
		spots_seed = seed_run
		spots.clear()
		var rng = RandomNumberGenerator.new()
		rng.seed = seed_run
		while spots.size() < 90:
			var best = Vector2.ZERO
			var far = -1.0
			var tries = 0
			while tries < 25:
				var a = rng.randf() * TAU
				var d = sqrt(rng.randf_range(0.12, 1.0))
				var p = Vector2(cos(a) * d * 262, sin(a) * d * 148 - 4)
				if Vector2(p.x / 75.0, (p.y - 4) / 50.0).length() < 1.0 or Vector2((p.x - 144) / 82.0, (p.y - 58) / 50.0).length() < 1.0:
					continue
				tries += 1
				var near = 9999.0
				for q in spots:
					near = min(near, ((p - q) * Vector2(1, 1.7)).length())
				if near > far:
					far = near
					best = p
			spots.append(best)
	return spots[n % spots.size()]

# ---- ayudas que aparecen cuando surge algo nuevo ----
var tips_on = true
var seen = []
var tip_now = ""
const TIPS = {
	"inicio": ["CÓMO SE JUEGA: toca la isla → gana Energía → compra plantas y animales → cumple el cartel de abajo → despierta el Árbol 10 veces.", -1],
	"agua": ["Para tener Agua compra el Manantial (pestaña Mejoras).", 2],
	"plantas": ["Cada planta produce un recurso sola. Abajo puedes comprar de x1, x10 o el máximo.", 0],
	"animales": ["¡Ya puedes tener animales! Cada uno necesita una planta. Con nivel 2 tienen crías.", 1],
	"ciencia": ["Con Biomasa y Esencia puedes investigar mejoras muy potentes en Ciencia.", 3],
	"biomas": ["Ya puedes viajar a otro bioma. Cada uno tiene una mecánica propia.", 5],
	"mutacion": ["Has despertado una fase. Las mutaciones duran hasta que evoluciones.", -1],
	"logro": ["Primer logro: cada uno da +5% de producción. Míralos en la pestaña Evo.", -1],
	"encargo": ["ENCARGOS: arriba te piden subir una especie. Al cumplirlo, cóbralo para ganar recursos.", -1],
	"expedicion": ["EXPEDICIONES: en Mundos puedes enviar a Brisa. Las largas traen reliquias con bonus permanente.", 5],
	"cantidad": ["Abajo a la derecha eliges comprar x1, x10 o el MÁXIMO.", 0],
	"evento": ["¡Un evento! Si ves una estrella, una botella o una ballena, tócala. Si te lo pierdes no pasa nada.", -1],
	"guia": ["En la Guía tienes cada especie y los recuerdos de Lía que vas desbloqueando.", 6],
	"offline": ["Puedes cerrar el juego: la isla sigue produciendo unas horas.", -1],
	"evo": ["El Árbol está despierto: en Evo puedes reiniciar con un bonus permanente.", 4]}

func tip_ready(id):
	match id:
		"inicio": return true
		"agua": return res[0] >= 60 and lv[9] == 0
		"plantas": return lv[9] > 0
		"animales": return lv[0] > 0 or lv[2] > 0
		"ciencia": return res[3] >= 40 or res[4] >= 8
		"biomas": return res[0] >= BIOMES[1][1]
		"mutacion": return stage > 0 and not choice.visible
		"logro": return done.size() > 0
		"evo": return stage >= LAST
		"encargo": return (stage >= 1 or G.infinite) and not order.is_empty()
		"expedicion": return stage >= 2 or G.infinite
		"cantidad": return lv[0] >= 5
		"evento": return event >= 0
		"guia": return lv[0] > 0 and lv[2] > 0
		"offline": return lv[10] > 0
	return false

func update_tips():
	if tip_now == "" and tips_on and not story.visible:
		for id in TIPS:
			if not id in seen and tip_ready(id):
				tip_now = id
				break
	tuto_b.visible = tips_on and tip_now != "" and not choice.visible
	if tuto_b.visible:
		tuto_b.text = ("MODO INFINITO: sin historia. Tu meta es completar el juego al 100%: especies, mejoras, mundos, reliquias, logros y encargos." if G.infinite and tip_now == "inicio" else TIPS[tip_now][0]) + "\n(pulsa para cerrar · se desactivan en Menú)"
		tuto_b.position = Vector2(14, top.position.y + top.get_combined_minimum_size().y + 8)
		tuto_b.size = Vector2(min(center.x * 2 - 28, 640), 100)

func close_tip():
	if TIPS[tip_now][1] >= 0:
		panel.current_tab = TIPS[tip_now][1]
	seen.append(tip_now)
	tip_now = ""

# ---- guia ----
var guide = []
const SPECIES = [0, 1, 2, 3, 4, 5, 6, 7, 18, 19, 20, 26, 27, 28]

func entry(title, icon = null):
	var l = Button.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	l.focus_mode = Control.FOCUS_NONE
	l.custom_minimum_size = Vector2(0, 110)
	l.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if icon != null:
		l.icon = icon
		l.expand_icon = true
		l.add_theme_constant_override("icon_max_width", 72)
	l.text = title
	wiki.add_child(l)
	return l

func update_guide():
	if guide.is_empty():
		entry("CÓMO FUNCIONA\nEnergía: compra casi todo. Agua, Nutrientes y Biomasa: plantas y mejoras. Esencia: ciencia. Las plantas y animales producen solos, incluso con el juego cerrado.")
		entry("PERSONAJES\nBrisa, la última abeja: tu guía.\nAbuelo Caparazón: recuerda el mundo antiguo.\nCeniza, el zorro: desconfía del Árbol.\nÁrbol Ancestral: duerme en el centro.")
		for k in SPECIES.size():
			guide.append(entry("", tex[sprite_of(SPECIES[k])]))
	for k in SPECIES.size():
		var i = SPECIES[k]
		var item = D.ITEMS[i]
		if lv[i] == 0:
			var need = "Se compra en " + D.TABS[item.t]
			if item.has("req"):
				need = "Necesita antes: " + D.ITEMS[item.req].n
			guide[k].text = "??? (sin descubrir)\n" + need
		else:
			var extra = "\nCrías: %d/3" % births.get(i, 0) if item.t == 1 else ""
			guide[k].text = "%s · nivel %d\n%s\nCada nivel: %s%s%s" % [item.n, lv[i], (FACTS + MORE_FACTS)[k], item.d, extra, "" if G.infinite else "\nRecuerdo de Lía: «%s»" % MEMORIES[k]]

func evo_text():
	if G.infinite:
		var out = "Evolucionar reinicia la isla y da +%d%% permanente.\n\nPara el 100%%:" % (gain_evo() * 25)
		for p in completion():
			out += "\n%s %s: %d%%" % ["✔" if p[1] >= 1.0 else "·", p[0], floor(p[1] * 100)]
		return out
	var head = "Árbol despierto: ¡pulsa para evolucionar y ganar +%d%%!" % (gain_evo() * 25) if stage >= LAST else "BLOQUEADO: despierta el Árbol 10 veces (llevas %d/10)" % stage
	var list = ""
	for g in GOALS.size():
		var have = min(lv[GOALS[g][1]], GOALS[g][2])
		list += "\n%s %s (%d/%d)" % ["✔" if g in done else "·", GOALS[g][0], GOALS[g][2] if g in done else have, GOALS[g][2]]
	return "%s\n\nBonus activos\nEvolución: +%d%%\nLogros: +%d%% (%d/%d)\n%s" % [head, evo * 25, done.size() * 5, done.size(), GOALS.size(), list]


# ---- HUD, menú, compra múltiple y música cambiante ----
var nav = []
var nav_box: GridContainer
var qty = 1
var qty_b: Button
var bars = []
var track = 0
var next_track: AudioStreamWAV
var worker: Thread
var tap_player: AudioStreamPlayer

func buy_many(i):
	for n in (qty if qty > 0 else 500):
		if not can_buy(i):
			break
		buy(i)

func setup_hud():
	var ui = panel.get_parent()
	panel.tabs_visible = false
	nav_box = GridContainer.new()
	nav_box.columns = 4
	nav_box.theme = panel.theme
	ui.add_child(nav_box)
	for n in ["Plantas", "Fauna", "Mejoras", "Ciencia", "Evolución", "Mundos", "Guía", "☰ Menú"]:
		var b = Button.new()
		b.text = n
		b.custom_minimum_size = Vector2(121, 42)
		b.focus_mode = Control.FOCUS_NONE
		var idx = nav.size()
		b.pressed.connect(func():
			if idx == 7:
				open_menu()
			else:
				panel.current_tab = idx)
		nav_box.add_child(b)
		nav.append(b)
	qty_b = Button.new()
	qty_b.theme = panel.theme
	qty_b.pressed.connect(func(): qty = {1: 10, 10: 0, 0: 1}[qty])
	ui.add_child(qty_b)
	for color in ["5ac54f", "ffd83d", "7fd4ff"]:
		var bar = ProgressBar.new()
		bar.show_percentage = false
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fill = StyleBoxFlat.new()
		fill.bg_color = Color(color)
		fill.set_corner_radius_all(5)
		bar.add_theme_stylebox_override("fill", fill)
		var back = fill.duplicate()
		back.bg_color = Color("23404a")
		bar.add_theme_stylebox_override("background", back)
		goal_b.add_child(bar)
		bars.append(bar)
	tap_player = AudioStreamPlayer.new()
	tap_player.stream = player.stream
	tap_player.volume_db = -16
	add_child(tap_player)
	music.finished.connect(play_next)
	if next_track == null and G.first_track == null:
		prepare_track()

func update_hud():
	var s = get_viewport_rect().size
	var w = s.x - 500
	nav_box.position = Vector2(w, 6)
	for i in 7:
		nav[i].modulate = Color(1.5, 1.35, 0.6) if panel.current_tab == i else Color.WHITE
	qty_b.visible = panel.current_tab < 4
	qty_b.position = Vector2(w, s.y - 56)
	qty_b.size = Vector2(496, 50)
	qty_b.text = "Comprar de: %s  (pulsa para cambiar)" % ("MÁXIMO" if qty == 0 else "x%d" % qty)
	if next_track != null and not music.playing:
		play_next()

func prepare_track():
	if worker != null and worker.is_started():
		worker.wait_to_finish()
	worker = Thread.new()
	worker.start(func(): next_track = make_track(track))

func play_next():
	if next_track == null:
		return
	music.stream = next_track
	next_track = null
	music.play()
	track += 1
	prepare_track()

func _exit_tree():
	if worker != null and worker.is_started():
		worker.wait_to_finish()

# cada pista tiene tonalidad, acordes, melodía e instrumento distintos
func make_track(n):
	var rng = RandomNumberGenerator.new()
	rng.seed = n * 7919 + randi()
	var rate = 22050
	var total_n = rate * 40
	var buf = PackedFloat32Array()
	buf.resize(total_n)
	var root = [48, 45, 50, 43, 47][n % 5]
	var progs = [[0, 9, 5, 7], [0, 5, 9, 7], [9, 5, 0, 7], [0, 4, 5, 5]]
	var prog = progs[n % 4]
	var scale = [0, 2, 4, 7, 9, 12, 14, 16]
	var harm = [[2.0, 0.25], [3.0, 0.18], [4.0, 0.12]][n % 3]
	var notes = []
	for c in 8:
		var base = root + prog[c % 4]
		var third = 3 if prog[c % 4] in [9, 4] else 4
		for j in 4:
			notes.append([c * 4.8 + j * 0.6, base + [0, 7, 12, 12 + third][j], 0.1, 4.5])
	var at = 2.4
	var step = 3
	while at < 36.0:
		step = clampi(step + rng.randi_range(-2, 2), 0, 7)
		notes.append([at, root + 24 + scale[step], 0.17, 3.0])
		at += [0.6, 1.2, 1.2, 2.4][rng.randi() % 4]
	for note in notes:
		var freq = 440.0 * pow(2.0, (note[1] - 69) / 12.0)
		var w = TAU * freq / rate
		var start = int(note[0] * rate)
		for i in min(int(note[3] * rate), total_n - start):
			var t = float(i) / rate
			var env = min(t * 40.0, 1.0) * exp(-t * 1.1) * min((note[3] - t) * 2.0, 1.0)
			buf[start + i] += (sin(w * i) + harm[1] * sin(w * harm[0] * i) * exp(-t * 3.0)) * env * note[2]
	var delay = int(rate * 0.45)
	for i in range(delay, total_n):
		buf[i] += buf[i - delay] * 0.3
	var data = PackedByteArray()
	data.resize(total_n * 2)
	for i in total_n:
		var fade = min(1.0, min(i, total_n - i) / float(rate * 2))
		data.encode_s16(i * 2, int(clamp(buf[i] * fade, -1.0, 1.0) * 28000))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

# ---- menú ----
var shade: ColorRect

func open_menu():
	if shade != null:
		shade.queue_free()
	shade = ColorRect.new()
	shade.color = Color(0, 0.03, 0.06, 0.75)
	shade.theme = panel.theme
	panel.get_parent().add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center_box = CenterContainer.new()
	shade.add_child(center_box)
	center_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card = PanelContainer.new()
	card.add_theme_stylebox_override("panel", box("0d1b24", "7df2c8"))
	center_box.add_child(card)
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	card.add_child(v)
	var close = func(): shade.queue_free()
	row(v, "MENÚ", [["Continuar", close]])
	row(v, "Música", [["Alta", set_vol.bind(-2.0)], ["Media", set_vol.bind(-8.0)], ["Baja", set_vol.bind(-16.0)], ["No", set_vol.bind(-80.0)]])
	row(v, "Efectos", [["Sí", set_sfx.bind(true)], ["No", set_sfx.bind(false)]])
	row(v, "Ayudas", [["Sí", func(): tips_on = true], ["No", func(): tips_on = false]])
	row(v, "Pantalla", [["Ventana", func(): get_window().mode = Window.MODE_MAXIMIZED], ["Completa", func(): get_window().mode = Window.MODE_FULLSCREEN]])
	var chapters = []
	for k in (0 if G.infinite else min(stage + 1, 11)):
		chapters.append(["Prólogo" if k == 0 else str(k), func():
			close.call()
			story.play(StoryScene.CH[k])])
	if not G.infinite:
		row(v, "Historia", chapters)
	row(v, "Partida", [["Guardar", save_game], ["Menú principal", func():
		save_game()
		get_tree().change_scene_to_file("res://title.tscn")], ["Borrar (x2)", new_game], ["Guardar y salir", func():
		save_game()
		get_tree().quit()]])

func row(parent, title, options):
	var h = HBoxContainer.new()
	var l = Label.new()
	l.text = title
	l.custom_minimum_size = Vector2(130, 46)
	l.add_theme_font_size_override("font_size", 24 if title == "MENÚ" else 19)
	h.add_child(l)
	for o in options:
		var b = Button.new()
		b.text = o[0]
		b.custom_minimum_size = Vector2(78, 46)
		b.pressed.connect(o[1])
		h.add_child(b)
	parent.add_child(h)

func set_vol(db):
	music.volume_db = db
	G.opt.music = db
	G.save_opt()

func set_sfx(on):
	G.opt.sfx = on
	G.save_opt()
	player.volume_db = -14.0 if on else -80.0
	tap_player.volume_db = -16.0 if on else -80.0

# ---- especies, recuerdos y encargos ----
const MORE_FACTS = ["Crece a la sombra y guarda humedad.", "Vigila la isla de noche.", "Mantiene el equilibrio."]
const MEMORIES = ["Mamá decía que la hierba es la primera en volver.", "Dormía sobre musgo cuando hacía calor.", "Le regalé una flor a la semilla el día que la encontré.", "En los arbustos escondía mi pan.", "Antes daba sombra a toda la aldea.", "Brisa fue la única que no huyó.", "Mi hermano quería tener cien conejos.", "Las ranas cantaban antes de llover. Dejaron de cantar.", "Ceniza me avisó y no quise escuchar.", "El último ciervo me miró como si supiera.", "Tomo me enseñó a esperar. Aprendí tarde.", "Los helechos taparon el pozo seco.", "El búho vio todo lo que hice aquella noche.", "El lobo aúlla por las islas que faltan."]
const ASKERS = ["Brisa", "Tomo", "Ceniza"]
var ui_t = 1.0
var order = {}
var orders_done = 0
var order_b: Button
var away_msg = false

func sprite_of(i):
	if i < 8:
		return i
	if i >= 18 and i <= 20:
		return i - 10
	if i >= 26 and i <= 28:
		return i - 14
	return -1

func setup_order():
	order_b = Button.new()
	order_b.theme = panel.theme
	order_b.pressed.connect(claim_order)
	panel.get_parent().add_child(order_b)

func new_order():
	var owned = SPECIES.filter(func(i): return lv[i] > 0)
	if owned.size() > 0:
		var i = owned.pick_random()
		order = {"i": i, "n": lv[i] + 3 + orders_done % 4, "who": ASKERS[orders_done % 3]}

func update_order():
	if away_msg and not story.visible:
		away_msg = false
		notice.popup_centered()
	if order.is_empty():
		new_order()
	order_b.visible = not order.is_empty() and tip_now == "" and not choice.visible
	if order.is_empty():
		return
	var ready = lv[order.i] >= order.n
	order_b.position = Vector2(12, top.position.y + top.get_combined_minimum_size().y + 8)
	order_b.disabled = not ready
	order_b.text = "Encargo de %s: %s nivel %d/%d%s" % [order.who, D.ITEMS[order.i].n, min(lv[order.i], order.n), order.n, "  ¡COBRAR!" if ready else ""]

func claim_order():
	if order.is_empty() or lv[order.i] < order.n:
		return
	var r = rates()
	for k in 5:
		res[k] += r[k] * 90
	orders_done += 1
	toast = "%s: ¡Gracias, Lía! +90 s de producción (%d encargos)" % [order.who, orders_done]
	toast_t = 4.0
	ding(1.5)
	burst(center, Color("ffd83d"), 80)
	order = {}
	save_game()

var LAST = 10
const REST = [4, 6, 8, 9, 10, 10, 11, 12, 12, 13]
var rest = 0.0
const TRIPS = [["Costa cercana", 3, 60], ["Islas hundidas", 8, 240], ["Mar del Silencio", 15, 600]]
const RELICS = ["Caracola", "Pozo de barro", "Muñeca de paja", "Campana", "Colmillo blanco", "Pluma de Nox", "Primera hoja", "Mapa viejo", "Cántaro", "Semilla gemela"]
var relics = 0
var trip = {}
var trip_buttons = []

func setup_trips():
	var box_node = bio_buttons[0].get_parent()
	for k in TRIPS.size():
		var b = Button.new()
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(0, 90)
		b.pressed.connect(go_trip.bind(k))
		box_node.add_child(b)
		box_node.move_child(b, k)
		trip_buttons.append(b)

func trip_left():
	return max(0, int(trip.get("end", 0) - Time.get_unix_time_from_system()))

func update_trips():
	for k in TRIPS.size():
		var b = trip_buttons[k]
		var t = TRIPS[k]
		if stage < 2 and not G.infinite:
			b.text = "Expedición: %s\nSe abre en el despertar 2" % t[0]
			b.disabled = true
		elif trip.is_empty():
			b.text = "Expedición: %s (%d min)\nReliquias %d/10, cada una +12%%" % [t[0], t[1], relics]
			b.disabled = false
		elif trip.k == k:
			var left = trip_left()
			b.text = "%s\n%s" % [t[0], "¡Ha vuelto! Pulsa para recoger" if left == 0 else "Brisa vuelve en %d:%02d" % [left / 60, left % 60]]
			b.disabled = left > 0
		else:
			b.text = "Expedición: %s\nBrisa ya está explorando" % t[0]
			b.disabled = true

func go_trip(k):
	if trip.is_empty():
		trip = {"k": k, "end": Time.get_unix_time_from_system() + TRIPS[k][1] * (30 if bio == 8 else 60)}
	elif trip_left() == 0:
		var r = rates()
		for n in 5:
			res[n] += r[n] * TRIPS[trip.k][2]
		toast = "Expedición completada: recursos"
		if trip.k > 0 and relics < RELICS.size():
			toast = "Reliquia encontrada: %s (+12%%)" % RELICS[relics]
			relics += 1
		toast_t = 5.0
		trip = {}
		ding(1.6)
		burst(center, Color("7df2c8"), 150)
	save_game()

# ---- eventos tranquilos: uno cada pocos minutos, nunca castigan ----
const CAPS = {0: 10, 1: 8, 2: 8, 3: 6, 4: 5, 26: 6}
const EVENTS = ["Lluvia suave: agua x3", "Floración: energía x3", "Arcoíris: todo x1,5", "Noche de luciérnagas: esencia x3", "Migración de mariposas: nutrientes x3", "Una estrella fugaz ha caído. ¡Tócala!", "El mar trae una botella. ¡Tócala!", "Una ballena asoma. ¡Salúdala!"]
const NOTES = ["«Guarda agua para todos.»", "«La primera hoja nunca se olvida.»", "«Si lees esto, aún hay islas.»", "«Espera. Las cosas buenas crecen despacio.»"]
var event_left = 0.0
var event_pos = Vector2.ZERO
var last_event = -1

func update_events(delta):
	if story.visible:
		return
	if event >= 0:
		event_left -= delta
		if event_left <= 0:
			event = -1
			event_t = randf_range(150.0, 260.0)
		return
	event_t -= delta
	if event_t <= 0:
		start_event(range(EVENTS.size()).filter(func(k): return k != last_event).pick_random())

func start_event(k):
	event = k
	last_event = k
	event_left = 25.0
	var s = get_viewport_rect().size
	event_pos = center + Vector2(randf_range(-200, 200), randf_range(-90, 110)) * zoom
	if k == 7:
		event_pos = Vector2(90, s.y * 0.72)
	toast = EVENTS[k]
	toast_t = 5.0

func catch_event(pos):
	if event < 5 or pos.distance_to(event_pos) > 70:
		return
	var r = rates()
	var secs = [60, 45, 90][event - 5]
	for n in 5:
		res[n] += r[n] * secs
	toast = ["Polvo de estrella", NOTES.pick_random(), "La ballena te saluda"][event - 5] + "  +%d s de producción" % secs
	toast_t = 5.0
	burst(event_pos, Color("fff08a"), 90)
	ding(1.7)
	event = -1
	event_t = randf_range(150.0, 260.0)

func draw_event(s):
	var p = event_pos
	var bob = sin(time * 2.0) * 5
	if event == 2:
		for k in 6:
			draw_arc(Vector2(center.x, center.y + 40), 330.0 * zoom - k * 9, PI * 1.08, PI * 1.92, 48, Color(Color.from_hsv(k / 7.0, 0.6, 1.0), 0.45), 9.0)
	elif event == 3:
		draw_rect(Rect2(0, 0, s.x - 500, s.y), Color(0.05, 0.05, 0.25, 0.3))
		for k in 30:
			var q = Vector2(fmod(k * 97.0 + sin(time + k) * 25, s.x - 500), 130 + fmod(k * 53.0, s.y - 270))
			draw_rect(Rect2(q, Vector2(5, 5)), Color(1, 1, 0.5, 0.5 + 0.5 * sin(time * 2 + k)))
	elif event == 4:
		for k in 9:
			var q = Vector2(fmod(k * 110.0 + time * 40, s.x - 500), 200 + fmod(k * 71.0, 250.0) + sin(time * 3 + k) * 20)
			var w = 4 + abs(sin(time * 8 + k)) * 7
			draw_rect(Rect2(q - Vector2(w, 5), Vector2(w, 10)), Color("ff9ccb"))
			draw_rect(Rect2(q + Vector2(2, -5), Vector2(w, 10)), Color("ffd83d"))
	elif event == 5:
		p.y += bob
		draw_line(p, p + Vector2(46, -46), Color(1, 1, 0.7, 0.6), 6.0)
		draw_rect(Rect2(p - Vector2(6, 18), Vector2(12, 36)), Color("ffe14d"))
		draw_rect(Rect2(p - Vector2(18, 6), Vector2(36, 12)), Color("ffe14d"))
	elif event == 6:
		p.y += bob
		draw_rect(Rect2(p - Vector2(22, 12), Vector2(36, 24)), Color("7fe0c0"))
		draw_rect(Rect2(p + Vector2(14, -6), Vector2(14, 12)), Color("a86a3a"))
		draw_rect(Rect2(p - Vector2(14, 5), Vector2(22, 10)), Color("fff3d0"))
	elif event == 7:
		p.y += bob
		draw_rect(Rect2(p - Vector2(46, 14), Vector2(92, 36)), Color("3f5f8a"))
		draw_rect(Rect2(p - Vector2(30, 28), Vector2(62, 14)), Color("3f5f8a"))
		draw_rect(Rect2(p + Vector2(46, -24), Vector2(16, 22)), Color("3f5f8a"))
		draw_rect(Rect2(p + Vector2(-30, -4), Vector2(8, 8)), Color.WHITE)
		for k in 3:
			draw_rect(Rect2(p + Vector2(-20 + k * 10, -44 - (k % 2) * 10 - bob), Vector2(6, 6)), Color(0.8, 0.95, 1))

# el Árbol necesita reposar entre despertares (tiempo de juego); menos al repetir
func rest_need():
	return REST[min(stage, 9)] * 60.0 * (0.25 if ends.size() > 0 or G.infinite else 1.0)

var goal_labels = []
var complete_shown = false

# modo infinito: cada apartado va de 0 a 1
func completion():
	var species = 0.0
	for i in SPECIES:
		species += min(lv[i], 30) / 30.0
	var have = 0.0
	var top = 0.0
	for i in D.ITEMS.size():
		if D.ITEMS[i].has("max"):
			have += min(lv[i], D.ITEMS[i].max)
			top += D.ITEMS[i].max
	var out = [["Especies a nivel 30", species / SPECIES.size()], ["Mejoras al máximo", have / top], ["Mundos abiertos", opened.size() / float(BIOMES.size())],
		["Reliquias", relics / float(RELICS.size())], ["Logros", done.size() / float(GOALS.size())], ["25 encargos", min(orders_done, 25) / 25.0]]
	if not complete_shown and out.all(func(p): return p[1] >= 1.0):
		complete_shown = true
		toast = "¡Juego completado al 100%!"
		toast_t = 10.0
	return out

# el aviso va por encima de la interfaz y justo sobre el cartel del objetivo
var toast_label: Label

func update_toast():
	if toast_label == null:
		toast_label = Label.new()
		toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		toast_label.add_theme_font_size_override("font_size", 22)
		toast_label.add_theme_color_override("font_color", Color("fff08a"))
		toast_label.add_theme_stylebox_override("normal", box("0d1b24ee", "ffe14d"))
		panel.get_parent().add_child(toast_label)
	var s = get_viewport_rect().size
	toast_label.visible = toast_t > 0 and not choice.visible
	toast_label.text = toast
	toast_label.custom_minimum_size.x = s.x - 524
	toast_label.size = Vector2(s.x - 524, 0)
	toast_label.position = Vector2(12, goal_b.position.y - toast_label.size.y - 8)
