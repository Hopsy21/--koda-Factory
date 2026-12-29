extends Node3D
# STARE MESTO (hrbolata kocici dlazba, radnice, domy) a TROLEJBUSOVE PARKOVISTE
var H = null
var u = null

const P_X = [39.0, 44.5, 50.0, 55.5, 61.0, 66.5, 72.0, 77.5]     # stani na parkovisti

func kocky(p):
	# jsem na dlazbe Stareho Mesta?
	return p.x > -81.0 and p.x < 81.0 and p.z > 155.0 and p.z < 211.0 and p.y < 1.5

func _k(p, v, c, pev = false, rx = 0.0):
	return H.vlaky._kv(u, p, v, c if c is Material else H._barva(c), pev, rx)

const DOMOV = Vector3(54.5, 0, 92.4)       # vchod do panelaku, kde bydlim
const NAD = Vector3(-119, 0, 113)      # stred autobusoveho nadrazi

const OBCH = Vector3(76, 0, 81)         # samoobsluha mezi domovem a silnici
const PULT = Vector3(80, 0, 83.2)      # misto pred pokladnou
const STANI25 = Vector3(-114, 0, 93)   # stani meho trolejbusu na autobusovem nadrazi

func na_parkovisti(p):
	return H.mesto.na_odpocivadle(p) or H.stavby.na_parkovisti(p) or p.x > -136 and p.x < -103 and p.z > 86 and p.z < 131 or p.x > 24 and p.x < 88 and p.z > (-46 if p.x > 30.0 else -48) and p.z < -20

# ------------------------------------------------------------ OBCHOD A BATOH
const ZBOZI = {
	"rohlik": ["Rohlík se sýrem", 35, 60.0], "kava": ["Káva s sebou", 45, 90.0], "limo": ["Limonáda", 30, 45.0], "klobasa": ["Klobása s hořčicí", 75, 120.0],
	"kanystr": ["Kanystr benzínu\n+25 % do nádrže", 250, 0.0], "sada": ["Opravná sada\n+50 % stavu dílů", 1200, 0.0],
	"kostky": ["Plyšové kostky\ndo kabiny", 350, 0.0], "strom": ["Voňavý stromeček\ndo kabiny", 120, 0.0]}
var batoh = {}
var sila = 0.0               # po jidle se chodi rychleji
var dvere = []

func nakup(_s = 0):
	var R = []
	for k in ZBOZI:
		var c = ZBOZI[k][1]
		R.append(["%s\n%d Kč" % [ZBOZI[k][0].replace("\n", " "), c], kup.bind(k), Color(0.1, 0.36, 0.2, 0.95) if c <= H.mesto.penize else Color(0.25, 0.25, 0.25, 0.95)])
	H.hud.seznam("POTRAVINY U SÍDLIŠTĚ   Máš %d Kč" % H.mesto.penize, R, ["BATOH", batoh_ukaz])

func kup(k):
	if ZBOZI[k][1] > H.mesto.penize:
		H.zprava("Na to nemáš dost peněz. Svez pár cestujících.")
		return
	H.mesto.penize -= ZBOZI[k][1]
	batoh[k] = batoh.get(k, 0) + 1
	H.zvuk3("kasa", H.hrac.global_position)
	H.uloz()
	nakup()

func batoh_ukaz(_s = 0):
	var R = []
	for k in batoh:
		R.append(["%s   %d×" % [ZBOZI[k][0].replace("\n", " "), batoh[k]], pouzij.bind(k), Color(0.12, 0.2, 0.24, 0.95)])
	H.hud.seznam("BATOH: ťukni a použiješ" if not R.is_empty() else "BATOH JE PRÁZDNÝ. Nakoupit můžeš v obchodě u sídliště.", R)

func pouzij(k):
	var v = null
	var bd = 9.0
	for t in H.vozy:
		var d = H.vozy[t].global_position.distance_to(H.hrac.global_position)
		if d < bd:
			bd = d
			v = H.vozy[t]
	var s = ""
	if ZBOZI[k][2] > 0.0:
		sila = maxf(sila, 0.0) + ZBOZI[k][2]
		s = "Mňam! Chvíli budeš chodit rychleji."
	elif v == null:
		H.zprava("Dojdi s tím ke svému vozu.")
		return
	elif k == "kanystr":
		if v.druh == "trolejbus":
			H.zprava("Trolejbus jezdí na proud, benzín nepotřebuje.")
			return
		v.palivo = minf(100.0, v.palivo + 25.0)
		s = "Dolito, v nádrži je %d %%." % int(v.palivo)
	elif k == "sada":
		for id in v.dily:
			if v.dily[id]["je"]:
				v.dily[id]["zdravi"] = minf(v.dily[id]["max"], v.dily[id]["zdravi"] + v.dily[id]["max"] * 0.5)
		s = "Opraveno: " + v.T["jm"]
	else:
		if k in v.ozdoby:
			H.zprava("Tohle už v kabině visí.")
			return
		v.ozdoby.append(k)
		v.ozdob()
		s = "Zavěšeno do kabiny."
	batoh[k] -= 1
	if batoh[k] <= 0:
		batoh.erase(k)
	H.hud.sez_zavri()
	H.zprava(s)
	H.uloz()

