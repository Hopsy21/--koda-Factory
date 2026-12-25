extends Node3D
# BARACKY S TOCNOU, okresni silnice, nove prejezdy, cizi vozovna v Hradejcine a domy navic
const Kolejov = preload("res://scripts/kolejov.gd")
var H = null
var kolejov : Variant = null
const K0 = [2.0, 38.0, 296.0, 352.0, 15.0]          # tocna Baracky (pod trolejemi)
const K1 = [5.0, 35.0, 452.0, 486.0, 13.0]          # osada Za trati
const K2 = [-656.0, -624.0, 40.0, 72.0, 13.0]       # Horni Kamenice
const K3 = [-1266.0, -1234.0, 24.0, 70.0, 14.0]     # dvur cizi vozovny
const K4 = [-520.0, -490.0, 452.0, 484.0, 13.0]     # Dolni Bohumin
const K5 = [130.0, 174.0, 246.0, 290.0, 22.0]        # Velky kruhak: tocna bez troleji, s odpocivarnou
const OHEN = Vector3(20, 0, 326)
# osy novych silnic [x, z, polomer zatacky]
const CARY = [
	[[20, 204, 0], [20, 297, 0]],
	[[20, 351, 0], [20, 453, 0]],
	[[2, 325, 0], [-110, 325, 30], [-200, 348, 40], [-330, 336, 40], [-440, 327, 40], [-574, 327, 0]],
	[[-598, 135.5, 0], [-640, 135.5, 14], [-640, 71, 0]],
	[[-1314, 150, 0], [-1250, 150, 14], [-1250, 69, 0]],
	[[-549, 407.5, 0], [-505, 407.5, 14], [-505, 453, 0]],
	[[152, 202, 0], [152, 247, 0]],
	[[131, 268, 0], [88, 277, 24], [20, 277, 0]],
	Kolejov.JIH]
# kde nove silnice krizi trat [bod, smer jizdy]
const PREJEZDY = [[Vector2(20, 430), Vector2(0, 1)], [Vector2(-640, 116), Vector2(0, -1)], [Vector2(-1250, 116), Vector2(0, -1)], [Vector2(-505, 430), Vector2(0, 1)]]
# rovna mista bez kopcu a nahodnych stromu
const MISTA = [Rect2(24, 362, 124, 64), Rect2(-119, 246, 136, 57), Rect2(70, 206, 112, 118), Rect2(-52, 200, 140, 188), Rect2(-32, 440, 104, 78), Rect2(-692, 4, 104, 96), Rect2(-1312, -22, 124, 118), Rect2(-556, 440, 104, 76), Rect2(-1572, 326, 286, 44), Rect2(-1300, 126, 40, 210), Rect2(-128, 160, 50, 56), Rect2(-216, 44, 15, 15), Rect2(-645, -112, 10, 120), Rect2(-1255, -112, 10, 130), Rect2(-227, -112, 10, 90), Kolejov.OBEC]
var osy = []                 # hotove osy silnic
var usek = []                # [a, b] rovne useky kvuli rychle vzdalenosti

func priprav():
	for c in CARY:
		osy.append(_obl(c))
		for i in range(c.size() - 1):
			usek.append([Vector2(c[i][0], c[i][1]), Vector2(c[i + 1][0], c[i + 1][1])])
	for c in [Kolejov.SEVER, Kolejov.STRED]:      # rozkopane ulice v Kolejove
		for i in range(c.size() - 1):
			usek.append([Vector2(c[i][0], c[i][1]), Vector2(c[i + 1][0], c[i + 1][1])])
	for k in [K0, K1, K2, K3, K4, K5]:
		var r = [Vector2(k[0], k[2]), Vector2(k[0], k[3]), Vector2(k[1], k[3]), Vector2(k[1], k[2])]
		for i in range(4):
			usek.append([r[i], r[(i + 1) % 4]])

func _obl(W):
	var R = []
	for i in range(W.size()):
		var b = Vector2(W[i][0], W[i][1])
		if W[i][2] <= 0.0:
			R.append(b)
			continue
		var p = b + (Vector2(W[i - 1][0], W[i - 1][1]) - b).normalized() * W[i][2]
		var q = b + (Vector2(W[i + 1][0], W[i + 1][1]) - b).normalized() * W[i][2]
		for k in range(9):
			var t = k / 8.0
			R.append(p.lerp(b, t).lerp(b.lerp(q, t), t))
	var O = []
	for i in range(R.size() - 1):
		var n = maxi(1, int(R[i].distance_to(R[i + 1]) / 2.0))
		for j in range(n):
			O.append(R[i].lerp(R[i + 1], float(j) / n))
	O.append(R[-1])
	return O

