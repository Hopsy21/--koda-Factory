extends Node3D
# ZELEZNICE: prestavba ostatnich nadrazi (dny 20-29), nove koleje po usecich A-G (dny 30-50) s nahradnimi autobusy
# a nakladni vlak, ktery z vlecky nove tovarny odvazi auta. Modely jsou hotove spojene sceny models/z (tools/spojit.gd).
var H = null
var W = null
# cislo stanice: [model, bourani, zaklady, hruba stavba, hotovo]; najednou nejvys jedno velke a jedno male
const N = {6: ["testo_sever", 20, 20.5, 21, 21.5], 3: ["bohumin_nad_jestedem", 20, 21, 22, 23], 4: ["testo_mesto", 21.5, 22, 22.5, 23], 9: ["hradejcin_sever", 23, 23.5, 24, 24.5],
	5: ["hradejcin", 23, 24, 25, 26], 8: ["horni_kamenice", 24.5, 25, 25.5, 26], 2: ["nadrazi_kamenice", 26, 27, 28, 29], 7: ["derby_nadrazi", 26, 26.5, 27, 27.5], 1: ["nadrazi_eko", 27.5, 28, 28.5, 29]}
# usek: [prvni den, odkud, kam, stred modelu, nazev, zastavky nahradniho autobusu]; dva dny bez vlaku, treti den se zase jezdi
const U = {"A": [30, 4, 3, Vector3(-61, 0, 355), "Těsto město – Bohumín", [4, 3]], "B": [33, 3, 1, Vector3.ZERO, "Bohumín – Eko", [3, 1, 5]], "C": [36, 1, 5, Vector3.ZERO, "Eko – Hradějčín", [3, 1, 5]],
	"D": [39, 5, 2, Vector3.ZERO, "Hradějčín – Kamenice", [5, 2]], "E": [42, 2, 0, Vector3.ZERO, "Kamenice – Těsto hl. n.", [2, 0]], "F": [45, 0, 4, Vector3.ZERO, "Těsto hl. n. – Těsto město", [0, 4]],
	"G": [48, 0, 0, Vector3.ZERO, "severní trať", [6, 7, 8, 9]]}
# kde u silnice stavi nahradni autobus
const BUS = [Vector2(20, -60), Vector2(-1104, 251), Vector2(-572, 133), Vector2(-571, 407), Vector2(165.6, 12), Vector2(-1460, 150), Vector2(-50, -60), Vector2(-208, -25), Vector2(-620, 100), Vector2(-1249, 22)]
const POSUN = 18.0           # o kolik dal zastavuji vlaky, kdyz je pulka nastupiste rozkopana
var stav = {}                # stanice / usek -> faze, ktera prave plati (0 = puvodni)
var m = {}                   # stanice / usek -> {u, telo, f}
var stred = {}
var body = {}                # usek -> body trati po 20 m (vzdalenost hrace)
var t = 0.0
var vyl = ""                 # usek, ktery je prave zavreny
var bus : Variant = null               # {T: [tam, zpet], cedule}

func postav():
	W = H.vlaky
	for i in N:
		stav[i] = 0
	for u in U:
		stav[u] = 0
		body[u] = PackedVector2Array()
	var S = {}
	var kde = func(p):
		var u = W.pismeno(p)
		S[u] = S.get(u, Vector2.ZERO) + p
		stred[u] = stred.get(u, 0) + 1
		if stred[u] % 10 == 0:
			body[u].append(p)
	for i in range(0, W.K[0]["B"].size(), 2):
		kde.call(W.K[0]["B"][i])
	for R in [W.K[3]["A"], W.K[3]["Z"]]:
		for i in range(0, R.size(), 2):
			if W.od_osy(R[i]) >= 9.0:
				S["G"] = S.get("G", Vector2.ZERO) + R[i]
				stred["G"] = stred.get("G", 0) + 1
				if stred["G"] % 10 == 0:
					body["G"].append(R[i])
	for u in U:
		var c = S[u] / stred[u]
		stred[u] = Vector3(roundf(c.x), 0, roundf(c.y))
	krok_dne(true)

func _faze(k):
	var D = H.stavby.den()
	if k is int:
		return [1, 2, 3, 4].filter(func(f): return D >= N[k][f]).size()
	return clampi(int(floor(D)) - U[k][0] + 1, 0, 3)

func _od(k, p):
	if k is int:
		return maxf(0.0, W.stanice[k]["u"].global_position.distance_to(p) - 40.0)
	var o = 1e9
	for b in body[k]:
		o = minf(o, b.distance_squared_to(Vector2(p.x, p.z)))
	return sqrt(o)

func krok(d):
	t -= d
	if t <= 0.0 and H.hrac != null:
		t = 0.5
		krok_dne(false)
	_vlecka(d)

