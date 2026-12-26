extends Control
# Cinemáticas por escenas: fondo, personajes y texto letra a letra
const WHO = {"o":["Nox, el búho",13,"c9a6ff"],"s":["Sil, el lobo blanco",14,"e8f0ff"],"n":["",-1,"cfe6ff"],"l":["Lía, la jardinera",11,"ff9ccb"],"b":["Brisa, la abeja",5,"ffd83d"],"m":["Tomo, la tortuga",10,"6fd0b0"],"z":["Ceniza, el zorro",8,"ff9a4d"],"a":["El Árbol",4,"b6ff6a"]}
# cada linea: quien|escena|texto
const CH = [
 ["n|vivo|PRÓLOGO\nEl mundo eran cien islas verdes, unidas por el mar.","n|gris|Una noche todo se volvió gris. Las plantas se secaron y los animales se fueron.","n|noche|Solo quedó una isla. En ella duerme un árbol pequeño.","l|noche|¿Dónde estoy? No recuerdo nada... salvo mi nombre: Lía.","b|dia|¡Lía! Si cuidas la isla, el Árbol despertará. Él sabrá devolver las otras.","b|dia|Planta, trae animales y entrégale Energía. Cinco veces. Yo te ayudo."],
 ["n|noche|CAPÍTULO 1\nLa primera voz","a|noche|...Lía... has vuelto...","l|noche|¿Vuelto? Nunca he estado aquí.","m|dia|Sí has estado, pequeña. Yo soy lenta, pero no olvido.","b|dia|Tomo, ¿qué quieres decir? Ella acaba de llegar.","m|dia|Pregúntale al zorro por qué se marchó."],
 ["n|gris|CAPÍTULO 2\nEl zorro","z|gris|Deja de regar ese árbol.","l|gris|¡Pero si es la única forma de recuperar las islas!","z|raiz|Mira debajo. Sus raíces cruzan el mar. Cada vez que crece, otra isla se seca.","z|raiz|El gris no atacó al Árbol, Lía. El gris ES el hambre del Árbol.","b|noche|No puede ser verdad... ¿verdad?"],
 ["n|vivo|CAPÍTULO 3\nHace mucho tiempo","m|seco|Tu aldea moría de sed. Tú eras una niña con una semilla.","l|seco|Le pedí que nadie volviera a pasar hambre...","a|vivo|Y yo obedecí. Tomé agua de la isla de al lado. Luego de todas.","m|gris|Cuando viste lo que habías hecho, pediste olvidar.","l|noche|Fui yo. Yo planté el gris."],
 ["n|raiz|CAPÍTULO 4\nLa promesa","a|raiz|Falta una ofrenda y despertaré entero.","a|vivo|Puedo darte tu aldea otra vez. Tu familia. Un verano sin fin.","z|raiz|Y el precio lo pagará todo lo demás.","b|noche|Ahora sabes la verdad, Lía. Esta vez nadie puede decidir por ti."],
 ["n|dia|CAPÍTULO 5\nEl primer horizonte","b|vivo|¡Lía, mira! Ha vuelto una isla en el horizonte.","a|vivo|Te la devuelvo. Todavía guardo noventa y nueve.","z|gris|No es un regalo. Es un cebo.","o|noche|Soy Nox, el búho. Yo vi aquella noche. El zorro no lo cuenta todo.","o|noche|Alguien le enseñó al Árbol a tener hambre antes que tú."],
 ["n|noche|CAPÍTULO 6\nEl testigo","o|noche|Antes del Árbol hubo un guardián: Sil, el lobo blanco.","o|seco|Cuando llegó la sequía, Sil cerró el manantial para salvar su manada.","l|seco|¿Entonces mi aldea tenía sed por su culpa?","m|seco|Y tú pediste agua a una semilla porque nadie más te la daba.","z|gris|Sil sigue vivo. Yo era de su manada."],
 ["n|gris|CAPÍTULO 7\nLa manada","s|gris|Jardinera. Has tardado cien inviernos en venir a mirarme.","l|gris|Cerraste el agua. Murió gente.","s|seco|Murió mi camada el invierno anterior. Tuve miedo de perder al resto.","z|noche|Los dos hicisteis lo mismo: salvar lo vuestro y no mirar más lejos.","b|dia|Entonces esta vez miremos todos a la vez."],
 ["n|raiz|CAPÍTULO 8\nLas raíces","a|raiz|No sé parar. Nací de un deseo que no tenía final.","l|raiz|«Que nadie vuelva a pasar hambre». Lo dije así.","o|raiz|Un deseo sin límite es un hambre sin límite.","m|noche|Los deseos se pueden volver a pedir, pequeña. Pero cuesta.","a|raiz|Baja a mis raíces. Allí guardo lo que olvidaste."],
 ["n|seco|CAPÍTULO 9\nLo que olvidaste","l|seco|Veo mi casa. Mi hermano. El pozo vacío.","l|vivo|Y la primera hoja saliendo entre mis manos. Fui tan feliz...","a|vivo|Puedes quedarte dentro del recuerdo. No te haría daño.","s|noche|Sal de ahí, niña. Yo me quedé en mi miedo cien años.","b|dia|Te esperamos arriba. Todos."],
 ["n|dia|CAPÍTULO 10\nEl nuevo deseo","z|dia|Nunca pensé que volvería a regar contigo.","s|dia|La manada guardará el agua para todos.","a|vivo|Estoy entero. Pide tu deseo otra vez, jardinera. ¿Qué hago con mi hambre?"]]