func od_cest(x, z):
	var q = Vector2(x, z)
	var m = 1e9
	for a in usek:
		m = minf(m, q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q, a[0], a[1])))
	return sqrt(m)

func rovina(x, z):
	# 0 = musi byt rovno (silnice, osady), 1 = kopce jako drive
	var r = smoothstep(20.0, 58.0, od_cest(x, z))
	if r <= 0.0:
		return 0.0
	for m in MISTA:
		r *= smoothstep(2.0, 40.0, H.kraj._od_rect(Vector2(x, z), m))
	return r

func zabrano(x, z):
	return od_cest(x, z) < 9.0 or MISTA.any(func(m): return m.grow(1.0).has_point(Vector2(x, z)))

func okruhy():
	return [K0, K1, K2, K3, K4, K5]

func body_c():
	# pro od_ctvrti: vsechny nove osy krom dlouhe okresni silnice
	var R = []
	for c in osy:
		R.append_array(c.filter(func(b): return b.x > -40.0 or b.x < -480.0))
	for k in okruhy():
		R.append_array(H._okruh(0.0, 2.0, k))
	return R

func dratuj():
	var a = _obl([[4, 206.2, 0], [17.8, 206.2, 9], [17.8, 293.8, 7], [-0.2, 293.8, 10], [-0.2, 354.2, 16], [40.2, 354.2, 16], [40.2, 293.8, 16], [22.2, 293.8, 1.5], [22.2, 206.2, 9], [36, 206.2, 0]])
	H._drat(a, false)
	H.stavby.drat("drat_tov", _obl([[86, 400, 0], [86, 379.5, 8], [18, 379.5, 9], [18, 353, 0]]))

func silnice():
	var asf = H._mat("zem_asfalt", 0.25)
	var bi = H._barva(Color(0.92, 0.92, 0.9))
	var y = -0.004
	for c in osy:
		y -= 0.0006
		var P = func(o):
			var R = []
			for i in range(c.size()):
				var d = (c[mini(i + 1, c.size() - 1)] - c[maxi(i - 1, 0)]).normalized()
				R.append(c[i] + Vector2(-d.y, d.x) * o)
			return R
		var kon = func(q): return minf(q.distance_to(c[0]), q.distance_to(c[-1])) < 7.5
		H._pas(P, -4.7, 4.7, y, asf, false)
		var kraje = kon
		if c == osy[2]:           # usti ulic v Kolejove
			kraje = func(q): return kon.call(q) or [-270.0, -380.0, -490.0].any(func(x): return absf(q.x - x) < 7.5)
		for s in [-4.4, 4.25]:
			H._pas(P, s, s + 0.15, 0.014, bi, false, 0, kraje)
		H._pas(P, -0.07, 0.07, 0.014, bi, false, 4, kon)
	for k in okruhy():
		y -= 0.0006
		var P = func(o): return H._okruh(o, 2.0, k)
		var usti = func(q): return osy.any(func(c): return minf(q.distance_to(c[0]), q.distance_to(c[-1])) < 6.5)
		H._pas(P, -4.7, 4.7, y, asf)
		for s in [-4.4, 4.25]:
			H._pas(P, s, s + 0.15, 0.014, bi, true, 0, usti)
		H._pas(P, -0.07, 0.07, 0.014, bi, true, 4, usti)
	# rozsirena usti krizovatek
	for q in [[20, 206, 0, 1], [20, 292, 0, -1], [20, 356, 0, 1], [-2, 325, -1, 0], [20, 448, 0, -1], [-568, 327, 1, 0], [-640, 76, 0, 1], [-1250, 74, 0, 1], [-505, 448, 0, -1], [152, 206, 0, 1], [152, 242, 0, -1], [126.5, 269, -1, 0], [24.5, 277, 1, 0]]:
		var a = Vector2(q[0], q[1])
		var d = Vector2(q[2], q[3])
		var n = Vector2(-d.y, d.x)
		H._roviny([a - n * 11.0, a + n * 11.0, a + n * 4.5 + d * 8.0, a - n * 4.5 + d * 8.0], -0.0075, asf)