func krok_dne(hned):
	if W == null or W.vlaky.is_empty():
		return
	var ja = H.mesto._kde() if H.hrac != null else Vector3(0, 0, 9000)
	var zmena = false
	for k in stav:
		var f = _faze(k)
		var od = _od(k, ja)
		if f != stav[k] and (hned or od > (30.0 if k is int else 20.0) or stav[k] < 0) and (k is int or hned or _prazdny(k, f)):
			stav[k] = f
			zmena = true
			_stare(k, f == 0)
			_zrus(k)
		_model(k, od, hned)
	if zmena or hned:
		_vyluka(hned)
	for v in W.vlaky:            # souprava, ktera dnes nejezdi, zmizi, az na ni nikdo nekouka
		_prirad(v, hned)
	if vyl != "" and not W.spoje.is_empty() and not W.spoje.has(96):
		_bus_spoje()

func _stare(k, a):
	if k is String:
		W.uz[k].visible = a
	elif H.stavby.sk.has("st_%d" % k):
		H.stavby._ukaz(H.stavby.sk["st_%d" % k], a)

func _zrus(k):
	if m.has(k):
		m[k]["u"].queue_free()
		if m[k]["telo"] != null:
			m[k]["telo"].queue_free()
		m.erase(k)
	if k is int:
		_puvodni(k)

func _cesta(k):
	return "res://models/z/%s.scn" % ("usek_%s_%d" % [k, stav[k]] if k is String else "%s_%d_%s" % [N[k][0], stav[k], ["", "bourani", "zaklady", "hruba_stavba", "hotove"][stav[k]]])

func _model(k, od, hned):
	if stav[k] == 0:
		return
	var dal = 330.0 if k is String else 380.0
	if m.has(k):
		if od > dal + 170.0 and not hned:
			_zrus(k)
		return
	if od > dal:
		return
	var c = _cesta(k)
	# nacita se po jednom a bez vedlejsiho vlakna: stejny model nacitany dvakrat najednou umel hru shodit
	if hned or od < 60.0 or Time.get_ticks_msec() > nacteno + 1500:
		nacteno = Time.get_ticks_msec()
		_osad(k, load(c))

func stred_st(i):
	# model je otoceny podle sveta a jeho nula lezi na hrane nastupiste u mesta
	return W.stanice[i]["u"].transform * (Vector3(0, 0, 7.7) if i == 1 else Vector3(-2.8, 0, 1.7))

var tm = null
func _tmava():
	# sterk a prazce o stupen tmavsi, na slunci by jinak svitily do bila
	if tm == null:
		tm = H.stavby._barevny().duplicate()
		tm.albedo_color = Color(0.66, 0.64, 0.62)
	return tm

var nacteno = 0
func _osad(k, sc):
	var u = sc.instantiate()
	u.position = (stred[k] if k is String else stred_st(k)) + Vector3(0, 0.012 if k is int else 0.0, 0)
	add_child(u)
	for mi in u.find_children("*", "MeshInstance3D", true, false):
		for i in range(mi.mesh.get_surface_count()):
			var nm = mi.mesh.surface_get_name(i)
			if nm == "b":
				mi.set_surface_override_material(i, _tmava() if k is String else H.stavby._barevny())
			elif nm != "m":
				mi.set_surface_override_material(i, H.stavby._zeme(nm))
		var s = str(mi.name)
		var a = mi.get_aabb().size
		mi.visibility_range_end = 60.0 if "nitrek" in s else (300.0 if s.begins_with("Trat") or s.begins_with("Tro") else (200.0 if k is String else 330.0))
		if k is String:
			mi.visibility_range_end += Vector2(a.x, a.z).length() * 0.35
		if k is String or a.y < 1.2 or "nitrek" in s:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var telo = null
	if u.has_meta("srazka"):
		telo = StaticBody3D.new()
		telo.collision_layer = H.pevne.collision_layer
		telo.collision_mask = H.pevne.collision_mask
		telo.transform = u.transform
		var cs = CollisionShape3D.new()
		cs.shape = u.get_meta("srazka")
		telo.add_child(cs)
		for r in u.get_meta("rampy", []):
			H.stavby._sikma(telo, r[0], r[1], r[2])
		add_child(telo)
	m[k] = {"u": u, "telo": telo, "bagr": [], "jerab": null, "dvere": []}
	for n in u.find_children("*", "Node3D", true, false):
		var s = str(n.name)
		if s.begins_with("Bagr") and s.ends_with("_vez"):
			m[k]["bagr"].append([n, n.rotation.y])
		elif s == "Jerab_vylozne":
			m[k]["jerab"] = [n, n.rotation.y]
	if k is int:
		_nadrazi(k, m[k])

# ------------------------------------------------------------ NADRAZI
func _uprav_lidi(i):
	# cekajici stoji jen tam, kde zustalo nastupiste
	var x = W.stanice[i]
	var f = stav[i]
	for j in range(x["lide"].size()):
		var l = x["lide"][j]
		if not is_instance_valid(l[0]):
			continue
		if not l[0].has_meta("p0"):
			l[0].set_meta("p0", l[0].position)
			var T = l[0].global_transform
			l[0].reparent(self)
			l[0].global_transform = T
		var p = l[0].get_meta("p0")
		if f > 0 and f < 4:
			p.x = 10.5 + (j * 3.7) - floorf(j * 3.7 / 15.0) * 15.0
		l[0].global_position = x["u"].global_transform * p

