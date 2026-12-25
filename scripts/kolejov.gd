extends Node3D
# KOLEJOV: nove mesto na okresni silnici. Do dne 4 jsou ulice rozkopane a depo zavrene, v den 5 se mesto otevre a vyjedou tramvaje.
const Tramvaje = preload("res://scripts/tramvaje.gd")
const OTEVRENO = 5
var H = null
var O = null                 # osada (spolecne pomucky a slucovani kvadru)
const JIH = [[-270, 341.5, 0], [-270, 398, 14], [-490, 398, 14], [-490, 327, 0]]       # hotova jizni ulice, da se po ni jezdit
const SEVER = [[-270, 341.5, 0], [-270, 262, 14], [-490, 262, 14], [-490, 327, 0]]     # uzavrena severni ulice
const STRED = [[-380, 262, 0], [-380, 398, 0]]                                         # budouci tramvajova trida
const OBEC = Rect2(-512, 240, 268, 176)
# vykopy: tady zem opravdu chybi
const DNO = -0.32
const JAMY = [Rect2(-383.8, 267, 7.6, 57), Rect2(-383.8, 341, 7.6, 49), Rect2(-374, 258.2, 84, 7.6)]
const TX = -381.7            # osa koleje do depa, druha je o 3,4 m vedle
const DEPO = Rect2(-440, 269, 45, 53)          # dvur depa
const VJEZD = Vector3(-431.7, 0, 289)            # kde koleje konci ve vratech; hala je za tim na zapad
const NAPIS = Color(0.08, 0.08, 0.08)
var ulice = []               # osy vsech ulic kvuli chodnikum
var hl = []                  # hlavni ulice (kus okresni silnice)

static func rozdel(r, od = 0):
	# obdelnik zeme bez vykopu
	for i in range(od, JAMY.size()):
		var j = JAMY[i]
		if not r.intersects(j):
			continue
		var R = []
		for q in [Rect2(r.position.x, r.position.y, j.position.x - r.position.x, r.size.y), Rect2(j.end.x, r.position.y, r.end.x - j.end.x, r.size.y),
			Rect2(j.position.x, r.position.y, j.size.x, j.position.y - r.position.y), Rect2(j.position.x, j.end.y, j.size.x, r.end.y - j.end.y)]:
			if q.size.x > 0.0 and q.size.y > 0.0:
				R.append_array(rozdel(q, i + 1))
		return R
	return [r]

func v_jame(q, o = 0.0):
	return JAMY.any(func(j): return j.grow(o).has_point(q))

func z_hl(x):
	for i in range(1, hl.size()):
		if hl[i].x <= x:
			return lerpf(hl[i - 1].y, hl[i].y, (hl[i - 1].x - x) / (hl[i - 1].x - hl[i].x))
	return 327.0

var cil : Variant = null     # kam se prave stavi
var spol : Variant = null    # co stoji porad
var stavba : Variant = null  # jen do dne 4
var nove = null              # od dne 5
var telo_s : Variant = null
var telo_n : Variant = null
var tram : Variant = null
var hotovo = false
var kusy = {}

func _do(u, telo, f):
	# vse, co f postavi, patri pod uzel u a srazky pod telo
	cil = u
	var zal = H.pevne
	var n = H.get_child_count()
	if telo != null:
		H.pevne = telo
	f.call()
	H.pevne = zal
	for x in H.get_children().slice(n):
		x.reparent(u)

func _q(p, v, c, pev = false, rx = 0.0):
	var kl = [cil, int(floor(p.x / 120.0)), int(floor(p.z / 120.0))]
	if not kusy.has(kl):
		kusy[kl] = Node3D.new()
		cil.add_child(kusy[kl])
	return H.vlaky._kv(kusy[kl], p, v, c if c is Material else H._barva(c), pev, rx)

func postav():
	hl = O.osy[2].filter(func(b): return b.x > -520.0 and b.x < -236.0)
	ulice = [hl, O._obl(JIH), O._obl(SEVER), O._obl(STRED)]
	var U = []
	for i in range(3):
		U.append(Node3D.new())
		add_child(U[i])
	telo_s = StaticBody3D.new()
	telo_n = StaticBody3D.new()
	for q in [telo_s, telo_n]:
		q.collision_layer = H.pevne.collision_layer
		q.collision_mask = H.pevne.collision_mask
		H.add_child(q)
	spol = U[0]
	stavba = U[1]
	nove = U[2]
	_do(spol, null, func():
		_silnice()
		_domy()
		_koleje_depo()
		_depo()
		_cedule()
		_zelen())
	_do(stavba, telo_s, func():
		_koleje()
		_stavba()
		_depo_zavrene())
	tram = Tramvaje.new()
	tram.H = H
	add_child(tram)
	tram.priprav()
	_do(nove, telo_n, func():
		_hotove()
		_depo_otevrene())
	for k in kusy.values():
		H.vlaky._sluc(k)
	_prepni(false)

func _prepni(a):
	hotovo = a
	stavba.visible = not a
	nove.visible = a
	for q in [[telo_s, not a], [telo_n, a]]:
		q[0].collision_layer = H.pevne.collision_layer if q[1] else 0
		q[0].collision_mask = H.pevne.collision_mask if q[1] else 0
	tram.zapni(a)
	for v in vrata:
		v[0].rotation.y = v[1] if a else 0.0

func krok(delta):
	var a = int(H.vlaky.den) >= OTEVRENO
	if a != hotovo:
		_prepni(a)
	tram.krok(delta)

func _posun(c):
	return func(o):
		var R = []
		for i in range(c.size()):
			var d = (c[mini(i + 1, c.size() - 1)] - c[maxi(i - 1, 0)]).normalized()
			R.append(c[i] + Vector2(-d.y, d.x) * o)
		return R