func _obchod():
	var o = OBCH
	var zed = Color(0.93, 0.9, 0.82)
	var ok = H.vlaky._okno_mat()
	H._plocha(o.x - 7, o.z - 5, o.x + 7, o.z + 5, 0.012, H._mat("zem_beton", 0.5, Color(1.0, 0.97, 0.9)))
	H._plocha(o.x - 9, o.z + 5, o.x + 9, o.z + 13, 0.004, H._mat("zem_beton", 0.4))
	_k(o + Vector3(0, 1.7, -5), Vector3(14, 3.4, 0.2), zed, true)
	for s in [-1, 1]:
		_k(o + Vector3(7 * s, 1.7, 0), Vector3(0.2, 3.4, 10.2), zed, true)
		_k(o + Vector3(4.0 * s, 0.3, 5), Vector3(5.8, 0.6, 0.2), Color(0.7, 0.2, 0.12), true)
		H._zed(o.x + 4.0 * s - 2.9, o.z + 4.9, o.x + 4.0 * s + 2.9, o.z + 5.1, 3.0)
		_k(o + Vector3(1.15 * s, 1.35, 5), Vector3(0.12, 2.7, 0.24), Color(0.3, 0.32, 0.35))
		_k(o + Vector3(6.8 * s, 1.35, 5), Vector3(0.3, 2.7, 0.24), zed)
	_k(o + Vector3(0, 3.05, 5), Vector3(14.2, 0.75, 0.24), Color(0.7, 0.2, 0.12))
	_k(o + Vector3(0, 3.5, 0), Vector3(14.8, 0.22, 11.2), Color(0.35, 0.35, 0.37))
	_k(o + Vector3(0, 3.36, 0), Vector3(13.8, 0.06, 9.8), Color(0.95, 0.95, 0.93))
	_cedule("POTRAVINY", o + Vector3(0, 3.06, 5.18), 0.0, 6.0, 0.62, Color(0.6, 0.12, 0.08), 160.0)
	_cedule("OTEVŘENO NONSTOP", o + Vector3(4.2, 1.9, 5.08), 0.0, 1.8, 0.3, Color(0.1, 0.4, 0.2), 40.0)
	# regaly se zbozim
	var r = RandomNumberGenerator.new()
	r.seed = 9
	for g in [[-4.6, -4.3, 4.4], [0.4, -4.3, 4.4], [-4.0, -1.2, 5.0], [-4.0, 1.4, 5.0]]:
		_k(o + Vector3(g[0], 0.95, g[1]), Vector3(g[2], 1.9, 0.06), Color(0.8, 0.8, 0.78))
		H._zed(o.x + g[0] - g[2] * 0.5, o.z + g[1] - 0.4, o.x + g[0] + g[2] * 0.5, o.z + g[1] + 0.4, 1.9)
		for y in [0.2, 0.75, 1.3]:
			_k(o + Vector3(g[0], y, g[1]), Vector3(g[2], 0.05, 0.75), Color(0.85, 0.85, 0.83))
			for s in [-1, 1]:
				var x = -g[2] * 0.5 + 0.2
				while x < g[2] * 0.5 - 0.15:
					var b = [Color(0.8, 0.2, 0.15), Color(0.95, 0.75, 0.2), Color(0.2, 0.5, 0.75), Color(0.3, 0.6, 0.3), Color(0.9, 0.88, 0.82), Color(0.6, 0.35, 0.2)][r.randi() % 6]
					var h = r.randf_range(0.18, 0.4)
					var w = r.randf_range(0.14, 0.26)
					_k(o + Vector3(g[0] + x, y + 0.025 + h * 0.5, g[1] + 0.2 * s), Vector3(w, h, 0.26), b)
					x += w + 0.03
	# pokladna
	_k(o + Vector3(4.6, 0.5, 0.6), Vector3(3.4, 1.0, 0.8), Color(0.55, 0.38, 0.22), true)
	_k(o + Vector3(4.6, 1.02, 0.6), Vector3(3.5, 0.06, 0.9), Color(0.2, 0.2, 0.22))
	_k(o + Vector3(5.4, 1.2, 0.55), Vector3(0.4, 0.32, 0.36), Color(0.12, 0.13, 0.15))
	_cedule("POKLADNA", o + Vector3(4.6, 2.5, 0.6), 0.0, 1.8, 0.4, Color(0.1, 0.26, 0.5), 40.0)
	var c = load("res://models/clovek_1.glb").instantiate()
	c.position = o + Vector3(4.6, 0.0, -0.4)
	c.rotation.y = -PI * 0.5
	add_child(c)
	# sklo (zvlast kvuli pruhlednosti) a posuvne dvere
	var sm = StandardMaterial3D.new()
	sm.albedo_color = Color(0.75, 0.88, 0.92, 0.22)
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.roughness = 0.1
	for q in [[-4.0, 5.5], [4.0, 5.5], [-0.55, 1.08], [0.55, 1.08]]:
		var m = MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = Vector3(q[1], 2.1 if q[1] > 2 else 2.65, 0.05)
		m.material_override = sm
		m.position = o + Vector3(q[0], 1.65 if q[1] > 2 else 1.34, 5.0 if q[1] > 2 else 4.94)
		add_child(m)
		if q[1] < 2:
			dvere.append([m, m.position.x, signf(q[0])])
	var sv = OmniLight3D.new()
	sv.position = o + Vector3(0, 2.9, 0.5)
	sv.omni_range = 9.5
	sv.light_energy = 0.7
	sv.light_color = Color(1, 0.96, 0.88)
	sv.distance_fade_enabled = true
	sv.distance_fade_begin = 45.0
	sv.distance_fade_length = 10.0
	add_child(sv)