func _puvodni(i):
	var x = W.stanice[i]
	if not x.has("led0"):
		x["led0"] = x["led"]
		x["hod0"] = x["hod"]
		x["p0"] = x["p"]
	x["led"] = x["led0"] if stav[i] == 0 else []
	x["hod"] = x["hod0"] if stav[i] == 0 else []
	x["p"] = x["p0"] if stav[i] == 0 else x["u"].global_transform * (Vector3(4.0 if i == 1 else -4.3, 0, 19.0) if stav[i] == 4 else Vector3(17, 0, 11.5))
	if stav[i] == 4 and i in [2, 5, 3]:
		x["p"] = x["u"].global_transform * Vector3(-9.0, 0, 19.5)
	_uprav_lidi(i)

func _nadrazi(i, o):
	var x = W.stanice[i]
	var u = o["u"]
	var b = x["u"].global_basis
	var mesto = atan2(b.z.x, b.z.z)       # kam kouka strana k mestu
	var jm = str(x["jm"]).to_upper()
	var nap = func(n, ry, vys, sir, c):
		var l = H.mesto._lab(n, jm, Basis(Vector3.UP, ry) * Vector3(0, 0, 0.12), ry, vys, c)
		l.pixel_size = minf(l.pixel_size, sir / ThemeDB.fallback_font.get_string_size(jm, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
		l.outline_size = 0
		l.shaded = false
		l.visibility_range_end = 150.0
	for n in u.find_children("Jmeno_*", "Node3D", true, false):
		var s = str(n.name)
		if s == "Jmeno_docasne":
			for r in [0.0, PI]:
				nap.call(n, mesto + r, 0.36, 3.2, Color(0.95, 0.95, 0.9))
		elif s == "Jmeno_5" or s == "Jmeno_6":
			nap.call(n, mesto + (0.0 if s == "Jmeno_5" else PI), 0.62, 7.4 if i in [2, 3, 5] else 4.2, Color.WHITE)
		else:
			for r in [0.0, PI]:
				nap.call(n, mesto + r, 0.36, 3.6, Color.WHITE)
	x["led"] = []
	x["hod"] = []
	if stav[i] < 4:
		return
	for n in u.find_children("Tabule_*", "Node3D", true, false):
		var s = str(n.name)
		var R = [mesto + PI * 0.5, mesto - PI * 0.5]
		var sir = 2.5
		if s.ends_with("_mesto"):
			R = [mesto]
			sir = 4.4
		elif s.ends_with("_koleje"):
			R = [mesto + PI]
			sir = 4.4
		elif s == "Tabule_hala":
			R = [mesto]
			sir = 3.4
		for r in R:
			var l = W._displej(n, Basis(Vector3.UP, r) * Vector3(0, 0, 0.05), r, sir, 3)
			l["prij"] = "prijezdy" in s
			x["led"].append(l)
	for n in u.find_children("Hodiny_*", "Node3D", true, false):
		for r in ([mesto] if n.name == "Hodiny_hala" else [mesto + PI * 0.5, mesto - PI * 0.5]):
			var l = H.mesto._lab(n, "00:00", Basis(Vector3.UP, r) * Vector3(0, 0, 0.13), r, 0.24, Color(0.1, 0.1, 0.12))
			l.visibility_range_end = 60.0
			x["hod"].append(l)
	for n in u.find_children("Dvere_*", "Node3D", true, false):
		var s = str(n.name)
		if s.length() == 7:
			o["dvere"].append([n, u.find_child(s + "_a", true, false), u.find_child(s + "_b", true, false), 0.0, 2 if i == 4 else 0])
	var vn = u.find_child("Vnitrek", true, false)
	var c = vn.mesh.get_aabb().get_center()
	var sv = OmniLight3D.new()
	sv.position = Vector3(c.x, 3.4, c.z)
	sv.omni_range = 13.0
	sv.light_energy = 0.7
	sv.light_color = Color(1, 0.95, 0.85)
	sv.distance_fade_enabled = true
	sv.distance_fade_begin = 35.0
	sv.distance_fade_length = 10.0
	u.add_child(sv)

func hybej(d):
	var p = H.hrac.global_position
	for k in m:
		var o = m[k]
		for i in range(o["bagr"].size()):
			o["bagr"][i][0].rotation.y = o["bagr"][i][1] + 0.7 * sin(H.stavby.cas * 0.35 + i * 2.0)
		if o["jerab"] != null:
			o["jerab"][0].rotation.y = o["jerab"][1] + 0.6 * sin(H.stavby.cas * 0.12)
		for q in o["dvere"]:
			var c = 1.0 if H.v_aute == null and q[0].global_position.distance_to(p) < 3.2 else 0.0
			if q[3] != c and q[1] != null and q[2] != null:
				q[3] = move_toward(q[3], c, d * 1.8)
				for j in [1, 2]:
					if not q[j].has_meta("x"):
						q[j].set_meta("x", q[j].position[q[4]])
					q[j].position[q[4]] = q[j].get_meta("x") + (-1.0 if j == 1 else 1.0) * q[3] * 1.0

# ------------------------------------------------------------ VYLUKY
func _interval(v, u) -> Variant:
	# kus trati mezi dvema zastavenimi, do ktereho zavreny usek spada: [odkud, delka]
	if v["k"] >= 2 or u == "G":
		return null
	var k = v["k"]
	var D = W.K[k]["DL"]
	var a = W.stanice[U[u][1] if k == 0 else U[u][2]]["sk"][k]
	var b = W.stanice[U[u][2] if k == 0 else U[u][1]]["sk"][k]
	var c = fposmod(a + fposmod(b - a, D) * 0.5 - v["s0"], D)
	var Z = v["zast"].filter(func(z): return not z["zn"])
	for j in range(1, Z.size()):
		if c > Z[j - 1]["l"] and c < Z[j]["l"]:
			return [fposmod(v["s0"] + Z[j - 1]["l"], D), Z[j]["l"] - Z[j - 1]["l"], Z[j - 1]["st"], Z[j]["st"]]
	return null

func _nejede(v, u):
	return v["k"] == 2 and u in ["D", "E"] or v["k"] == 3 and u in ["E", "F", "G"]

func _prazdny(u, f):
	# usek se zavre (nebo otevre) az kdyz v nem neni zadny vlak
	if f == stav[u] or f > 1 and f < 3:
		return true
	for v in W.vlaky:
		if _nejede(v, u):
			if not v.get("skr", false) and v["auta"][0]["b"].global_position.distance_to(H.mesto._kde()) < 200.0:
				return false
			continue
		var q : Variant = _interval(v, u)
		if q == null:
			continue
		var x = fposmod(v["s"] - q[0], W.K[v["k"]]["DL"])
		if x > 1.0 and x < q[1] - 1.0:
			return false
	return true

func _vyluka(_hned):
	var z = ""
	for u in U:
		if stav[u] in [1, 2]:
			z = u
	for v in W.vlaky:
		v["vy_n"] = _interval(v, z) if z != "" else null
		v["nej_n"] = z != "" and _nejede(v, z)
		var L = []
		for i in N:
			if stav[i] in [1, 2, 3]:
				_posuny(v, i, W.stanice[i]["u"].global_basis.x * POSUN, L)
		if z == "A" and v["k"] == 3:      # kolej 3 v Teste meste je z pulky vytrhana, vlak stoji dal od stavby
			_posuny(v, 4, Vector3(0, 0, -v["pul"] - 4.0), L)
		v["pos_l"] = L
	if z != vyl:
		vyl = z
		_bus()

func _prirad(v, _hned):
	v["vy"] = v.get("vy_n")
	v["skr_den"] = v.get("nej_n", false)

func _posuny(v, i, w, L):
	var D = W.K[v["k"]]["DL"]
	for z in v["zast"]:
		if z["st"] != i:
			continue
		var s = v["s0"] + z["l"]
		var konec = v["k"] >= 2 and (absf(z["l"] - W.K[v["k"]]["LA"]) < 2.0 or z["l"] < 2.0 or z["l"] > D - 2.0)
		for str_ in ([-1, 1] if konec else [0]):
			var a = W.raw(v["k"], s + str_ * 3.0 + 1.0) - W.raw(v["k"], s + str_ * 3.0 - 1.0)
			L.append([s, (1.0 if a.dot(Vector2(w.x, w.z)) > 0.0 else -1.0) * w.length(), str_])

func posun(v):
	# o kolik jinde vlak opravdu stoji, nez kde by podle jizdniho radu byl
	if v.get("skr_den", false):
		v["skr"] = true
		v["zpet"] = false
		return 0.0
	var D = W.K[v["k"]]["DL"]
	var p = 0.0
	v["skr"] = false
	v["zpet"] = false
	for q in v.get("pos_l", []):
		var x = wrapf(v["s"] - q[0], -D * 0.5, D * 0.5)
		if q[2] != 0 and (x > 0.0) != (q[2] > 0) and absf(x) > 0.001 or q[2] == 1 and x == 0.0 and v["s"] > 1.0 and v["s"] < D - 1.0:
			continue
		p += q[1] * (1.0 - smoothstep(25.0, 200.0, absf(x)))
	var y : Variant = v.get("vy")
	if y != null:
		# zavreny usek: vlak pred nim zastavi a couva zpatky, na druhem konci prijede couvanim a jede dal
		var off = v["pul"] + 4.0
		var x = fposmod(v["s"] - y[0], D)
		var lim = 150.0 if y[2] in [0, 4] or y[3] in [0, 4] else 330.0
		lim = minf(lim, y[1] * 0.5 - 6.0)
		if x > D - 200.0:
			p -= off * (1.0 - smoothstep(0.0, 200.0, D - x))
		elif x <= y[1] * 0.5:
			p += -off - 2.0 * x
			v["zpet"] = x > 0.3
			v["skr"] = x > lim
		elif x < y[1]:
			p += off + 2.0 * (y[1] - x)
			v["zpet"] = y[1] - x > 0.3
			v["skr"] = y[1] - x > lim
		elif x < y[1] + 200.0:
			p += off * (1.0 - smoothstep(0.0, 200.0, x - y[1]))
	return p

func zavreno_za(v, st):
	# odjizdi vlak z teto stanice do zavreneho useku? pak se do nej nenastupuje
	return v.get("skr_den", false) or v.get("vy") != null and v["vy"][2] == st

func zavreno_pred(v, st):
	return v.get("skr_den", false) or v.get("vy") != null and v["vy"][3] == st

func nast_ok(i, x):
	# pri stavbe zbyla jen pulka nastupiste
	return not stav.get(i, 0) in [1, 2, 3] or x > 7.0 and x < (49.0 if i == 5 else 32.0)

func zprava():
	return "" if vyl == "" else "Úsek %s je zavřený, pokládají se nové koleje. Místo vlaku jede autobus NB." % U[vyl][4]

# ------------------------------------------------------------ NAHRADNI AUTOBUS
func _bus():
	if bus != null:
		bus["u"].queue_free()
		if bus["telo"] != null:
			bus["telo"].queue_free()
	bus = null
	W.spoje.erase(96)
	W.spoje.erase(97)
	for n in W.n90s.duplicate():
		if n["l90"] in [96, 97]:
			if W.jedu != null and W.jedu.get("n90") == n:
				W._ven90("Náhradní autobus dnes dojezdil, vlaky už zase jezdí.")
			n["b"].queue_free()
			W.npc.erase(n)
			W.n90s.erase(n)
	if vyl == "":
		return
	var L = U[vyl][5]
	bus = {"u": Node3D.new(), "telo": StaticBody3D.new(), "T": [_trasa(L)]}
	var Z = L.duplicate()
	Z.reverse()
	bus["T"].append(_trasa(Z))
	add_child(bus["u"])
	bus["telo"].collision_layer = H.pevne.collision_layer
	bus["telo"].collision_mask = H.pevne.collision_mask
	add_child(bus["telo"])
	for i in range(2):
		for z in bus["T"][i]["zast"]:
			_oznacnik(bus["T"][i], z)
	_bus_spoje()

func _bus_spoje():
	if W.spoje.is_empty() or bus == null:
		return
	var L = U[vyl][5]
	for i in range(2):
		W._profil(bus["T"][i], 9.0)
		var O = []
		var o = 5.0 + i * 60.0
		while o < 1440.0:
			O.append(o)
			o += 120.0
		W.spoje[96 + i] = {"odj": O, "T": bus["T"][i], "dest": W.stanice[L[-1] if i == 0 else L[0]]["jm"].to_upper()}

func _trasa(L):
	# po silnicni siti od nadrazi k nadrazi, v pravem pruhu
	var sit = H.mesto.sit
	var C = PackedVector2Array()
	for j in range(L.size() - 1):
		var a = sit.get_closest_point(BUS[L[j]])
		var b = sit.get_closest_point(BUS[L[j + 1]])
		var R = sit.get_point_path(a, b)
		C.append_array(R if C.is_empty() else R.slice(1))
	var B = []
	for q in C:
		if B.is_empty() or B[-1].distance_to(q) > 0.5:
			B.append(q)
	var M = W.rovnomerne(B, 2.0, false)
	for k in range(3):
		var O = [M[0]]
		for i in range(1, M.size() - 1):
			O.append((M[i - 1] + M[i] * 2.0 + M[i + 1]) * 0.25)
		O.append(M[-1])
		M = O
	var O = []
	for i in range(M.size()):
		var d = (M[mini(i + 1, M.size() - 1)] - M[maxi(i - 1, 0)]).normalized()
		O.append(M[i] + Vector2(-d.y, d.x) * (H.kraj.pruh(M[i]) if H.kraj.na_dalnici(M[i]) else 2.2))
	for k in range(4):
		for i in range(1, O.size() - 1):
			O[i] = (O[i - 1] + O[i] * 2.0 + O[i + 1]) * 0.25
	var P = PackedVector3Array()
	for q in W.rovnomerne(O, 2.0, false):
		P.append(Vector3(q.x, H.mesto.zem(q.x, q.y) + 0.02, q.y))
	var T = {"P": P, "zast": [], "prej": [], "D": P.size() * 2.0, "otev": true, "dal": PackedByteArray(), "jmena": {}}
	for q in P:
		T["dal"].append(1 if H.kraj.na_dalnici(Vector2(q.x, q.z)) else 0)
	for j in range(L.size()):
		var i = W._nej3(P, Vector3(BUS[L[j]].x, 0, BUS[L[j]].y))
		i = clampi(i, 6, P.size() - 4)
		T["zast"].append(i * 2.0)
		T["jmena"][i * 2.0] = W.stanice[L[j]]["jm"]
	T["zast"].sort()
	for x in W.prejezdy:
		var i = W._nej3(P, Vector3(x["p"].x, 0, x["p"].y))
		if Vector2(P[i].x, P[i].z).distance_to(x["p"]) < 6.0:
			T["prej"].append([i * 2.0, x])
	return T

func _oznacnik(T, z):
	# sloupek s cedulí a jizdnim radem u kraje silnice
	var p = W.na_trase(T, z)
	var a = W.na_trase(T, z + 2.0) - W.na_trase(T, z - 2.0)
	var d = Vector2(a.x, a.z).normalized()
	var q = Vector2(p.x, p.z) + Vector2(-d.y, d.x) * 3.1
	var u = Node3D.new()
	u.transform = Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y)), Vector3(q.x, H.mesto.zem(q.x, q.y), q.y))
	bus["u"].add_child(u)
	H.mesto.kvadr(Vector3(0, 1.35, 0), Vector3(0.09, 2.7, 0.09), H._barva(Color(0.4, 0.42, 0.45)), false, 0.0, u)
	H.mesto.kvadr(Vector3(0, 2.45, 0), Vector3(1.5, 0.95, 0.06), H._barva(Color(0.95, 0.55, 0.05)), false, 0.0, u)
	H.mesto.kvadr(Vector3(0, 0.08, 0), Vector3(0.5, 0.16, 0.5), H._barva(Color(0.5, 0.5, 0.5)), false, 0.0, u)
	var s = "NB  NÁHRADNÍ AUTOBUS\n%s\nza zavřený úsek\n%s" % [T["jmena"][z], U[vyl][4]]
	for r in [0.0, PI]:
		var l = H.mesto._lab(u, s, Vector3(0, 2.45, 0.04 if r == 0.0 else -0.04), r, 0.17, Color(0.08, 0.06, 0.04))
		l.outline_size = 0
		l.pixel_size = minf(l.pixel_size, 1.4 / ThemeDB.fallback_font.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
		l.visibility_range_end = 70.0
	var cs = CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	cs.shape.size = Vector3(0.2, 2.7, 0.2)
	cs.position = u.position + Vector3(0, 1.35, 0)
	bus["telo"].add_child(cs)

# ------------------------------------------------------------ VLECKA: vlak odvazi nova auta z tovarny
# osa vlecky od vyhybky k zarazedlu (stred modelu vlecky je v (-61, 355))
const OSA = [[251, -21], [250.85, -16], [250.4, -12], [249.95, -8], [249.1, -4], [248.15, 0], [245.7, 8], [244.75, 12], [243.9, 16], [243.4, 20], [243.05, 24], [242.9, 28], [242.8, 32], [242.35, 36], [241.5, 40], [240.1, 44], [238.1, 48], [235.5, 52], [232.0, 56], [227.0, 60], [219.0, 64], [212.0, 65.9], [206.0, 66.75], [200, 66.9], [135.5, 66.9]]
const JIZDY = [480.0, 840.0]  # kdy prijizdi pro auta
const AUT = 12
const ROZ = [0.0, 27.4, 47.0] # jak daleko za sebou jsou stredy: vagon, vagon, lokomotiva
var cara = PackedVector2Array()
var sypka = 0.0              # kde na care stoji prvni vagon pri nakladani
var nv : Variant = null       # {stav, s, v, u: [vozy], n: nalozeno, auto, jizda}
var hotovo = {}

func _osa_priprav():
	var L = []
	var s = W.nej_k(0, Vector2(190, 334))
	for i in range(620, 0, -1):
		L.append(W.kbod(0, s - i))
	for q in OSA:
		L.append(Vector2(q[0] - 61.0, q[1] + 355.0))
	L = W.rovnomerne(L, 1.0, false)
	for k in range(3):
		for i in range(1, L.size() - 1):
			L[i] = (L[i - 1] + L[i] * 2.0 + L[i + 1]) * 0.25
	cara = PackedVector2Array(L)
	sypka = float(W._nej2(L, Vector2(87.7, 421.9)))

func _na_care(s):
	var i = clampi(int(s), 0, cara.size() - 2)
	return cara[i].lerp(cara[i + 1], clampf(s - i, 0.0, 1.0))

var tr_t = 0.0
func _volna_trat():
	# hlavni kolej musi byt volna, nez po ni nakladni vlak popojede k vyhybce a zpatky
	# (podiva se minutu dopredu do jizdniho radu)
	if W.cas_r < tr_t:
		return false
	tr_t = W.cas_r + 1.0
	var c0 = W.cas
	var volno = true
	for v in W.vlaky:
		if not v["k"] in [0, 3] or v.get("skr", false):
			continue
		var s0 = v["s"]
		for dt in range(0, 61, 5):
			if dt > 0:
				W.cas = c0 + dt
				v["s"] = W.plan(v["i"])[0]
			for q in [-v["pul"], 0.0, v["pul"]]:
				var b = W.poloha(v, q)
				if b.x < 60.0 or b.y > 420.0:
					continue
				for i in range(0, cara.size(), 6):
					if cara[i].distance_squared_to(b) < 16.0:
						volno = false
						break
			if not volno:
				break
		W.cas = c0
		v["s"] = s0
		if not volno:
			return false
	return vyl != "A" and vyl != "F" and stav["A"] == 3

func _novy(s, st, i):
	nv = {"stav": st, "s": s, "v": 0.0, "u": [], "n": 0, "auto": null, "jizda": i, "t": 3.0, "auta": []}
	for q in [["autovuz", 13.6, 9.6], ["autovuz", 13.6, 9.6], ["broucek", 4.9, 2.25]]:
		var b = AnimatableBody3D.new()
		b.sync_to_physics = false
		b.collision_layer = 4 | 2
		b.collision_mask = 0
		var cs = CollisionShape3D.new()
		cs.shape = BoxShape3D.new()
		cs.shape.size = Vector3(q[1] * 2.0, 3.3, 2.8)
		cs.position.y = 2.05
		b.add_child(cs)
		var u = load("res://models/z/%s.scn" % q[0]).instantiate()
		for mi in u.find_children("*", "MeshInstance3D", true, false):
			mi.visibility_range_end = 330.0
			for k in range(mi.mesh.get_surface_count()):
				if mi.mesh.surface_get_name(k) == "b":
					mi.set_surface_override_material(k, H.stavby._barevny())
		b.add_child(u)
		add_child(b)
		b.set_meta("pul", q[2])
		nv["u"].append(b)
	_poloz()

func _poloz():
	for j in range(3):
		var b = nv["u"][j]
		var p1 = _na_care(nv["s"] - ROZ[j] - b.get_meta("pul"))
		var p2 = _na_care(nv["s"] - ROZ[j] + b.get_meta("pul"))
		var d = (p1 - p2).normalized()
		var c = (p1 + p2) * 0.5
		b.global_transform = Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(c.x, W.TEMENO, c.y))