func _silnice():
	var asf = H._mat("zem_asfalt", 0.25)
	var bet = H._mat("zem_beton", 0.4)
	var hlina = H._mat("zem_beton", 0.35, Color(0.52, 0.38, 0.26))
	H._pas(_posun(ulice[2]), -4.7, 4.7, -0.0092, asf, false, 0, func(q): return v_jame(q, 1.0))
	H._pas(_posun(ulice[3]), -4.7, 4.7, -0.0098, asf, false, 0, func(q): return v_jame(q, 1.0))
	for j in JAMY:
		# okraj asfaltu, dno a steny vykopu
		var e = j.end
		var p = j.position
		if j.size.y > j.size.x:
			H._plocha(-384.7, p.y - 1.0, p.x, e.y + 1.0, -0.0105, asf)
			H._plocha(e.x, p.y - 1.0, -375.3, e.y + 1.0, -0.0105, asf)
			H._plocha(-384.7, p.y - 3.5, -375.3, p.y, -0.0111, asf)
			H._plocha(-384.7, e.y, -375.3, e.y + 3.5, -0.0111, asf)
		else:
			H._plocha(p.x - 1.0, 257.3, e.x + 1.0, p.y, -0.0105, asf)
			H._plocha(p.x - 1.0, e.y, e.x + 1.0, 266.7, -0.0105, asf)
			H._plocha(p.x - 3.5, 257.3, p.x, 266.7, -0.0111, asf)
			H._plocha(e.x, 257.3, e.x + 3.5, 266.7, -0.0111, asf)
		H._plocha(p.x, p.y, e.x, e.y, DNO, hlina)
		var h = -DNO
		for q in [[Vector3(p.x - 0.05, DNO * 0.5 - 0.012, (p.y + e.y) * 0.5), Vector3(0.1, h, j.size.y)], [Vector3(e.x + 0.05, DNO * 0.5 - 0.012, (p.y + e.y) * 0.5), Vector3(0.1, h, j.size.y)],
			[Vector3((p.x + e.x) * 0.5, DNO * 0.5 - 0.012, p.y - 0.05), Vector3(j.size.x, h, 0.1)], [Vector3((p.x + e.x) * 0.5, DNO * 0.5 - 0.012, e.y + 0.05), Vector3(j.size.x, h, 0.1)]]:
			_q(q[0], q[1], Color(0.33, 0.24, 0.16))
	# odfrezovany asfalt na zapade severni ulice
	H._plocha(-474, 258.0, -388, 266.0, -0.006, H._mat("zem_beton", 0.35, Color(0.62, 0.52, 0.42)))
	# rozsirena usti krizovatek
	for q in [[-270, 1], [-270, -1], [-490, 1], [-490, -1], [-380, 1], [-380, -1]]:
		var a = Vector2(q[0], z_hl(q[0]))
		var d = Vector2(0, q[1])
		var n = Vector2(-d.y, d.x)
		H._roviny([a - n * 9.0 + d * 3.0, a + n * 9.0 + d * 3.0, a + n * 4.5 + d * 8.0, a - n * 4.5 + d * 8.0], -0.0082, asf)
	# chodniky po obou stranach, v krizovatkach prerusene
	for i in range(4):
		var c = ulice[i]
		var mimo = func(q):
			if DEPO.grow(0.5).has_point(q) or i == 0 and (q.x < -505.0 or q.x > -252.0):
				return true
			for k in range(4):
				if k != i:
					var m = 1e9
					for b in ulice[k]:
						m = minf(m, b.distance_squared_to(q))
					if m < 26.0:
						return true
			return i == 3 and q.x < -384.0 and q.y > 288.0 and q.y < 316.0
		for s in [-7.2, 5.0]:
			H._pas(_posun(c), s, s + 2.2, 0.018 + i * 0.001, bet, false, 0, mimo)

func _domy():
	var S = PI * 0.5
	var J = -PI * 0.5
	O._domy([["d_panelak_a", -290, 246, J], ["d_cinzak", -325, 246, J], ["d_cinzak_b", -346, 246, J], ["d_panelak_b", -380, 246, J], ["d_cinzak_c", -410, 246, J], ["d_cinzak", -432, 246, J], ["d_panelak_c", -466, 246, J],
		["d_cinzak_b", -474, 311, J],
		["d_cinzak", -364, 284, PI], ["d_cinzak_b", -364, 306, PI], ["d_cinzak_c", -286, 284, 0.0], ["d_cinzak", -286, 306, 0.0],
		["d_rodinny", -468, 343, S], ["d_rodinny_b", -449, 343, S], ["d_cinzak", -428, 344, S], ["d_cinzak_c", -407, 346, S],
		["d_rodinny_c", -468, 382, J], ["d_vila", -447, 382, J], ["d_rodinny", -426, 382, J], ["d_cinzak_b", -396, 376, 0.0],
		["d_cinzak_b", -364, 356, PI], ["d_cinzak_c", -364, 378, PI], ["d_rodinny_b", -336, 353, S], ["d_cinzak", -311, 354, S], ["d_cinzak_b", -290, 356, S],
		["d_rodinny_c", -338, 382, J], ["d_rodinny", -318, 382, J], ["d_vila", -298, 382, J],
		["d_rodinny_b", -506, 350, 0.0], ["d_baracek_3", -505, 374, 0.0], ["d_rodinny", -254, 316, PI], ["d_rodinny_c", -254, 292, PI], ["d_baracek_1", -254, 366, PI], ["d_baracek_0", -254, 385, PI],
		["d_kiosek", -326, 318, J], ["d_garaze", -346, 366, 0.0]])