func _obchod_krok(delta):
	if sila > 0.0:
		sila -= delta
	if H == null or H.hrac == null or dvere.is_empty():
		return
	var a = 1.0 if H.v_aute == null and H.hrac.global_position.distance_to(OBCH + Vector3(0, 0, 5)) < 3.2 else 0.0
	for d in dvere:
		d[0].position.x = move_toward(d[0].position.x, d[1] + d[2] * a * 1.05, delta * 2.6)

func spat():
	# prespi se doma do budiku; vlaky i dalsi provoz jedou podle hodin dal
	var W = H.vlaky
	if W.cas > H.tel.budik:
		W.den += 1
	W.cas = H.tel.budik
	W.skok_casu()
	H.noc = 3
	H._doba()
	W.nebe_t = 0.0
	H.sml.rano()
	if H.sml.v_byte():
		H.uloz()
		H.zprava(("Dobré ráno, je %s a dnes máš VOLNO. Celé město máš za rohem." if H.tel.volno(W.den) else "Dobré ráno, je %s. Bydlíš ve městě, žádné dojíždění: do práce je to kousek.") % W.cas_text(), 7.0)
		return
	H.uloz()
	H.zprava(("Dobré ráno, je %s a dnes máš VOLNO." if H.tel.volno(W.den) else "Dobré ráno, je %s. V 3:50 ti jede 809 do Kamenice a odtud v 5:00 linka 94 k vozovně.") % W.cas_text(), 7.0)

func postav():
	u = Node3D.new()
	add_child(u)
	_dlazba()
	var F = [Color(0.93, 0.8, 0.52), Color(0.86, 0.56, 0.44), Color(0.72, 0.8, 0.66), Color(0.93, 0.9, 0.8), Color(0.68, 0.77, 0.86), Color(0.9, 0.7, 0.68), Color(0.8, 0.68, 0.5)]
	var i = 0
	for r in [[164.0, -1.0], [177.0, 1.0], [190.5, 1.0]]:
		for x in [-57.0, -47.6, -38.2, -28.8, 48.5, 57.9]:
			_dum(x, r[0], 9.2, 8.0, [6.6, 7.6, 9.6][(i * 5) % 3], F[(i * 3) % 7], r[1], i)
			i += 1
	_radnice(Vector3(4, 0, 188))
	_namesti()
	H.vlaky._sluc(u)
	u = Node3D.new()
	add_child(u)
	_parkoviste()
	H.vlaky._sluc(u)
	u = Node3D.new()
	add_child(u)
	H.stavby.skupina("obchod", [self], func():
		u = Node3D.new()
		add_child(u)
		_obchod()
		H.vlaky._sluc(u))
	u = Node3D.new()
	add_child(u)
	_krizovatky()
	H.stavby.skupina("nadrazi", [self], func():
		u = Node3D.new()
		add_child(u)
		_bus_nadrazi()
		H.vlaky._sluc(u))

func _dlazba():
	var koc = H._mat("zem_kocky", 0.5)
	var sv = H._mat("zem_kocky", 0.5, Color(1.0, 0.93, 0.84))
	var ob = H._mat("zem_beton", 0.5, Color(0.86, 0.82, 0.76))
	var P = func(o): return H._okruh(o, 2.0, H.CT4)
	var sil = func(q): return q.y < 154.9
	var cho = func(q): return q.y < 156.7
	H._pas(P, -4.7, 4.7, -0.012, koc, true, 0, sil)
	H._pas(P, -6.6, -4.66, 0.0, ob, true, 0, cho)
	H._pas(P, 4.66, 6.6, 0.0, ob, true, 0, cho)
	for o in [-4.9, 4.7]:
		H._pas(P, o - 0.12, o + 0.32, 0.012, H._barva(Color(0.55, 0.53, 0.5)), true, 0, cho)
	H._plocha(-63.5, 156.6, 63.5, 197.4, -0.016, sv)
	H._plocha(-68.4, 163.0, 68.4, 191.0, -0.017, sv)