func _misto(i):
	# kam patri i-te auto: nejdriv dolu, pak nahoru; dal od rampy driv. Vraci [vagon, x ve voze, vyska]
	var v = 1 - (i % 6) / 3
	return [v, [6.6, 0.4, -5.8][i % 3], 1.23 if i < 6 else 3.2]

func _auto_model(i):
	var a = W._npc_novy(["auto", "zetax", "lux", "lux2", "lux2000", "lux"][i % 6], [Color(0.75, 0.12, 0.1), Color(0.9, 0.88, 0.8), Color(0.12, 0.3, 0.62), Color(0.2, 0.45, 0.25), Color(0.72, 0.74, 0.78), Color(0.95, 0.6, 0.1)][(i * 5 + int(W.den)) % 6], true)
	var n = Node3D.new()
	var mo = a["m"]
	mo.reparent(n, false)
	a["b"].queue_free()
	add_child(n)
	for mi in n.find_children("*", "GeometryInstance3D", true, false):
		mi.visibility_range_end = 220.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n

func _na_vagon(i):
	var q = _misto(i)
	var n = _auto_model(i)
	n.reparent(nv["u"][q[0]], false)
	n.transform = Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(q[1], q[2], 0))
	nv["auta"].append(n)

func _konec_nakladu():
	if nv["auto"] != null:
		nv["auto"]["n"].queue_free()
	for b in nv["u"]:
		b.queue_free()
	hotovo[nv["jizda"]] = W.den
	nv = null
	_navest(false)