func _dily(nm, T, dal = 170.0, drat = false):
	# dily z kolejove stavebnice, zatim bez dratu nad koleji
	var s = load("res://models/%s.glb" % nm).instantiate()
	for mi in s.find_children("*", "MeshInstance3D", true, false):
		if mi.name == "Trolej" and not drat:
			continue
		var x = Transform3D.IDENTITY
		var q = mi
		while q != s:
			x = q.transform * x
			q = q.get_parent()
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mi.mesh
		mm.instance_count = T.size()
		for i in range(T.size()):
			mm.set_instance_transform(i, T[i] * x)
		var m = MultiMeshInstance3D.new()
		m.multimesh = mm
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.visibility_range_end = dal
		cil.add_child(m)
	s.free()

func _tk(x, z, ry, y = 0.008):
	return Transform3D(Basis(Vector3.UP, ry), Vector3(x, y, z))

func _koleje_depo():
	var N = PI * 0.5         # dil miri na sever
	var P = []               # rovne 10 m
	var VL = [_tk(TX, 314.0, N)]
	var B = []
	var ko = Transform3D(Basis(Vector3.UP, deg_to_rad(15.0)), Vector3(6.4704761, 0, -0.8518543))
	var a = VL[0] * Transform3D(Basis(Vector3.UP, deg_to_rad(30.0)), Vector3(12.5, 0, -3.3493649))
	for i in range(4):       # oblouk do depa
		B.append(a)
		a = a * ko
	# na dvore se kolej deli do prvnich a druhych vrat, treti vrata maji zatim jen kousek
	var VP = [a]
	P.append(a * Transform3D(Basis.IDENTITY, Vector3(15, 0, 0)))
	a = a * Transform3D(Basis(Vector3.UP, deg_to_rad(-30.0)), Vector3(12.5, 0, 3.3493649))
	for i in range(2):
		B.append(a)
		a = a * ko
	konec = a.origin
	for x in [-421.7, -411.7]:
		P.append(_tk(x, VJEZD.z + 6.69873, PI))
	_dily("kolej_prima", P)
	_dily("kolej_vyhybka", VL)
	_dily("kolej_vyhybka_p", VP)
	_dily("kolej_oblouk", B)
	# sloupy pro draty uprostred tridy
	var L = []
	for z in [318.0, 294.0]:
		L.append(_tk(TX + 1.7, z, N, 0.0))
		H._zed(TX + 1.6, z - 0.1, TX + 1.8, z + 0.1, 6.0)
	_dily("kolej_sloup", L, 220.0)

func _koleje():
	var N = PI * 0.5
	var P = []
	var B = []
	for z in [324.0, 299.0, 289.0, 279.0]:
		P.append(_tk(TX, z, N))
	for z in [324.0, 314.0]:
		P.append(_tk(TX + 3.4, z, N))
	for x in [-372.0, -362.0, -352.0, -342.0]:       # severni ulice: jedna kolej uz lezi
		P.append(_tk(x, 260.3, 0.0))
	# skladka panelu s kolejemi na namesti
	for q in [[-347, 281, 3], [-347, 285, 2], [-333, 281, 2]]:
		for i in range(q[2]):
			P.append(_tk(q[0], q[1], 0.0, 0.42 + i * 0.44))
		H._zed(q[0], q[1] - 1.6, q[0] + 10.0, q[1] + 1.6, q[2] * 0.44)
		for i in range(q[2]):
			for x in [1.5, 8.5]:
				_q(Vector3(q[0] + x, 0.06 + i * 0.44, q[1]), Vector3(0.16, 0.13, 3.0), Color(0.5, 0.36, 0.2))
	for i in range(3):
		B.append(_tk(-331, 288.5, 0.0, 0.42 + i * 0.44))
		for x in [1.2, 5.2]:
			_q(Vector3(-331 + x, 0.06 + i * 0.44, 288.2), Vector3(0.16, 0.13, 3.0), Color(0.5, 0.36, 0.2))
	H._zed(-331, 286.0, -324.2, 290.1, 1.3)
	_dily("kolej_prima", P)
	_dily("kolej_oblouk", B)
	for i in range(4):
		_valec(Vector3(-340.0, 0.2 + (0.32 if i == 3 else 0.0), 293.5 + (0.36 * i if i < 3 else 0.36)), 0.16, 7.0, Color(0.32, 0.36, 0.33), Vector3(0, 0, PI * 0.5))
	H._zed(-343.5, 293.2, -336.5, 294.6, 0.6)

var konec = Vector3.ZERO     # kam vysla severni kolej ve dvore (kontroluje test)
func _valec(p, r, v, c, rot = Vector3.ZERO, r2 = -1.0):
	var m = MeshInstance3D.new()
	m.mesh = CylinderMesh.new()
	m.mesh.top_radius = r if r2 < 0.0 else r2
	m.mesh.bottom_radius = r
	m.mesh.height = v
	m.mesh.radial_segments = 10
	m.mesh.rings = 1
	m.material_override = H._barva(c)
	m.position = p
	m.rotation = rot
	m.visibility_range_end = 140.0
	cil.add_child(m)
	return m

func _otoc(p, ry, L):
	# vic kvadru v jednom otocenem uzlu: [poloha, velikost, barva, naklon]
	var u = Node3D.new()
	u.transform = Transform3D(Basis(Vector3.UP, ry), p)
	cil.add_child(u)
	for q in L:
		H.vlaky._kv(u, q[0], q[1], H._barva(q[2]), false, q[3] if q.size() > 3 else 0.0)
	return u