func _dum(x, z, w, d, h, c, ce, i):
	# mestansky dum: podlazi oken, rimsa, sedlova strecha a u kazdeho druheho barokni stit
	var ra = Color(0.96, 0.94, 0.88)
	var ok = H.vlaky._okno_mat()
	var st = Color(0.6, 0.25, 0.15) if i % 3 != 1 else Color(0.5, 0.2, 0.13)
	_k(Vector3(x, h * 0.5, z), Vector3(w, h, d), c, true)
	_k(Vector3(x, 0.35, z), Vector3(w + 0.06, 0.7, d + 0.14), Color(0.5, 0.48, 0.45))
	_k(Vector3(x, h, z), Vector3(w + 0.1, 0.3, d + 0.6), ra)
	_k(Vector3(x, 3.2, z), Vector3(w + 0.02, 0.16, d + 0.2), ra)
	for s in [-1.0, 1.0]:
		_k(Vector3(x, h + 1.35, z + s * d * 0.262), Vector3(w + 0.05, 0.16, d * 0.68), st, false, s * 0.6)
		for y in range(int((h - 0.8) / 3.0)):
			for k in range(3):
				var px = x - w * 0.31 + k * w * 0.31
				if y == 0 and k == i % 3:
					_k(Vector3(px, 1.35, z + s * d * 0.5), Vector3(1.5, 2.7, 0.24), ra)
					_k(Vector3(px, 1.25, z + s * d * 0.5), Vector3(1.15, 2.4, 0.3), Color(0.36, 0.22, 0.12))
					continue
				var py = 1.75 + y * 3.0
				_k(Vector3(px, py, z + s * d * 0.5), Vector3(1.35, 1.75, 0.16), ra)
				_k(Vector3(px, py, z + s * d * 0.5), Vector3(1.05, 1.45, 0.22), ok)
				_k(Vector3(px, py, z + s * d * 0.5), Vector3(0.07, 1.45, 0.26), ra)
				if y > 0:
					_k(Vector3(px, py - 0.95, z + s * (d * 0.5 + 0.15)), Vector3(1.2, 0.14, 0.22), [Color(0.8, 0.15, 0.15), Color(0.9, 0.55, 0.65), Color(0.9, 0.75, 0.2)][(i + k) % 3])
	for s in [-1.0, 1.0]:        # stitove zdi
		for k in range(4):
			_k(Vector3(x + s * (w * 0.5 - 0.12), h + 0.35 + k * 0.6, z), Vector3(0.22, 0.6, d * (0.84 - k * 0.23)), c)
	if i % 2 == 0:
		for k in range(4):
			_k(Vector3(x, h + 0.45 + k * 0.75, z + ce * d * 0.5), Vector3(w * [0.9, 0.7, 0.48, 0.24][k], 0.76, 0.3), c)
			_k(Vector3(x, h + 0.84 + k * 0.75, z + ce * d * 0.5), Vector3(w * [0.94, 0.74, 0.52, 0.28][k], 0.1, 0.4), ra)
		_k(Vector3(x, h + 1.0, z + ce * d * 0.5), Vector3(0.9, 1.0, 0.36), ok)
	_k(Vector3(x + w * 0.25, h + 2.7, z - ce * 0.9), Vector3(0.6, 1.5, 0.6), Color(0.55, 0.3, 0.22))

func _radnice(p):
	var c = Color(0.9, 0.84, 0.68)
	var ra = Color(0.97, 0.95, 0.9)
	var st = Color(0.33, 0.5, 0.42)
	var ok = H.vlaky._okno_mat()
	_k(p + Vector3(0, 5, 1.5), Vector3(18, 10, 9), c, true)
	_k(p + Vector3(0, 0.4, 1.5), Vector3(18.2, 0.8, 9.2), Color(0.5, 0.48, 0.45))
	_k(p + Vector3(0, 10.1, 1.5), Vector3(18.8, 0.4, 9.8), ra)
	for s in [-1.0, 1.0]:
		_k(p + Vector3(0, 11.8, 1.5 + s * 2.5), Vector3(18.4, 0.18, 6.4), Color(0.55, 0.22, 0.14), false, s * 0.62)
		for x in [-7.6, -5.4, 5.4, 7.6]:
			for y in [2.2, 5.4, 8.3]:
				_k(p + Vector3(x, y, 1.5 + s * 4.5), Vector3(1.6, 2.1, 0.2), ra)
				_k(p + Vector3(x, y, 1.5 + s * 4.5), Vector3(1.2, 1.75, 0.28), ok)
		for k in range(5):
			_k(p + Vector3(s * 8.9, 10.5 + k * 0.62, 1.5), Vector3(0.24, 0.64, 7.6 - k * 1.6), c)
	# vez s hodinami
	_k(p + Vector3(0, 9.5, -3.6), Vector3(5, 19, 5), c, true)
	for y in [3.6, 10.2, 14.2, 19.0]:
		_k(p + Vector3(0, y, -3.6), Vector3(5.5, 0.35, 5.5), ra)
	_k(p + Vector3(0, 1.5, -6.1), Vector3(2.2, 3.0, 0.3), Color(0.33, 0.2, 0.11))
	_k(p + Vector3(0, 6.8, -6.1), Vector3(1.6, 2.6, 0.24), ok)
	_k(p + Vector3(0, 17, -3.6), Vector3(1.4, 2.2, 5.1), Color(0.12, 0.11, 0.1))
	_k(p + Vector3(0, 17, -3.6), Vector3(5.1, 2.2, 1.4), Color(0.12, 0.11, 0.1))
	for k in range(7):
		_k(p + Vector3(0, 19.6 + k * 0.95, -3.6), Vector3(5.2 - k * 0.74, 0.96, 5.2 - k * 0.74), st)
	_k(p + Vector3(0, 27.4, -3.6), Vector3(0.14, 2.6, 0.14), Color(0.85, 0.68, 0.2))
	for q in [[Vector3(0, 12.2, -6.12), PI, 0.0], [Vector3(-2.52, 12.2, -3.6), -PI * 0.5, 0.0], [Vector3(2.52, 12.2, -3.6), PI * 0.5, 0.0]]:
		var l = H.mesto._lab(self, "", p + q[0] + Basis(Vector3.UP, q[1]) * Vector3(0, 0, 0.16), q[1], 1.0, Color(0.1, 0.08, 0.06))
		l.visibility_range_end = 160.0
		hodiny.append(l)
		_k(p + q[0], Vector3(3.0, 1.7, 0.2) if absf(q[0].x) < 1.0 else Vector3(0.2, 1.7, 3.0), ra)
	var n = H.mesto._lab(self, "RADNICE", p + Vector3(0, 4.3, -6.16), PI, 0.55, Color(0.2, 0.13, 0.08))
	n.visibility_range_end = 90.0