const END = {
 "guardian":["n|dia|FINAL 1: La Guardiana","l|dia|Beberás solo lo que la lluvia te dé. Y yo estaré aquí para vigilarlo.","a|dia|Creceré despacio... Nadie me había enseñado a parar.","n|vivo|Las islas volvieron una a una. Tardaron años. Lía las vio todas."],
 "corona":["n|vivo|FINAL 2: El verano eterno","l|vivo|Devuélveme mi aldea.","a|vivo|Aquí la tienes. No mires al horizonte.","n|gris|Lía fue feliz. Más allá de su playa ya no quedaba nada."],
 "raiz":["n|vivo|FINAL 3 (secreto): Entre todos","b|vivo|Somos once especies. Que ninguno cargue solo con el mundo.","a|vivo|Entonces no seré el corazón. Seré un árbol más.","n|dia|El hambre se repartió hasta ser tan pequeña que no dañó a nadie."]}
const SKY = {"vivo":["6ec6ff","c8f7d0","4caf50"],"gris":["4a4d57","8a8d96","55585f"],"noche":["0b1030","2a2f66","1d4a44"],"dia":["58b7f0","ffe9b0","5ac54f"],"seco":["f2a65a","ffd9a0","b07a45"],"raiz":["12071f","3a1440","24102c"]}
var lines = []
var i = 0
var t = 0.0
var tex = []
var done: Callable
var skip: Button

func _ready():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	visible = false
	skip = Button.new()
	skip.text = "Saltar escena"
	skip.position = Vector2(24, 14)
	skip.pressed.connect(finish_scene)
	add_child(skip)

func play(l, then = Callable()):
	lines = l
	i = 0
	t = 0.0
	done = then
	visible = true

func finish_scene():
	visible = false
	if done.is_valid():
		done.call()

func _gui_input(e):
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and t > 0.15:
		if t * 40 < lines[i].length():
			t = 99.0
		elif i + 1 < lines.size():
			i += 1
			t = 0.0
		else:
			finish_scene()

func _process(delta):
	if visible:
		t += delta
		queue_redraw()

func actor(k, pos, sc, a = 1.0):
	draw_texture_rect(tex[k], Rect2(pos - Vector2(sc / 2, sc), Vector2(sc, sc)), false, Color(1, 1, 1, a))