func _bagr(p, ry):
	var z = Color(0.95, 0.68, 0.08)
	var c = Color(0.12, 0.12, 0.13)
	_otoc(p, ry, [[Vector3(-0.95, 0.4, 0), Vector3(0.5, 0.75, 3.0), c], [Vector3(0.95, 0.4, 0), Vector3(0.5, 0.75, 3.0), c], [Vector3(0, 1.25, 0.2), Vector3(2.0, 0.95, 2.4), z],
		[Vector3(-0.5, 2.2, -0.2), Vector3(1.0, 1.3, 1.3), Color(0.2, 0.28, 0.34)], [Vector3(-0.5, 2.9, -0.2), Vector3(1.1, 0.1, 1.4), z],
		[Vector3(0.45, 2.5, -2.0), Vector3(0.3, 0.4, 3.2), z, 0.6], [Vector3(0.45, 2.3, -3.9), Vector3(0.26, 0.32, 2.4), z, -1.1], [Vector3(0.45, 1.0, -4.3), Vector3(0.8, 0.6, 0.6), Color(0.3, 0.3, 0.32)]])
	H._zed(p.x - 1.6, p.z - 1.6, p.x + 1.6, p.z + 1.6, 3.0, p.y)

func _zabrana(p, ry, w, s = ""):
	# cervenobila zabrana pres celou ulici
	var L = []
	var n = int(w / 0.8)
	for h in [0.55, 1.05]:
		for k in range(n):
			L.append([Vector3(-w * 0.5 + 0.4 + k * w / n, h, 0), Vector3(w / n, 0.28, 0.08), Color(0.85, 0.1, 0.08) if k % 2 == 0 else Color(0.95, 0.95, 0.95)])
	for x in [-w * 0.5 + 0.2, -w * 0.17, w * 0.17, w * 0.5 - 0.2]:
		L.append([Vector3(x, 0.6, 0), Vector3(0.1, 1.2, 0.5), Color(0.3, 0.3, 0.32)])
	if s != "":
		L.append([Vector3(0, 2.05, 0), Vector3(4.4, 1.2, 0.1), Color(0.95, 0.75, 0.1)])
		for x in [-1.7, 1.7]:
			L.append([Vector3(x, 1.0, -0.08), Vector3(0.08, 2.0, 0.08), Color(0.3, 0.3, 0.32)])
	var u = _otoc(p, ry, L)
	for x in [-w * 0.5 + 0.2, w * 0.5 - 0.2]:
		var m = H._barva(Color(1.0, 0.55, 0.05))
		m.emission_enabled = true
		m.emission = Color(1.0, 0.55, 0.05)
		m.emission_energy_multiplier = 3.0
		H.vlaky._kv(u, Vector3(x, 1.32, 0), Vector3(0.2, 0.22, 0.2), m, false)
	if s != "":
		H.mesto._lab(u, s, Vector3(0, 2.05, 0.07), 0.0, 0.36, NAPIS).visibility_range_end = 120.0
	var v = Vector2(w, 0.6) if absf(sin(ry)) < 0.5 else Vector2(0.6, w)
	H._zed(p.x - v.x * 0.5, p.z - v.y * 0.5, p.x + v.x * 0.5, p.z + v.y * 0.5, 1.6)

func _zabradli(a, b):
	# plot podel vykopu, at tam nikdo nespadne
	var d = b - a
	var m = (a + b) * 0.5
	var v = Vector3(absf(d.x) + 0.06, 0.16, absf(d.y) + 0.06)
	_q(Vector3(m.x, 1.0, m.y), v, Color(0.85, 0.1, 0.08))
	_q(Vector3(m.x, 0.55, m.y), v, Color(0.95, 0.95, 0.95))
	var n = maxi(1, int(d.length() / 6.0))
	for i in range(n + 1):
		var q = a.lerp(b, float(i) / n)
		_q(Vector3(q.x, 0.55, q.y), Vector3(0.1, 1.15, 0.1), Color(0.3, 0.3, 0.32))
	H._zed(minf(a.x, b.x) - 0.1, minf(a.y, b.y) - 0.1, maxf(a.x, b.x) + 0.1, maxf(a.y, b.y) + 0.1, 1.2)