var hodiny = []
var ht = 0.0

func _process(delta):
	_obchod_krok(delta)
	ht -= delta
	if ht <= 0.0:
		ht = 1.0
		for l in hodiny:
			l.text = H.vlaky.cas_text()

func _namesti():
	var kam = Color(0.64, 0.61, 0.56)
	var dr = Color(0.5, 0.33, 0.18)
	var kov = Color(0.16, 0.2, 0.18)
	# kasna
	for i in range(8):
		var a = TAU * i / 8.0
		H.mesto.kvadr(Vector3(4 + cos(a) * 2.9, 0.4, 170 + sin(a) * 2.9), Vector3(0.4, 0.8, 2.5), H._barva(kam), true, -a, u)
	_k(Vector3(4, 0.35, 170), Vector3(4.6, 0.1, 4.6), Color(0.25, 0.5, 0.65))
	_k(Vector3(4, 1.3, 170), Vector3(0.8, 2.6, 0.8), kam, true)
	_k(Vector3(4, 2.6, 170), Vector3(1.8, 0.2, 1.8), kam)
	_k(Vector3(4, 3.2, 170), Vector3(0.4, 1.1, 0.4), Color(0.4, 0.55, 0.48))
	# sloup se sochou
	for k in range(3):
		_k(Vector3(-13, 0.2 + k * 0.4, 171), Vector3(4.2 - k, 0.4, 4.2 - k), kam, true)
	_k(Vector3(-13, 4.2, 171), Vector3(0.7, 6.0, 0.7), kam)
	_k(Vector3(-13, 7.4, 171), Vector3(1.2, 0.4, 1.2), kam)
	_k(Vector3(-13, 8.4, 171), Vector3(0.5, 1.6, 0.4), Color(0.85, 0.68, 0.2))
	for q in [Vector2(-18, 163), Vector2(-6, 163), Vector2(20, 163), Vector2(29, 172), Vector2(-20, 180), Vector2(20, 180), Vector2(29, 190)]:
		_k(Vector3(q.x, 1.8, q.y), Vector3(0.14, 3.6, 0.14), kov, true)      # lucerny
		_k(Vector3(q.x, 3.75, q.y), Vector3(0.42, 0.5, 0.42), H.vlaky.lampa_m)
		_k(Vector3(q.x, 4.08, q.y), Vector3(0.56, 0.12, 0.56), kov)
		_k(Vector3(q.x + 1.6, 0.45, q.y), Vector3(1.8, 0.08, 0.5), dr, true)  # lavicky
		_k(Vector3(q.x + 1.6, 0.8, q.y + 0.25), Vector3(1.8, 0.36, 0.06), dr)
		_k(Vector3(q.x + 1.6, 0.2, q.y), Vector3(1.4, 0.4, 0.1), kov)
	for i in range(4):           # trhove stanky
		var x = -17.0 + i * 4.4 + (10.0 if i > 1 else 0.0)
		_k(Vector3(x, 0.5, 176.5), Vector3(2.8, 1.0, 1.1), dr, true)
		for s in [-1.3, 1.3]:
			_k(Vector3(x + s, 1.2, 176.5), Vector3(0.08, 2.4, 0.08), dr)
		for k in range(6):
			_k(Vector3(x - 1.3 + k * 0.52, 2.4, 176.5), Vector3(0.52, 0.09, 2.0), [Color(0.7, 0.12, 0.12), Color(0.12, 0.35, 0.6), Color(0.15, 0.45, 0.22), Color(0.85, 0.6, 0.1)][i] if k % 2 == 0 else Color(0.95, 0.94, 0.9))

