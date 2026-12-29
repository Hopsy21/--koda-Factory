extends Node
# DENIK PADU: hra si kazdych par vterin zapise, co se zrovna deje. Kdyz pri dalsim startu zapis zustal, minule spadla
# a v nastaveni je zprava, ktera jde zkopirovat. Nic se nikam neposila.
const BEH = "user://beh.txt"
const PAD = "user://pad.txt"
const LOG = "user://logs/"
var H = null
var t = 0.0
var spadla = false
var co = ""                   # co hrac delal naposledy

static func zacatek():
	# vola se hned po spusteni, jeste pred stavenim sveta
	if FileAccess.file_exists(BEH):
		var s = FileAccess.get_file_as_string(BEH)
		var n = int(s.get_slice("\n", 0)) + 1 if s.get_slice("\n", 0).is_valid_int() else 1
		_pis(PAD, "%d\n%s\n%s" % [n, s.substr(s.find("\n") + 1), _log()])
	var n = int(FileAccess.get_file_as_string(PAD).get_slice("\n", 0)) if FileAccess.file_exists(PAD) else 0
	_pis(BEH, "%d\nHra se nacitala.\n%s" % [n if FileAccess.file_exists(BEH) else 0, telefon()])

static func _pis(kam, s):
	var f = FileAccess.open(kam, FileAccess.WRITE)
	if f != null:
		f.store_string(s)

static func telefon():
	var m = OS.get_memory_info()
	return "Verze %s, %s, Android/OS %s, grafika %s, pamet %d MB, volno %d MB" % [ProjectSettings.get_setting("application/config/version", "?"), OS.get_model_name(), OS.get_version(),
		RenderingServer.get_video_adapter_name(), int(m.get("physical", 0)) / 1048576, int(m.get("available", 0)) / 1048576]

static func _log():
	# chyby z minuleho behu: predposledni zaznam, ten posledni patri uz tomuhle
	if not DirAccess.dir_exists_absolute(LOG):
		return ""
	var L = Array(DirAccess.get_files_at(LOG)).filter(func(x): return x.ends_with(".log") and x != "godot.log")
	L.sort()
	if L.is_empty():
		return ""
	var R = []
	for r in FileAccess.get_file_as_string(LOG + L[-1]).split("\n"):
		var x = r.strip_edges()
		if (x.contains("ERROR") or x.begins_with("at:")) and not x in R:
			R.append(x)
	return "Posledni chyby:\n" + "\n".join(R.slice(-14)) if not R.is_empty() else ""

func _ready():
	spadla = FileAccess.file_exists(PAD)

func zprava():
	var s = FileAccess.get_file_as_string(PAD)
	return s.substr(s.find("\n") + 1)

func kolikrat():
	return int(FileAccess.get_file_as_string(PAD).get_slice("\n", 0)) if FileAccess.file_exists(PAD) else 0

func ukaz():
	var L = []
	for r in zprava().split("\n"):
		if r != "":
			L.append(r)
	H.hud.pust_vse()
	H.hud.seznam("MINULE HRA SPADLA: zkopíruj zprávu a pošli ji autorovi", [["ZKOPÍROVAT ZPRÁVU", kopiruj, Color(0.1, 0.45, 0.2, 0.95)], ["SMAZAT ZPRÁVU", smaz, Color(0.45, 0.2, 0.08, 0.95)]] + L.slice(0, 13).map(func(r): return [r.substr(0, 90), func(): pass, Color(0.13, 0.17, 0.2, 0.95)]))

func kopiruj():
	DisplayServer.clipboard_set(zprava())
	H.zprava("Zkopírováno. Vlož to do zprávy.", 4.0)

func smaz():
	if FileAccess.file_exists(PAD):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PAD))
	spadla = false
	H.hud.sez_zavri()

static func v_poradku():
	# odchod ze hry nebo do pozadi neni pad: kdyz system hru v pozadi zavre, nic se nestalo
	if FileAccess.file_exists(BEH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(BEH))

func zapis():
	var W = H.vlaky
	var p = H.mesto._kde()
	var v = H.v_aute
	var m = OS.get_memory_info()
	_pis(BEH, "0\nDen %d, %s, misto %d;%d, %s\n%s\nNaposledy: %s\n%d snimku/s, hra bezi %d min, uzlu %d, pamet hry %d MB, textury %d MB, site %d MB, volno %d MB\n%s" % [W.den, W.cas_text(), int(p.x), int(p.z),
		"pesky" if v == null else "%s %d km/h" % [v.typ, int(absf(v.rychlost()) * 3.6)], "menu" if H.hud.skup["menu"].visible else ("telefon " + H.tel.strana if H.hud.skup["telefon"].visible else "hra"), co,
		Engine.get_frames_per_second(), Time.get_ticks_msec() / 60000, get_tree().get_node_count(), OS.get_static_memory_usage() / 1048576, Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576,
		Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576, int(m.get("available", 0)) / 1048576, telefon()])

func _process(d):
	t -= d
	if t <= 0.0 and H != null and H.hrac != null and not H.konec:
		t = 4.0
		zapis()

func _notification(w):
	if w in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_EXIT_TREE]:
		t = 4.0
		v_poradku()
	elif w == NOTIFICATION_APPLICATION_RESUMED:
		t = 0.0