func _stavba():
	_uvitani("KOLEJOV STAVÍ TRAMVAJE\n2 linky, 1 vozovna\nOTEVŘENO OD DNE 5")
	var hl_ = Color(0.36, 0.25, 0.16)
	_zabrana(Vector3(-380, 0, 325.6), 0.0, 9.6, "STAVBA TRAMVAJE\nVSTUP ZAKÁZÁN")
	_zabrana(Vector3(-380, 0, 338.6), PI, 9.6, "STAVBA TRAMVAJE\nVSTUP ZAKÁZÁN")
	_zabrana(Vector3(-380, 0, 392.0), 0.0, 9.6, "STAVBA TRAMVAJE\nVSTUP ZAKÁZÁN")
	_zabrana(Vector3(-270, 0, 333.0), 0.0, 9.6, "ULICE UZAVŘENA\nSTAVÍ SE TRAMVAJ")
	_zabrana(Vector3(-490, 0, 318.5), 0.0, 9.6, "ULICE UZAVŘENA\nSTAVÍ SE TRAMVAJ")
	for q in [[-384.3, 267, -384.3, 294], [-375.7, 267, -375.7, 324], [-380.0, 267, -380.0, 303.5], [-380.0, 303.5, -375.7, 303.5], [-384.3, 267, -375.7, 267],
		[-384.3, 340.6, -384.3, 390.4], [-375.7, 340.6, -375.7, 390.4],
		[-374.4, 257.8, -289.6, 257.8], [-374.4, 266.2, -289.6, 266.2], [-374.4, 257.8, -374.4, 266.2], [-289.6, 257.8, -289.6, 266.2]]:
		_zabradli(Vector2(q[0], q[1]), Vector2(q[2], q[3]))
	# sterk pod budouci koleje
	var st = H._mat("zem_beton", 0.9, Color(0.6, 0.6, 0.62))
	H._plocha(-379.9, 284, -376.7, 304, DNO + 0.08, st)
	H._plocha(-383.3, 268, -380.1, 274, DNO + 0.08, st)
	H._plocha(-332, 258.7, -308, 261.9, DNO + 0.08, st)
	H._plocha(-383.3, 341.5, -380.1, 362, DNO + 0.08, st)
	# trubky na dne vykopu
	for q in [[Vector3(-378.0, DNO + 0.2, 353), 22.0, Vector3(PI * 0.5, 0, 0)], [Vector3(-331, DNO + 0.2, 264.2), 78.0, Vector3(0, 0, PI * 0.5)]]:
		_valec(q[0], 0.2, q[1], Color(0.75, 0.4, 0.15), q[2])
	_bagr(Vector3(-378.4, DNO, 277), PI)
	_bagr(Vector3(-380.6, DNO, 372), 0.0)
	_bagr(Vector3(-300, DNO, 262), PI * 0.5)
	# hromady hliny, pisku a kry stareho asfaltu
	var G = RandomNumberGenerator.new()
	G.seed = 1901
	for q in [[-381, 382, 1.5], [-378.4, 385, 1.2], [-381.6, 386.6, 1.0], [-315, 262.4, 1.3], [-311.6, 261, 1.0], [-398, 262, 1.6], [-402, 260.4, 1.2], [-426, 263, 1.5], [-452, 261, 1.3], [-318, 296, 2.0], [-313.5, 297, 1.6], [-309, 295, 1.8]]:
		var m = MeshInstance3D.new()
		m.mesh = SphereMesh.new()
		m.mesh.radius = q[2]
		m.mesh.height = q[2] * 1.3
		m.mesh.radial_segments = 10
		m.mesh.rings = 5
		m.material_override = H._barva(hl_.lightened(G.randf() * 0.12) if q[1] < 294 or q[1] > 300 else Color(0.76, 0.66, 0.44))
		m.position = Vector3(q[0], DNO if v_jame(Vector2(q[0], q[1])) else 0.0, q[1])
		m.visibility_range_end = 150.0
		cil.add_child(m)
		H._zed(q[0] - q[2] * 0.7, q[1] - q[2] * 0.7, q[0] + q[2] * 0.7, q[1] + q[2] * 0.7, q[2] * 0.6)
	for i in range(16):
		var x = G.randf_range(-470, -404)
		_otoc(Vector3(x, 0.1, G.randf_range(258.6, 265.4)), G.randf() * 3.0, [[Vector3.ZERO, Vector3(G.randf_range(0.5, 1.1), 0.16, G.randf_range(0.4, 0.9)), Color(0.2, 0.2, 0.21), G.randf_range(-0.3, 0.3)]])
	# namesti: zatim dvur stavby s bunkami
	H._plocha(-352, 274, -298, 316, 0.004, H._mat("zem_kocky", 0.5))
	for q in [[-304, 278, Color(0.2, 0.42, 0.62)], [-304, 284, Color(0.8, 0.5, 0.12)]]:
		_q(Vector3(q[0], 1.3, q[1]), Vector3(6.0, 2.6, 2.5), q[2], true)
		_q(Vector3(q[0] - 1.8, 1.05, q[1] + 1.27), Vector3(0.9, 2.0, 0.05), Color(0.85, 0.86, 0.84))
		_q(Vector3(q[0] + 1.2, 1.5, q[1] + 1.27), Vector3(1.6, 0.9, 0.05), Color(0.2, 0.28, 0.34))
	_q(Vector3(-311, 1.15, 278), Vector3(1.1, 2.3, 1.1), Color(0.15, 0.4, 0.7), true)
	_q(Vector3(-311, 1.1, 278.57), Vector3(0.8, 1.9, 0.04), Color(0.85, 0.88, 0.9))
	# delnici ve vestach
	for q in [[Vector3(-386.6, 0, 280.0), 1.4, 1], [Vector3(-373.0, 0, 309.0), -1.6, 2], [Vector3(-335, 0, 298), 0.4, 0], [Vector3(-306, 0, 288), 3.0, 1], [Vector3(-386.8, 0, 366), 1.6, 2]]:
		var c = load("res://models/clovek_%d.glb" % q[2]).instantiate()
		c.position = q[0]
		c.rotation.y = q[1]
		for m in c.find_children("*", "MeshInstance3D", true, false):
			m.visibility_range_end = 100.0
		cil.add_child(c)
		_otoc(q[0], q[1], [[Vector3(0, 1.2, 0), Vector3(0.44, 0.5, 0.3), Color(1.0, 0.45, 0.05)], [Vector3(0, 1.74, 0), Vector3(0.27, 0.14, 0.27), Color(0.95, 0.8, 0.1)]])