func _parkoviste():
	var asf = H._mat("zem_asfalt", 0.25)
	var bila = H._barva(Color(0.92, 0.92, 0.9))
	var kov = Color(0.45, 0.48, 0.5)
	H._plocha(23.0, -48, 28.5, -17.3, -0.012, asf)
	H._plocha(23.0, -54, 30.9, -48, -0.012, asf)
	H._plocha(28.5, -48, 83, -10, -0.012, asf)
	H._plocha(82.9, -22.5, 99.8, -11.5, 0.002, asf)
	for i in range(-2, P_X.size() + 1):
		H._plocha(36.2 + i * 5.5, -46, 36.36 + i * 5.5, -25, 0.002, bila)
	H._plocha(25.2, -46.1, 80.4, -45.9, 0.002, bila)
	for i in range(14):
		H._plocha(38 + i * 4.2, -17.07, 40 + i * 4.2, -16.93, 0.004, bila)
	# brany nad stanimi nesou troleje
	for z in [-45.0, -25.5]:
		_k(Vector3(52.75, 6.1, z), Vector3(57.0, 0.16, 0.16), kov)
		for x in [24.4, 81.1]:
			_k(Vector3(x, 3.1, z), Vector3(0.24, 6.2, 0.24), kov, true)
	for x in [28.0, 33.5] + P_X:
		for s in [-0.3, 0.3]:
			for z in [-45.0, -25.5]:
				_k(Vector3(x + s, 5.83, z), Vector3(0.03, 0.46, 0.03), kov)
		_k(Vector3(x, 0.09, -45.2 if x > 30.0 else -51.4), Vector3(2.2, 0.18, 0.25), Color(0.9, 0.75, 0.1))
	for q in [[30.9, -48.2, 82.4, -48.0], [23.1, -54.2, 30.9, -54.0], [30.8, -54.2, 31.0, -48.0], [23.0, -54.2, 23.2, -21.0]]:      # plot
		var v = Vector3(q[2] - q[0], 1.5, q[3] - q[1])
		_k(Vector3((q[0] + q[2]) * 0.5, 0.75, (q[1] + q[3]) * 0.5), v, Color(0.3, 0.42, 0.36), true)
	_cedule("VŮZ 25", Vector3(33.5, 2.3, -47.6), 0.0, 1.9, 0.55, Color(0.08, 0.3, 0.14), 60.0)
	_k(Vector3(33.5, 1.0, -47.7), Vector3(0.1, 2.0, 0.1), kov, true)
	_cedule("T89  MIMO PROVOZ", Vector3(27.0, 2.3, -53.6), 0.0, 2.6, 0.55, Color(0.5, 0.12, 0.08), 60.0)
	_k(Vector3(27.0, 1.0, -53.7), Vector3(0.1, 2.0, 0.1), kov, true)
	_k(Vector3(85, 1.7, -9.2), Vector3(0.16, 3.4, 0.16), kov, true)
	_k(Vector3(92, 1.7, -9.2), Vector3(0.16, 3.4, 0.16), kov, true)
	_k(Vector3(88.5, 3.3, -9.2), Vector3(7.6, 1.0, 0.12), Color(0.08, 0.26, 0.5))
	for r in [0.0, PI]:
		var l = H.mesto._lab(self, "TROLEJBUSOVÉ PARKOVIŠTĚ", Vector3(88.5, 3.3, -9.2 + (0.12 if r == 0.0 else -0.12)), r, 0.5, Color.WHITE)
		l.visibility_range_end = 120.0