var kusy = {}                # stavby po mistech, aby kazda mizela podle sve vlastni vzdalenosti
func _k(p, v, c, pev = false, rx = 0.0):
	var kl = Vector2i(int(floor(p.x / 120.0)), int(floor(p.z / 120.0)))
	if not kusy.has(kl):
		kusy[kl] = Node3D.new()
		add_child(kusy[kl])
	return H.vlaky._kv(kusy[kl], p, v, c if c is Material else H._barva(c), pev, rx)

func _ced(s, p, ry, w, h, c, nohy = false):
	_k(p, Vector3(w, h, 0.12) if absf(sin(ry)) < 0.5 else Vector3(0.12, h, w), c)
	if nohy:
		for x in [-w * 0.4, w * 0.4]:
			var q = p + Basis(Vector3.UP, ry) * Vector3(x, 0, 0)
			_k(Vector3(q.x, (p.y - h * 0.5) * 0.5, q.z), Vector3(0.1, p.y - h * 0.5, 0.1), Color(0.35, 0.36, 0.38), true)
	var r = s.split("\n")
	for a in [0.0, PI]:
		for i in range(r.size()):
			var v = h / r.size()
			var l = H.mesto._lab(self, r[i], p + Basis(Vector3.UP, ry + a) * Vector3(0, h * 0.5 - v * (i + 0.5), 0.09), ry + a, v * 0.62, Color.WHITE)
			l.pixel_size = minf(l.pixel_size, w * 0.92 / ThemeDB.fallback_font.get_string_size(r[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
			l.visibility_range_end = 120.0

func _skup(id, f):
	# samostatna skupina i s vlastnimi kusy, aby sla pozdeji zbourat
	var zal = kusy
	kusy = {}
	H.stavby.skupina(id, [self], func():
		f.call()
		for k in kusy.values():
			H.vlaky._sluc(k))
	kusy = zal

func _domy(D):
	for q in D:
		H._dum(q[0], q[1], q[2], q[3])

func postav():
	silnice()
	var J = -PI * 0.5
	var S = PI * 0.5
	# Baracky: chalupy podel ulice a kolem tocny
	_domy([["d_baracek_0", 4, 226, 0.0], ["d_baracek_1", 36, 226, PI], ["d_baracek_2", 4, 243, 0.0], ["d_baracek_3", 36, 243, PI], ["d_baracek_1", 61, 330, PI], ["d_baracek_0", 36, 260, PI], ["d_baracek_3", 4, 277, 0.0], ["d_baracek_2", 58, 296, PI],
		["d_baracek_2", -14, 303, 0.0], ["d_baracek_0", -14, 345, 0.0], ["d_baracek_1", 61, 313, PI], ["d_baracek_3", 61, 346, PI], ["d_baracek_0", 1, 369, S], ["d_baracek_2", 40, 369, S], ["d_kaplicka", 13, 341, S], ["d_garaze", 58, 256, PI], ["d_vodarna", 84, 300, 0.0], ["d_sklenik", -32, 300, 0.0], ["d_statek", -34, 348, S], ["d_rodinny_b", 58, 226, PI]])
	_domy([["d_cinzak_b", 106, 240, 0.0], ["d_cinzak_c", 106, 222, 0.0], ["d_rodinny_b", 114, 306, 0.0], ["d_panelak_c", 128, 334, S], ["d_panelak_b", 172, 334, S]])
	_domy([["d_hriste", 25, 309, 0.0]])
	# Za trati, Horni Kamenice, Dolni Bohumin a domy u okresni silnice
	_domy([["d_baracek_3", -13, 462, 0.0], ["d_statek", 52, 474, PI], ["d_baracek_1", 20, 503, S], ["d_sklenik", -14, 480, 0.0],
		["d_baracek_0", -674, 46, 0.0], ["d_rodinny_c", -676, 64, 0.0], ["d_baracek_2", -606, 48, PI], ["d_statek", -640, 20, J], ["d_kaplicka", -606, 66, PI],
		["d_rodinny_b", -541, 460, 0.0], ["d_baracek_1", -538, 478, 0.0], ["d_baracek_3", -472, 468, PI], ["d_rodinny", -505, 503, S],
		["d_rodinny", -66, 343, S], ["d_baracek_2", -96, 307, J], ["d_statek", -532, 309, J]])
	# mesto a Hradejcin: dalsi domy
	_domy([["d_cinzak_b", -94, 178, 0.0], ["d_cinzak_c", -94, 199, 0.0], ["d_garaze", -114, 199, 0.0], ["d_kiosek", 62, 55, S], ["d_kiosek", -1328, 226, PI]])
	_domy([["d_rodinny_b", -1548, 348, S], ["d_rodinny_c", -1530, 348, S], ["d_cinzak_b", -1505, 348, S], ["d_cinzak_c", -1480, 348, S], ["d_rodinny", -1456, 348, S], ["d_cinzak", -1370, 348, S], ["d_cinzak_b", -1346, 348, S], ["d_rodinny_c", -1322, 348, S],
		["d_cinzak_c", -1280, 178, PI], ["d_cinzak_b", -1280, 202, PI], ["d_rodinny_b", -1281, 272, PI], ["d_rodinny", -1281, 290, PI], ["d_vila", -1281, 310, PI]])
	_tocna()
	_skup("kruhak", _kruhak)
	_skup("kiosek", func(): H._dum("d_kiosek", 137, 306, S))
	_vozovna()
	_drobnosti()
	kolejov = Kolejov.new()
	kolejov.H = H
	kolejov.O = self
	add_child(kolejov)
	kolejov.postav()
	for k in kusy.values():
		H.vlaky._sluc(k)
	var L = []
	for z in [214, 235, 252, 269, 286]:
		L.append(H._tr(14.4, z, 0.0))
	for q in [[43.6, 310], [43.6, 338], [-3.6, 310], [-3.6, 340], [14.4, 366], [25.6, 400], [14.4, 440], [40.6, 470], [-0.6, 470], [-618.4, 56], [-661.6, 56], [-645.6, 100], [-1244.4, 134], [-1244.4, 90], [-499.4, 420], [-484.4, 468], [-525.6, 468], [-66, 331], [-96, 319], [-262, 348.6], [-372, 337.6], [-500, 321]]:
		L.append(H._tr(q[0], q[1], 0.0 if q[0] in [14.4, -3.6, -0.6, -661.6, -645.6, -525.6] else PI))
	H.mnoho("lampa", L, 170.0)
	# ovocne stromy v zahradach
	var T = []
	var G = RandomNumberGenerator.new()
	G.seed = 31
	for q in [[-8, 234], [-10, 252], [-8, 268], [50, 243], [48, 236], [96, 262], [100, 288], [112, 300], [176, 238], [180, 300], [146, 262], [158, 274], [146, 275], [158, 261], [-28, 318], [-24, 330], [76, 310], [74, 340], [31, 384], [60, 366], [-14, 372], [14, 316], [28, 338], [30, 330], [12, 330], [-6, 498], [44, 500], [-20, 450], [-664, 30], [-616, 26], [-690, 54], [-590, 56], [-530, 500], [-478, 496], [-460, 450], [-1540, 362], [-1492, 364], [-1360, 364]]:
		T.append(H._tr(q[0], q[1], G.randf() * TAU, G.randf_range(0.6, 1.0)))
		H._zed(q[0] - 0.2, q[1] - 0.2, q[0] + 0.2, q[1] + 0.2, 4.0)
	H.mnoho("strom", T, 260.0)

func _tocna():
	# ostruvek uprostred tocny s ohnistem
	var o = load("res://models/ohniste.glb").instantiate()
	o.position = OHEN
	add_child(o)
	for m in o.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 120.0
	H._plocha(17.5, 296 + 4.7, 22.5, 322.5, 0.006, H._mat("zem_beton", 0.4, Color(0.8, 0.72, 0.6)))
	_ced("BARÁČKY", Vector3(12.6, 0, 210.5) + Vector3(0, 2.4, 0), 0.0, 2.6, 0.7, Color(0.12, 0.36, 0.2), true)
	_ced("BARÁČKY – TOČNA", Vector3(-4.6, 0, 318.0) + Vector3(0, 2.4, 0), PI * 0.5, 3.4, 0.7, Color(0.12, 0.36, 0.2), true)

const ODP2 = Rect2(138, 283, 28, 13)
func _kruhak():
	# tocna bez troleji: nabijecka u zastavky, odpocivarna pro ridice, zahon uprostred
	var c = Vector3(152, 0, 268)
	for q in [[9.0, 0.25, Color(0.45, 0.43, 0.42)], [8.6, 0.42, Color(0.3, 0.2, 0.13)]]:
		var m = MeshInstance3D.new()
		m.mesh = CylinderMesh.new()
		m.mesh.top_radius = q[0]
		m.mesh.bottom_radius = q[0]
		m.mesh.height = q[1]
		m.material_override = H._barva(q[2])
		m.position = c + Vector3(0, q[1] * 0.5, 0)
		add_child(m)
	var G = RandomNumberGenerator.new()
	G.seed = 8
	for i in range(70):              # kvetiny
		var a = i * 2.4
		var r = 8.0 * sqrt((i + 0.5) / 70.0)
		_k(c + Vector3(cos(a) * r, 0.58, sin(a) * r), Vector3(0.34, 0.36, 0.34), [Color(0.85, 0.15, 0.2), Color(0.95, 0.75, 0.15), Color(0.9, 0.9, 0.95), Color(0.6, 0.25, 0.7)][i % 4])
	H._zed(c.x - 7.0, c.z - 7.0, c.x + 7.0, c.z + 7.0, 0.8)
	for r in [0.0, PI * 0.5]:
		_ced("VELKÝ KRUHÁK", c + Vector3(0, 2.6, 0), r, 6.0, 1.1, Color(0.1, 0.32, 0.6), r == 0.0)
	# odpocivarna
	var o = Vector3(152, 0, 309)
	H._plocha(140, 299, 166, 314, 0.005, H._mat("zem_beton", 0.35))
	_k(o + Vector3(0, 1.6, 0), Vector3(15, 3.2, 5.4), Color(0.9, 0.86, 0.76), true)
	_k(o + Vector3(0, 3.3, -0.5), Vector3(16, 0.22, 7.6), Color(0.12, 0.42, 0.24))
	_k(o + Vector3(0, 0.25, 0), Vector3(15.1, 0.5, 5.5), Color(0.45, 0.43, 0.42))
	for x in [-5.6, -3.2, 3.4]:
		_k(o + Vector3(x, 1.75, -2.72), Vector3(1.8, 1.2, 0.1), H.vlaky._okno_mat())
	_k(o + Vector3(0, 1.1, -2.74), Vector3(1.2, 2.2, 0.1), Color(0.15, 0.4, 0.3))
	_k(o + Vector3(6.1, 1.1, -2.74), Vector3(1.0, 2.1, 0.1), Color(0.2, 0.35, 0.6))
	_ced("ODPOČÍVÁRNA", o + Vector3(0, 2.75, -2.8), PI, 4.4, 0.6, Color(0.1, 0.4, 0.2))
	_ced("WC", o + Vector3(6.1, 2.5, -2.8), PI, 0.9, 0.4, Color(0.2, 0.35, 0.6))
	_k(o + Vector3(1.9, 0.95, -3.1), Vector3(0.9, 1.9, 0.7), Color(0.7, 0.12, 0.1), true)
	for x in [143.0, 161.0]:         # stoly s lavicemi
		_k(Vector3(x, 0.74, 302.5), Vector3(2.2, 0.08, 0.9), Color(0.55, 0.36, 0.2), true)
		_k(Vector3(x, 0.37, 302.5), Vector3(1.6, 0.7, 0.12), Color(0.3, 0.34, 0.38))
		for s in [-0.85, 0.85]:
			_k(Vector3(x, 0.45, 302.5 + s), Vector3(2.2, 0.07, 0.36), Color(0.55, 0.36, 0.2))
			_k(Vector3(x, 0.22, 302.5 + s), Vector3(1.8, 0.42, 0.1), Color(0.3, 0.34, 0.38))
	# nabijeci rameno nad zastavkou
	var ze = Color(0.15, 0.55, 0.25)
	_k(Vector3(163.5, 2.95, 297.2), Vector3(0.28, 5.9, 0.28), ze, true)
	_k(Vector3(163.0, 5.8, 293.6), Vector3(0.22, 0.2, 7.4), ze)
	_k(Vector3(161.8, 5.5, 291.8), Vector3(2.6, 0.12, 0.9), Color(0.3, 0.34, 0.38))
	_k(Vector3(164.6, 1.0, 297.4), Vector3(0.7, 2.0, 0.6), Color(0.93, 0.95, 0.94), true)
	_ced("NABÍJENÍ", Vector3(164.6, 1.6, 297.05), PI, 0.6, 0.3, ze)

func _vozovna():
	# vozovna jine firmy: do vozu ani do haly se nesmi
	var asf = H._mat("zem_asfalt", 0.25)
	H._plocha(-1296, 20, -1204, 74, -0.02, asf)
	var c = Vector3(-1250, 0, 0)
	var ze = Color(0.86, 0.84, 0.78)
	var cer = Color(0.62, 0.1, 0.12)
	_k(c + Vector3(0, 3.6, 0), Vector3(46, 7.2, 24), ze, true)
	_k(c + Vector3(0, 7.4, 0), Vector3(47, 0.4, 25), Color(0.3, 0.32, 0.35))
	_k(c + Vector3(0, 6.3, 12.05), Vector3(46.1, 1.1, 0.12), cer)
	for i in range(6):           # zavrena vrata
		var x = -19.0 + i * 7.6
		_k(c + Vector3(x, 2.4, 12.06), Vector3(5.6, 4.8, 0.14), Color(0.42, 0.5, 0.56))
		for j in range(5):
			_k(c + Vector3(x, 0.7 + j * 0.95, 12.15), Vector3(5.5, 0.07, 0.05), Color(0.25, 0.3, 0.34))
		_k(c + Vector3(x, 3.4, 12.17), Vector3(4.6, 0.6, 0.04), H.vlaky._okno_mat())
	_ced("DOPRAVA HRADĚJČÍN", c + Vector3(0, 6.3, 12.2), 0.0, 15.0, 0.9, cer)
	# plot s branou a vratnice
	var pl = Color(0.35, 0.38, 0.4)
	for q in [[-1297, 14, -1297, 76], [-1203, 14, -1203, 76], [-1297, 76, -1256.5, 76], [-1243.5, 76, -1203, 76]]:
		var a = Vector2(q[0], q[1])
		var b = Vector2(q[2], q[3])
		var m = (a + b) * 0.5
		var v = Vector3(absf(b.x - a.x) + 0.08, 0.06, absf(b.y - a.y) + 0.08)
		for y in [0.3, 1.0, 1.7]:
			_k(Vector3(m.x, y, m.y), v, pl)
		var n = int(a.distance_to(b) / 1.2)
		for i in range(n + 1):
			var p = a.lerp(b, float(i) / n)
			_k(Vector3(p.x, 0.95, p.y), Vector3(0.06, 1.9, 0.06), pl)
		H._zed(minf(a.x, b.x) - 0.1, minf(a.y, b.y) - 0.1, maxf(a.x, b.x) + 0.1, maxf(a.y, b.y) + 0.1, 1.9)
	_k(Vector3(-1259.5, 1.4, 80), Vector3(3.2, 2.8, 3.2), ze, true)
	_k(Vector3(-1259.5, 2.9, 80), Vector3(3.8, 0.2, 3.8), cer)
	_k(Vector3(-1257.85, 1.6, 80), Vector3(0.08, 1.0, 2.2), H.vlaky._okno_mat())
	_ced("CIZÍ VOZOVNA\nVOZY JSOU ZAMČENÉ", Vector3(-1240.2, 2.3, 77.0), 0.0, 3.4, 1.0, cer)
	_k(Vector3(-1240.2, 0.9, 76.9), Vector3(0.1, 1.8, 0.1), pl, true)
	for i in range(CIZI.size()):
		var z = CIZI[i]
		var b = H.vlaky._npc_novy(z[2], z[3], true)["b"]
		b.set_meta("cizi", true)
		b.global_transform = Transform3D(Basis(Vector3.UP, z[4]), Vector3(z[0], 0.02, z[1]))
		var l = H.mesto._lab(b, "H%d" % (101 + i * 3), Vector3(0.22, 0.8, -5.42), PI, 0.17, Color.WHITE)
		l.visibility_range_end = 40.0
		cizi.append(b)

const CIZI = [[-1284, 30, "century", Color(0.62, 0.1, 0.12), -PI * 0.5], [-1284, 38, "autobus", Color(0.62, 0.1, 0.12), -PI * 0.5], [-1284, 46, "century", Color(0.9, 0.88, 0.8), -PI * 0.5], [-1216, 30, "p20", Color(0.62, 0.1, 0.12), PI * 0.5], [-1216, 38, "century", Color(0.62, 0.1, 0.12), PI * 0.5], [-1216, 46, "autobus", Color(0.9, 0.88, 0.8), PI * 0.5], [-1250, 41, "p20", Color(0.9, 0.88, 0.8), 0.0]]
var cizi = []

func co():
	# u ciziho autobusu: dvere jsou zamcene
	var p = H.hrac.global_position
	if p.x > -1200.0 or p.x < -1300.0 or p.z > 80.0:
		return ""
	for b in cizi:
		var o = b.global_transform.affine_inverse() * p
		if absf(o.x) < 2.6 and absf(o.z) < 7.0:
			return "cizi"
	return ""

var zam = 0
func zamceno():
	H.zvuk3("cvak", H.hrac.global_position, 0.0, 0.7)
	H.zprava(["Zamčeno. Tenhle autobus patří Dopravě Hradějčín.", "Klika ani nehne. Klíče má jen jejich řidič.", "„Hej, co tam děláte? To není váš vůz!“ volá vrátný.", "Zamčené dveře. Ty máš doma trolejbusy."][zam % 4], 4.0)
	zam += 1

func _drobnosti():
	# baliky slamy, reklamy, autobusove cekani, plutky, pumpa na vodu
	var sl = H._barva(Color(0.85, 0.72, 0.34))
	for q in [[-70, 312], [-76, 316], [-84, 313], [-150, 352], [-158, 356], [-228, 322], [-222, 318], [-226, 362], [70, 480], [76, 486], [-660, 90], [-666, 86], [-470, 500]]:
		var y = H.kraj.zem(q[0], q[1])
		var m = MeshInstance3D.new()
		m.mesh = CylinderMesh.new()
		m.mesh.top_radius = 0.75
		m.mesh.bottom_radius = 0.75
		m.mesh.height = 1.3
		m.mesh.radial_segments = 14
		m.material_override = sl
		m.transform = Transform3D(Basis(Vector3.UP, q[0]) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(q[0], y + 0.72, q[1]))
		m.visibility_range_end = 200.0
		add_child(m)
		H._zed(q[0] - 0.7, q[1] - 0.7, q[0] + 0.7, q[1] + 0.7, 1.4, y)
	for q in [["LUX 2000\nPOHODLÍ NA CESTY", Vector3(-104, 0, 156), 0.0, Color(0.1, 0.25, 0.5)], ["LINKA A1\nHRADĚJČÍN – VOZOVNA", Vector3(-262, 0, 146), PI * 0.5, Color(0.55, 0.12, 0.1)], ["ROHLÍK S PÁRKEM\nNA BENZINCE", Vector3(-160, 0, 326), PI * 0.5, Color(0.75, 0.5, 0.05)], ["VÍTEJTE\nNA BARÁČKÁCH", Vector3(9, 0, 212.5), PI, Color(0.15, 0.4, 0.2)]]:
		var y = H.mesto.zem(q[1].x, q[1].z)
		var b = Basis(Vector3.UP, q[2])
		for x in [-1.9, 1.9]:
			var p = q[1] + b * Vector3(x, 0, 0)
			_k(Vector3(p.x, y + 1.13, p.z), Vector3(0.14, 2.26, 0.14), Color(0.35, 0.36, 0.38), true)
		_ced(q[0], Vector3(q[1].x, y + 3.2, q[1].z), q[2], 5.0, 1.9, q[3])
	# studna s pumpou na navsi, posta, lavicky u ohne nejsou potreba (klady)
	_k(Vector3(27, 0.4, 322), Vector3(1.4, 0.8, 1.4), Color(0.6, 0.58, 0.54), true)
	_k(Vector3(27, 1.3, 322), Vector3(0.16, 1.4, 0.16), Color(0.15, 0.35, 0.22))
	_k(Vector3(27.35, 1.6, 322), Vector3(0.6, 0.06, 0.06), Color(0.15, 0.35, 0.22))
	# parkoviste kamaradu u odpocivadla
	H.stavby.skupina("stani_kam", [], func():
		H._plocha(-217, 45.2, -201.6, 58, 0.0055, H._mat("zem_asfalt", 0.25))
		for i in range(4):
			H._plocha(-215.16 + i * 3.0, 45.6, -215.04 + i * 3.0, 50.4, 0.012, H._barva(Color(0.92, 0.92, 0.9))))