func _depo():
	var kr = Color(0.8, 0.8, 0.8)
	var or_ = Color(0.88, 0.38, 0.1)
	var sed = Color(0.27, 0.3, 0.34)
	H._plocha(DEPO.position.x, DEPO.position.y, DEPO.end.x, DEPO.end.y, -0.012, H._mat("zem_beton", 0.3))
	H._plocha(-470, 272.6, -432, 300.6, -0.011, H._mat("zem_beton", 0.3))
	# hala (model Vozovna Kolejov), vsechna vrata zavrena
	var d = load("res://models/depo_kolejov.glb").instantiate()
	d.transform = Transform3D(Basis(Vector3.UP, PI), VJEZD + Vector3(-1.2, 0.008, 0))
	cil.add_child(d)
	for m in d.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 60.0 if m.name == "Vnitrek" or m.name == "Trolej" else 260.0
	for v in d.find_children("Vrata_?_?", "Node3D", true, false):
		vrata.append([v, -PI * 0.5 if str(v.name).ends_with("a") else PI * 0.5])
	# prvni tramvaje uz cekaji: jedna na dvore, druha v hale za okny
	for q in [["tram_1975", Vector3(-419.0, 0.008, VJEZD.z + 6.69873), 0.0, 130.0], ["tram_2010", Vector3(-450.0, 0.008, VJEZD.z), 0.0, 60.0]]:
		var s = load("res://models/%s.glb" % q[0]).instantiate()
		s.transform = Transform3D(Basis(Vector3.UP, q[2]), q[1])
		cil.add_child(s)
		for m in s.find_children("*", "MeshInstance3D", true, false):
			m.visibility_range_end = minf(q[3], 45.0) if m.name.begins_with("Vnitrek") or m.name.begins_with("Naprava") else q[3]
	H._zed(-426.1, VJEZD.z + 5.2, -411.9, VJEZD.z + 8.2, 3.3)
	# plot kolem dvora a zamcena vrata nad koleji
	var p = DEPO.position
	var e = DEPO.end
	var z = 314.0 - 25.0 * sin(acos(1.0 - (TX - e.x) / 25.0))
	for q in [[Vector2(p.x, p.y), Vector2(e.x, p.y)], [Vector2(p.x, e.y), Vector2(e.x, e.y)], [Vector2(p.x, p.y), Vector2(p.x, VJEZD.z - 15.6)], [Vector2(p.x, VJEZD.z + 10.9), Vector2(p.x, e.y)], [Vector2(e.x, p.y), Vector2(e.x, z - 4.4)], [Vector2(e.x, z + 4.4), Vector2(e.x, e.y)]]:
		_plot(q[0], q[1], sed)
	for s in [-1.0, 1.0]:
		_q(Vector3(e.x, 1.3, z + s * 4.4), Vector3(0.36, 2.6, 0.36), sed)
	# vratnice
	_q(Vector3(e.x - 3.0, 1.4, e.y - 4.0), Vector3(3.6, 2.8, 4.4), kr, true)
	_q(Vector3(e.x - 3.0, 2.45, e.y - 4.0), Vector3(3.64, 0.25, 4.44), or_)
	_q(Vector3(e.x - 3.0, 2.95, e.y - 4.0), Vector3(4.2, 0.24, 5.0), sed)
	_q(Vector3(e.x - 1.17, 1.6, e.y - 4.0), Vector3(0.06, 1.1, 2.6), Color(0.2, 0.28, 0.34))
	_lab("VRÁTNICE", Vector3(e.x - 1.1, 2.46, e.y - 4.0), PI * 0.5, 0.26, Color(1, 1, 1), 60.0)

var vrata = []
func _depo_zavrene():
	var or_ = Color(0.88, 0.38, 0.1)
	var e = DEPO.end
	var z = 314.0 - 25.0 * sin(acos(1.0 - (TX - e.x) / 25.0))
	H._zed(VJEZD.x - 37.8, VJEZD.z - 15.6, VJEZD.x - 1.2, VJEZD.z + 10.9, 7.5)
	for s in [-1.0, 1.0]:
		for y in [0.25, 1.15, 2.05]:
			_q(Vector3(e.x, y, z + s * 2.1), Vector3(0.08, 0.1, 4.1), or_)
		for k in range(9):
			_q(Vector3(e.x, 1.15, z + s * (0.12 + k * 0.5)), Vector3(0.05, 1.9, 0.05), or_)
	_q(Vector3(e.x + 0.07, 1.15, z), Vector3(0.1, 0.12, 0.7), Color(0.6, 0.62, 0.64))      # retez a zamek
	_q(Vector3(e.x + 0.13, 0.98, z), Vector3(0.08, 0.24, 0.2), Color(0.85, 0.65, 0.15))
	_q(Vector3(e.x + 0.08, 1.7, z + 2.1), Vector3(0.05, 0.85, 3.0), Color(0.95, 0.95, 0.93))
	_lab("ZAVŘENO", Vector3(e.x + 0.12, 1.84, z + 2.1), PI * 0.5, 0.44, Color(0.8, 0.08, 0.06), 90.0)
	_lab("Otevíráme v den 5", Vector3(e.x + 0.12, 1.44, z + 2.1), PI * 0.5, 0.2, NAPIS, 60.0)
	H._zed(e.x - 0.15, z - 4.4, e.x + 0.15, z + 4.4, 2.4)

func _depo_otevrene():
	# vrata dokoran: do haly se da vejit
	var or_ = Color(0.88, 0.38, 0.1)
	var e = DEPO.end
	var z = 314.0 - 25.0 * sin(acos(1.0 - (TX - e.x) / 25.0))
	for s in [-1.0, 1.0]:
		var zz = z + s * 4.5
		for y in [0.25, 1.15, 2.05]:
			_q(Vector3(e.x - 2.2, y, zz), Vector3(4.1, 0.1, 0.08), or_)
		for k in range(9):
			_q(Vector3(e.x - 0.2 - k * 0.5, 1.15, zz), Vector3(0.05, 1.9, 0.05), or_)
		H._zed(e.x - 4.3, zz - 0.1, e.x, zz + 0.1, 2.2)
	var a = VJEZD.x - 1.2
	var c = VJEZD.z
	for q in [[a - 36.6, c - 15.6, a, c - 10.0], [a - 36.6, c + 10.0, a, c + 10.9], [a - 36.6, c - 10.0, a - 34.8, c + 10.0], [a - 0.5, c - 10.0, a, c - 8.8], [a - 0.5, c - 4.6, a, c - 2.1], [a - 0.5, c + 2.1, a, c + 4.6], [a - 0.5, c + 8.8, a, c + 10.0], [-466.0, c - 1.5, -434.0, c + 1.5]]:
		H._zed(q[0], q[1], q[2], q[3], 7.0)