func _draw():
	var s = size
	var part = lines[i].split("|")
	var who = WHO[part[0]]
	var scene = part[1]
	var sky = SKY[scene]
	var now = Time.get_ticks_msec() * 0.001
	for k in 12:
		draw_rect(Rect2(0, k * s.y / 16, s.x, s.y / 16 + 1), Color(sky[0]).lerp(Color(sky[1]), k / 11.0))
	if scene == "noche" or scene == "raiz":
		for k in 70:
			draw_rect(Rect2(fmod(k * 191.0, s.x), fmod(k * 83.0, s.y * 0.4), 4, 4), Color(1, 1, 1, 0.4 + 0.4 * sin(now * 2 + k)))
	else:
		draw_circle(Vector2(s.x * 0.8, s.y * 0.2), 50, Color(1, 0.93, 0.6, 0.9 if scene != "gris" else 0.2))
		for k in 4:
			var c = Vector2(fmod(k * 370.0 + now * 18, s.x + 240) - 120, 100 + k * 29 % 80)
			draw_rect(Rect2(c, Vector2(110, 24)), Color(1, 1, 1, 0.45))
			draw_rect(Rect2(c + Vector2(24, -16), Vector2(60, 16)), Color(1, 1, 1, 0.45))
	var ground = s.y * 0.66
	var pts = PackedVector2Array([Vector2(0, s.y)])
	for k in 33:
		pts.append(Vector2(k * s.x / 32, ground - 46 * sin(k / 32.0 * PI)))
	pts.append(Vector2(s.x, s.y))
	draw_colored_polygon(pts, Color(sky[2]))
	var tree = 190.0 + min(t, 8.0) * 4
	actor(4, Vector2(s.x * 0.5, ground - 20), tree, 1.0)
	if scene == "vivo" or scene == "dia":
		for k in 8:
			actor([0, 2, 3, 4][k % 4], Vector2(s.x * (0.06 + k * 0.125), ground + 8 - 30 * sin(k / 7.0 * PI)), 64 if k % 4 < 3 else 100)
	if scene == "raiz":
		for k in 9:
			var p = Vector2(s.x * 0.5, ground - 24)
			for j in 10:
				var q = p + Vector2((k - 4) * s.x * 0.05 + sin(j + k + now) * 10, 10 + abs(k - 4))
				draw_line(p, q, Color(0.7, 1, 0.3, 0.8), 7.0 - j * 0.5)
				p = q
	if who[1] >= 0 and who[1] != 4:
		var x = lerp(-150.0, s.x * 0.22, ease(min(t * 1.8, 1.0), 0.3))
		actor(who[1], Vector2(x, ground + 6 - abs(sin(now * 3)) * 10), 190)
		if who[1] != 11:
			actor(11, Vector2(s.x * 0.8, ground + 6), 150)
	if scene == "gris" or scene == "seco":
		for k in 90:
			draw_rect(Rect2(fmod(k * 131.0 + now * 25, s.x), fmod(k * 67.0 + now * 60, s.y), 5, 5), Color(0.8, 0.8, 0.8, 0.5))
	draw_rect(Rect2(0, 0, s.x, 64), Color.BLACK)
	var box = Rect2(s.x * 0.06, s.y * 0.7, s.x * 0.88, s.y * 0.27)
	draw_rect(box, Color(0.03, 0.08, 0.11, 0.95))
	draw_rect(box, Color(who[2]), false, 4.0)
	var f = ThemeDB.fallback_font
	draw_string(f, box.position + Vector2(26, 38), who[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(who[2]))
	draw_multiline_string(f, box.position + Vector2(26, 76), part[2].left(int(t * 40)), HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 52, 27)
	draw_string(f, box.end - Vector2(210, 16), "Toca ▶  %d/%d" % [i + 1, lines.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 1, 0.6))