func _navest(bila):
	if H.stavby.model.has("vlecka"):
		var u = H.stavby.model["vlecka"]["u"]
		for q in [["Navestidlo_vlecka_bila", bila], ["Navestidlo_vlecka_cervena", not bila]]:
			var n = u.find_child(q[0], true, false)
			if n != null:
				n.visible = q[1]

func _vlecka(d):
	if H.stavby.den() < 38.0 or H.stavby.stav.get("vlecka", 0) < 37 or stav["A"] < 3 or H.hrac == null:
		if nv != null:
			_konec_nakladu()
		return
	if cara.is_empty():
		_osa_priprav()
	var ja = H.mesto._kde()
	if nv == null:
		for i in range(JIZDY.size()):
			var e = W.cas - JIZDY[i]
			if e < 0.0 or e > 260.0 or hotovo.get(i, -1) == W.den:
				continue
			if e > 60.0 and ja.distance_to(Vector3(100, 0, 400)) > 190.0:      # uz davno prijel, stoji a naklada se
				_novy(sypka, "naklada", i)
				for j in range(clampi(int((e - 40.0) / 14.0), 0, AUT)):
					_na_vagon(j)
				nv["n"] = nv["auta"].size()
			elif _volna_trat():
				var s = 60.0 if ja.distance_to(Vector3(190, 0, 60)) > 170.0 else 400.0
				var p = _na_care(s)
				if ja.distance_to(Vector3(p.x, 0, p.y)) > 130.0:
					_novy(s, "prijizdi", i)
					_navest(true)
					H.zvuk3("dvere", nv["u"][2].global_position)
			return
		return
	if nv["stav"] == "prijizdi":
		var zb = sypka - nv["s"]
		var vm = 14.0 if zb > 190.0 else 5.0
		nv["v"] = minf(move_toward(nv["v"], vm, 0.9 * d), sqrt(maxf(0.0, 1.0 * zb)) + 0.02)
		nv["s"] = minf(sypka, nv["s"] + nv["v"] * d)
		_poloz()
		if zb < 0.05:
			nv["stav"] = "naklada"
			nv["t"] = 6.0
			_navest(false)
	elif nv["stav"] == "naklada":
		_nakladej(d)
	else:
		var ven = sypka - nv["s"]
		nv["v"] = move_toward(nv["v"], 5.0 if ven < 160.0 else 14.0, 0.7 * d)
		nv["s"] -= nv["v"] * d
		_poloz()
		if nv["s"] < 60.0 or nv["s"] < 420.0 and ja.distance_to(nv["u"][0].global_position) > 230.0:
			_konec_nakladu()