func _hotove():
	var asf = H._mat("zem_asfalt", 0.25)
	for j in JAMY:           # vykopy jsou zasypane
		H._plocha(j.position.x - 0.2, j.position.y - 0.2, j.end.x + 0.2, j.end.y + 0.2, -0.0114, asf)
	H._plocha(-476, 257.3, -386, 266.7, -0.0056, asf)
	# koleje obou linek i s draty
	var P = []
	var B = []
	var L1 = []
	var L2 = []
	var ko = Transform3D(Basis(Vector3.UP, deg_to_rad(15.0)), Vector3(6.4704761, 0, -0.8518543))
	for l in [0, 1]:
		var k = tram.KRUH[l]
		var de = tram.delka(l)
		var S = [[k[0], k[2] + 25.0, -PI * 0.5], [k[0] + 25.0, k[3], 0.0], [k[1], k[3] - 25.0, PI * 0.5], [k[1] - 25.0, k[2], PI]]
		for i in range(4):
			var T = _tk(S[i][0], S[i][1], S[i][2], 0.009)
			var n = int(round(de[i % 2] / 10.0))
			var x = de[i % 2] / n
			for q in range(n):
				P.append(T * Transform3D(Basis.from_scale(Vector3(x / 10.0, 1, 1)), Vector3(q * x, 0, 0)))
			var a = T * Transform3D(Basis.IDENTITY, Vector3(de[i % 2], 0, 0))
			for q in range(6):
				B.append(a)
				a = a * ko
			if i == 1 or i == 3 or absf(S[i][0] + 380.0) > 5.0:      # mimo stredni tridu stoji sloupy na kraji
				for d in [6.0, 26.0, 46.0, 64.0, 84.0]:
					if d < de[i % 2]:
						var s = T * Transform3D(Basis(Vector3.UP, PI), Vector3(d, -0.009, 2.75))
						if absf(s.origin.z - z_hl(s.origin.x)) > 9.0:
							L1.append(s)
	for z in [345.0, 368.0]:
		L2.append(_tk(-380.0, z, PI * 0.5, 0.0))
	_dily("kolej_prima", P, 170.0, true)
	_dily("kolej_oblouk", B, 170.0, true)
	_dily("kolej_sloup", L2, 220.0)
	_dily("kolej_sloup1", L1, 220.0)
	for s in L1 + L2:
		H._zed(s.origin.x - 0.1, s.origin.z - 0.1, s.origin.x + 0.1, s.origin.z + 0.1, 6.0)
	# zastavky
	var i = 0
	for z in tram.zast:
		var n = z["n"]
		var d = Vector3(z["d"].x, 0, z["d"].y)
		var ry = atan2(-n.x, -n.z)           # celem ke koleji
		var o = z["p"] + n * 1.9
		_otoc(o, ry, [[Vector3(-0.0, 2.45, -0.2), Vector3(4.2, 0.12, 1.7), Color(0.27, 0.3, 0.34)], [Vector3(-2.0, 1.2, -0.95), Vector3(0.1, 2.4, 0.1), Color(0.27, 0.3, 0.34)], [Vector3(2.0, 1.2, -0.95), Vector3(0.1, 2.4, 0.1), Color(0.27, 0.3, 0.34)],
			[Vector3(0, 1.35, -0.98), Vector3(3.9, 1.7, 0.04), Color(0.62, 0.74, 0.8)], [Vector3(0, 0.5, -0.6), Vector3(3.0, 0.08, 0.45), Color(0.55, 0.36, 0.2)], [Vector3(-1.2, 0.25, -0.6), Vector3(0.08, 0.5, 0.4), Color(0.27, 0.3, 0.34)], [Vector3(1.2, 0.25, -0.6), Vector3(0.08, 0.5, 0.4), Color(0.27, 0.3, 0.34)],
			[Vector3(3.4, 1.5, 0.3), Vector3(0.08, 3.0, 0.08), Color(0.27, 0.3, 0.34)], [Vector3(3.4, 2.75, 0.3), Vector3(1.5, 0.75, 0.08), Color(0.88, 0.38, 0.1)]])
		var x = o - n * 0.0 + Basis(Vector3.UP, ry) * Vector3(3.4, 0, 0.3)
		for v in [0.0, PI]:
			var pp = x + Basis(Vector3.UP, ry + v) * Vector3(0, 0, 0.05)
			_lab("TRAMVAJ %d" % (z["l"] + 1), Vector3(pp.x, 2.93, pp.z), ry + v, 0.26, Color(1, 1, 1), 90.0)
			_lab(z["jm"], Vector3(pp.x, 2.6, pp.z), ry + v, 0.17, Color(1, 1, 1), 60.0)
		var w = o + n * 0.95
		var h = (d * 2.0).abs() + (n * 0.08).abs()
		H._zed(w.x - h.x, w.z - h.z, w.x + h.x, w.z + h.z, 2.4)
		for c in range(3):
			var m = load("res://models/clovek_%d.glb" % ((i + c) % 3)).instantiate()
			var q = z["p"] + n * 1.1 + d * (c * 1.3 - 1.5)
			m.position = q
			m.rotation.y = ry + PI * 0.5 + c * 0.4
			for g in m.find_children("*", "MeshInstance3D", true, false):
				g.visibility_range_end = 70.0
			cil.add_child(m)
			z["lide"].append(m)
		i += 1
	# namesti bez staveniste: dlazba, lavicky a zahony
	H._plocha(-352, 274, -298, 316, 0.004, H._mat("zem_kocky", 0.5))
	for x in [-342, -325, -308]:
		_q(Vector3(x, 0.25, 288), Vector3(6.0, 0.5, 3.0), Color(0.6, 0.58, 0.55), true)
		_q(Vector3(x, 0.52, 288), Vector3(5.5, 0.06, 2.5), Color(0.3, 0.2, 0.13))
		for k in range(8):
			_q(Vector3(x - 2.3 + k * 0.65, 0.68, 287.4 + (k % 3) * 0.6), Vector3(0.3, 0.3, 0.3), [Color(0.9, 0.2, 0.2), Color(0.95, 0.8, 0.2), Color(0.9, 0.45, 0.1)][k % 3])
		_q(Vector3(x, 0.48, 292), Vector3(2.2, 0.08, 0.5), Color(0.55, 0.36, 0.2), true)
		_q(Vector3(x, 0.22, 292), Vector3(1.8, 0.44, 0.3), Color(0.3, 0.3, 0.32))
	_uvitani("VÍTEJTE V KOLEJOVĚ\nlinky 1 a 2 jezdí\npozor na tramvaj")

