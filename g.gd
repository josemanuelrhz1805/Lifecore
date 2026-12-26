extends RefCounted
# Datos compartidos entre el menú y el juego
class_name G
static var slot := 1
static var infinite := false
static var tex: Array = []
static var first_track: AudioStreamWAV
static var menu_track: AudioStreamWAV
static var opt := {"music": -8.0, "sfx": true, "full": false, "ends": []}

static func path(n, inf = false) -> String:
	if inf:
		return "user://lifecore_infinito.save"
	return "user://lifecore4.save" if n == 1 else "user://lifecore_ranura%d.save" % n

static func read(p) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var f = FileAccess.open(p, FileAccess.READ)
	var d = f.get_var() if f else null
	return d if d is Dictionary else {}

static func save_opt():
	var f = FileAccess.open("user://opciones.dat", FileAccess.WRITE)
	if f:
		f.store_var(opt)

static func load_opt():
	opt.merge(read("user://opciones.dat"), true)
	for n in [1, 2, 3]:
		for e in read(path(n)).get("ends", []):
			if not e in opt.ends:
				opt.ends.append(e)