func _nakladej(d):
	var ja = H.mesto._kde()
	if nv["auto"] == null:
		nv["t"] -= d
		if nv["t"] > 0.0:
			return
		if nv["n"] >= AUT:
			if W.cas - JIZDY[nv["jizda"]] > 150.0 and _volna_trat():
				nv["stav"] = "odjizdi"
				nv["v"] = 0.0
				_navest(true)
				if ja.distance_to(nv["u"][0].global_position) < 90.0:
					H.zprava("Vlak s novými auty odjíždí z továrny.", 4.0)
			return
		if ja.distance_to(Vector3(90, 0, 420)) > 240.0:      # nikdo nekouka
			_na_vagon(nv["n"])
			nv["n"] += 1
			nv["t"] = 12.0
			return
		var q = _misto(nv["n"])
		var cil = nv["u"][q[0]].global_transform * Vector3(q[1], q[2], 0)
		var P = [Vector3(52.7, 0.05, 405), Vector3(52.7, 0.05, 415), Vector3(53.3, 0.07, 419.2), Vector3(55.4, 0.07, 421.5), Vector3(58.5, 0.07, 421.9), Vector3(60.0, 0.1, 421.9), Vector3(72.4, q[2] + 0.1, 421.9), cil]
		nv["auto"] = {"n": _auto_model(nv["n"]), "P": P, "s": 0.0, "v": 0.0}
	var a = nv["auto"]
	var dl = 0.0
	for i in range(a["P"].size() - 1):
		dl += a["P"][i].distance_to(a["P"][i + 1])
	# rampa se zvedne driv, nez na ni auto vjede; pred hracem auto zastavi
	var ram = null
	if H.stavby.model.has("vlecka"):
		ram = H.stavby.model["vlecka"]["u"].find_child("Rampa_most", true, false)
	var uhel = deg_to_rad(9.0) if nv["n"] >= 6 else 0.0
	var hot = true
	if ram != null:
		ram.rotation.z = move_toward(ram.rotation.z, uhel, 0.08 * d)
		hot = absf(ram.rotation.z - uhel) < 0.01
	var p = _po(a["P"], a["s"])
	var pr = _po(a["P"], a["s"] + 4.5)
	var stuj = not hot and a["s"] > 12.0 and a["s"] < 24.0 or H.v_aute == null and pr.distance_to(ja) < 3.2 or H.v_aute != null and pr.distance_to(ja) < 5.0
	if a["s"] < 8.0 and H.stavby.model.has("nova_tovarna"):
		for q in H.stavby.model["nova_tovarna"].get("brana", []):
			if q[0].name == "Brana_vlecka" and q[1] < 0.95:
				stuj = stuj or a["s"] > 3.0
	a["v"] = move_toward(a["v"], 0.0 if stuj else minf(4.8, sqrt(maxf(0.03, 2.4 * (dl - a["s"])))), (6.0 if stuj else 2.0) * d)
	a["s"] += a["v"] * d
	p = _po(a["P"], a["s"])
	var w = _po(a["P"], a["s"] + 1.3) - _po(a["P"], a["s"] - 1.3)
	if w.length() > 0.2:
		a["n"].global_transform = Transform3D(Basis.looking_at(w.normalized(), Vector3.UP), p)
	if a["s"] >= dl - 0.06:
		a["n"].queue_free()
		_na_vagon(nv["n"])
		nv["n"] += 1
		nv["auto"] = null
		nv["t"] = 2.0

func _po(P, s):
	if s <= 0.0:
		return P[0] + (P[0] - P[1]).normalized() * -s
	for i in range(P.size() - 1):
		var l = P[i].distance_to(P[i + 1])
		if s <= l:
			return P[i].lerp(P[i + 1], s / l)
		s -= l
	return P[-1] + (P[-1] - P[-2]).normalized() * s

func u_brany(g):
	return nv != null and nv["auto"] != null and nv["auto"]["n"].global_position.distance_to(g) < 13.0