func _uvitani(s):
	var p = Vector3(-248, 3.3, z_hl(-248) - 9.5)
	_q(p, Vector3(0.12, 2.4, 6.2), Color(0.8, 0.34, 0.08))
	for d in [-2.4, 2.4]:
		_q(p + Vector3(0, -2.25, d), Vector3(0.14, 2.1, 0.14), Color(0.35, 0.36, 0.38), true)
	var r = s.split("\n")
	for i in range(3):
		_lab(r[i], p + Vector3(0.08, 0.75 - i * 0.75, 0), PI * 0.5, 0.52, Color.WHITE, 120.0)

func _plot(a, b, c):
	var d = b - a
	var m = (a + b) * 0.5
	var rovne = Vector3(absf(d.x) + 0.05, 0.07, absf(d.y) + 0.05)
	for y in [0.3, 1.1, 1.9]:
		_q(Vector3(m.x, y, m.y), rovne, c)
	var n = maxi(1, int(d.length() / 3.0))
	for i in range(n + 1):
		var q = a.lerp(b, float(i) / n)
		_q(Vector3(q.x, 1.05, q.y), Vector3(0.1, 2.1, 0.1), c)
	H._zed(minf(a.x, b.x) - 0.1, minf(a.y, b.y) - 0.1, maxf(a.x, b.x) + 0.1, maxf(a.y, b.y) + 0.1, 2.2)

func _lab(s, p, ry, vel, c, dal):
	H.mesto._lab(cil, s, p, ry, vel, c).visibility_range_end = dal

func _cedule():
	for q in [[-240.0, PI * 0.5, -1.0, false], [-242.0, -PI * 0.5, 1.0, true], [-515.0, -PI * 0.5, 1.0, false], [-513.0, PI * 0.5, -1.0, true]]:
		H.kraj._znacka(Vector3(q[0], 0, z_hl(q[0]) + q[2] * 6.2), q[1], "KOLEJOV", q[3])
	_lab("NÁMĚSTÍ KOLEJOV", Vector3(-324, 3.2, 316.2), 0.0, 0.7, Color(1, 1, 1), 90.0)
	_q(Vector3(-324, 3.2, 316.1), Vector3(7.4, 0.95, 0.1), Color(0.75, 0.1, 0.1))
	for x in [-327.4, -320.6]:
		_q(Vector3(x, 1.8, 316.0), Vector3(0.12, 3.6, 0.12), Color(0.35, 0.36, 0.38), true)

func _zelen():
	var L = []
	for x in [-256, -300, -326, -352, -404, -430, -456, -478]:
		L.append(H._tr(x, z_hl(x) + 5.8, PI * 0.5))
	for x in [-284, -314, -340, -362, -416, -443, -466]:
		L.append(H._tr(x, z_hl(x) - 5.8, -PI * 0.5))
	for x in [-296, -328, -358, -402, -434, -464]:
		L.append(H._tr(x, 403.8, PI * 0.5))
	for z in [358, 380]:
		L.append(H._tr(-264.2, z, PI))
		L.append(H._tr(-495.8, z, 0.0))
	for z in [284, 312]:
		L.append(H._tr(-264.2, z, PI))
		L.append(H._tr(-495.8, z, 0.0))
	H.mnoho("lampa", L, 170.0)
	for l in L:
		H._zed(l.origin.x - 0.12, l.origin.z - 0.12, l.origin.x + 0.12, l.origin.z + 0.12, 6.0)
	var T = []
	var G = RandomNumberGenerator.new()
	G.seed = 1902
	for q in [[-346, 311], [-336, 311], [-314, 311], [-304, 311], [-446, 364], [-466, 362], [-430, 363], [-412, 364], [-326, 367], [-306, 368], [-290, 372], [-480, 362], [-420, 411], [-450, 412], [-390, 411], [-350, 412], [-310, 411], [-280, 410], [-476, 410], [-505, 330.0 + 6.0], [-506, 390], [-252, 340.0 - 8.0], [-248, 276], [-262.0, 256], [-498, 300], [-500, 282], [-496, 262], [-444, 318], [-452, 306], [-476, 280], [-478, 296]]:
		T.append(H._tr(q[0], q[1], G.randf() * TAU, G.randf_range(0.6, 1.0)))
		H._zed(q[0] - 0.2, q[1] - 0.2, q[0] + 0.2, q[1] + 0.2, 4.0)
	H.mnoho("strom", T, 260.0)