func _cedule(s, p, ry, w, h, c, dal = 110.0):
	_k(p, Vector3(w, h, 0.12) if absf(sin(ry)) < 0.5 else Vector3(0.12, h, w), c)
	for r in [0.0, PI]:
		var l = H.mesto._lab(self, s, p + Basis(Vector3.UP, ry + r) * Vector3(0, 0, 0.11), ry + r, h * 0.62, Color.WHITE)
		l.pixel_size = minf(l.pixel_size, w * 0.94 / ThemeDB.fallback_font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
		l.visibility_range_end = dal

func _krizovatky():
	# rozsirene krizovatky, kudy projizdi linka 90
	for q in [[79, 35.4, 99, 44], [89, 44, 99.6, 60]] + H.KRIZ:
		H._plocha(q[0], q[1], q[2], q[3], -0.0145, H._mat("zem_asfalt", 0.25))
	H._roviny([Vector2(-103, 43.5), Vector2(-91, 36.5), Vector2(-80, 36.5), Vector2(-80, 50), Vector2(-103, 50)], -0.0145, H._mat("zem_asfalt", 0.25))

func _bus_nadrazi():
	var n = NAD
	var be = H._mat("zem_beton", 0.3)
	var asf = H._mat("zem_asfalt", 0.25)
	var kov = Color(0.3, 0.34, 0.38)
	var ok = H.vlaky._okno_mat()
	var bila = H._barva(Color(0.92, 0.92, 0.9))
	H._plocha(-136, 86, -99.6, 131, -0.013, asf)
	H._plocha(-105.5, 99.2, -99.7, 131, 0.004, be)
	# odbavovaci hala
	_k(n + Vector3(-11, 2.2, 0), Vector3(7, 4.4, 20), Color(0.88, 0.86, 0.8), true)
	_k(n + Vector3(-11, 4.6, 0), Vector3(8.4, 0.35, 21.4), Color(0.75, 0.32, 0.08))
	_k(n + Vector3(-11, 0.3, 0), Vector3(7.1, 0.6, 20.1), Color(0.45, 0.43, 0.42))
	for i in range(6):
		if i == 2 or i == 3:
			continue
		_k(n + Vector3(-7.5, 2.0, -8.0 + i * 3.2), Vector3(0.12, 2.0, 2.5), ok)
	_k(n + Vector3(-7.5, 1.35, 0), Vector3(0.14, 2.7, 3.6), Color(0.25, 0.36, 0.42))
	_cedule("AUTOBUSOVÉ NÁDRAŽÍ", n + Vector3(-7.0, 5.4, 0), PI * 0.5, 12.0, 1.1, Color(0.08, 0.26, 0.5), 170.0)
	# stani s pristresky
	for i in range(3):
		var z = 104.0 + i * 9.0
		for x in [-108.0, -112.0, -116.0, -120.0]:
			H._plocha(x, z + 4.4, x + 3.2, z + 4.52, 0.004, bila)
	for z in [108.0, 121.0]:
		for q in [-3.2, 3.2]:
			_k(Vector3(-102.4, 1.4, z + q), Vector3(0.12, 2.8, 0.12), kov, true)
		_k(Vector3(-102.4, 2.85, z), Vector3(2.6, 0.12, 7.6), Color(0.2, 0.4, 0.62))
		_k(Vector3(-103.0, 0.45, z), Vector3(0.5, 0.08, 3.4), Color(0.5, 0.33, 0.18), true)
		_k(Vector3(-103.0, 0.22, z), Vector3(0.1, 0.42, 2.8), kov)
	# stani mojeho trolejbusu c. 25
	for z in [90.6, 95.4]:
		H._plocha(-125, z, -104, z + 0.14, 0.004, bila)
	_k(Vector3(-126.2, 1.4, 93), Vector3(0.1, 2.8, 0.1), kov, true)
	_cedule("VŮZ 25  TROLEJBUS", Vector3(-126.2, 2.7, 93), PI * 0.5, 2.6, 0.6, Color(0.08, 0.3, 0.14), 70.0)
	# odjezdova tabule linky 90
	_k(Vector3(-101.6, 1.9, 99.6), Vector3(0.12, 3.8, 0.12), kov, true)
	_k(Vector3(-101.6, 3.0, 99.6), Vector3(2.9, 1.7, 0.14), Color(0.03, 0.03, 0.04))
	for r in [0.0, PI]:
		var l = H.mesto._lab(self, "LINKA 90  HRADĚJČÍN\nODJEZD  20:30  22:00\nZ HRADĚJČÍNA (sídliště)\n2:30  3:30  4:30", Vector3(-101.6, 3.0, 99.6 + (0.08 if r == 0.0 else -0.08)), r, 0.24, Color(1.0, 0.7, 0.16))
		l.shaded = false
		l.visibility_range_end = 60.0

func dratuj():
	# troleje: Stare Mesto, stani a vyjezd z parkoviste
	for o in [2.2, -2.2]:
		H._drat(H._okruh(o, 2.0, H.CT4), true)
	var hl = []
	for x in range(33, 91, 2):
		hl.append(Vector2(x, -17))
	H._drat(hl, false)
	for q in [Vector2(101.8, -5), Vector2(106.2, -29), Vector2(101.8, -29)]:
		var b = []
		for i in range(11):
			var t = i / 10.0
			var r = Vector2(q.x, -17)
			b.append(Vector2(90, -17).lerp(r, t).lerp(r.lerp(q, t), t))
		H._drat(b, false)
	for x in [28.0, 33.5] + P_X:
		var b = []
		for z in range(-44 if x > 30.0 else -52, -23, 2):
			b.append(Vector2(x, z))
		for i in range(1, 9):
			var t = i / 8.0
			b.append(Vector2(x, -24).lerp(Vector2(x, -17), t).lerp(Vector2(x, -17).lerp(Vector2(x + 7, -17), t), t))
		H._drat(b, false)
	# stani vozu 25 na autobusovem nadrazi: vjezd i vyjezd, navazuje na pravy pruh okruhu
	for k in [-1.0, 1.0]:
		var b = [Vector2(-125, 93), Vector2(-118, 93), Vector2(-112, 93)]
		for i in range(1, 11):
			var t = i / 10.0
			var r = Vector2(-97.2, 93)
			b.append(Vector2(-109, 93).lerp(r, t).lerp(r.lerp(r + Vector2(0, 11 * k), t), t))
		H.stavby.drat("drat_nadrazi", b)

# ------------------------------------------------------------ SLOUPY TROLEJI
func drzi_dilna(q):
	# v halach drzi trolej strop
	return q.x > -34.0 and q.x < 68.0 and q.y > -13.0 and q.y < 18.0

func drzeno(q, dal = 1.3):
	for s in H.drzaky:
		if Geometry2D.get_closest_point_to_segment(q, s[0], s[1]).distance_to(q) < dal:
			return true
	return drzi_dilna(q)

var rohy_b = []
func _rohy():
	if rohy_b.is_empty():
		for k in H.osada.okruhy():
			rohy_b.append_array(H._okruh(0.0, 3.0, k))
	return rohy_b

func sloupy():
	# projde kazdy drat a kde ho dlouho nic nedrzi, postavi vedle silnice sloup s ramenem
	for z in [-45.0, -25.5]:
		H.drzaky.append([Vector2(24.4, z), Vector2(81.1, z)])
	var zdi = []
	for c in H.pevne.get_children() + H.stavby.tvary():
		if c.shape is BoxShape3D and c.shape.size.x < 100.0 and c.position.y - c.shape.size.y * 0.5 < 3.0:
			var a = (c.transform * AABB(-c.shape.size * 0.5, c.shape.size))
			zdi.append(Rect2(a.position.x, a.position.z, a.size.x, a.size.z).grow(0.45))
	u = Node3D.new()
	add_child(u)
	var kov = Color(0.42, 0.48, 0.46)
	var hot = H.Pec.vem("sloupy")      # vybrana mista sloupu
	var vyb = []
	for D in H.draty:
		var B = D[0]
		var n = B.size()
		var mez = 0.0 if D[1] else 9.0
		for i in range(n):
			if i > 0:
				mez += B[i].distance_to(B[i - 1])
			if drzeno(B[i]):
				mez = 0.0
				continue
			if mez < 15.0:
				continue
			var t = (B[(i + 1) % n if D[1] else mini(i + 1, n - 1)] - B[maxi(i - 1, 0)]).normalized()
			var naj = null
			if hot != null:
				naj = hot[vyb.size()]
			for dal in [] if hot != null else [3.4, 4.4, 5.6, 6.8, 7.8, 9.0, 10.5, 12.0]:
				for s in [1.0, -1.0]:
					var p = B[i] + Vector2(-t.y, t.x) * s * dal
					if naj == null and not Rect2(44, 364, 104, 58).has_point(p) and _volno(p, zdi):
						naj = p
			vyb.append(naj)
			if naj == null:
				continue
			mez = 0.0
			var e = (B[i] - naj).normalized()
			var l = naj.distance_to(B[i])
			var visi = [l]
			for q in H.troleje:      # rameno unese i druhou stopu
				var o = q - naj
				if absf(o.cross(e)) < 1.0 and o.dot(e) > l + 0.8 and o.dot(e) < maxf(l, 9.0):
					l = o.dot(e)
					visi.append(l)
			H.drzaky.append([naj, naj + e * (l + 0.5)])
			zdi.append(Rect2(naj, Vector2.ZERO).grow(2.0))
			var P = Vector3(naj.x, 0, naj.y)
			var S = Node3D.new()
			S.transform = Transform3D(Basis(Vector3.UP, atan2(-e.y, e.x)), P)
			var sid = D[2] if D.size() > 2 else ""
			(u if sid == "" else H.stavby.sk[sid][0]).add_child(S)
			var kus = func(p, v, rz = 0.0):
				H.mesto.kvadr(p, v, H._barva(kov), false, 0.0, S).rotation.z = rz
			kus.call(Vector3(0, 3.6, 0), Vector3(0.22, 7.2, 0.22))
			kus.call(Vector3(0, 0.08, 0), Vector3(0.55, 0.16, 0.55))
			kus.call(Vector3((l + 0.5) * 0.5, 6.02, 0), Vector3(l + 0.5, 0.08, 0.08))
			var tah = Vector2(l * 0.85, -1.08)
			kus.call(Vector3(tah.x * 0.5, 6.56, 0), Vector3(tah.length(), 0.03, 0.03), atan2(tah.y, tah.x))
			for x in visi:
				for k in [-0.3, 0.3]:
					kus.call(Vector3(x + k, 5.81, 0), Vector3(0.03, 0.42, 0.03))
			if sid == "":
				H._zed(naj.x - 0.15, naj.y - 0.15, naj.x + 0.15, naj.y + 0.15, 7.0)
			else:
				H.stavby.uvnitr(sid, func(): H._zed(naj.x - 0.15, naj.y - 0.15, naj.x + 0.15, naj.y + 0.15, 7.0))
	H.Pec.dej("sloupy", func(): return vyb)
	H.vlaky._sluc(u)

func _volno(p, zdi):
	for b in _rohy():           # oblouky v osadach (od_cest je bere jako ostre rohy)
		if b.distance_squared_to(p) < 27.0:
			return false
	for r in zdi:
		if r.has_point(p):
			return false
	for r in [Rect2(-111, 55, 11.5, 73), Rect2(44, 21, 21, 8), Rect2(-37, 255, 53, 12), Rect2(-190, 82, 12, 56), Rect2(-158, 141, 13, 8), Rect2(-215, 141, 13, 8)]:      # vjezdy na prestavena mista
		if r.has_point(p):
			return false
	if H.sloup_v_silnici(p) or H.od_ctvrti(p.x, p.y) < 5.25 or H.u_zastavky(p, 3.0):
		return false
	if p.x > -123.0 and p.x < -103.0 and p.y > 99.0 and p.y < 132.0 or p.x > 72.0 and p.x < 80.0 and p.y > 74.0 and p.y < 90.0:
		return false
	if p.x > 28.0 and p.x < 101.0 and p.y > -24.5 and p.y < -11.0:      # vyjezd z parkoviste
		return false
	if p.distance_to(Vector2(DOMOV.x, DOMOV.z)) < 4.0:
		return false
	for q in H.troleje:
		if q.distance_squared_to(p) < 9.0:
			return false
	if H.osada.od_cest(p.x, p.y) < 5.4:
		return false
	for T in H.vlaky.trasy + [H.vlaky.trasa90, H.vlaky.trasa94, H.vlaky.trasaA1]:
		for a in T.P:
			if Vector2(a.x - p.x, a.z - p.y).length_squared() < 7.0:
				return false
	for i in range(0, H.vlaky.B.size(), 3):
		if H.vlaky.B[i].distance_squared_to(p) < 20.0:
			return false
	return true
