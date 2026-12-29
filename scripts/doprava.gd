extends Node3D
# HERNI CAS, VLAKY PODLE JIZDNIHO RADU, PREJEZDY SE ZAVORAMI A DOPRAVA NPC
const Vozidlo = preload("res://scripts/vozidlo.gd")
var H = null

# ------------------------------------------------------------ CAS: 1 sekunda = 1 herni minuta
var cas = 20.0 * 60.0       # nova hra zacina ve 20:00, kdyz konci smena
var den = 1

func vikend(d = null):
	return int(den if d == null else d) % 7 in [6, 0]
var nebe_t = 0.0

func cas_text(m = -1.0):
	var x = int(cas if m < 0.0 else fposmod(m, 1440.0))
	return "%d:%02d" % [x / 60, x % 60]

# hodina -> [nebe nahore, obzor, slunce sila, barva slunce, okoli, okoli sila]
const KLICE = [[0.0, 2], [4.5, 2], [6.3, 1], [8.0, 0], [17.5, 0], [19.6, 1], [21.3, 2], [24.0, 2]]

func osvetleni(delta):
	if H.noc != 3:
		return
	var h = cas / 60.0
	var den_ = sin(PI * clampf((h - 5.2) / 15.6, 0.0, 1.0))
	H.slunce.rotation = Vector3(-0.22 - 0.85 * den_ if den_ > 0.02 else -0.8, 0.6 + (h - 13.0) * 0.11 if den_ > 0.02 else 0.6, 0)
	nebe_t -= delta
	if nebe_t > 0.0:
		return
	nebe_t = 1.0
	for i in range(KLICE.size() - 1):
		if h >= KLICE[i][0] and h <= KLICE[i + 1][0]:
			var k = smoothstep(KLICE[i][0], KLICE[i + 1][0], h)
			var a = H.DOBY[KLICE[i][1]]
			var b = H.DOBY[KLICE[i + 1][1]]
			var D = []
			for j in range(6):
				D.append(lerp(a[j], b[j], k))
			H.nasvit(D)
			tma = lerpf(float(KLICE[i][1]) * 0.5, float(KLICE[i + 1][1]) * 0.5, k)
			break
	_svetla_noc()

var tma = 0.0
var lampy: Variant = null
var npc_sv = {}

func _sv_mat(x):
	if not npc_sv.has(x.resource_name):
		npc_sv[x.resource_name] = x.duplicate()
	return npc_sv[x.resource_name]

func _svetla_noc():
	var n = [0.0, 0.5, 1.0, tma][H.noc]
	if lampy == null:
		lampy = []
		for mi in load("res://models/lampa.glb").instantiate().find_children("*", "MeshInstance3D", true, false):
			for i in range(mi.mesh.get_surface_count()):
				var m = mi.mesh.surface_get_material(i)
				if m.resource_name.begins_with("svetlo"):
					lampy.append(m)
	for m in lampy:
		m.emission_energy_multiplier = 0.2 + 3.0 * n
	for m in H.okna_sv:
		m.emission_energy_multiplier = 1.0 + 22.0 * n * (0.35 if cas < 300.0 and H.noc == 3 else 1.0)
	for k in npc_sv:
		if k.begins_with("lak2") or k.begins_with("zhasle"):
			continue
		npc_sv[k].emission_energy_multiplier = (0.2 + (3.0 if k.ends_with("svetlo_p") else 1.4) * n)

# ------------------------------------------------------------ TRAT
const VR = [[190, -92, 45], [-194, -92, 45], [-194, 116, 50], [-1760, 116, 70], [-1760, 430, 70], [190, 430, 45]]
const TEMENO = 0.1
const KO = 5.0                # vzdalenost os obou koleji
const K3 = 12.0               # treti kolej v Hradejcine (soupravy se Syslem), mereno od osy koleje 2
var K = []                    # koleje: [{B, DL}]; 0 = vnitrni (kolej 2, 809 a Regionova), 1 = vnejsi (kolej 1, RegioPanter)
var B = PackedVector2Array()  # osa koleje po 1 m
var DL = 0.0
var prejezdy = []             # {s, p, d, zav:[], zavreno, k, zvon}
var stanice = []              # {jm, s (na zaklade), sk [s na koleji], p (kam jit), zn (na znameni)}

static func rovnomerne(L, krok, uzavri = true):
	var R = PackedVector2Array()
	var n = L.size()
	var zb = 0.0
	for i in range(n if uzavri else n - 1):
		var a = L[i]
		var b = L[(i + 1) % n]
		var d = a.distance_to(b)
		while zb < d:
			R.append(a.lerp(b, zb / d))
			zb += krok
		zb -= d
	return R

func trat():
	var L = []
	var n = VR.size()
	for i in range(n):
		var p = Vector2(VR[i][0], VR[i][1])
		var a = (Vector2(VR[(i - 1 + n) % n][0], VR[(i - 1 + n) % n][1]) - p).normalized()
		var b = (Vector2(VR[(i + 1) % n][0], VR[(i + 1) % n][1]) - p).normalized()
		var r = float(VR[i][2])
		var c = p + (a + b) * r
		var u0 = (p + a * r - c).angle()
		var du = wrapf((p + b * r - c).angle() - u0, -PI, PI)
		for k in range(25):
			L.append(c + Vector2.from_angle(u0 + du * k / 24.0) * r)
	B = rovnomerne(L, 1.0)
	DL = float(B.size())
	var o = []
	for i in range(B.size()):
		var d = smer(i)
		o.append(B[i] + Vector2(-d.y, d.x) * KO)
	var zpet = Array(B)
	zpet.reverse()
	for q in [zpet, o]:
		var R = rovnomerne(q, 1.0)
		K.append({"B": R, "DL": float(R.size())})
	_trat_sysel()

var s_hl = 0.0                # poloha hlavniho nadrazi a Hradejcina na zakladni ose
var s_hr = 0.0

func _trat_sysel():
	# tam a zpet: hlavni nadrazi kolej 2 -> vyhybky -> kolej 1 -> Hradejcin kolej 3 -> vyhybky -> kolej 2 -> hlavni nadrazi
	s_hl = nej_s(STANICE[0][1])
	s_hr = nej_s(STANICE[5][1])
	var A = []
	var Z = []
	for i in range(int(s_hl) - 70, int(s_hr) + 71):
		var d = smer(i)
		var n = Vector2(-d.y, d.x)
		var o = KO * smoothstep(s_hl + 78.0, s_hl + 128.0, i) + (K3 - KO) * smoothstep(s_hr - 150.0, s_hr - 62.0, i)
		A.append(B[i] + n * o)
		Z.append(B[i] + n * K3 * smoothstep(s_hr - 205.0, s_hr - 62.0, i))
	Z.reverse()
	var q = {"A": rovnomerne(A, 1.0, false), "Z": rovnomerne(Z, 1.0, false), "B": B}
	var dh = smer(s_hr)
	var ph = B[int(s_hr)] + Vector2(-dh.y, dh.x) * K3
	q["a0"] = _nej2(q["A"], B[int(s_hl)])
	q["b0"] = _nej2(q["Z"], ph)
	q["LA"] = float(_nej2(q["A"], ph) - q["a0"])
	q["LB"] = float(_nej2(q["Z"], B[int(s_hl)]) - q["b0"])
	q["DL"] = q["LA"] + q["LB"]
	_mapuj(q)
	K.append(q)
	_trat_sever()

func _mapuj(q):
	# ktere misto na kolejich 1 a 2 to je (kvuli navestidlum)
	for w in [["A", 1], ["A", 0], ["Z", 1], ["Z", 0]]:
		var M = PackedInt32Array()
		var R = K[w[1]]["B"]
		var j = _nej2(R, q[w[0]][0])
		for x in q[w[0]]:
			for k in range(6):
				for e in [1, -1]:
					var u = (j + e + R.size()) % R.size()
					if R[u].distance_squared_to(x) < R[j].distance_squared_to(x):
						j = u
			M.append(j if R[j].distance_to(x) < 3.4 else -1)
		q[w[0] + str(w[1])] = M

func _nej2(L, q):
	var m = 1e9
	var o = 0
	for i in range(L.size()):
		var d = L[i].distance_squared_to(q)
		if d < m:
			m = d
			o = i
	return o

func _noha(x, tam, k = 2):
	var q = K[k]
	var R = q["A"] if tam else q["Z"]
	var y = clampf(q["a0"] + x if tam else q["b0"] + x - q["LA"], 0.0, R.size() - 1.001)
	return R[int(y)].lerp(R[int(y) + 1], y - int(y))

func kbod(k, s):
	if k >= 2:
		var y = fposmod(s, K[k]["DL"])
		return _noha(y, y <= K[k]["LA"], k)
	var R = K[k]["B"]
	var x = fposmod(s, K[k]["DL"])
	var i = int(x)
	return R[i % R.size()].lerp(R[(i + 1) % R.size()], x - i)

func nej_k(k, q):
	var m = 1e9
	var o = 0
	var R = K[k]["B"]
	for i in range(R.size()):
		var d = R[i].distance_squared_to(q)
		if d < m:
			m = d
			o = i
	return float(o)

func tam(v):
	# souprava se Syslem: jede tam (vepredu 854), nebo zpet (vepredu Sysel)
	return v["k"] < 2 or v["s"] <= K[v["k"]]["LA"]

func poloha(v, q):
	q += v.get("pz", 0.0)           # vyluka: vlak stoji nebo jede jinde nez podle jizdniho radu
	if v["k"] >= 2:
		return _noha(v["s"] + q, tam(v), v["k"])
	return kbod(v["k"], v["s"] + q)

func raw(k, s):
	return kbod(k, s)

var uz = {}                  # stare koleje po usecich A-G, aby je slo vymenit za nove
var usekem = true
func pismeno(p):
	if od_osy(p) >= 9.0 and not (p.x < -1300.0 and p.y > 0.0):
		return "G"
	if p.y > 320.0 or p.x > 150.0 and p.y > 12.0:
		return "A" if p.x > -574.0 else ("B" if p.x > -1100.0 else "C")
	if p.x < -574.0:
		return "C" if p.x < -1470.0 else "D"
	return "E" if p.x < 0.0 else "F"

func _kam(p):
	return uz[pismeno(p)] if usekem else self

# jmena nadrazi se daji zmenit jen tady (a v hlaseni: tvorba/hlaseni.py)
const STANICE = [["Těsto hl. n.", Vector2(0, -92), false], ["Nádraží Eko", Vector2(-1100, 430), true], ["Nádraží Kamenice", Vector2(-574, 116), false], ["Bohumín nad Ještědem", Vector2(-574, 430), false], ["Těsto město", Vector2(190, 12), false], ["Hradějčín", Vector2(-1470, 116), false]]

func bod(s):
	var x = fposmod(s, DL)
	var i = int(x)
	return B[i % B.size()].lerp(B[(i + 1) % B.size()], x - i)

func smer(s):
	return (bod(s + 1.0) - bod(s - 1.0)).normalized()

func nej_s(q):
	var m = 1e9
	var o = 0
	for i in range(B.size()):
		var d = B[i].distance_squared_to(q)
		if d < m:
			m = d
			o = i
	return float(o)

var mriz = {}                 # body koleji po ctvercich 32 m, at se vzdalenost pocita rychle
func od_trati(x, z):
	if mriz.is_empty():
		for R in [B, K[1]["B"], K[2]["A"], K[2]["Z"], K[3]["A"], K[3]["Z"]]:
			for i in range(0, R.size(), 4):
				var c = Vector2i(floori(R[i].x / 32.0), floori(R[i].y / 32.0))
				if not mriz.has(c):
					mriz[c] = PackedVector2Array()
				mriz[c].append(R[i])
	var q = Vector2(x, z)
	for st in STANICE:
		if st[1].distance_to(q) < (52.0 if st[0] in [STANICE[0][0], STANICE[5][0]] else 27.0):
			return 0.0
	if KOLEJOV_ST[1].distance_to(q) < 30.0:
		return 0.0
	for st in SEVER:
		if absf(st[1] - 4.0 - x) < 40.0 and absf(z - SZ - 4.0) < 27.0:
			return 0.0
	var m = 64.0 * 64.0
	var c = Vector2i(floori(x / 32.0), floori(z / 32.0))
	for i in range(-2, 3):
		for j in range(-2, 3):
			for p in mriz.get(c + Vector2i(i, j), []):
				m = minf(m, q.distance_squared_to(p))
	return sqrt(m)

func u_prejezdu(s, dal):
	for p in prejezdy:
		if absf(wrapf(s - p["s"], -DL * 0.5, DL * 0.5)) < dal:
			return true
	return false

var pis_b = []
func _pas(o1, o2, y1, y2, m, vynech, svisle = false):
	if pis_b.is_empty():
		pis_b = range(B.size() / 2).map(func(i): return pismeno(bod(i * 2 + 1)))
	# pruh podel trati po dilech 240 m; svisle = bok kolejnice
	var n = B.size() / 2
	var mm = m.duplicate()
	mm.cull_mode = BaseMaterial3D.CULL_DISABLED
	var d0 = 0
	while d0 < n:                # dilek konci i tam, kde zacina dalsi usek trati
		var u = pis_b[d0]
		var d1 = d0 + 1
		while d1 < n and d1 % 120 != 0 and pis_b[d1] == pis_b[d0]:
			d1 += 1
		_pas_dil(o1, o2, y1, y2, mm, vynech, svisle, d0, d1, u)
		d0 = d1

func _pas_dil(o1, o2, y1, y2, mm, vynech, svisle, d0, d1, u):
	pec_n += 1
	var mi = MeshInstance3D.new()
	mi.mesh = H.Pec.dej("k%d" % pec_n, func(): return _pas_mesh(o1, o2, y1, y2, vynech, svisle, d0, d1))
	mi.material_override = mm
	mi.visibility_range_end = 480.0 if absf(o2 - o1) > 1.0 else 260.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	uz[u].add_child(mi)
	H.mesto.Sluc.P.append([mi, "%d %s %d" % [d0, mm.albedo_color, mi.visibility_range_end]])

var pec_n = 0
func _pas_mesh(o1, o2, y1, y2, vynech, svisle, d0, d1):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(d0, d1):
		if vynech > 0.0 and u_prejezdu(i * 2 + 1, vynech):
			continue
		var q = []
		for k in [i * 2, i * 2 + 2]:
			var p = bod(k)
			var d = smer(k)
			var r = Vector2(-d.y, d.x)
			var a = p + r * o1
			var b = p + r * o2
			var j = -0.06 if vynech == 0.0 and u_prejezdu(k, 6.0) else 0.0
			q.append([Vector3(a.x, y1 + j, a.y), Vector3(b.x, y2 + j, b.y)])
		for v in [q[0][0], q[1][0], q[0][1], q[1][0], q[1][1], q[0][1]]:
			st.set_normal(Vector3.UP if not svisle else (q[0][1] - q[0][0]).cross(q[1][0] - q[0][0]).normalized())
			st.add_vertex(v)
	return st.commit()

func _pas_po(L, o1, o2, y1, y2, m, svisle = false):
	# totez podel libovolne cary (kolej 3 a spojky mezi kolejemi)
	var D_ = {}
	for i in range(1, L.size() - 2):
		var u = _kam(L[i])
		if not D_.has(u):
			D_[u] = SurfaceTool.new()
			D_[u].begin(Mesh.PRIMITIVE_TRIANGLES)
		var st = D_[u]
		var q = []
		for k in [i, i + 1]:
			var d = (L[k + 1] - L[k - 1]).normalized()
			var a = L[k] + Vector2(-d.y, d.x) * o1
			var b = L[k] + Vector2(-d.y, d.x) * o2
			q.append([Vector3(a.x, y1, a.y), Vector3(b.x, y2, b.y)])
		for v in [q[0][0], q[1][0], q[0][1], q[1][0], q[1][1], q[0][1]]:
			st.set_normal(Vector3.UP if not svisle else (q[0][1] - q[0][0]).cross(q[1][0] - q[0][0]).normalized())
			st.add_vertex(v)
	for u in D_:
		var mi = MeshInstance3D.new()
		mi.mesh = D_[u].commit()
		mi.material_override = m.duplicate()
		mi.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
		mi.visibility_range_end = 300.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		u.add_child(mi)

func _zhlavi():
	# spojky mezi kolejemi, kolej 3 v Hradejcine a navestidla
	var q = K[2]
	var be = H._mat("zem_beton", 0.5, Color(0.6, 0.56, 0.52))
	var ko = H._barva(Color(0.5, 0.47, 0.44))
	ko.metallic = 0.5
	ko.roughness = 0.4
	var nA = q["A"].size()
	var nZ = q["Z"].size()
	for L in [q["A"].slice(int(q["a0"]) + 70, int(q["a0"]) + 136), q["A"].slice(nA - 226, nA - 1), q["Z"].slice(70, 282)]:
		_kolej_po(L, be, ko)
	# zarazedlo na konci koleje 3
	var e = q["A"][nA - 2]
	var de = (q["A"][nA - 2] - q["A"][nA - 6]).normalized()
	_zarazedlo(e, de)
	# vyhybky: [misto na care A/Z, ktera cara, jmeno]
	for w in [["A", int(q["a0"]) + 78, 1.0, "1"], ["A", int(q["a0"]) + 128, -1.0, "2"], ["A", nA - 221, 1.0, "3"], ["Z", 132, 1.0, "4"], ["Z", 275, -1.0, "5"]]:
		_vyhybka(q[w[0]], w[0], w[1], w[2], w[3])
	# navestidla: pred stanici, za stanici a mezi nimi
	for k in [0, 1]:
		var D = K[k]["DL"]
		var L = []
		for i in [0, 2, 3, 5]:
			var s = stanice[i]["sk"][k]
			L.append(fposmod(s - ({0: 150.0, 5: 235.0}.get(i, 120.0) if k == 1 or i == 0 else 120.0), D))
			L.append(fposmod(s + 62.0, D))
		L.sort()
		var V = []
		for i in range(L.size()):
			V.append(L[i])
			var d = fposmod(L[(i + 1) % L.size()] - L[i], D)
			var n = int(d / 420.0)
			for j in range(1, n):
				V.append(fposmod(L[i] + d * j / n, D))
		V.sort()
		for i in range(V.size()):
			navesti[k].append({"s": V[i], "l": fposmod(V[(i + 1) % V.size()] - V[i], D), "cerv": false, "rez": null, "m": _navestidlo(k, V[i])})
	navesti_sys = [_navestidlo(2, 62.0), _navestidlo(2, q["LA"] + 60.0)]

func _kolej_po(L, be, ko):
	_pas_po(L, -1.6, 1.6, 0.018, 0.018, be)
	for s in [-0.72, 0.72]:
		_pas_po(L, s - 0.035, s + 0.035, TEMENO - 0.004, TEMENO - 0.004, ko)
		for e in [-0.035, 0.035]:
			_pas_po(L, s + e, s + e, 0.02, TEMENO - 0.004, ko, true)
	# prazce
	var T = []
	for i in range(1, L.size() - 1):
		if od_osy(L[i]) < 0.35:
			continue
		var d = (L[i + 1] - L[i - 1]).normalized()
		T.append(Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), Vector3(L[i].x, 0.032, L[i].y)))
	_mnoho_kv(T, Vector3(0.2, 0.06, 2.3), Color(0.27, 0.22, 0.18), 130.0)

func _kus(L):
	# kolej s troleji a stozary podel cary
	var be = H._mat("zem_beton", 0.5, Color(0.6, 0.56, 0.52))
	var ko = H._barva(Color(0.5, 0.47, 0.44))
	ko.metallic = 0.5
	ko.roughness = 0.4
	_kolej_po(L, be, ko)
	var dr = H._barva(Color(0.2, 0.17, 0.14))
	_pas_po(L, -0.035, 0.035, DRAT, DRAT, dr)
	_pas_po(L, 0.0, 0.0, DRAT - 0.035, DRAT + 0.035, dr, true)
	_pas_po(L, -0.03, 0.03, DRAT + 0.95, DRAT + 0.95, dr)
	for i in range(16, L.size() - 4, 34):
		var d = (L[i + 1] - L[i - 1]).normalized()
		var r = Vector2(-d.y, d.x)
		for st in [5.6, -5.6]:
			var a = L[i] + r * st
			if minf(od_osy(a), _u_severu(a)) < 2.8 or stanice[4]["u"].position.distance_to(Vector3(a.x, 0, a.y)) < 11.0 or sloupy.any(func(x): return x.distance_to(a) < 9.0):
				continue
			sloupy.append(a)
			H.mesto.kvadr(Vector3(a.x, 3.6, a.y), Vector3(0.22, 7.2, 0.22), H._barva(Color(0.45, 0.49, 0.5)), true, 0.0, _kam(a))
			var c = (a + L[i]) * 0.5
			H.mesto.kvadr(Vector3(c.x, DRAT + 0.98, c.y), Vector3(5.6, 0.07, 0.07), H._barva(Color(0.45, 0.49, 0.5)), false, atan2(-r.y, r.x), _kam(a))
			break

func _zarazedlo(e, de):
	var z = Node3D.new()
	z.transform = Transform3D(Basis(Vector3.UP, atan2(-de.y, de.x)), Vector3(e.x, 0, e.y))
	add_child(z)
	for y in [-0.7, 0.7]:
		_kv(z, Vector3(0, 0.6, y), Vector3(0.25, 1.2, 0.25), H._barva(Color(0.2, 0.2, 0.22)))
	_kv(z, Vector3(-0.1, 1.05, 0), Vector3(0.3, 0.35, 2.4), H._barva(Color(0.8, 0.12, 0.08)))

func _vyhybka(L, leg, i, str_, jm):
	var c = L[i]
	var d = (L[i + 1] - L[i - 1]).normalized()
	var p = c + Vector2(-d.y, d.x) * 2.5 * str_
	var u = Node3D.new()
	u.transform = Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), Vector3(p.x, 0, p.y))
	add_child(u)
	_kv(u, Vector3(0, 0.16, 0), Vector3(0.7, 0.3, 0.5), H._barva(Color(0.22, 0.23, 0.25)), false)
	_kv(u, Vector3(0, 0.12, -1.2 * str_), Vector3(0.06, 0.06, 2.0), H._barva(Color(0.45, 0.45, 0.47)), false)
	var te = Node3D.new()
	te.position = Vector3(0, 0.62, 0)
	u.add_child(te)
	H.mesto.kvadr(Vector3.ZERO, Vector3(0.34, 0.5, 0.34), H._barva(Color(0.05, 0.05, 0.06)), false, 0.0, te)
	for ry in [0.0, PI * 0.5, PI, -PI * 0.5]:
		var l = H.mesto._lab(te, "↑" if absf(sin(ry)) > 0.5 else "●", Basis(Vector3.UP, ry) * Vector3(0, 0, 0.175), ry, 0.34, Color(1, 1, 0.95))
		l.shaded = false
		l.visibility_range_end = 60.0
	var l2 = H.mesto._lab(u, jm, Vector3(0.36, 0.2, 0), PI * 0.5, 0.18, Color.WHITE)
	l2.visibility_range_end = 25.0
	vyhybky.append({"te": te, "leg": leg, "i": i, "u": 0.0, "cil": 0.0})

func od_osy(p):
	var m = 1e9
	for R in [K[0]["B"], K[1]["B"]]:
		var j = nej_blizko(R, p)
		m = minf(m, R[j].distance_to(p))
	return m

func nej_blizko(R, p):
	var m = 1e9
	var o = 0
	for i in range(0, R.size(), 12):
		var d = R[i].distance_squared_to(p)
		if d < m:
			m = d
			o = i
	var c = o
	for i in range(c - 12, c + 13):
		var j = (i + R.size()) % R.size()
		if R[j].distance_squared_to(p) < m:
			m = R[j].distance_squared_to(p)
			o = j
	return o

func _mnoho_kv(T, v, c, dal, mat: Variant = null):
	var D_ = {}
	for x in T:
		var u = _kam(Vector2(x.origin.x, x.origin.z))
		if not D_.has(u):
			D_[u] = []
		D_[u].append(x)
	for u in D_:
		_mnoho_u(u, D_[u], v, c, dal, mat)

func _mnoho_u(u, T, v, c, dal, mat):
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = BoxMesh.new()
	mm.mesh.size = v
	mm.instance_count = T.size()
	for i in range(T.size()):
		mm.set_instance_transform(i, T[i])
	var m = MultiMeshInstance3D.new()
	m.multimesh = mm
	m.material_override = H._barva(c) if mat == null else mat
	m.visibility_range_end = dal
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	u.add_child(m)

# ------------------------------------------------------------ NAVESTIDLA A VYHYBKY
var navesti = [[], []]        # pro kolej 2 a 1: {s, l delka useku za nim, cerv, rez, m}
var navesti_sys = []          # odjezdova navestidla soupravy se Syslem (hlavni nadrazi, Hradejcin kolej 3)
var vyhybky = []
var nav_m = {}

func _nav_mat(c, sviti):
	var kl = str(c) + str(sviti)
	if not nav_m.has(kl):
		var m = StandardMaterial3D.new()
		m.albedo_color = c if sviti else c.darkened(0.85)
		if sviti:
			m.emission_enabled = true
			m.emission = c
			m.emission_energy_multiplier = 4.0
		nav_m[kl] = m
	return nav_m[kl]

func _navestidlo(k, s):
	# stozar vpravo od koleje, svetla proti vlaku; vraci [zelena, cervena]
	var a = kbod(k, s)
	var d = (kbod(k, s + 1.0) - kbod(k, s - 1.0)).normalized()
	var p = a + Vector2(-d.y, d.x) * 2.55
	var u = Node3D.new()
	u.transform = Transform3D(Basis(Vector3(-d.y, 0, d.x), Vector3.UP, Vector3(-d.x, 0, -d.y)), Vector3(p.x, 0, p.y))
	add_child(u)
	var se = H._barva(Color(0.55, 0.57, 0.6))
	H.mesto.kvadr(Vector3(0, 2.1, 0), Vector3(0.13, 4.2, 0.13), se, false, 0.0, u)
	for i in range(4):
		H.mesto.kvadr(Vector3(0, 1.1 + i * 0.5, 0.02), Vector3(0.15, 0.25, 0.13), H._barva(Color(0.8, 0.1, 0.08) if i % 2 == 0 else Color(0.95, 0.95, 0.93)), false, 0.0, u)
	H.mesto.kvadr(Vector3(0, 4.3, 0), Vector3(0.5, 1.15, 0.14), H._barva(Color(0.04, 0.04, 0.05)), false, 0.0, u)
	_sluc(u)
	var R = []
	for y in [4.6, 4.05]:
		var g = MeshInstance3D.new()
		g.mesh = SphereMesh.new()
		g.mesh.radius = 0.15
		g.mesh.height = 0.3
		g.mesh.radial_segments = 12
		g.mesh.rings = 6
		g.position = Vector3(0, y, 0.09)
		g.visibility_range_end = 380.0
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		u.add_child(g)
		R.append(g)
	_nav_sviti(R, false)
	return R

func _nav_sviti(m, cerv):
	m[0].material_override = _nav_mat(Color(0.1, 0.95, 0.35), not cerv)
	m[1].material_override = _nav_mat(Color(1.0, 0.08, 0.05), cerv)

var useky = []                # kde vsude prave neco stoji nebo jede: [vlak, kolej, misto]

func _obsad():
	useky.clear()
	for v in vlaky:
		var q = -v["pul"]
		while q <= v["pul"] + 0.1:
			if v["k"] < 2:
				useky.append([v, v["k"], fposmod(v["s"] + q, K[v["k"]]["DL"])])
			else:
				for k in [0, 1]:
					var x = _sys_na(v, q, k)
					if x >= 0:
						useky.append([v, k, float(x)])
			q += v["pul"] * 0.25
	if H.zav != null:
		H.zav.obsad(useky)

func _sys_na(v, q, k):
	# cislo mista na koleji k, kde je bod soupravy se Syslem; -1 = je jinde
	var Q = K[v["k"]]
	var t = tam(v)
	var y = int(Q["a0"] + v["s"] + q if t else Q["b0"] + v["s"] - Q["LA"] + q)
	var M = Q[("A" if t else "Z") + str(k)]
	return M[clampi(y, 0, M.size() - 1)]

func _usek_volny(k, i, v):
	var n = navesti[k][i]
	if n["rez"] != null and n["rez"] != v:
		return false
	for u in useky:
		if u[1] == k and u[0] != v and fposmod(u[2] - n["s"], K[k]["DL"]) < n["l"]:
			return false
	return true

func _usek_cislo(k, s):
	for i in range(navesti[k].size()):
		if fposmod(s - navesti[k][i]["s"], K[k]["DL"]) < navesti[k][i]["l"]:
			return i
	return 0

func _cesta_sys(v):
	# useky, pres ktere souprava se Syslem odjede po vyhybkach ze stanice
	var Q = K[2]
	var R = []
	var od = 60 if v["stoji"] == 0 else 62
	for k in [0, 1]:
		var M = Q[("A" if v["stoji"] == 0 else "Z") + str(k)]
		for x in range(od, od + 170, 6):
			var y = M[int(Q["a0"] if v["stoji"] == 0 else Q["b0"]) + x]
			if y >= 0:
				var c = [k, _usek_cislo(k, y)]
				if not c in R and not (v["stoji"] == 0 and k == 0):
					R.append(c)
	return R

func povoleno(v):
	# kolik metru smi vlak ujet, nez narazi na navestidlo Stuj (1e9 = volno)
	var m = 1e9
	if v["k"] == 3:
		m = _povol_sever(v)
		if v["stoji"] == 4:
			return minf(m, _cesta_mesto(v))
		if v.get("cesta", null) != null and v["s"] > 130.0 + v["pul"]:
			_pust_cestu(v)
		if not tam(v):
			return m
	if v["k"] == 2:
		if v["stoji"] in [0, 5]:
			if v.get("cesta", null) != null:
				return 1e9
			var pl = plan(v["i"])
			if pl[1] == v["stoji"] and pl[4] > 1.2:      # cestu pres vyhybky si zabere az tesne pred odjezdem
				return 1e9
			var C = _cesta_sys(v)
			for c in C:
				if not _usek_volny(c[0], c[1], v):
					return 0.0
			for c in C:
				navesti[c[0]][c[1]]["rez"] = v
			v["cesta"] = C
			return 1e9
		if v.get("cesta", null) != null:          # opustene useky zase uvolni
			var x = v["s"] - (0.0 if tam(v) else K[2]["LA"])
			if x > 62.0 + v["pul"] * 2.0:
				_pust_cestu(v)
	var k = v["k"]
	var s = v["s"] + v["pul"]
	if k >= 2:
		k = 1 if tam(v) else 0
		s = _sys_na(v, v["pul"], k)
		if s < 0:
			return m
	for i in range(navesti[k].size()):
		var d = fposmod(navesti[k][i]["s"] - s, K[k]["DL"])
		if d < 260.0 and d < m and not _usek_volny(k, i, v):
			m = d
	return m

func _pust_cestu(v):
	for c in v["cesta"]:
		navesti[c[0]][c[1]]["rez"] = null
	v["cesta"] = null

func _useky_mesto():
	# useky koleje 1, na ktere vlak ze severni trati najede vyhybkou z koleje 3 v Testo meste
	var R = []
	for x in range(40, 150, 5):
		var y = K[3]["A1"][K[3]["a0"] + x]
		if y >= 0:
			var c = [1, _usek_cislo(1, y)]
			if not c in R:
				R.append(c)
	return R

func _cesta_mesto(v):
	if v.get("cesta", null) != null:
		return 1e9
	var pl = plan(v["i"])
	if pl[1] == 4 and pl[4] > 1.2:
		return 1e9
	var C = _useky_mesto()
	for c in C:
		if not _usek_volny(c[0], c[1], v):
			return 0.0
	for c in C:
		navesti[c[0]][c[1]]["rez"] = v
	v["cesta"] = C
	return 1e9

var nav_t = 0.0

func _navesti_krok(delta):
	for w in vyhybky:
		if w["u"] != w["cil"]:
			w["u"] = move_toward(w["u"], w["cil"], delta * 1.6)
			w["te"].rotation.y = w["u"]
	nav_t -= delta
	if nav_t > 0.0:
		return
	nav_t = 0.15             # staci par prepoctu za sekundu
	_obsad()
	for k in [0, 1]:
		for i in range(navesti[k].size()):
			var n = navesti[k][i]
			var c = not _usek_volny(k, i, null)
			if c != n["cerv"]:
				n["cerv"] = c
				_nav_sviti(n["m"], c)
	_nav_sever()
	for w in vyhybky:
		if w["leg"].length() > 1:
			var bl = false
			for v in vlaky:
				if v["k"] == 3 and tam(v) == (w["leg"] == "A3"):
					var y = v["s"] + K[3]["a0"] if tam(v) else v["s"] - K[3]["LA"] + K[3]["b0"]
					bl = bl or w["i"] - y > -v["pul"] - 5.0 and w["i"] - y < 200.0
			w["cil"] = PI * 0.5 if bl else 0.0
	for v in vlaky:
		if v["k"] == 2:
			var jede = v.get("cesta", null) != null
			_nav_sviti(navesti_sys[0], not (jede and tam(v)))
			_nav_sviti(navesti_sys[1], not (jede and not tam(v) or jede and v["stoji"] == 5))
			for w in vyhybky:
				var y = v["s"] + K[2]["a0"] if tam(v) else v["s"] - K[2]["LA"] + K[2]["b0"]
				var leg = "A" if tam(v) and v["stoji"] != 5 else "Z"
				var bl = absf(w["i"] - y) < 260.0 and leg == w["leg"] and (jede or v["stoji"] < 0)
				if w["leg"].length() == 1:
					w["cil"] = PI * 0.5 if bl else 0.0

func _kv(u, p, v, m, pevny = true, rx = 0.0):
	var mi = H.mesto.kvadr(p, v, m, false, 0.0, u)
	mi.rotation.x = rx
	if pevny:
		var cs = CollisionShape3D.new()
		cs.shape = BoxShape3D.new()
		cs.shape.size = v
		cs.transform = u.transform * mi.transform
		H.pevne.add_child(cs)
	return mi

func postav():
	_zvuky_nacti()
	for u in ["A", "B", "C", "D", "E", "F", "G"]:
		uz[u] = Node3D.new()
		uz[u].name = "Usek_" + u
		add_child(uz[u])
	for q in [Vector2(-194, -22), Vector2(-241, 116)]:
		var s = nej_s(q)
		var i = H.mesto._nej(H.mesto.P, bod(s))
		s = nej_s(H.mesto.P[i])
		prejezdy.append({"s": s, "p": bod(s), "i": i, "d": (H.mesto.P[i + 1] - H.mesto.P[i - 1]).normalized(), "sk": [], "zav": [], "zavreno": false, "k": 1.4, "zvon": null})
	for q in H.osada.PREJEZDY:
		prejezdy.append({"s": nej_s(q[0]), "p": Vector2.ZERO, "i": 0, "d": q[1], "osa": q[0], "sk": [], "zav": [], "zavreno": false, "k": 1.4, "zvon": null})
		prejezdy[-1]["p"] = bod(prejezdy[-1]["s"])
	for p in prejezdy:
		var d = smer(p["s"])
		p["p"] = p["p"] + Vector2(-d.y, d.x) * KO * 0.5
		p["sk"] = [nej_k(0, p["p"]), nej_k(1, p["p"])]
		p["sk"].append([_nej2(K[2]["A"], p["p"]) - K[2]["a0"], _nej2(K[2]["Z"], p["p"]) - K[2]["b0"] + K[2]["LA"]])
	_pas(-1.6, KO + 1.6, 0.025, 0.025, H._mat("zem_beton", 0.5, Color(0.6, 0.56, 0.52)), 6.0)
	var ko = H._barva(Color(0.5, 0.47, 0.44))
	ko.metallic = 0.5
	ko.roughness = 0.4
	for s in [-0.72, 0.72, KO - 0.72, KO + 0.72]:
		_pas(s - 0.035, s + 0.035, TEMENO, TEMENO, ko, 0.0)
		_pas(s - 0.035, s - 0.035, 0.02, TEMENO, ko, 0.0, true)
		_pas(s + 0.035, s + 0.035, 0.02, TEMENO, ko, 0.0, true)
	var dr = H._barva(Color(0.2, 0.17, 0.14))
	for s in [0.0, KO]:            # trolej nad obema kolejemi
		_pas(s - 0.035, s + 0.035, DRAT, DRAT, dr, 0.0)
		_pas(s, s, DRAT - 0.035, DRAT + 0.035, dr, 0.0, true)
		_pas(s - 0.03, s + 0.03, DRAT + 0.95, DRAT + 0.95, dr, 0.0)
	await H._krok(0.52, "Pokládám pražce")
	_stozary()
	var bm = BoxMesh.new()
	bm.size = Vector3(0.2, 0.06, 2.3)
	var pr = H._barva(Color(0.27, 0.22, 0.18))
	for k in range(0, B.size(), 80):
		var D_ = {}
		var stred = bod(k + 40)
		for i in range(k, mini(k + 80, B.size())):
			if not u_prejezdu(i, 5.0):
				var d = smer(i)
				var u = pis_b[mini(i / 2, pis_b.size() - 1)]
				if not D_.has(u):
					D_[u] = []
				D_[u].append(Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), Vector3(B[i].x - stred.x, 0.035, B[i].y - stred.y)))
				D_[u].append(Transform3D(D_[u][-1].basis, D_[u][-1].origin + Vector3(-d.y, 0, d.x) * KO))
		for u in D_:
			var mm = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = bm
			mm.instance_count = D_[u].size()
			for i in range(D_[u].size()):
				mm.set_instance_transform(i, D_[u][i])
			var m = MultiMeshInstance3D.new()
			m.multimesh = mm
			m.material_override = pr
			m.position = Vector3(stred.x, 0, stred.y)
			m.visibility_range_end = 130.0
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			uz[u].add_child(m)
	for p in prejezdy:
		_prejezd(p)
	await H._krok(0.55, "Stavím nádraží")
	for q in STANICE:
		if stanice.is_empty():
			H.stavby.skupina("hl_n", [self], func(): _stanice(q[0], nej_s(q[1]), q[2]))
		else:
			H.stavby.skupina("st_%d" % stanice.size(), [self], func(): _stanice(q[0], nej_s(q[1]), q[2]))
		await H._krok(0.55 + stanice.size() * 0.004, "Stavím nádraží")
	usekem = false
	H.stavby.skupina("odst", [self], _odstavna)
	H.stavby.skupina("+odst", [self], _odstavna)
	usekem = true
	_zhlavi()
	_postav_sever()
	H.stavby.skupina("st_%d" % stanice.size(), [self], func(): _stanice(KOLEJOV_ST[0], nej_s(KOLEJOV_ST[1]), true))
	await H._krok(0.59, "Vlaky vyjíždějí")
	for i in range(VLAKY.size()):
		_vlak(i)
	for x in stanice:
		H.stavby.uvnitr("hl_n" if x["velka"] else "st_%d" % stanice.find(x), func(): _rad_cedule(x))
		_sluc(x["u"])
	await H._krok(0.63, "Sázím stromy")
	_trasy()
	# stromky podel trati
	var T = []
	var G = RandomNumberGenerator.new()
	G.seed = 77
	for i in range(0, B.size(), 6):
		var d = smer(i)
		for st in [-1.0, 1.0]:
			if G.randf() < 0.45:
				continue
			var q = B[i] + Vector2(-d.y, d.x) * (st * G.randf_range(9.0, 15.0) + (KO if st > 0.0 else 0.0))
			var volno = od_trati(q.x, q.y) > 8.0 and H.od_ctvrti(q.x, q.y) > 10.0 and H.mesto.od_silnice(q.x, q.y) > 11.0 and not (q.x > -60 and q.x < 180 and q.y > -70 and q.y < 215 and q.x < 171)
			for x in stanice:
				volno = volno and Vector2(x["p"].x, x["p"].z).distance_to(q) > (62.0 if x["velka"] else 40.0)
			for p in prejezdy:
				volno = volno and p["p"].distance_to(q) > 30.0
			for r in [H.mesto.VRAK, Rect2(-250, 60, 40, 60), Rect2(-346, -71, 92, 92), Rect2(-190, -60, 70, 75)]:
				volno = volno and not r.has_point(q)
			if volno and H.kraj.volno_na_strom(q.x, q.y):
				T.append(H._tr(q.x, q.y, G.randf() * TAU, G.randf_range(0.7, 1.25)))
	H.mnoho("strom", T, 230.0)

const DRAT = 5.42

var sloupy = []               # kde uz stoji stozary troleje
func _stozary():
	var S = []
	var R = []
	for i in range(0, B.size(), 42):
		var s = float(i)
		for x in STANICE:
			var ds = wrapf(s - nej_s(x[1]), -DL * 0.5, DL * 0.5)
			if absf(absf(ds) - 10.0) < 3.5 or absf(ds) < 3.0 or absf(ds - 62.0) < 3.0 or absf(ds + 62.0) < 3.0:
				s += 7.0
		if u_prejezdu(s, 12.0):
			s += 24.0
		var p = bod(s)
		var d = smer(s)
		var r = Vector2(-d.y, d.x)
		var daleko = s > s_hr - 215.0 and s < s_hr + 85.0        # vedle koleje 3 stoji stozary az za ni
		for q in [[-5.6, 0.0], [KO + (10.4 if daleko else 5.6), KO]]:
			var a = p + r * q[0]
			while q[0] > 0.0 and _u_severu(a) < 2.8:
				q[0] += 0.8
				a = p + r * q[0]
			var b = p + r * q[1]
			var bas = Basis(Vector3.UP, atan2(-r.y, r.x))
			S.append(Transform3D(bas, Vector3(a.x, 3.6, a.y)))
			sloupy.append(a)
			R.append(Transform3D(bas * Basis.from_scale(Vector3(a.distance_to(b) / 5.6, 1, 1)), Vector3((a.x + b.x) * 0.5, DRAT + 0.98, (a.y + b.y) * 0.5)))
	_mnoho_kv(S, Vector3(0.22, 7.2, 0.22), Color(0.45, 0.49, 0.5), 0.0)
	_mnoho_kv(R, Vector3(5.6, 0.07, 0.07), Color(0.45, 0.49, 0.5), 0.0)
	for t in S:
		var cs = CollisionShape3D.new()
		cs.shape = BoxShape3D.new()
		cs.shape.size = Vector3(0.24, 7.2, 0.24)
		cs.transform = t
		H.pevne.add_child(cs)

func _prejezd(p):
	var ce = H._barva(Color(0.8, 0.1, 0.07))
	var bi = H._barva(Color(0.95, 0.95, 0.93))
	var se = H._barva(Color(0.35, 0.37, 0.4))
	var kol = smer(p["s"])
	var sikmo = (4.2 + KO * 0.5) / maxf(0.4, absf(p["d"].cross(kol)))
	for s in [1.0, -1.0]:
		var d = p["d"] * s                 # smer jizdy k prejezdu
		var r = Vector2(-d.y, d.x)
		var q = p["p"] - d * (sikmo + 0.8) + r * 5.1
		var u = Node3D.new()
		var y = H.mesto.zem(q.x, q.y)
		u.transform = Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y)), Vector3(q.x, y, q.y))     # -z = smer jizdy, +x = vpravo
		add_child(u)
		_kv(u, Vector3(0, 0.55, 0), Vector3(0.4, 1.1, 0.4), se)
		_kv(u, Vector3(0.75, 1.6, 0), Vector3(0.1, 3.2, 0.1), se)
		for a in [-1.0, 1.0]:
			var x = _kv(u, Vector3(0.75, 3.1, 0.06), Vector3(1.3, 0.16, 0.03), bi, false)
			x.rotation.z = a * 0.5
		_kv(u, Vector3(0.75, 2.4, 0.03), Vector3(0.8, 0.4, 0.08), H._barva(Color(0.05, 0.05, 0.06)), false)
		var sv = []
		for a in [-0.2, 0.2]:
			var g = MeshInstance3D.new()
			g.mesh = SphereMesh.new()
			g.mesh.radius = 0.12
			g.mesh.height = 0.24
			var m = StandardMaterial3D.new()
			m.albedo_color = Color(0.3, 0.02, 0.02)
			m.emission_enabled = true
			m.emission = Color(1, 0.08, 0.04)
			m.emission_energy_multiplier = 0.0
			g.material_override = m
			g.position = Vector3(0.75 + a, 2.4, 0.08)
			u.add_child(g)
			sv.append(m)
		var ra = Node3D.new()
		ra.position = Vector3(0, 1.0, 0)
		u.add_child(ra)
		for i in range(6):
			H.mesto.kvadr(Vector3(-0.45 - i * 0.82, 0, 0), Vector3(0.82, 0.12, 0.09), ce if i % 2 == 0 else bi, false, 0.0, ra)
		p["zav"].append({"u": u, "ra": ra, "sv": sv, "zlom": false})
	p["zvon"] = AudioStreamPlayer3D.new()
	p["zvon"].stream = H.zvuky["zvonek"]
	p["zvon"].unit_size = 8.0
	p["zvon"].max_distance = 110.0
	p["zvon"].volume_db = -8.0
	add_child(p["zvon"])
	p["zvon"].global_position = Vector3(p["p"].x, 2.5, p["p"].y)

func _ramp(u, p, v, m, osa, uh):
	var mi = H.mesto.kvadr(p, v, m, false, 0.0, u)
	mi.rotation[osa] = uh
	var cs = CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	cs.shape.size = v
	cs.transform = u.transform * mi.transform
	H.pevne.add_child(cs)

func _nastupiste(u, L, zn, z0, sm, velka):
	# nastupiste podel koleje v z0, smerem sm (+1 k mestu, -1 od mesta)
	var be = H._mat("zem_beton", 0.3)
	var kov = H._barva(Color(0.16, 0.3, 0.45))
	_kv(u, Vector3(0, 0.25, z0 + sm * 3.4), Vector3(L, 0.5, 3.4), be)
	_kv(u, Vector3(0, 0.505, z0 + sm * 2.15), Vector3(L, 0.012, 0.14), H._barva(Color(0.95, 0.75, 0.1)), false)
	var n = int(L * 0.4 / 9.0)
	for i in range(-n, n + 1):
		if velka and i == 0:
			continue
		_kv(u, Vector3(i * 9.0, 1.95, z0 + sm * 4.7), Vector3(0.14, 2.9, 0.14), kov)
	_kv(u, Vector3(0, 3.45, z0 + sm * 3.9), Vector3(n * 18.0 + 4.0, 0.14, 2.6), kov, false)
	for x in ([-5.0, 4.0] if not velka else [-32.0, -23.0, -14.0, -5.0, 4.0, 13.0, 22.0, 31.0]):
		_kv(u, Vector3(x, 0.95, z0 + sm * 4.6), Vector3(1.9, 0.07, 0.45), H._barva(Color(0.55, 0.38, 0.2)))
		_kv(u, Vector3(x, 0.72, z0 + sm * 4.6), Vector3(1.5, 0.44, 0.1), kov, false)
	if zn:
		_kv(u, Vector3(-3.0, 3.05, z0 + sm * 2.75), Vector3(3.4, 0.4, 0.06), H._barva(Color(0.75, 0.1, 0.08)), false)

func _cedule(u, s, p, ry, sir, vys, c = Color(0.08, 0.26, 0.5)):
	_kv(u, p, Vector3(sir, vys, 0.08), H._barva(c), false)
	for r in ry:
		var l = H.mesto._lab(u, s, p + Vector3(0, 0, 0.05 if r == 0.0 else -0.05), r, vys * 0.66, Color.WHITE)
		l.pixel_size = minf(vys * 0.66 / 48.0, sir * 0.92 / ThemeDB.fallback_font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
		l.visibility_range_end = 100.0

func _led_tabule(u, p, ry, sir, radku):
	# velka LED tabule: cas, vlak, smer, kolej, kde vlak prave je
	var k = sir / 6.0
	var vys = (radku + 1.7) * 0.34 * k
	var t = Node3D.new()
	t.position = p
	t.rotation.y = ry
	u.add_child(t)
	H.mesto.kvadr(Vector3(0, 0, 0), Vector3(sir + 0.14, vys + 0.14, 0.12), H._barva(Color(0.3, 0.32, 0.35)), false, 0.0, t)
	H.mesto.kvadr(Vector3(0, 0, 0.02), Vector3(sir, vys, 0.12), H._barva(Color(0.02, 0.02, 0.025)), false, 0.0, t)
	var sl = []
	for x in [["ODJEZD", -2.92], ["VLAK", -2.28], ["SMĚR", -0.72], ["KOL.", 0.82], ["KDE JE", 1.22]]:
		for h in [true, false]:
			var l = H.mesto._lab(t, x[0] if h else "", Vector3(x[1] * k, vys * 0.5 - (0.07 if h else 0.42) * k, 0.09), 0.0, (0.15 if h else 0.2) * k, Color(0.6, 0.75, 0.9) if h else Color(1, 0.72, 0.15))
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
			l.line_spacing = 14.0 if h else 25.0
			if not h:
				l.font = load("res://models/led.ttf")
			l.shaded = false
			l.visibility_range_end = 45.0
			if not h:
				sl.append(l)
				l.set_meta("sir", {"ODJEZD": 0.58, "VLAK": 1.48, "SMĚR": 1.46, "KOL.": 0.34, "KDE JE": 1.72}[x[0]] * k)
	return {"sl": sl, "n": radku}

func _lcd(c):
	var kl = "lcd" + c.to_html()
	if not npc_sv.has(kl):
		var m = StandardMaterial3D.new()
		m.albedo_color = c
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		npc_sv[kl] = m
	return npc_sv[kl]

func _displej(u, p, ry, sir, radku):
	# prestavena nadrazi: digitalni displej: cerveny pruh s nazvem a hodinami, pod nim cas, vlak, smer, kolej, kde vlak prave je
	var k = sir / 6.0
	var vys = (radku + 2.55) * 0.34 * k
	var t = Node3D.new()
	t.position = p
	t.rotation.y = ry
	u.add_child(t)
	H.mesto.kvadr(Vector3(0, 0, 0), Vector3(sir + 0.24, vys + 0.24, 0.12), H._barva(Color(0.15, 0.16, 0.18)), false, 0.0, t)
	H.mesto.kvadr(Vector3(0, 0, 0.02), Vector3(sir, vys, 0.12), _lcd(Color(0.045, 0.085, 0.13)), false, 0.0, t)
	H.mesto.kvadr(Vector3(0, vys * 0.5 - 0.22 * k, 0.025), Vector3(sir, 0.44 * k, 0.12), _lcd(Color(0.88, 0.0, 0.16)), false, 0.0, t)
	H.mesto.kvadr(Vector3(0, -vys * 0.5 + 0.06 * k, 0.025), Vector3(sir, 0.12 * k, 0.12), _lcd(Color(0.08, 0.16, 0.25)), false, 0.0, t)
	var nap = func(s, x, y, v, c, vlevo):
		var l = H.mesto._lab(t, s, Vector3(x * k, y, 0.095), 0.0, v * k, c)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if vlevo else HORIZONTAL_ALIGNMENT_RIGHT
		l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		l.font = ThemeDB.fallback_font
		l.outline_size = 0
		l.shaded = false
		l.visibility_range_end = 45.0
		return l
	var tit = nap.call("ODJEZDY", -2.88, vys * 0.5 - 0.06 * k, 0.25, Color.WHITE, true)
	var hod = nap.call("00:00", 2.88, vys * 0.5 - 0.06 * k, 0.25, Color.WHITE, false)
	var sl = []
	var sm = null
	for x in [["ČAS", -2.88], ["VLAK", -2.24], ["SMĚR", -0.72], ["KOL.", 0.82], ["KDE JE", 1.24]]:
		var h = nap.call(x[0], x[1], vys * 0.5 - 0.5 * k, 0.13, Color(0.5, 0.62, 0.75), true)
		if x[0] == "SMĚR":
			sm = h
		var l = nap.call("", x[1], vys * 0.5 - 0.7 * k, 0.2, Color(1, 0.8, 0.2) if x[0] == "ČAS" else Color.WHITE, true)
		l.line_spacing = 81.6 - l.font.get_height(48)
		l.set_meta("sir", {"ČAS": 0.56, "VLAK": 1.44, "SMĚR": 1.46, "KOL.": 0.34, "KDE JE": 1.68}[x[0]] * k)
		sl.append(l)
	return {"sl": sl, "n": radku, "tit": tit, "hod": hod, "sm": sm}

func _tabule(x):
	if x["p"].distance_to(H.mesto._kde()) > 110.0:
		return
	var Lo = odjezdy(stanice.find(x), 6)
	for t in x["led"]:
		var L = Lo if not t.get("prij", false) else prijezdy(stanice.find(x), 6)
		if t.has("tit"):
			H.mesto._dej_text(t["hod"], cas_text())
			H.mesto._dej_text(t["tit"], "PŘÍJEZDY" if t.get("prij", false) else "ODJEZDY")
			H.mesto._dej_text(t["sm"], "ZE SMĚRU" if t.get("prij", false) else "SMĚR")
		var s = ["", "", "", "", ""]
		for i in range(mini(t["n"], L.size())):
			for j in range(5):
				s[j] += L[i][j] + "\n"
		for j in range(5):
			var l = t["sl"][j]
			if l.text != s[j]:
				l.text = s[j]
				var m = 0.01
				for y in s[j].split("\n"):
					m = maxf(m, l.font.get_string_size(y, HORIZONTAL_ALIGNMENT_LEFT, -1, l.font_size).x)
				l.scale.x = minf(1.0, l.get_meta("sir") / (m * l.pixel_size))      # dlouhy nazev se zuzi

func _stanice(jm, s, zn, osa: Variant = null):
	var velka = stanice.is_empty()
	var c = bod(s) if osa == null else osa
	var d = -smer(s) if osa == null else Vector2(1, 0)
	var r = Vector2(-d.y, d.x)            # od trati k mestu (vlevo ve smeru zakladu)
	var u = Node3D.new()
	u.transform = Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(r.x, 0, r.y)), Vector3(c.x, 0, c.y))
	add_child(u)
	var obe = not zn
	var L = 92.0 if velka or jm == "Hradějčín" else (58.0 if obe else 46.0)
	var be = H._mat("zem_beton", 0.3)
	var rx = 0.0 if velka else 10.0
	_nastupiste(u, L, zn, 0.0, 1.0, velka)
	_ramp(u, Vector3(rx, 0.22, 6.55), Vector3(6.0 if velka else 3.4, 0.1, 3.2), be, 0, 0.157)
	if obe:
		_nastupiste(u, L, zn, -KO, -1.0, velka)
		# prechod pres koleje na konci nastupist
		var xk = -(L * 0.5)
		for z in [3.4, -KO - 3.4]:
			_ramp(u, Vector3(xk - 1.58, 0.2, z), Vector3(3.2, 0.1, 3.2), be, 2, 0.157)
		_kv(u, Vector3(xk - 4.3, 0.06, -KO * 0.5), Vector3(2.6, 0.1, 13.6), H._barva(Color(0.33, 0.27, 0.22)), false)
		for z in [4.7, -KO - 4.7]:
			_cedule(u, "PŘECHOD NA KOLEJ " + ("1" if z > 0.0 else "2"), Vector3(xk + 4.0, 2.5, z), [0.0, PI], 3.6, 0.4, Color(0.8, 0.5, 0.05))
	var ko_c = [[Vector3(6.5, 3.0, 2.9), "2"]] + ([[Vector3(6.5, 3.0, -KO - 2.9), "1"]] if obe else [])
	if jm in ["Hradějčín", "Těsto město"]:
		ko_c.append([Vector3(-12.0, 3.0, -KO - 4.6), "3"])
	for q in ko_c:
		_cedule(u, "KOLEJ " + q[1], q[0], [0.0, PI], 1.8, 0.45, Color(0.1, 0.12, 0.16))
		if zn:
			_cedule(u, "ZASTÁVKA NA ZNAMENÍ", Vector3(-3.0, 3.05, 2.85), [0.0, PI], 3.4, 0.36, Color(0.75, 0.1, 0.08))
	var led = []
	var sg = jm.to_upper() if not velka else "TĚSTO HLAVNÍ NÁDRAŽÍ"
	_cedule(u, sg, Vector3(0, 3.0, 5.3), [0.0, PI], 6.0, 0.7)
	if obe:
		_cedule(u, sg, Vector3(0, 3.0, -KO - 5.3), [0.0, PI], 6.0, 0.7)
		led.append(_led_tabule(u, Vector3(-9.0 if not velka else -10.0, 2.75, -KO - 5.0), 0.0, 5.2, 3))
	led.append(_led_tabule(u, Vector3(-9.0 if not velka else -10.0, 2.75, 5.0), PI, 5.2, 3))
	if velka:
		_hlavni(u, led)
	else:
		_mala(u, led, sg)
	_vybaveni(u, L, obe, velka)
	var hod = []
	for z in ([4.0] if not obe else [4.0, -KO - 4.0]):
		_kv(u, Vector3(-3.6, 2.95, z), Vector3(1.3, 0.5, 0.16), H._barva(Color(0.04, 0.04, 0.05)), false)
		for ry in [0.0, PI]:
			var l = H.mesto._lab(u, "", Vector3(-3.6, 2.95, z + (0.09 if ry == 0.0 else -0.09)), ry, 0.42, Color(1, 0.75, 0.2))
			l.shaded = false
			l.font = load("res://models/led.ttf")
			l.visibility_range_end = 40.0
			hod.append(l)
	var lide = []
	for i in range(9 if velka or jm == "Hradějčín" else 3):
		var cl = load("res://models/clovek_%d.glb" % (i % 3)).instantiate()
		var b = obe and i % 3 == 2
		cl.position = Vector3(-6.0 + i * 5.5 - (18.0 if velka else 0.0), 0.5, (3.3 + 0.3 * (i % 3)) if not b else -KO - 3.4)
		cl.rotation.y = (PI if not b else 0.0) + i * 0.5
		u.add_child(cl)
		for mi in cl.find_children("*", "MeshInstance3D", true, false):
			mi.visibility_range_end = 70.0
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lide.append([cl, 1 if b else 0, -1.0])
	var ven = u.transform * (Vector3(0, 0, 25.5) if velka else Vector3(10, 0, 8.6))
	stanice.append({"jm": jm, "s": s, "nova": osa != null, "sk": [nej_k(0, c), nej_k(1, c + -r * KO), -1.0], "zn": zn, "velka": velka, "p": ven, "u": u, "hod": hod, "led": led, "lide": lide, "lt": [0.0, 0.0], "L": L, "hl": {},
		"nast": [u.transform * Vector3(0, 0.55, 3.4), u.transform * Vector3(0, 0.55, -KO - 3.4), u.transform * Vector3(0, 0.55, -KO - 3.4)]})
	# cesticka k silnici
	var kam = {"Těsto hl. n.": Vector2(ven.x, -19), "Nádraží Eko": Vector2(ven.x, ven.z - 9.0), "Kolejov": Vector2(ven.x, 405), "Nádraží Kamenice": Vector2(ven.x, 133), "Bohumín nad Ještědem": Vector2(ven.x, 412), "Těsto město": Vector2(171, ven.z), "Hradějčín": Vector2(ven.x, 143)}.get(jm, Vector2(ven.x, -98.5))
	if osa != null and jm != SEVER[0][0]:       # chodnik az k nejblizsi silnici
		while kam.y < 120.0 and minf(H.osada.od_cest(kam.x, kam.y), H.mesto.od_silnice(kam.x, kam.y)) > 5.5:
			kam.y += 1.0
	var sr = 3.0 if velka else 1.3
	var a = Vector2(minf(ven.x, kam.x) - sr, minf(ven.z, kam.y) - sr)
	var b = Vector2(maxf(ven.x, kam.x) + sr, maxf(ven.z, kam.y) + sr)
	H._plocha(a.x, a.y, b.x, b.y, -0.022, be)

func _okno_mat():
	if not npc_sv.has("nadrazi_okna"):
		var m = StandardMaterial3D.new()
		m.albedo_color = Color(0.16, 0.24, 0.32)
		m.roughness = 0.25
		m.emission_enabled = true
		m.emission = Color(0.5, 0.36, 0.16)
		npc_sv["nadrazi_okna"] = m
	return npc_sv["nadrazi_okna"]

func _mala(u, led, sg):
	# mensi nadrazni budova: da se projit, uvnitr cekarna s LED tabuli
	var zd = H._barva(Color(0.86, 0.76, 0.56))
	var vn = H._barva(Color(0.93, 0.9, 0.82))
	var so = H._barva(Color(0.4, 0.38, 0.36))
	var st = H._barva(Color(0.45, 0.18, 0.12))
	var ok = _okno_mat()
	var ra = H._barva(Color(0.95, 0.93, 0.88))
	var dr = H._barva(Color(0.5, 0.33, 0.18))
	for z in [8.1, 12.9]:
		var ven = -1.0 if z < 10.0 else 1.0
		for q in [[-6.65, 5.7], [0.65, 5.7]]:
			_kv(u, Vector3(q[0], 1.95, z), Vector3(q[1], 3.9, 0.24), zd)
			_kv(u, Vector3(q[0], 0.3, z), Vector3(q[1] + 0.02, 0.6, 0.32), so, false)
			for x in [-1.4, 1.4]:
				_kv(u, Vector3(q[0] + x, 2.0, z), Vector3(1.6, 1.7, 0.3), ra, false)
				_kv(u, Vector3(q[0] + x, 2.0, z), Vector3(1.4, 1.5, 0.34), ok, false)
				_kv(u, Vector3(q[0] + x, 2.0, z), Vector3(0.06, 1.5, 0.36), ra, false)
				# truhlik s kvetinami
				_kv(u, Vector3(q[0] + x, 1.08, z + ven * 0.24), Vector3(1.4, 0.16, 0.2), dr, false)
				for k in range(5):
					_kv(u, Vector3(q[0] + x - 0.52 + k * 0.26, 1.24, z + ven * 0.24), Vector3(0.14, 0.16, 0.14), H._barva([Color(0.85, 0.12, 0.15), Color(0.95, 0.5, 0.65), Color(0.95, 0.8, 0.2)][k % 3]), false)
		_kv(u, Vector3(-3, 3.35, z), Vector3(1.6, 1.1, 0.24), zd, false)
		for x in [-3.85, -2.15]:
			_kv(u, Vector3(x, 1.4, z), Vector3(0.12, 2.8, 0.36), dr, false)
	for x in [-9.4, 3.4]:
		_kv(u, Vector3(x, 1.95, 10.5), Vector3(0.24, 3.9, 5.04), zd)
	_kv(u, Vector3(-3, 3.86, 10.5), Vector3(12.8, 0.1, 4.8), vn, false)
	_kv(u, Vector3(-3, 0.03, 10.5), Vector3(12.8, 0.05, 5.0), H._barva(Color(0.55, 0.42, 0.33)), false)
	# sedlova strecha a komin
	for sm in [-1.0, 1.0]:
		_kv(u, Vector3(-3, 4.75, 10.5 + sm * 1.62), Vector3(14, 0.14, 3.75), st, false, sm * 0.5)
	for x in [-9.45, 3.45]:
		_kv(u, Vector3(x, 4.35, 10.5), Vector3(0.2, 0.9, 3.4), zd, false)
		_kv(u, Vector3(x, 4.95, 10.5), Vector3(0.2, 0.6, 1.4), zd, false)
	_kv(u, Vector3(0.5, 5.6, 11.3), Vector3(0.6, 1.5, 0.6), so, false)
	_cedule(u, sg, Vector3(-3, 3.3, 13.1), [0.0], 8.0, 0.75)
	# cekarna: lavice, pokladna, LED
	led.append(_led_tabule(u, Vector3(-9.1, 2.45, 10.5), PI * 0.5, 4.4, 4))
	for z in [8.55, 12.45]:
		_kv(u, Vector3(-6.6, 0.45, z), Vector3(3.4, 0.08, 0.5), dr)
		_kv(u, Vector3(-6.6, 0.22, z), Vector3(3.0, 0.42, 0.12), so, false)
	_kv(u, Vector3(3.2, 1.7, 10.5), Vector3(0.12, 1.3, 2.2), ok, false)
	_kv(u, Vector3(2.95, 1.0, 10.5), Vector3(0.5, 0.08, 2.4), dr, false)
	var l = H.mesto._lab(u, "POKLADNA", Vector3(3.24, 2.65, 10.5), -PI * 0.5, 0.34, Color(0.15, 0.13, 0.1))
	l.visibility_range_end = 25.0
	var sv = OmniLight3D.new()
	sv.position = Vector3(-3, 3.2, 10.5)
	sv.omni_range = 8.0
	sv.light_color = Color(1, 0.92, 0.76)
	sv.visible = false
	u.add_child(sv)
	lampy_st.append(sv)

var lampy_st = []
var lampa_m: Variant = null

func _vybaveni(u, L, obe, velka):
	# lampy, kose, automaty, rozhlas, vodici pas, hodinovy sloupek
	var kov = H._barva(Color(0.2, 0.24, 0.27))
	if lampa_m == null:
		lampa_m = StandardMaterial3D.new()
		lampa_m.albedo_color = Color(1, 0.97, 0.88)
		lampa_m.emission_enabled = true
		lampa_m.emission = Color(1, 0.9, 0.68)
		npc_sv["nadrazi_svetlo_p"] = lampa_m
	for q in ([[0.0, 1.0]] if not obe else [[0.0, 1.0], [-KO, -1.0]]):
		var z0 = q[0]
		var sm = q[1]
		_kv(u, Vector3(0, 0.508, z0 + sm * 2.75), Vector3(L, 0.012, 0.3), H._barva(Color(0.78, 0.78, 0.74)), false)
		for i in range(-1, 2, 2):
			for k in range(1, int(L / 22.0) + 1):
				var x = i * (k * 11.0 + (L * 0.5 - 13.0 - 11.0 * int(L / 22.0) if k == int(L / 22.0) else 0.0) + 2.5)
				if absf(x) > L * 0.5 - 0.5:
					continue
				_kv(u, Vector3(x, 2.5, z0 + sm * 4.95), Vector3(0.1, 4.0, 0.1), kov)
				_kv(u, Vector3(x, 4.5, z0 + sm * 4.5), Vector3(0.1, 0.08, 1.0), kov, false)
				_kv(u, Vector3(x, 4.44, z0 + sm * 4.2), Vector3(0.26, 0.07, 0.6), lampa_m, false)
				# rozhlas
				_kv(u, Vector3(x, 3.6, z0 + sm * 4.75), Vector3(0.3, 0.22, 0.3), H._barva(Color(0.75, 0.77, 0.78)), false)
		for x in [-7.2, 6.2]:       # odpadkove kose
			_kv(u, Vector3(x, 0.85, z0 + sm * 4.7), Vector3(0.36, 0.7, 0.36), H._barva(Color(0.13, 0.36, 0.2)))
		# automat na napoje
		var ax = 8.0
		_kv(u, Vector3(ax, 1.45, z0 + sm * 4.7), Vector3(1.0, 1.9, 0.7), H._barva(Color(0.72, 0.1, 0.12)))
		_kv(u, Vector3(ax - 0.1, 1.65, z0 + sm * 4.34), Vector3(0.68, 1.2, 0.03), lampa_m, false)
		for r in range(4):
			for c in range(4):
				_kv(u, Vector3(ax - 0.34 + c * 0.16, 1.22 + r * 0.28, z0 + sm * 4.3), Vector3(0.09, 0.17, 0.05), H._barva([Color(0.1, 0.4, 0.8), Color(0.9, 0.5, 0.1), Color(0.2, 0.6, 0.25), Color(0.85, 0.15, 0.2)][(r + c) % 4]), false)
	if velka:
		for x in [-27.5, 27.5]:     # kvetinace pred nadrazim
			for z in [18.0, 21.0]:
				_kv(u, Vector3(x, 0.35, z), Vector3(1.6, 0.7, 1.6), H._mat("zem_beton", 0.6))
				_kv(u, Vector3(x, 0.95, z), Vector3(1.3, 0.6, 1.3), H._barva(Color(0.2, 0.42, 0.16)), false)
				_kv(u, Vector3(x, 1.3, z), Vector3(0.8, 0.2, 0.8), H._barva(Color(0.9, 0.3, 0.4)), false)

func _hlavni(u, led):
	# velka budova hlavniho nadrazi: dve kridla a mezi nimi vysoka pruchozi hala
	var zd = H._barva(Color(0.84, 0.74, 0.56))
	var so = H._barva(Color(0.42, 0.4, 0.38))
	var st = H._barva(Color(0.42, 0.17, 0.12))
	var ok = _okno_mat()
	var ra = H._barva(Color(0.95, 0.93, 0.88))
	var be = H._mat("zem_beton", 0.3)
	for x in [-15.0, 15.0]:
		_kv(u, Vector3(x, 3.6, 16), Vector3(20, 7.2, 11), zd)
		_kv(u, Vector3(x, 0.35, 16), Vector3(20.15, 0.7, 11.15), so, false)
		_kv(u, Vector3(x, 3.75, 16), Vector3(20.2, 0.18, 11.2), ra, false)
		_kv(u, Vector3(x, 7.35, 16), Vector3(21, 0.35, 12.2), st, false)
		_kv(u, Vector3(x, 7.9, 16), Vector3(17, 0.8, 8), st, false)
		for i in range(6):
			for y in [2.1, 5.4]:
				for z in [10.48, 21.52]:
					_kv(u, Vector3(x - 8.0 + i * 3.2, y, z), Vector3(1.75, 2.15, 0.05), ra, false)
					_kv(u, Vector3(x - 8.0 + i * 3.2, y, z), Vector3(1.5, 1.9, 0.09), ok, false)
	# hala
	for x in [-5.6, 5.6]:
		_kv(u, Vector3(x, 5.2, 16), Vector3(1.2, 10.4, 13), zd)
	for z in [9.8, 22.2]:
		_kv(u, Vector3(0, 8.0, z), Vector3(10.0, 4.8, 0.6), zd, false)
		_kv(u, Vector3(0, 7.7, z), Vector3(8.4, 2.6, 0.7), ok, false)
		for i in range(-2, 3):
			_kv(u, Vector3(i * 2.0, 7.7, z), Vector3(0.12, 2.6, 0.76), ra, false)
	_kv(u, Vector3(0, 10.6, 16), Vector3(13.6, 0.4, 14.4), st, false)
	_kv(u, Vector3(0, 11.3, 16), Vector3(9.5, 1.0, 9.5), st, false)
	_kv(u, Vector3(0, 0.03, 16), Vector3(10.0, 0.06, 16), be, false)
	_cedule(u, "TĚSTO HLAVNÍ NÁDRAŽÍ", Vector3(0, 5.8, 22.6), [0.0], 10.6, 0.95)
	_cedule(u, "TĚSTO HLAVNÍ NÁDRAŽÍ", Vector3(0, 5.8, 9.4), [PI], 10.6, 0.95)
	_cedule(u, "K VLAKŮM", Vector3(0, 5.0, 10.2), [0.0], 3.6, 0.5, Color(0.1, 0.12, 0.16))
	_cedule(u, "VÝCHOD DO MĚSTA", Vector3(0, 5.0, 21.8), [PI], 4.6, 0.5, Color(0.05, 0.35, 0.15))
	led.append(_led_tabule(u, Vector3(0, 3.95, 12.6), 0.0, 8.0, 6))
	for x in [-3.4, 3.4]:
		_kv(u, Vector3(x, 0.45, 17.5), Vector3(0.6, 0.1, 5.0), H._barva(Color(0.55, 0.38, 0.2)))
		_kv(u, Vector3(x, 0.2, 17.5), Vector3(0.3, 0.4, 4.4), so, false)
	for x in [-4.94, 4.94]:
		_kv(u, Vector3(x, 1.5, 13.6), Vector3(0.12, 2.0, 3.0), ok, false)
		var l = H.mesto._lab(u, "POKLADNA" if x < 0.0 else "ČEKÁRNA", Vector3(x * 0.985, 2.9, 13.6), PI * 0.5 if x < 0.0 else -PI * 0.5, 0.42, Color(0.1, 0.1, 0.12))
		l.visibility_range_end = 40.0
	var sv = OmniLight3D.new()
	sv.position = Vector3(0, 6.0, 16)
	sv.omni_range = 13.0
	sv.light_color = Color(1, 0.92, 0.76)
	sv.light_energy = 0.0
	sv.visible = false
	u.add_child(sv)
	hala_sv = sv

var hala_sv: Variant = null

var barvy_m: Variant = null

func _sluc(u):
	# vsechny kvadry nadrazi do par meshu (telefon: misto stovek kresleni jen nekolik)
	if barvy_m == null:
		barvy_m = StandardMaterial3D.new()
		barvy_m.vertex_color_use_as_albedo = true
		barvy_m.vertex_color_is_srgb = true
		barvy_m.roughness = 0.9
	var K_ = {}
	for mi in u.find_children("*", "MeshInstance3D", true, false):
		if not mi.mesh is BoxMesh or mi.material_override == null:
			continue
		var m = mi.material_override
		var bar = m.albedo_texture == null and not m.emission_enabled
		var kl = "barvy" if bar else (str(m.get_instance_id()) if m.emission_enabled else "%s%s%s" % [m.albedo_texture.resource_path, m.uv1_scale, m.albedo_color])
		if not K_.has(kl):
			K_[kl] = {"m": barvy_m if bar else m, "v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "i": PackedInt32Array()}
		var q = K_[kl]
		var T = mi.transform
		var r = mi.get_parent()
		while r != u:
			T = r.transform * T
			r = r.get_parent()
		var A = mi.mesh.get_mesh_arrays()
		var o = q["v"].size()
		q["v"].append_array(T * A[Mesh.ARRAY_VERTEX])
		var c = PackedColorArray()
		c.resize(A[Mesh.ARRAY_VERTEX].size())
		c.fill(m.albedo_color)
		q["c"].append_array(c)
		if T.basis.is_conformal() and absf(T.basis.x.length_squared() - 1.0) < 0.001:
			q["n"].append_array(Transform3D(T.basis, Vector3.ZERO) * A[Mesh.ARRAY_NORMAL])
		else:
			for v in A[Mesh.ARRAY_NORMAL]:
				q["n"].append((T.basis * v).normalized())
		for i in A[Mesh.ARRAY_INDEX]:
			q["i"].append(i + o)
		mi.get_parent().remove_child(mi)
		mi.free()
	for kl in K_:
		var q = K_[kl]
		var A = []
		A.resize(Mesh.ARRAY_MAX)
		A[Mesh.ARRAY_VERTEX] = q["v"]
		A[Mesh.ARRAY_NORMAL] = q["n"]
		A[Mesh.ARRAY_INDEX] = q["i"]
		if kl == "barvy":
			A[Mesh.ARRAY_COLOR] = q["c"]
		var mi = MeshInstance3D.new()
		mi.mesh = ArrayMesh.new()
		mi.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
		mi.material_override = q["m"]
		mi.visibility_range_end = 300.0
		u.add_child(mi)

func _odstavna():
	# odstavna kolej za hlavnim nadrazim, stoji tu puvodni cerveny vlak
	var u = Node3D.new()
	add_child(u)
	u.global_transform = stanice[0]["u"].global_transform
	var z = -KO - 9.4
	_kv(u, Vector3(0, 0.0, z), Vector3(86, 0.05, 3.2), H._mat("zem_beton", 0.5, Color(0.6, 0.56, 0.52)), false)
	var ko = H._barva(Color(0.42, 0.33, 0.28))
	for q in [-0.72, 0.72]:
		_kv(u, Vector3(0, 0.05, z + q), Vector3(86, 0.1, 0.07), ko, false)
	for q in [["lokomotiva", 14.5, 6.2], ["vagon", 0.0, 7.5], ["vagon", -15.5, 7.5]]:
		var m = load("res://models/" + q[0] + ".glb").instantiate()
		m.position = Vector3(q[1], TEMENO, z)
		u.add_child(m)
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			mi.visibility_range_end = 200.0
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cs = CollisionShape3D.new()
		cs.shape = BoxShape3D.new()
		cs.shape.size = Vector3(q[2] * 2.0, 2.9, 2.7)
		cs.transform = u.transform * Transform3D(Basis.IDENTITY, Vector3(q[1], 1.85, z))
		H.pevne.add_child(cs)
	_sluc(u)

func _rad_cedule(x):
	# papirovy jizdni rad na cely den
	var u = x["u"]
	var i = stanice.find(x)
	var L = []
	for v in vlaky:
		for z in v["zast"].slice(0, -1):
			if z["st"] == i:
				var c = []
				for k in range(int(1440.0 / v["cyk"])):
					c.append(int(fposmod(v["off"] + z["dep"] + k * v["cyk"], 1440.0)))
				var hl = "%s %s  →  %s   (kolej %d)" % [v["druh"], v["jm"], smer_jm(v, i, z), kolej(v, z)]
				var je = false
				for y in L:
					if y[0] == hl:
						y[1].append_array(c)
						je = true
				if not je:
					L.append([hl, c])
	var s = ""
	for y in L:
		y[1].sort()
		s += y[0] + "\n"
		for k in range(y[1].size()):
			s += cas_text(y[1][k]) + ("\n" if k % 9 == 8 and k < y[1].size() - 1 else "   ")
		s += "\n\n"
	var X = 14.0 if x["velka"] else 5.8
	_kv(u, Vector3(X, 1.75, 4.9), Vector3(2.6, 1.7, 0.07), H._barva(Color(0.96, 0.95, 0.9)))
	for q in [-1.25, 1.25]:
		_kv(u, Vector3(X + q, 1.3, 4.9), Vector3(0.07, 1.7, 0.09), H._barva(Color(0.25, 0.27, 0.3)), false)
	for ry in [0.0, PI]:
		var z = 4.94 if ry == 0.0 else 4.86
		H.mesto._lab(u, "ODJEZDY VLAKŮ", Vector3(X, 2.46, z), ry, 0.15, Color(0.65, 0.08, 0.05))
		var l = H.mesto._lab(u, s.strip_edges(), Vector3(X, 1.68, z), ry, 0.095, Color(0.08, 0.08, 0.1))
		if x["zn"]:
			H.mesto._lab(u, "Zastávka na znamení: stůj na nástupišti, vlak ti zastaví.", Vector3(X, 1.0, z), ry, 0.08, Color(0.65, 0.08, 0.05))

# ------------------------------------------------------------ SEVERNI TRAT: dve rovne koleje vedle sebe, vlaky jezdi tam a zpatky
const SZ = -130.0            # osa koleje 2; kolej 1 je o KO metru severneji
const KOLEJOV_ST = ["Kolejov", Vector2(-325, 430)]      # zastavka na znameni, prestup na tramvaj; index 10
const SEVER = [["Těsto sever", -60.0], ["Derby nádraží", -232.0], ["Horní Kamenice", -650.0], ["Hradějčín sever", -1260.0]]
var nav_sev = []             # [navestidlo, od, do]: cerv, kdyz v useku x (na te koleji) neco je

var krizeni = [0.0, 0.0]      # kde se obe cesty krizi: [poloha tam, poloha zpet]

func _trat_sever():
	# okruh pres mesto. Tam: Testo mesto (kolej 3) -> kolej 1 -> hlavni nadrazi -> vyhybka -> Derby -> Hradejcin sever
	# zpet: Hradejcin sever -> Derby -> Testo sever -> oblouk -> Testo mesto
	var sm = nej_s(STANICE[4][1])
	var x1 = SEVER[3][1] - 70.0
	var A = []
	var s = sm - 42.0
	while true:
		var c = bod(s)
		if s > DL and c.x < -64.0:
			break
		var d = smer(s)
		A.append(c + Vector2(-d.y, d.x) * (KO + (K3 - KO) * (1.0 - smoothstep(sm + 36.0, sm + 92.0, s))))
		s += 1.0
	for k in range(8):              # vyhlazeni spoju, at vlak neskubne
		for i in range(1, A.size() - 1):
			A[i] = (A[i - 1] + A[i] * 2.0 + A[i + 1]) * 0.25
	var xa = A[-1].x
	var z1 = SZ - KO
	var h = STANICE[0][1].y - KO - z1       # dva protismerne oblouky z koleje 1 na severni trat
	var l = 126.0
	var ra = (l * l + h * h) / (4.0 * h)
	for i in range(1, int(l) + 1):
		var y = ra - sqrt(ra * ra - i * i) if i < l * 0.5 else h - ra + sqrt(ra * ra - (l - i) * (l - i))
		A.append(Vector2(xa - i, STANICE[0][1].y - KO - y))
	var x = xa - l - 1.0
	while x > x1:
		A.append(Vector2(x, z1))
		x -= 1.0
	var Z = []
	var ro = 80.0
	var xb = STANICE[4][1].x + K3
	x = x1
	while x < xb - ro:              # z koleje 1 vyhybkou na kolej 2 a rovne na vychod
		Z.append(Vector2(x, z1 + KO * smoothstep(SEVER[3][1] + 78.0, SEVER[3][1] + 128.0, x)))
		x += 1.0
	for i in range(0, 91):
		var u = deg_to_rad(i)
		Z.append(Vector2(xb - ro + sin(u) * ro, SZ + ro - cos(u) * ro))
	x = SZ + ro + 1.0
	while x < STANICE[4][1].y + 42.0:
		Z.append(Vector2(xb, x))
		x += 1.0
	var q = {"A": rovnomerne(A, 1.0, false), "Z": rovnomerne(Z, 1.0, false), "B": B}
	var pm = Vector2(xb, STANICE[4][1].y)
	var ph = Vector2(SEVER[3][1], z1)
	q["a0"] = _nej2(q["A"], pm)
	q["b0"] = _nej2(q["Z"], ph)
	q["LA"] = float(_nej2(q["A"], ph) - q["a0"])
	q["LB"] = float(_nej2(q["Z"], pm) - q["b0"])
	q["DL"] = q["LA"] + q["LB"]
	_mapuj(q)
	for i in range(q["a0"] + 200, q["A"].size()):
		if q["A"][i].x < -64.0 and q["A"][i].y < SZ:
			krizeni = [float(i - q["a0"]), q["LA"] + _nej2(q["Z"], q["A"][i]) - q["b0"]]
			break
	K.append(q)

func _u_severu(p):
	var m = 1e9
	for R in [K[3]["A"], K[3]["Z"]]:
		m = minf(m, R[_nej2(R, p)].distance_to(p))
	return m

func konce(v):
	return [0, 5] if v["k"] == 2 else [4, STANICE.size() + SEVER.size() - 1]

func pul_rad(v):
	# poradi konecne, kde se vlak obraci, v jizdnim radu
	for j in range(v["zast"].size()):
		if v["zast"][j]["st"] == konce(v)[1]:
			return j
	return 0

func _rad_sever(v):
	var S = SOUPRAVY[v["typ"]]
	var Q = K[3]
	var n0 = STANICE.size()
	var L = [[0.0, 4, 2], [float(_nej2(Q["A"], STANICE[0][1] - Vector2(0, KO)) - Q["a0"]), 0, 1]]
	for i in [1, 2, 3]:
		L.append([float(_nej2(Q["A"], Vector2(SEVER[i][1], SZ - KO)) - Q["a0"]), n0 + i, 1])
	for i in [2, 1, 0]:
		L.append([Q["LA"] + _nej2(Q["Z"], Vector2(SEVER[i][1], SZ)) - Q["b0"], n0 + i, 0])
	L.append([Q["DL"], 4, 2])
	var t = 0.0
	v["zast"] = [{"st": 4, "l": 0.0, "arr": 0.0, "dep": 0.0, "zn": false, "kk": 2}]
	for j in range(1, L.size()):
		t += (L[j][0] - L[j - 1][0]) / S["vm"] + S["vm"] / S["zr"]
		var d = t + 14.0
		if L[j][1] == n0 + 3:      # na druhem konci pocka do pulky cyklu, aby se oba vlaky potkaly na trati
			d = maxf(d, v["cyk"] * 0.5)
		v["zast"].append({"st": L[j][1], "l": L[j][0], "arr": t, "dep": d, "zn": false, "kk": L[j][2]})
		t = d
	v["zast"][-1]["dep"] = v["cyk"]
	v["s0"] = 0.0

func _povol_sever(v):
	# pred konecnou pocka, dokud na ni nebo na jejich vyhybkach stoji druhy vlak; stejne tak pred krizenim
	var D = K[3]["DL"]
	var m = 1e9
	for T in [[K[3]["LA"], 230.0, 230.0], [D, 130.0, 110.0]]:
		var d = T[0] - T[1] - (v["s"] + v["pul"])
		if d < -6.0 or d > 260.0:
			continue
		for w in vlaky:
			if w != v and w["k"] == 3 and fposmod(w["s"] - (T[0] - T[1]), D) < T[1] + T[2]:
				m = minf(m, maxf(0.0, d))
	for i in [0, 1]:
		var d = krizeni[i] - 25.0 - (v["s"] + v["pul"])
		if d > -6.0 and d < 260.0 and _krizi(v, i):
			m = minf(m, maxf(0.0, d))
	return m

func _krizi(v, i):
	# prekazi na krizeni druhy vlak? (vlak do mesta ma prednost, proto se nemuzou zablokovat navzajem)
	for w in vlaky:
		if w != v and w["k"] == 3:
			var x = w["s"] - krizeni[1 - i]
			if x > -(w["pul"] + (150.0 if i == 0 else 19.0)) and x < w["pul"] + 14.0:
				return true
	return false

func _nav_sever():
	for n in nav_sev:
		var c = vlaky.any(func(v): return v["k"] == 3 and fposmod(v["s"] + v["pul"] - n[1], K[3]["DL"]) < n[2])
		if not c and n[1] == nav_sev[0][1]:      # odjezd z Testo mesta: cerv, dokud neni volna kolej 1
			c = not vlaky.any(func(v): return v["k"] == 3 and v.get("cesta", null) != null)
		for i in [0, 1]:
			if not c and absf(n[1] - krizeni[i] + 25.0) < 1.0:
				c = _krizi(null, i)
		if c != n[3]:
			n[3] = c
			_nav_sviti(n[0], c)

func _postav_sever():
	var be = H._mat("zem_beton", 0.5, Color(0.6, 0.56, 0.52))
	var ko = H._barva(Color(0.5, 0.47, 0.44))
	ko.metallic = 0.5
	ko.roughness = 0.4
	var dr = H._barva(Color(0.2, 0.17, 0.14))
	var x0 = SEVER[0][1] + 72.0
	var x2 = STANICE[4][1].x + K3 - 82.0      # kolej 2 pokracuje az k oblouku do Testo mesta
	var x1 = SEVER[3][1] - 72.0
	var R = []                   # po 60 m, at se kresli jen to, co je blizko
	for z in [SZ, SZ - KO]:
		var T = []
		R.clear()
		var a = x2 if z == SZ else x0
		while a > x1:
			R.append([a, maxf(x1, a - 60.0)])
			a -= 60.0
		for r in R:
			var s = r[0] - r[1]
			var c = Vector3((r[0] + r[1]) * 0.5, 0, z)
			_kv_sev(c + Vector3(0, 0.0, 0), Vector3(s, 0.05, KO if z == SZ else 3.2), be)
			for e in [-0.72, 0.72]:
				_kv_sev(c + Vector3(0, TEMENO * 0.5, e), Vector3(s, TEMENO, 0.07), ko)
			_kv_sev(c + Vector3(0, DRAT, 0), Vector3(s, 0.05, 0.05), dr)
			_kv_sev(c + Vector3(0, DRAT + 0.95, 0), Vector3(s, 0.04, 0.04), dr)
		for i in range(int(R[0][0] - x1)):
			T.append(Transform3D(Basis.IDENTITY, Vector3(R[0][0] - i, 0.035, z)))
			if T.size() == 80:
				_mnoho_kv(T, Vector3(0.2, 0.06, 2.3), Color(0.27, 0.22, 0.18), 130.0)
				T = []
		_mnoho_kv(T, Vector3(0.2, 0.06, 2.3), Color(0.27, 0.22, 0.18), 130.0)
		for x in ([x0, x1] if z != SZ else [x1]):           # zarazedla
			for y in [-0.7, 0.7]:
				H.mesto.kvadr(Vector3(x, 0.6, z + y), Vector3(0.25, 1.2, 0.25), H._barva(Color(0.2, 0.2, 0.22)), true, 0.0, self)
			H.mesto.kvadr(Vector3(x, 1.05, z), Vector3(0.3, 0.35, 2.4), H._barva(Color(0.8, 0.12, 0.08)), false, 0.0, self)
	# spojky mezi kolejemi
	var Q = K[3]
	var iz = _nej2(Q["Z"], Vector2(x2, SZ))
	_kus(Q["A"].slice(0, 136))                # z koleje 3 na kolej 1
	var ih = _nej2(Q["A"], Vector2(-63, STANICE[0][1].y - KO))
	_kus(Q["A"].slice(ih, ih + 132))          # od hlavniho nadrazi nahoru na severni trat
	_kus(Q["Z"].slice(iz - 3, _nej2(Q["Z"], Q["A"][Q["a0"] + 34])))                # oblouk z Testo severu do Testo mesta
	_zarazedlo(Q["A"][1], (Q["A"][1] - Q["A"][5]).normalized())
	for w in [["A", Q["a0"] + 46, 1.0, "6"], ["A", Q["a0"] + 84, 1.0, "7"], ["A", ih + 12, 1.0, "8"], ["A", ih + 124, 1.0, "9"], ["Z", 151, 1.0, "10"]]:
		_vyhybka(Q[w[0]], w[0] + "3", w[1], w[2], w[3])
	for L in [Q["Z"].slice(146, 200)]:
		for s in [-0.72, 0.72]:
			_pas_po(L, s - 0.035, s + 0.035, TEMENO - 0.004, TEMENO - 0.004, ko)
			for e in [-0.035, 0.035]:
				_pas_po(L, s + e, s + e, 0.02, TEMENO - 0.004, ko, true)
	# stozary troleje
	var S = []
	var P = []
	var x = x0 - 6.0
	while x > x1:
		var px = x
		for st in SEVER:
			var d = px - st[1]
			if absf(absf(d) - 10.0) < 3.5 or absf(d) < 3.0 or absf(d + 33.0) < 4.0:
				px -= 7.0
		while Q["A"][_nej2(Q["A"], Vector2(px, SZ + 5.6))].distance_to(Vector2(px, SZ + 5.6)) < 2.8:
			px -= 3.0
		for y in [SZ + 5.6, SZ - KO - 5.6]:
			S.append(Transform3D(Basis.IDENTITY, Vector3(px, 3.6, y)))
			var cs = CollisionShape3D.new()
			cs.shape = BoxShape3D.new()
			cs.shape.size = Vector3(0.24, 7.2, 0.24)
			cs.transform = S[-1]
			H.pevne.add_child(cs)
		P.append(Transform3D(Basis.IDENTITY, Vector3(px, DRAT + 0.98, SZ - KO * 0.5)))
		x -= 42.0
	_mnoho_kv(S, Vector3(0.22, 7.2, 0.22), Color(0.45, 0.49, 0.5), 0.0)
	_mnoho_kv(P, Vector3(0.07, 0.07, KO + 11.2), Color(0.45, 0.49, 0.5), 0.0)
	for q in SEVER:
		H.stavby.skupina("st_%d" % stanice.size(), [self], func(): _stanice(q[0], 0.0, false, Vector2(q[1], SZ)))
	# navestidla: odjezdova na konecnych a oddilova na trati
	var LA = Q["LA"]
	var na = _nej2(Q["A"], Vector2(-480, SZ - KO)) - Q["a0"]
	for s in [36.0, krizeni[0] - 25.0, na, na + 400.0, LA + 60.0, LA + 300.0, LA + 560.0, LA + 900.0, krizeni[1] - 25.0, Q["DL"] - 130.0]:
		nav_sev.append([_navestidlo(3, s), s, 250.0, false])

func _kv_sev(p, v, m):
	var mi = MeshInstance3D.new()
	mi.mesh = BoxMesh.new()
	mi.mesh.size = v
	mi.material_override = m
	mi.position = p
	mi.visibility_range_end = 330.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_kam(Vector2(p.x, p.z)).add_child(mi)

# ------------------------------------------------------------ VLAKY A JIZDNI RAD
# Poloha kazdeho vlaku je dana hernim casem. Vyjizdi z hlavniho nadrazi v "off" a pak kazdych "cyk" minut.
const SOUPRAVY = {
	"r": {"druh": "R", "jm": "RegioPanter", "cyk": 480.0, "vm": 28.0, "zr": 1.4, "pul": 26.6, "stavi": [0, 3, 5], "ceka": {3: 126.0}, "vozy": [["panter", 13.2, 13.2, 9.6, false], ["panter", -13.2, 13.2, 9.6, true]], "ledy": [[-3.3, 2.93], [5.3, 2.93]], "celo": Vector3(11.96, 2.86, 1.0), "oci": Vector3(0.6, 0.62, 0.82)},
	"os": {"druh": "Os", "jm": "Regionova", "cyk": 480.0, "vm": 20.0, "zr": 1.4, "pul": 14.7, "stavi": [0, 2, 3, 4, 5], "vozy": [["v814", 7.0, 7.3, 4.45, false], ["v814", -7.0, 7.3, 4.45, true]], "ledy": [[3.4, 2.82]], "celo": Vector3(6.8, 2.965, 1.2), "oci": Vector3(-0.4, 0.72, 0.85)},
	"tur": {"druh": "Lo", "jm": "Lokálka", "stoji": 12.0, "cyk": 480.0, "vm": 20.0, "zr": 1.4, "pul": 7.7, "stavi": [0, 1, 2, 3, 4, 5, 10], "vozy": [["v809", 0.0, 7.6, 4.0, false]], "ledy": [[-3.9, 2.82], [3.9, 2.82]], "celo": Vector3(6.75, 2.95, 1.0), "oci": Vector3(0.3, 0.75, 0.85)},
	"sys": {"druh": "Sp", "jm": "Sysel a 854", "cyk": 480.0, "vm": 20.0, "zr": 1.2, "pul": 51.6, "stavi": [], "vozy": [["v854", 38.6, 12.8, 8.6, false], ["vagon_mb", 13.0, 12.7, 8.6, false], ["vagon_mb", -12.6, 12.7, 8.6, true], ["sysel", -38.3, 12.8, 8.4, true]], "ledy": [[-7.7, 2.86], [7.7, 2.86]], "celo": Vector3(12.47, 3.24, 1.0), "obrat": true, "celo2": Vector3(11.5, 3.12, 1.0), "oci": Vector3(0.25, 0.72, 0.82), "oci_sysel": Vector3(-0.7, 0.84, 0.95)},
	"rs": {"druh": "Os", "jm": "RegioPanter", "obrat": true, "cyk": 480.0, "vm": 20.0, "zr": 1.4, "pul": 26.6, "stavi": [], "vozy": [["panter", 13.2, 13.2, 9.6, false], ["panter", -13.2, 13.2, 9.6, true]], "ledy": [[-3.3, 2.93], [5.3, 2.93]], "celo": Vector3(11.96, 2.86, 1.0), "celo2": Vector3(11.96, 2.86, 1.0), "oci": Vector3(0.6, 0.62, 0.82)},
	"oss": {"druh": "Os", "jm": "Regionova", "obrat": true, "cyk": 480.0, "vm": 20.0, "zr": 1.4, "pul": 14.7, "stavi": [], "vozy": [["v814", 7.0, 7.3, 4.45, false], ["v814", -7.0, 7.3, 4.45, true]], "ledy": [[3.4, 2.82]], "celo": Vector3(6.8, 2.965, 1.2), "celo2": Vector3(6.8, 2.965, 1.2), "oci": Vector3(-0.4, 0.72, 0.85)}}
# Den D (nater.gd): nove soupravy Testskych drah. Poradi jako VLAKY, jizdni rad zustava stejny.
const N_RYCH = {"jm": "Blesk", "zvuk": "r", "pul": 47.8, "vozy": [["td40", 38.2, 9.4, 4.78, false], ["tdbt", 16.0, 12.7, 9.0, false], ["tdjid", -9.5, 12.7, 9.0, false], ["td90", -35.0, 12.7, 8.5, true]]}
const N_NOC = {"jm": "Blesk", "zvuk": "r", "pul": 47.8, "vozy": [["td40", 38.2, 9.4, 4.78, false], ["tdspa", 16.0, 12.7, 9.0, false], ["tdjid", -9.5, 12.7, 9.0, false], ["td90", -35.0, 12.7, 8.5, true]]}
const N_SPES = {"jm": "Bručoun", "zvuk": "os", "pul": 45.7, "obrat": true, "vozy": [["td70", 38.2, 7.5, 3.68, false], ["tdbt", 18.0, 12.7, 9.0, false], ["tdbdk", -7.5, 12.7, 9.0, true], ["td90", -33.0, 12.7, 8.5, true]]}
const N_KREC = {"jm": "Křeček", "zvuk": "os", "pul": 15.0, "vozy": [["td20", 7.55, 7.4, 4.7, false], ["td20b", -7.55, 7.4, 4.7, true]]}
const N_KREO = {"jm": "Křeček", "zvuk": "os", "pul": 15.0, "obrat": true, "vozy": [["td20", 7.55, 7.4, 4.7, false], ["td20b", -7.55, 7.4, 4.7, true]]}
const N_CVRC = {"jm": "Cvrček", "zvuk": "tur", "pul": 7.6, "vozy": [["td8", 0.0, 7.5, 4.0, false]]}
const NOVE = [N_RYCH, N_NOC, N_CVRC, N_KREC, N_CVRC, N_SPES, N_KREO, N_KREO]
# LED cedule novych vozu: celo [x, y, sirka], uvnitr [x, y, z, kam kouka, sirka]
const LED_CELO = {"td40": [7.64, 3.36, 1.36], "td70": [1.38, 3.45, 1.0], "td8": [6.72, 3.02, 1.1], "td20": [6.52, 3.04, 1.1], "td20b": [6.52, 3.04, 1.1], "td90": [10.93, 3.27, 1.15]}
const LED_UV = {"tdbt": [[9.975, 3.38, 0.0, -1, 0.94], [-9.975, 3.38, 0.0, 1, 0.94]], "tdbdk": [[9.975, 3.38, 0.0, -1, 0.94], [-9.975, 3.38, 0.0, 1, 0.94]], "tdjid": [[9.975, 3.38, 0.0, -1, 0.85], [-9.975, 3.38, 0.0, 1, 0.85]],
	"tdspa": [[9.925, 3.38, 0.93, -1, 0.56], [-9.925, 3.38, 0.93, 1, 0.56]], "td90": [[-9.975, 3.38, 0.0, 1, 0.94], [7.575, 3.38, 0.0, -1, 0.94]], "td8": [[5.375, 3.21, 0.0, -1, 0.85], [-5.375, 3.21, 0.0, 1, 0.85]],
	"td20": [[4.975, 3.29, 0.0, -1, 0.94], [-6.985, 3.29, 0.0, 1, 0.85]], "td20b": [[4.975, 3.29, 0.0, -1, 0.94], [-6.985, 3.29, 0.0, 1, 0.85]]}
const OCI = {"tdbt": Vector3(-8.35, 0.86, 0.66), "tdbdk": Vector3(-8.35, 0.86, 0.66), "tdjid": Vector3(-8.5, 0.86, 0.72), "tdspa": Vector3(-1.0, 1.24, 0.9), "td90": Vector3(-8.35, 0.86, 0.66), "td8": Vector3(-2.6, 0.78, 0.7), "td20": Vector3(-3.4, 0.78, 0.7), "td20b": Vector3(-3.4, 0.78, 0.7)}
const VLAKY = [["r", 1, 0.0, "R 801"], ["r", 1, 240.0, "R 803"], ["tur", 0, 0.0, "Lo 8091"], ["os", 0, 120.0, "Os 8141"], ["tur", 0, 240.0, "Lo 8093"], ["sys", 2, 300.0, "Sp 1854"], ["rs", 3, 70.0, "Os 7201"], ["oss", 3, 310.0, "Os 7203"]]
const ODJ809 = 230.0          # 3:50 odjizdi 809 z Hradejcina do Kamenice, abych stihl autobus 94 a smenu od 6:00
const ZDRZ_KOL = 12.0 + 20.0 / 1.4      # o kolik drive vyjizdi vlaky, ktere stavi v Kolejove; ostatni jezdi postaru
const R_POSUN = 25.0          # rychliky proti ostatnim vlakum: projizdeji Hradejcinem, kdyz souprava se Syslem ceka na vyhybky
const STOJI = 16.0
var vlaky = []
var jedu: Variant = null      # {v, j}: hrac sedi ve vlaku

func bez_nast(v):
	# pri prestavbe hlavniho nadrazi je jedno nastupiste zavrene: vlak tu jen pocka na odjezd a dvere neotevre
	return v["stoji"] == 0 and H.stavby.vyluka_k() == kolej(v)

func prijezdy(st, n):
	var L = []
	for v in vlaky:
		var Z = v["zast"]
		for j in range(1, Z.size()):
			if Z[j]["st"] == st:
				var o = fposmod(v["off"] + Z[j]["arr"] - cas, v["cyk"])
				var od = Z[j - 1]["st"]
				if od == st:
					continue
				for k in range(3):
					L.append([o + k * v["cyk"], v, od, Z[j]])
	L.sort_custom(func(a, b): return a[0] < b[0])
	return L.slice(0, n).map(func(x): return [cas_text(cas + x[0] + 0.01), x[1]["cislo"] + " " + x[1]["jm"].get_slice(" ", 0), "z: " + kratce(x[2]), str(kolej(x[1], x[3])), "výluka, bus NB" if H.zel != null and H.zel.zavreno_pred(x[1], st) else "za %d min" % int(x[0])])

func kolej(v, z = null):
	if v["k"] < 2:
		return 2 - v["k"]
	if z == null:
		z = plan(v["i"])[5]
	return [2, 1, 3][z["kk"]]

func _rad_sys(v):
	# tam po koleji 1, zpet po koleji 2
	var S = SOUPRAVY["sys"]
	var Q = K[2]
	var c = stanice[2]
	var pa = kbod(1, c["sk"][1])
	var pz = kbod(0, c["sk"][0])
	var L = [[0.0, 0, 0], [float(_nej2(Q["A"], pa) - Q["a0"]), 2, 1], [Q["LA"], 5, 2], [Q["LA"] + _nej2(Q["Z"], pz) - Q["b0"], 2, 0], [Q["DL"], 0, 0]]
	var t = 0.0
	v["zast"] = [{"st": 0, "l": 0.0, "arr": 0.0, "dep": 0.0, "zn": false, "kk": 0}]
	for j in range(1, L.size()):
		t += (L[j][0] - L[j - 1][0]) / S["vm"] + S["vm"] / S["zr"]
		var d = t + STOJI
		if L[j][1] == 5:            # v Hradejcine ceka na obrat; odjezd podle projizdejiciho rychliku
			d = maxf(t + 40.0, 312.0)
		v["zast"].append({"st": L[j][1], "l": L[j][0], "arr": t, "dep": d, "zn": false, "kk": L[j][2]})
		t = d
	v["zast"][-1]["dep"] = v["cyk"]
	v["s0"] = 0.0

func _rad(v):
	if v["k"] == 2:
		_rad_sys(v)
		return
	if v["k"] == 3:
		_rad_sever(v)
		return
	var S = SOUPRAVY[v["typ"]]
	var D = K[v["k"]]["DL"]
	var s0 = stanice[0]["sk"][v["k"]]
	var L = []
	for i in S["stavi"]:
		L.append([fposmod(stanice[i]["sk"][v["k"]] - s0, D) if i != 0 else 0.0, i])
	L.sort_custom(func(a, b): return a[0] < b[0])
	L.append([D, 0])
	var t = 0.0
	v["zast"] = [{"st": 0, "l": 0.0, "arr": 0.0, "dep": 0.0, "zn": false, "kk": v["k"]}]
	for j in range(1, L.size()):
		t += (L[j][0] - L[j - 1][0]) / S["vm"] + S["vm"] / S["zr"]
		v["zast"].append({"st": L[j][1], "l": L[j][0], "arr": t, "dep": t + S.get("stoji", STOJI), "zn": stanice[L[j][1]]["zn"], "kk": v["k"]})
		t += S.get("stoji", STOJI) + S.get("ceka", {}).get(L[j][1], 0.0)      # rychlik pocka v Bohumine, aby na hlavnim nadrazi uvolnil kolej 1
		v["zast"][-1]["dep"] = t
	v["zast"][-1]["dep"] = v["cyk"]
	v["s0"] = s0

func aktivni(v):
	# zastavky, kde vlak opravdu zastavi (na znameni jen kdyz to nekdo chce)
	return v["zast"].filter(func(z): return not z["zn"] or z["st"] in v["zad"])

func uvolni_cesty():
	# zrusi vsechny postavene jizdni cesty na navestidlech
	for k in navesti:
		for n in k:
			n["rez"] = null
	for v in vlaky:
		v["cesta"] = null

func skok_casu():
	# hodiny poskocily (spanek, gauc): vlaky i linky se postavi tam, kde v tu chvili podle jizdniho radu jsou
	uvolni_cesty()
	for v in vlaky:
		if v["stav"] == "vrak" or jedu != null and jedu.get("v") == v:
			continue
		v["s"] = plan(v["i"])[0]
		v["v"] = 0.0
		v["stoji"] = -1
	for n in n90s.duplicate():
		n["b"].queue_free()
		npc.erase(n)
		n90s.erase(n)

func cas_v(v):
	return fposmod(cas - v["off"] - H.sez.namraza, v["cyk"])

func plan(i):
	# [poloha, stanice kde stoji nebo -1, pristi stanice, za jak dlouho tam bude, za jak dlouho odjede]
	var v = vlaky[i]
	var D = K[v["k"]]["DL"]
	var a = aktivni(v)
	var t = cas_v(v)
	for j in range(1, a.size()):
		var p = a[j - 1]
		var q = a[j]
		if t < q["arr"]:
			var x = t - p["dep"]
			var T = q["arr"] - p["dep"]
			var L = q["l"] - p["l"]
			var zr = SOUPRAVY[v["typ"]]["zr"]
			var vm = (T - sqrt(maxf(0.0, T * T - 4.0 * L / zr))) * zr * 0.5
			var tr = vm / zr
			var s = L - 0.5 * zr * (T - x) * (T - x)
			if x < tr:
				s = 0.5 * zr * x * x
			elif x < T - tr:
				s = vm * (x - tr * 0.5)
			return [fposmod(v["s0"] + p["l"] + s, D), -1, q["st"], T - x, 0.0, q]
		if t < q["dep"]:
			var d = a[j + 1] if j + 1 < a.size() else a[1]
			return [fposmod(v["s0"] + q["l"], D), q["st"], d["st"], d["arr"] + (0.0 if j + 1 < a.size() else v["cyk"]) - t, q["dep"] - t, q]
	return [v["s0"], 0, a[1]["st"], a[1]["arr"], 0.0, a[0]]

func smer_st(v, st, z = null):
	# kam vlak z teto stanice pokracuje (nejblizsi dalsi zastaveni bez znameni); souprava se Syslem hlasi konecnou
	var Z = v["zast"]
	for j in range(Z.size() - 1):
		if Z[j]["st"] == st and (z == null or Z[j] == z):
			if v["k"] >= 2:
				return konce(v)[1] if j < pul_rad(v) else konce(v)[0]
			for k in range(j + 1, Z.size()):
				if not Z[k]["zn"]:
					return Z[k]["st"]
	return 0

func smer_jm(v, st, z = null):
	return kratce(smer_st(v, st, z))

func dal_jede(v, st, z = null):
	# vsechny dalsi zastavky az do konecne, pro jizdni rady
	var Z = v["zast"]
	var R = []
	for j in range(Z.size() - 1):
		if Z[j]["st"] == st and (z == null or Z[j] == z):
			for k in range(j + 1, Z.size()):
				R.append(kratce(Z[k]["st"]) + (" (na znam.)" if Z[k]["zn"] else ""))
				if v["k"] >= 2 and Z[k]["st"] == konce(v)[1]:
					break
			break
	return ", ".join(R)

func kratce(i):
	return stanice[i]["jm"].trim_prefix("Nádraží ").replace("nad Ještědem", "n. J.")

func zpozdeni(v):
	# o kolik minut je vlak za jizdnim radem
	if v["stav"] == "vrak":
		return 0
	var D = K[v["k"]]["DL"]
	var ch = fposmod(plan(v["i"])[0] - v["s"], D)
	return int(H.sez.namraza) + (int(ch / 14.0) if ch > 60.0 and ch < D * 0.75 else 0)

func kde(v):
	if v.get("skr_den", false):
		return "nejede, výluka"
	var zp = zpozdeni(v)
	if zp >= 3 and v["stav"] == "" and not v.get("ceka", false):
		return "zpoždění %d min" % zp
	# posledni minuta polohy pro LED tabule
	if v["stav"] == "vrak":
		return "NEHODA"
	if v.get("ceka", false):
		return "čeká u návěstidla"
	if v["stav"] == "nouze":
		return "NEHODA  +%d min" % zp if zp > 0 else "stojí na trati"
	if v["stoji"] >= 0:
		return "stojí: " + kratce(v["stoji"])
	var D = K[v["k"]]["DL"]
	var m = 1e9
	var a = 0
	var n = 1e9
	var b = 0
	for w in (range(STANICE.size()) if v["k"] < 2 else v["zast"].slice(1)):
		var i = w if v["k"] < 2 else w["st"]
		var x = fposmod(v["s"] - (stanice[i]["sk"][v["k"]] if v["k"] < 2 else w["l"]), D)
		if x < m:
			m = x
			a = i
		if D - x < n:
			n = D - x
			b = i
	if n < 160.0:
		return "přijíždí: " + kratce(b)
	return "za: " + kratce(a)

func odjezdy(st, n):
	var L = []
	for v in vlaky:
		for z in v["zast"].slice(0, -1):
			if z["st"] == st:
				var o = fposmod(v["off"] + z["dep"] - cas, v["cyk"])
				for k in range(3):
					L.append([o + k * v["cyk"], v, k == 0, z])
	L.sort_custom(func(a, b): return a[0] < b[0])
	L = L.slice(0, n).map(func(x): return [cas_text(cas + x[0] + 0.01), x[1]["cislo"] + " " + x[1]["jm"].get_slice(" ", 0), smer_jm(x[1], st, x[3]), str(kolej(x[1], x[3])), "výluka, bus NB" if H.zel != null and H.zel.zavreno_za(x[1], st) else (kde(x[1]) if x[2] else "")])
	if st == 0 and H.stavby.vyluka_k() > 0:
		for x in L:
			if x[3] == str(H.stavby.vyluka_k()):
				x[4] = "bez nástupu"
	return L

var odj5 = -1.0

func _odj5():
	# za kolik minut od hlavniho nadrazi odjizdi 809 z Hradejcina
	if odj5 < 0.0:
		var v = {"typ": "tur", "k": 0, "cyk": SOUPRAVY["tur"]["cyk"]}
		_rad(v)
		for z in v["zast"]:
			if z["st"] == 5:
				odj5 = z["dep"]
	return odj5

func _vlak(i):
	var Q = VLAKY[i]
	var S = SOUPRAVY[Q[0]]
	var v = {"i": i, "typ": Q[0], "k": Q[1], "off": Q[2], "cislo": Q[3], "jm": S["jm"], "druh": S["druh"], "cyk": S["cyk"], "pul": S["pul"], "s": 0.0, "v": 0.0, "auta": [], "stav": "", "t": 0.0, "posk": 0.0, "k_": 0.0, "stoji": -1, "houk": 0.0, "zad": [], "led": [], "vyk": 0.0, "dv": false, "svet": [], "sm": 0.0}
	_rad(v)
	v["off"] = fposmod(Q[2] + ODJ809 - _odj5() + (R_POSUN if Q[0] == "r" else 0.0) + (0.0 if 10 in S["stavi"] else ZDRZ_KOL), S["cyk"])
	vlaky.append(v)
	v["s"] = plan(i)[0]
	_souprava(v, S)

func vymen(v):
	# den D: stara souprava zmizi a na jeji misto vyjede nova
	for x in v["led"]:
		x["l"].queue_free()
	for a in v["auta"]:
		a["b"].queue_free()
	for q in v["mechy"]:
		q["m"].queue_free()
	for k in ["auta", "led", "svet", "mechy"]:
		v[k] = []
	v.erase("sl2")
	v["sm"] = 0.0
	var S = NOVE[v["i"]]
	v["jm"] = S["jm"]
	v["pul"] = S["pul"]
	_souprava(v, S)

func _souprava(v, S):
	v["S"] = S
	v["zvuk"] = S.get("zvuk", {"rs": "r", "oss": "os", "sys": "os"}.get(v["typ"], v["typ"]))
	v["dvo"] = 0.0
	v["lis"] = false
	var n = S["vozy"].size()
	for j in range(n):
		var q = S["vozy"][j]
		var b = AnimatableBody3D.new()
		b.sync_to_physics = false
		b.collision_layer = 4 | 2
		b.collision_mask = 0
		var cs = CollisionShape3D.new()
		cs.shape = BoxShape3D.new()
		cs.shape.size = Vector3(q[2] * 2.0, 3.3, 2.8)
		cs.position.y = 2.05
		b.add_child(cs)
		var m = Node3D.new()
		m.rotation.y = PI if q[4] else 0.0
		b.add_child(m)
		for nm in ["telo", "vnitrek", "dvereL", "dvereP"]:
			if not ResourceLoader.exists("res://models/vlaky/" + q[0] + "_" + nm + ".res"):
				continue
			var mi = MeshInstance3D.new()
			mi.name = {"telo": "Telo", "vnitrek": "Sedadla", "dvereL": "DvereL", "dvereP": "DvereP"}[nm]
			mi.mesh = load("res://models/vlaky/" + q[0] + "_" + nm + ".res")
			mi.visibility_range_end = 330.0 if nm != "vnitrek" else 55.0
			if nm != "telo":
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			m.add_child(mi)
			for k in range(mi.mesh.get_surface_count()):
				var x = mi.mesh.surface_get_material(k)
				var r = x.resource_name
				if r.begins_with("reflektor") or r.begins_with("koncove"):
					if S.has("obrat"):        # sviti jen konec, ktery je zrovna vepredu nebo vzadu
						if j in [0, n - 1] and not r.ends_with("_z"):
							v["svet"].append([mi, k, x, r.begins_with("koncove"), j == 0])
						else:
							mi.set_surface_override_material(k, _vl_mat(x, r.begins_with("koncove"), false))
						continue
					if n > 1 and r.ends_with("_z"):        # svetla mezi vozy nesviti
						mi.set_surface_override_material(k, _vl_mat(x, r.begins_with("koncove"), false))
						continue
					var zadni = j == n - 1 and (n > 1 or r.ends_with("_z"))
					var sviti = r.begins_with("koncove") == zadni
					mi.set_surface_override_material(k, _vl_mat(x, r.begins_with("koncove"), sviti))
		add_child(b)
		v["auta"].append({"b": b, "m": m, "q": q})
		H.sez.skla.call_deferred(b)
		# LED cedule: smer na cele a panely uvnitr
		if S.has("zvuk"):
			if j in [0, n - 1] and LED_CELO.has(q[0]):
				var w = LED_CELO[q[0]]
				_led_vlak(v, m, Vector3(w[0] + 0.02, w[1], 0), PI * 0.5, w[2], 0.13, "celo")
				if n == 1:
					_led_vlak(v, m, Vector3(-w[0] - 0.02, w[1], 0), -PI * 0.5, w[2], 0.13, "celo")
			for w in LED_UV.get(q[0], []):
				_led_vlak(v, m, Vector3(w[0], w[1], w[2]), w[3] * PI * 0.5, w[4], 0.14, "uvnitr")
			continue
		var c = S["celo"]
		if S.has("obrat"):
			if j == n - 1:
				c = S["celo2"]
			if j in [0, n - 1]:
				_led_vlak(v, m, Vector3(c.x + 0.03, c.y, 0), PI * 0.5, c.z, 0.2, "celo")
		elif j == 0 or n > 1:
			_led_vlak(v, m, Vector3(c.x + 0.03, c.y, 0), PI * 0.5, c.z, 0.2, "celo")
		if n == 1:
			_led_vlak(v, m, Vector3(-c.x - 0.03, c.y, 0), -PI * 0.5, c.z, 0.2, "celo")
		for y in S["ledy"]:
			H.mesto.kvadr(Vector3(y[0], y[1], 0), Vector3(0.07, 0.27, 1.5), H._barva(Color(0.02, 0.02, 0.03)), false, 0.0, m)
			for sm in [1.0, -1.0]:
				_led_vlak(v, m, Vector3(y[0] + sm * 0.045, y[1], 0), sm * PI * 0.5, 1.42, 0.17, "uvnitr")
	for nm in ["zi", "zv"]:
		var z = AudioStreamPlayer3D.new()
		z.stream = H.zvuky[v["zvuk"] + ("_idle" if nm == "zi" else "_run")]
		z.unit_size = 9.0
		z.max_distance = 150.0
		z.volume_db = -60.0
		v["auta"][0]["b"].add_child(z)
		v[nm] = z
	var sl = SpotLight3D.new()
	sl.spot_range = 45.0
	sl.spot_angle = 24.0
	sl.light_energy = 6.0
	sl.light_color = Color(1, 0.95, 0.82)
	sl.position = Vector3(S["vozy"][0][2] + 0.3, 1.8, 0)
	sl.rotation = Vector3(-0.06, -PI * 0.5, 0)
	v["auta"][0]["b"].add_child(sl)
	v["sl"] = sl
	if S.has("obrat"):
		var s2 = sl.duplicate()
		s2.position = Vector3(-S["vozy"][-1][2] - 0.3, 1.8, 0)
		s2.rotation = Vector3(-0.06, PI * 0.5, 0)
		v["auta"][-1]["b"].add_child(s2)
		v["sl2"] = s2
	_mech_pro(v)
	_umisti(v, 0.0)

func _vl_mat(x, cerv, sviti):
	var k = ("svetlo_z" if cerv else "svetlo_p") if sviti else "zhasle" + str(cerv)
	if sviti:
		k = "vl_" + k
	if not npc_sv.has(k):
		var m = x.duplicate()
		if not sviti:
			m.emission_enabled = false
			m.albedo_color = Color(0.3, 0.03, 0.03) if cerv else Color(0.75, 0.77, 0.8)
		npc_sv[k] = m
	return npc_sv[k]

func _led_vlak(v, m, p, ry, sir, vys, druh):
	var l = H.mesto._lab(m, "", p, ry, vys * 0.75, Color(1, 0.62, 0.12))
	l.shaded = false
	l.visibility_range_end = 45.0 if druh == "celo" else 20.0
	v["led"].append({"l": l, "sir": sir, "vys": vys, "druh": druh, "t": ""})

func led_vlaku(v):
	# text na cele a stridajici se stranky uvnitr: smer, kde jsme, pristi stanice, cas
	var P = plan(v["i"])
	var a = aktivni(v)
	var st = v["stoji"]
	var kam_ = smer_jm(v, st, P[5]) if st >= 0 and not stanice[st]["zn"] else (kratce(konce(v)[1 if tam(v) else 0]) if v["k"] >= 2 else "")
	if kam_ == "":
		var t = cas_v(v)
		kam_ = kratce(0)
		for z in a:
			if z["arr"] > t and not z["zn"]:
				kam_ = kratce(z["st"])
				break
	var S = [v["cislo"] + "  směr " + kam_]
	if st >= 0:
		S.append("Stanice: " + kratce(st))
		S.append("Odjezd " + cas_text(cas + P[4]) + "  kolej " + str(kolej(v)))
	else:
		S.append(kde(v).capitalize() if v["stav"] != "" else "Jsme " + kde(v).replace("za: ", "za stanicí ").replace("přijíždí: ", "před stanicí "))
		S.append("Příští: " + kratce(P[2]) + "  " + cas_text(cas + P[3]))
	S.append(cas_text() + "   %d km/h" % int(v["v"] * 3.6))
	var s = S[int(cas_r / 3.0) % S.size()]
	for q in v["led"]:
		var x = v["druh"] + "  " + kam_ if q["druh"] == "celo" else s
		if x != q["t"]:
			q["t"] = x
			q["l"].text = x
			q["l"].pixel_size = minf(q["vys"] * 0.75 / 48.0, q["sir"] * 0.94 / ThemeDB.fallback_font.get_string_size(x, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)

func _umisti(v, _delta):
	var sm = 1.0
	if v["k"] >= 2:
		# u obratu se vlak neotaci: jen se zmeni, ktery konec jede vepredu
		sm = 1.0 if tam(v) and v["stoji"] != konce(v)[1] else -1.0
		if v["stoji"] == konce(v)[0]:
			sm = 1.0
		if sm != v["sm"]:
			v["sm"] = sm
			for x in v["svet"]:
				x[0].set_surface_override_material(x[1], _vl_mat(x[2], x[3], x[3] != ((sm > 0.0) == x[4])))
		sm = 1.0 if tam(v) else -1.0
	for j in range(v["auta"].size()):
		var a = v["auta"][j]
		var q = a["q"]
		var p1 = poloha(v, q[1] * sm + q[3])
		var p2 = poloha(v, q[1] * sm - q[3])
		var d = (p1 - p2).normalized() * sm
		var c = (p1 + p2) * 0.5
		var T = Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(c.x, TEMENO, c.y))
		if v["k_"] > 0.0:           # vykolejeny: vozy lezi na boku vedle trati (ven od druhe koleje)
			var k = v["k_"]
			T.origin += T.basis.z * [3.4, 2.4, 1.2, 0.5][j] * k + Vector3.UP * 0.25 * k
			T.basis = T.basis * Basis(Vector3.UP, [-0.2, 0.12, 0.1, 0.0][j] * k) * Basis(Vector3.RIGHT, [1.15, 0.6, 0.18, 0.05][j] * k)
		a["b"].global_transform = T
	_mechy_krok(v)

func _vyluka_krok(v, delta):
	# kde vlak pri vyluce opravdu je; true = zrovna neni videt
	var p0 = v.get("pz", 0.0)
	var s0 = v.get("skr", false)
	var p = H.zel.posun(v)
	var sk = v.get("skok", 0.0)
	if not s0 and not v["skr"] and v.has("pz") and absf(p + sk - p0) > 4.0 and v["auta"][0]["b"].global_position.distance_to(H.mesto._kde()) < 300.0 and absf(p + sk - p0) < 90.0:
		sk = p0 - p              # vlak pred hracem neposkoci, pomalu dojede
	v["skok"] = move_toward(sk, 0.0, delta * 5.0)
	v["pz"] = p + v["skok"]
	if v["skr"] != s0:
		for a in v["auta"]:
			a["b"].visible = not v["skr"]
			a["b"].collision_layer = 0 if v["skr"] else 4 | 2
		_umisti(v, delta)
	if jedu != null and jedu["v"] == v and (v["skr"] or v["stoji"] >= 0 and v["dvo"] > 0.9 and H.zel.zavreno_za(v, v["stoji"])):
		_ven("Dál vlak nejede. " + H.zel.zprava())
	if not v["skr"]:
		return false
	for nm in ["zi", "zv"]:
		if v[nm].playing:
			v[nm].stop()
	v["sl"].visible = false
	if v.has("sl2"):
		v["sl2"].visible = false
	v["dv"] = false
	_dvere_vlaku(v, delta)
	return true

func vlak_krok(v, delta):
	var D = K[v["k"]]["DL"]
	_znameni(v)
	var P = plan(v["i"])
	var st = P[0]
	var st0 = v["stoji"]
	var v0 = v["v"]
	v["t"] -= delta
	if v["stav"] != "":
		v["stoji"] = -1
	if v["stav"] == "":
		var chybi = fposmod(st - v["s"], D)
		if chybi > D * 0.75:
			chybi = 0.0            # je kousek napred, pocka
		var dal = 1e9
		for w in vlaky:            # nenajizdet do vlaku pred sebou
			if w != v and w["k"] == v["k"]:
				dal = minf(dal, fposmod(w["s"] - v["s"], D) - v["pul"] - w["pul"] - 15.0)
		v["pov_t"] = v.get("pov_t", 0.0) - delta
		if v["pov_t"] <= 0.0 or not v.has("pov"):
			v["pov_t"] = 0.1
			v["pov"] = povoleno(v)
		else:
			v["pov"] = maxf(0.0, v["pov"] - absf(v["v"]) * delta)
		var pov = v["pov"]
		var rych = minf(minf(chybi / maxf(delta, 0.0001), 34.0 if v["typ"] == "r" else 28.0), v["v"] + 2.6 * delta)
		if pov < 260.0:
			rych = minf(rych, sqrt(2.2 * maxf(0.0, pov - 8.0)))
		v["ceka"] = pov < 30.0 and rych < 0.5 and chybi > 1.0
		if dal < 40.0:
			rych = minf(rych, maxf(0.0, dal * 0.5))
		v["s"] = fposmod(v["s"] + rych * delta, D)
		v["v"] = rych
		v["stoji"] = -1
		if P[1] >= 0 and rych < 0.15 and chybi < 1.0:
			v["stoji"] = P[1]
		elif st0 >= 0 and rych < 0.02 and v["v"] < 0.02:      # odjezd zdrzelo navestidlo, dvere jsou jeste otevrene
			v["stoji"] = st0
	elif v["stav"] == "nouze":
		v["v"] = maxf(0.0, v["v"] - 3.2 * delta)
		v["s"] = fposmod(v["s"] + v["v"] * delta, D)
		if v["t"] <= 0.0:
			v["stav"] = ""
	elif v["stav"] == "vrak":
		v["v"] = maxf(0.0, v["v"] - 5.5 * delta)
		v["s"] = fposmod(v["s"] + v["v"] * delta, D)
		v["k_"] = minf(1.0, v["k_"] + delta * 0.75)
		if v["t"] <= 0.0:
			var volno = true
			for w in vlaky:
				if w != v and w["k"] == v["k"] and absf(wrapf(w["s"] - st, -D * 0.5, D * 0.5)) < 75.0:
					volno = false
			if volno and P[1] < 0:
				_oprav_vlak(v, st)
	if H.zel != null and _vyluka_krok(v, delta):
		return
	var dl = v["auta"][0]["b"].global_position.distance_to(H.mesto._kde())
	v["sl"].visible = [0.0, 0.5, 1.0, tma][H.noc] > 0.35 and v["stav"] != "vrak" and dl < 130.0
	if v.has("sl2"):
		dl = minf(dl, v["auta"][-1]["b"].global_position.distance_to(H.mesto._kde()))
		v["sl2"].visible = [0.0, 0.5, 1.0, tma][H.noc] > 0.35 and v["stav"] != "vrak" and dl < 130.0 and v["sm"] < 0.0
		v["sl"].visible = v["sl2"].visible != ([0.0, 0.5, 1.0, tma][H.noc] > 0.35 and v["stav"] != "vrak" and dl < 130.0)
	# vlak daleko za mlhou staci posunout parkrat za vterinu
	v["um"] = v.get("um", v["i"]) - 1
	if v["um"] <= 0 or dl < (300.0 if H.easy else 520.0) or v["stav"] != "" or jedu != null and jedu["v"] == v:
		v["um"] = 8
		_umisti(v, delta)
	_vlak_zvuk(v, delta, dl, (v["v"] - v0) / maxf(delta, 0.001), P)
	var dvo0 = v["dvo"]
	_dvere_vlaku(v, delta)
	_cestujici(v, delta, dvo0 < 0.8 and v["dvo"] >= 0.8)
	if v["v"] > 3.0 and v["lis"] and (jedu == null or jedu["v"] != v):
		v["lis"] = false
	v["houk"] -= delta
	if v["v"] > 3.0 and v["houk"] <= 0.0 and not v.get("zpet", false):
		var celo = v["s"] + v["pul"] + v.get("pz", 0.0)
		for p in prejezdy:
			for y in psk(p, v["k"]):
				var d = fposmod(y - celo, D)
				if d < 85.0 and d > 70.0:
					_houkni(v)
		if H.v_aute == null and jedu == null:
			var zpet = v["k"] >= 2 and not tam(v)
			var o = v["auta"][-1 if zpet else 0]["b"].global_transform.affine_inverse() * H.hrac.global_position
			if zpet:
				o.x = -o.x
			if o.x > 6.0 and o.x < 85.0 and absf(o.z) < 2.2 and absf(o.y) < 2.0:
				_houkni(v)
	if v["v"] > 1.0:
		_srazky(v)

func psk(p, k):
	# mista prejezdu na koleji vlaku (souprava se Syslem ho prejizdi tam i zpet)
	return [] if k == 3 else (p["sk"][2] if k == 2 else [p["sk"][k]])

func _znameni(v):
	# splnene zadosti pryc, az vlak z te zastavky odjede
	if not v["zad"].is_empty():
		for z in v["zast"]:
			if z["zn"] and cas_v(v) > z["dep"]:
				v["zad"].erase(z["st"])
	# zastavka na znameni: kdyz hrac stoji na nastupisti, vlak mu zastavi
	if H.v_aute != null or jedu != null:
		return
	var t = cas_v(v)
	for z in v["zast"]:
		if z["zn"] and not z["st"] in v["zad"] and z["arr"] - t > 9.0 and z["arr"] - t < 60.0:
			var x = stanice[z["st"]]
			var o = x["u"].transform.affine_inverse() * H.hrac.global_position
			if absf(o.x) < x["L"] * 0.5 and absf(o.z - 3.4) < 2.2:
				v["zad"].append(z["st"])
				H.zprava("Strojvedoucí tě vidí, vlak na znamení zastaví", 4.0)

func _vlak_zvuk(v, delta, dl, zr, P):
	if dl > 150.0 or v["stav"] == "vrak":
		for nm in ["zi", "zv"]:
			if v[nm].playing:
				v[nm].stop()
				v[nm].volume_db = -60.0
		v["dv"] = v["stoji"] >= 0 and not bez_nast(v)
		return
	for nm in ["zi", "zv"]:
		if not v[nm].playing:
			v[nm].play()
	v["vyk"] = lerpf(v["vyk"], 1.0 if zr > 0.15 else 0.0, minf(1.0, delta * 1.5))
	var h = 0.0 if v["v"] < 0.3 else (0.3 + 0.7 * v["vyk"] if not v["zvuk"] == "r" else clampf(v["v"] / 14.0, 0.1, 0.9))
	var ti = 0.5 if jedu != null and jedu["v"] == v else 1.0
	v["zv"].volume_db = move_toward(v["zv"].volume_db, linear_to_db(maxf(0.001, h * ti)), 60.0 * delta)
	v["zi"].volume_db = move_toward(v["zi"].volume_db, linear_to_db(maxf(0.001, (0.75 - 0.5 * h) * ti)), 60.0 * delta)
	v["zv"].pitch_scale = 0.35 + v["v"] * 0.055 if v["zvuk"] == "r" else 0.85 + v["v"] * 0.018
	var stoji = v["stoji"] >= 0 and (P[4] > 2.2 or v.get("ceka", false)) and not bez_nast(v)
	if stoji != v["dv"]:
		v["dv"] = stoji
		H.zvuk3("r_dvere" if v["zvuk"] == "r" else ("os_dvere_o" if stoji else "os_dvere_z"), v["auta"][-1]["b"].global_position + Vector3(0, 2, 0), -4.0)
	if v["stoji"] < 0 and v["v"] < 1.0 and zr > 0.5 and v.get("rz", -99.0) + 15.0 < cas_r and v["zvuk"] == "r":
		v["rz"] = cas_r
		H.zvuk3("r_rozjezd", v["auta"][0]["b"].global_position + Vector3(0, 1, 0), 0.0)
	if zr < -0.7 and v["v"] > 5.0 and v.get("bz", -99.0) + 20.0 < cas_r:
		v["bz"] = cas_r
		H.zvuk3("vl_brzda", v["auta"][-1]["b"].global_position + Vector3(0, 1, 0), -8.0)

func _zvuky_nacti():
	for n in ["os_idle", "os_run", "os_houk", "tur_idle", "tur_run", "tur_houk", "os_dvere_o", "os_dvere_z", "brzda"]:
		var w = load("res://sounds/vlaky/" + n + ".ogg")
		w.loop = n.ends_with("idle") or n.ends_with("run")
		H.zvuky["vl_brzda" if n == "brzda" else n] = w
	for n in ["idle", "run", "houk", "dvere", "rozjezd"]:
		var w = load("res://sounds/pan_" + n + ".wav")
		if n in ["idle", "run"]:
			w.loop_mode = AudioStreamWAV.LOOP_FORWARD
			w.loop_begin = 0
			w.loop_end = int(w.get_length() * w.mix_rate)
		H.zvuky["r_" + n] = w
	for n in ["idle", "run", "houk"]:
		H.zvuky["sys_" + n] = H.zvuky["os_" + n]
		H.zvuky["oss_" + n] = H.zvuky["os_" + n]
		H.zvuky["rs_" + n] = H.zvuky["r_" + n]

func _houkni(v):
	v["houk"] = 5.0
	H.zvuk3(v["zvuk"] + "_houk", v["auta"][0]["b"].global_position + Vector3(0, 3, 0), 6.0)

func _oprav_vlak(v, s):
	v["stav"] = ""
	v["k_"] = 0.0
	v["posk"] = 0.0
	v["s"] = s
	v["v"] = 12.0
	if v.has("ohen"):
		v["ohen"].queue_free()
		v.erase("ohen")
	for a in v["auta"]:
		for mi in a["m"].find_children("*", "MeshInstance3D", true, false):
			mi.material_overlay = null
			if mi.has_meta("puvodni"):
				mi.mesh = mi.get_meta("puvodni")
				mi.remove_meta("puvodni")

func _body_vozu(b):
	# body obrysu vozidla v jeho souradnicich (predek -z)
	var x = b[0]
	var R = []
	for z in [-x[3], -(x[0] + x[3]) * 0.5, -x[0]]:
		for u in [x[2], 0.0, x[5]]:
			R.append(Vector3(u, 0.8, z))
	return R

func _srazky(v):
	var zpet = v["k"] >= 2 and not tam(v)
	var cile = []
	for m in H.vozy:
		cile.append(H.vozy[m])
	for n in npc:
		cile.append(n["b"])
	for j in range(v["auta"].size()):
		var a = v["auta"][j]
		var Ti = a["b"].global_transform.affine_inverse()
		var L = a["q"][2]
		for c in cile:
			var klo = "cl2" in c and c.cl2 != null
			if c.global_position.distance_squared_to(a["b"].global_position) > (1300.0 if klo else 620.0) or c.get_meta("vl_t", 0.0) > cas_r:
				continue
			var Tc = c.global_transform.affine_inverse()
			for w in (_body_meho(c) if klo else _body_vozu(Vozidlo.TYPY[c.get_meta("typ", "auto") if not "typ" in c else c.typ]["box"]).map(func(b): return c.global_transform * b)):
				var q = Tc * w
				var p = Ti * w
				if absf(p.x) < L + 0.25 and absf(p.z) < 1.42 and p.y < 3.0:
					c.set_meta("vl_t", cas_r + 1.6)
					_sraz(v, a, c, q, p, j == (v["auta"].size() - 1 if zpet else 0) and (p.x < 3.2 - L if zpet else p.x > L - 3.2))
					break
		if H.v_aute == null and jedu == null:
			var h = Ti * H.hrac.global_position
			if absf(h.x) < L + 0.3 and absf(h.z) < 1.5 and h.y > -0.5 and h.y < 2.5:
				var kam = a["b"].global_transform * Vector3(minf(h.x, L) + 1.0, 0, 4.2)         # vzdy ven, ne na druhou kolej
				H.hrac.global_position = Vector3(kam.x, 0.6, kam.z)
				H.hrac.velocity = Vector3.ZERO
				H.otres = 1.0
				H.zvuk3("naraz", H.hrac.global_position, 0.0, 0.8)
				H.zprava("Srazil tě vlak! Na poslední chvíli jsi odskočil. Pozor na koleje.", 5.0)

func _sraz(v, a, c, q, p, celem):
	var smr = -1.0 if v["k"] >= 2 and not tam(v) else 1.0
	var d = a["b"].global_basis.x * smr
	var r = v["v"]
	var st = signf(p.z) if absf(p.z) > 0.1 else (1.0 if randf() > 0.5 else -1.0)
	var hmot = c.mass
	var lehky = hmot < 3000.0
	if not celem:
		r *= 0.45
	var dv = d * r * (1.05 if lehky else 0.8) + a["b"].global_basis.z * st * r * 0.28 + Vector3.UP * (r * 0.2 if lehky else 0.6)
	if "typ" in c:
		c.freeze = false
		c.naraz_cd = 0.4
		c.linear_velocity = c.linear_velocity * 0.3 + dv
		c.angular_velocity += Vector3(randf_range(-0.6, 0.6), randf_range(1.0, 2.0) * st, randf_range(-1.0, 1.0)) * (1.0 if lehky else 0.4)
		c.nestab = 2.2 if lehky else 1.0
		c.minv = c.linear_velocity
		c.naraz(q, clampf(r * 0.95, 3.0, 14.0), 0.9)
		H.zprava("SRÁŽKA S VLAKEM!", 4.0)
	else:
		for n in npc:
			if n["b"] == c:
				nabouraj(n, q, r, dv)
	H.zvuk3("naraz", a["b"].global_transform * p, 6.0, 0.6)
	if not celem:
		return
	# co to udela s vlakem: auto ho promackne, autobus vykoleji
	v["posk"] += r / 14.0 * (0.34 if lehky else 1.55)
	pomackej(a["m"], Vector3(a["q"][2] - 0.2, 1.2, clampf(p.z, -1.0, 1.0) * smr), Vector3(-1, 0, 0), 1.7, 0.25 + 0.3 * minf(v["posk"], 1.5))
	nb_start("na přejezdu" if prejezdy.any(func(x): return x["p"].distance_to(Vector2(a["b"].global_position.x, a["b"].global_position.z)) < 60.0) else "na trati")
	if v["posk"] >= 1.0:
		_vykolej(v)
	elif v["stav"] == "":
		v["stav"] = "nouze"
		v["t"] = 40.0
		H.zprava("%s srazil vozidlo na trati a stojí. Nabere zpoždění!" % v["cislo"], 5.0)
		H.zvuk3("brzdy", a["b"].global_position, 2.0)

func _vykolej(v):
	if v["stav"] == "vrak":
		return
	v["stav"] = "vrak"
	H.tel.nov.nehoda(v["cislo"])
	v["t"] = 80.0
	H.zvuk3("vybuch", v["auta"][0]["b"].global_position, 4.0, 0.8)
	H.zprava("VLAK VYKOLEJIL! Trať za chvíli uklidí jeřáb.", 6.0)
	H.otres = 1.0
	var o = _ohen()
	v["auta"][0]["b"].add_child(o)
	o.position = Vector3(1.5, 2.6, 0)
	v["ohen"] = o
	for mi in v["auta"][0]["m"].find_children("*", "MeshInstance3D", true, false):
		mi.material_overlay = H.mat_spalene
	for a in v["auta"]:
		pomackej(a["m"], Vector3(a["q"][2] - 0.4, 2.0, 0.8), Vector3(-0.7, -0.3, -0.5).normalized(), 2.2, 0.6)
	if jedu != null and jedu["v"] == v:
		_ven("Vlak vykolejil! Vylezl jsi z vagonu v pořádku.")

func _ohen():
	var u = Node3D.new()
	for k in range(2):
		var c = CPUParticles3D.new()
		var q = QuadMesh.new()
		q.size = Vector2(1.4, 1.6)
		c.mesh = q
		c.material_override = H.mat_ohen if k == 0 else H.mat_kour
		c.amount = 26
		c.lifetime = 0.9 if k == 0 else 3.0
		c.local_coords = false
		c.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		c.emission_box_extents = Vector3(2.0, 0.3, 0.8)
		c.direction = Vector3.UP
		c.gravity = Vector3(0, 2.5, 0)
		c.initial_velocity_min = 0.8
		c.initial_velocity_max = 2.4
		c.scale_amount_max = 1.0 if k == 0 else 2.6
		var g = Gradient.new()
		g.set_color(0, Color(1, 0.7, 0.25, 0.9) if k == 0 else Color(0.1, 0.1, 0.1, 0.7))
		g.set_color(1, Color(0.6, 0.1, 0, 0) if k == 0 else Color(0.25, 0.25, 0.25, 0))
		c.color_ramp = g
		u.add_child(c)
	return u

func pomackej(m, c0, s0, R, hl):
	# stejny vypocet jako u vozidel hrace, jen najednou
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		if str(mi.name).begins_with("Podv") or str(mi.name).begins_with("Sed") or str(mi.name).begins_with("Palub") or not mi.is_visible_in_tree():
			continue
		var inv = mi.global_transform.affine_inverse() * m.global_transform
		var c = inv * c0
		var ab = mi.get_aabb()
		if c.distance_to(c.clamp(ab.position, ab.end)) > R:
			continue
		var q = {"mi": mi, "c": c, "s": (inv.basis * s0).normalized(), "st": inv * (c0 + s0 * 4.0), "R": R, "hl": hl, "sk": hl > 0.25, "A": [], "P": []}
		fronta.append(q)

var fronta = []
var pocita: Variant = null
var uloha = -1

func pomackej_krok():
	# deformace se pocita ve vedlejsim vlakne, hotova sit se pak vymeni
	if uloha >= 0:
		if not WorkerThreadPool.is_task_completed(uloha):
			return
		WorkerThreadPool.wait_for_task_completion(uloha)
		uloha = -1
		var q = pocita
		var mi = q["mi"]
		if is_instance_valid(mi) and q["zm"] and mi.mesh == q["puv"]:
			if not mi.has_meta("puvodni"):
				mi.set_meta("puvodni", mi.mesh)
			var nova = ArrayMesh.new()
			var om = []
			for i in range(q["A"].size()):
				if q["A"][i][Mesh.ARRAY_INDEX] != null and q["A"][i][Mesh.ARRAY_INDEX].is_empty():
					continue
				nova.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q["A"][i])
				nova.surface_set_material(nova.get_surface_count() - 1, mi.mesh.surface_get_material(i))
				om.append(mi.get_surface_override_material(i))
			mi.mesh = nova
			for i in range(om.size()):
				mi.set_surface_override_material(i, om[i])
			if not q["ran"].is_empty():
				H.strepy(mi.global_transform * q["ran"][0])
	while not fronta.is_empty():
		var q = fronta.pop_front()
		if not is_instance_valid(q["mi"]):
			continue
		q["puv"] = q["mi"].mesh
		for i in range(q["puv"].get_surface_count()):
			q["A"].append(q["puv"].surface_get_arrays(i))
			var x = q["puv"].surface_get_material(i)
			q["P"].append(x != null and x.resource_name.begins_with("sklo"))
		pocita = q
		uloha = WorkerThreadPool.add_task(Vozidlo._spocti.bind([q]))
		return

func _exit_tree():
	if uloha >= 0:
		WorkerThreadPool.wait_for_task_completion(uloha)

# ------------------------------------------------------------ JIZDA VLAKEM
const LISTEK = 40

func vlak_u_me() -> Variant:
	if H.v_aute != null or jedu != null:
		return null
	for v in vlaky:
		if v["stoji"] >= 0 and not v.get("skr", false) and stanice[v["stoji"]]["nast"][0].distance_to(H.hrac.global_position) < 64.0:
			for j in range(v["auta"].size()):
				var o = v["auta"][j]["b"].global_transform.affine_inverse() * H.hrac.global_position
				if CELA.has(v["auta"][j]["q"][0]) and absf(o.z) < 4.6 and absf(o.x) < v["auta"][j]["q"][2] + 0.6 and o.y > -0.2:
					return [v, j]
	return null

func na_znameni(v):
	# pristi zastavka na znameni, kterou jeste jde vyzadat
	var t = cas_v(v)
	for z in v["zast"]:
		if z["zn"] and z["arr"] - t > 9.0 and not z["st"] in v["zad"]:
			return z["st"]
	return -1

func co():
	if jedu != null and jedu.has("tram"):
		return H.osada.kolejov.tram.co()
	if jedu == null and H.osada.kolejov.tram.u_me() != null:
		return "vlak_tram"
	if jedu != null and jedu.has("n90"):
		return "vlak90ven" if absf(jedu["n90"]["v"]) < 0.4 else ""
	if n90_u_me() != null:
		return "vlak90"
	if jedu != null:
		var zk = H.zav.vlak_co(jedu) if H.zav != null else ""
		if zk != "":
			return zk
		var v = jedu["v"]
		if v["stoji"] >= 0 or v["v"] < 0.1:
			return "vlak_ven"
		if na_znameni(v) >= 0:
			return "vlak_znam"
		return "vlak_sed" if jedu.get("stoj", false) else ""
	return "vlak" if vlak_u_me() != null else ""

func tukni():
	if co().begins_with("vlak_tram"):
		if jedu != null:
			H.osada.kolejov.tram.ven()
		else:
			H.osada.kolejov.tram.nastup(H.osada.kolejov.tram.u_me())
		return
	if co().begins_with("vlak90"):
		if jedu != null:
			_ven90("Vystoupil jsi z linky 90")
		else:
			_nastup90()
		return
	if jedu != null and H.zav != null and H.zav.POPIS.has(co()):
		H.zav.vlak_udelej(co())
		return
	if jedu != null:
		var v = jedu["v"]
		if co() == "vlak_sed":
			jedu["stoj"] = false
			return
		if co() == "vlak_znam":
			var z = na_znameni(v)
			v["zad"].append(z)
			H.zvuk3("cvak", H.hrac.global_position)
			H.zprava("Znamení dáno, vlak zastaví: " + stanice[z]["jm"], 4.0)
			return
		_ven("Vystoupil jsi: " + stanice[v["stoji"]]["jm"] if v["stoji"] >= 0 else "Vystoupil jsi na trati")
		return
	var x: Variant = vlak_u_me()
	if x == null:
		return
	if H.zel != null and H.zel.zavreno_za(x[0], x[0]["stoji"]):
		H.zprava("Tady vlak končí. " + H.zel.zprava(), 6.0)
		return
	jedu = {"v": x[0], "j": x[1], "yaw": x[0]["auta"][x[1]]["b"].global_rotation.y, "st": -1}
	H.hrac.yaw = jedu["yaw"] - PI * 0.5 - 0.7
	H.hrac.pit = -0.05
	_uvitej(x[0])

func _uvitej(v):
	# jizdenka se zaplati sama; kdo jen vystoupi a hned se vrati do stejneho vlaku, podruhe neplati
	var pl = ""
	if not v["lis"]:
		if H.mesto.penize >= LISTEK:
			H.mesto.plat(-LISTEK)
			pl = "Jízdenka za %d Kč je zaplacená. " % LISTEK
		else:
			pl = "Na jízdenku nemáš, průvodčí tě dnes sveze zadarmo. "
		v["lis"] = true
	H.zprava("%sJedeš vlakem %s %s, dopravce %s. Joystickem se projdeš celým vlakem." % [pl, v["cislo"], v["jm"], H.nater.dopravce(v["i"])], 5.0)
	hl_fronta.clear()
	hlas_rada(["vl_nastup"])

func _oci(v, j):
	# kde sedim, kdyz nestojim
	var S = v["S"]
	var typ = S["vozy"][j][0]
	return OCI[typ] if OCI.has(typ) else S.get("oci_" + typ, S["oci"])

# ------------------------------------------------------------ DVERE VLAKU
# Kridla jsou v souradnicich vozu: pri otvirani se vysunou ven a odjedou podel skrine. Zavrene dvere kresli jedna sit na kazde strane.
var dv_typ = {}

func _dv_data(typ):
	if dv_typ.has(typ):
		return dv_typ[typ]
	var R = []
	var i = 0
	while ResourceLoader.exists("res://models/vlaky/%s_dv%d.res" % [typ, i]):
		var m = load("res://models/vlaky/%s_dv%d.res" % [typ, i])
		var b = m.get_aabb()
		R.append({"m": m, "x": b.get_center().x, "w": b.size.x, "z": signf(b.get_center().z), "s": 0.0, "d": b.get_center().x, "p": b.size.x * 0.5})
		i += 1
	for q in R:
		for r in R:                  # dve kridla vedle sebe = jedny dvere
			if q != r and q["z"] == r["z"] and absf(q["x"] - r["x"]) < (q["w"] + r["w"]) * 0.6 + 0.1:
				q["d"] = (q["x"] + r["x"]) * 0.5
				q["p"] = (q["w"] + r["w"]) * 0.5
				q["s"] = signf(q["x"] - r["x"])
		if q["s"] == 0.0:            # jedno kridlo jede smerem ke stredu vozu
			q["s"] = -signf(q["x"])
	dv_typ[typ] = R
	return R

func _strana(v, a):
	# na ktere strane vozu (-1, 1 podle osy z) je nastupiste
	var x = stanice[v["stoji"]]
	var o = x["u"].transform.affine_inverse() * a["b"].global_position
	return signf((a["m"].global_transform.affine_inverse() * (x["u"].transform * Vector3(o.x, 0.6, 3.2 if kolej(v) == 2 else -KO - 3.2))).z)

func _dvere_vlaku(v, delta):
	var otev = v["dv"] and v["stav"] == "" and v["stoji"] >= 0
	var o0 = v["dvo"]
	if otev and o0 > 0.0 and v.get("dv_st", -1) != v["stoji"]:      # po skoku casu stoji jinde: nejdriv zavrit
		otev = false
	if otev and o0 == 0.0:
		v["dv_st"] = v["stoji"]
		if v["auta"].all(func(a): return a["b"].global_position.distance_to(H.mesto._kde()) > 130.0):
			return
		var x = stanice[v["stoji"]]
		var T = x["u"].transform.affine_inverse()
		for a in v["auta"]:
			a["st"] = _strana(v, a)
			a["ot"] = []
			for q in _dv_data(a["q"][0]):
				# jen dvere, pred kterymi je opravdu nastupiste
				if q["z"] == a["st"] and absf((T * (a["m"].global_transform * Vector3(q["d"], 0, 0))).x) < x["L"] * 0.5 - 0.2 and (H.zel == null or H.zel.nast_ok(v["stoji"], (T * (a["m"].global_transform * Vector3(q["d"], 0, 0))).x)):
					a["ot"].append(q)
			if a["ot"].is_empty():
				continue
			var nm = "DvereP" if a["st"] > 0.0 else "DvereL"
			a["m"].get_node(nm).visible = false
			a["kr"] = []
			for q in _dv_data(a["q"][0]):
				if q["z"] == a["st"]:
					var mi = MeshInstance3D.new()
					mi.name = "Kridlo"
					mi.mesh = q["m"]
					a["m"].add_child(mi)
					if H.nater.hotovo.has(v["i"]):
						H.nater.oblec(mi, a["q"][0])
					a["kr"].append([mi, q, q in a["ot"]])
	v["dvo"] = move_toward(o0, 1.0 if otev else 0.0, delta / 1.4)
	if v["dvo"] == o0:
		return
	var k1 = minf(1.0, v["dvo"] * 5.0)
	var k2 = smoothstep(0.12, 1.0, v["dvo"])
	for a in v["auta"]:
		if not a.has("kr"):
			continue
		for k in a["kr"]:
			if k[2]:
				k[0].position = Vector3(k[1]["s"] * k[1]["w"] * 0.96 * k2, 0, k[1]["z"] * 0.075 * k1)
		if v["dvo"] == 0.0:
			for k in a["kr"]:
				k[0].queue_free()
			a.erase("kr")
			a["m"].get_node("DvereP" if a["st"] > 0.0 else "DvereL").visible = true

# ------------------------------------------------------------ CESTUJICI VE VLAKU
# Sedi na sedackach, prochazeji se ulickou a ve stanicich vystupuji a nastupuji otevrenymi dvermi.
const MistaV = preload("res://scripts/mista_vlak.gd")

func _mista_vozu(typ):
	return MistaV.M.get(typ, []).filter(func(q): return absf(q[2]) > 0.5 and (not OCI.has(typ) or Vector2(q[0], q[2]).distance_to(Vector2(OCI[typ].x, OCI[typ].z)) > 0.75))

func _posad(a, i):
	var q = _mista_vozu(a["q"][0])[i]
	var n = Vozidlo.Lide.clovek(randi() % 8, Vector3(q[0], q[1] + 0.07, q[2]), a["lu"], 50.0)
	n.rotation.y = 0.0 if q[3] > 0 else PI
	a["lid"].append([n, i])

func _volne_misto(a):
	var V = range(_mista_vozu(a["q"][0]).size()).filter(func(i): return not a["lid"].any(func(l): return l[1] == i))
	return V.pick_random() if not V.is_empty() else -1

func _kolik_lidi(n):
	# rano a odpoledne je plno, v noci skoro prazdno
	var h = cas / 60.0
	return mini(n / 2, 3 if H.easy else 11 if h > 6.0 and h < 9.0 or h > 14.0 and h < 18.0 else (3 if h < 5.0 or h > 22.0 else 7))

func _lide_pryc(a):
	if a.has("lu"):
		a["lu"].queue_free()
		for k in ["lu", "lid", "ch"]:
			a.erase(k)

func _cestujici(v, delta, otevreno):
	var kde_ = H.mesto._kde()
	for j in range(v["auta"].size()):
		var a = v["auta"][j]
		var typ = a["q"][0]
		if not CELA.has(typ):
			continue
		var d = a["b"].global_position.distance_to(kde_)
		if v["stav"] == "vrak" or d > 95.0:
			_lide_pryc(a)
			continue
		if d < 70.0 and not a.has("lu"):
			a["lu"] = Node3D.new()
			a["lu"].name = "Lide"
			a["lu"].rotation = a["m"].rotation
			a["b"].add_child(a["lu"])
			a["lid"] = []
			for i in range(_kolik_lidi(_mista_vozu(typ).size())):
				_posad(a, _volne_misto(a))
		if a.has("lu"):
			if otevreno:
				_vymena_lidi(v, a)
			_prochazka(v, a, j, delta)

func _prochazka(v, a, j, delta):
	# jeden cestujici v kazdem druhem voze chodi ulickou
	var typ = a["q"][0]
	if not a.has("ch"):
		var c = _chodec(randi() % 3)
		remove_child(c)
		a["lu"].add_child(c)
		var x = randf_range(-0.8, 0.8) * KABINA[typ] if typ != "vagon_mb" else 3.0
		a["ch"] = {"n": c, "x": x, "cil": -x, "t": randf() * 6.0, "f": 0.0}
		c.visible = not H.easy and j % 2 == v["auta"].size() % 2 or not H.easy and v["auta"].size() == 1
	var h = a["ch"]
	if not h["n"].visible:
		return
	h["t"] -= delta
	if h["t"] <= 0.0:
		var s = signf(h["cil"] - h["x"])
		var potka = jedu != null and jedu.get("v") == v and jedu["j"] == j and jedu.get("stoj", false) and (jedu["x"] - h["x"]) * s > 0.0 and absf(jedu["x"] - h["x"]) < 1.3
		if absf(h["cil"] - h["x"]) < 0.05 or potka:
			var k = minf(KABINA[typ] - 0.4, 10.6)
			h["cil"] = clampf(h["x"] - s * randf_range(2.0, 9.0), -k, k)
			h["t"] = 0.4 if potka else randf_range(2.0, 8.0)
		else:
			h["x"] = move_toward(h["x"], h["cil"], delta * 0.95)
			h["f"] += delta * 4.0
			h["n"].rotation.y = 0.0 if s > 0.0 else PI
	h["n"].position = Vector3(h["x"], _podlaha(typ, h["x"]) + absf(sin(h["f"])) * 0.03, _osa(typ, h["x"]))

func _vymena_lidi(v, a):
	# ve stanici: par lidi vystoupi, pak nastoupi cekajici z nastupiste
	if a["ot"].is_empty():
		return
	var b = a["b"]
	var x = stanice[v["stoji"]]
	var T = a["m"].global_transform
	var ven = randi_range(1, 3)
	for i in range(ven):
		var q = a["ot"][i % a["ot"].size()]
		get_tree().create_timer(0.3 + i * 1.1).timeout.connect(func():
			if not is_instance_valid(b) or v["dvo"] < 0.8 or not a.has("lu"):
				return
			if not a["lid"].is_empty():
				a["lid"].pop_at(randi() % a["lid"].size())[0].queue_free()
			var c = _chodec(randi() % 3)
			var pod = _podlaha(a["q"][0], q["d"])
			c.global_position = T * Vector3(q["d"], pod, 0.0)
			var pred = T * Vector3(q["d"], 0, q["z"] * 2.6)
			pred.y = 0.5
			H._projdi(c, T * Vector3(q["d"], pod, q["z"] * 1.5), func():
				H._projdi(c, pred, func():
					# odchazi po nastupisti ke stredu nadrazi
					var o = x["u"].transform.affine_inverse() * pred
					H._projdi(c, x["u"].transform * Vector3(move_toward(o.x, 0.0, 9.0) + randf(), 0.5, o.z + signf(o.z + KO * 0.5) * randf_range(0.2, 0.9)), func(): get_tree().create_timer(4.0).timeout.connect(c.queue_free)))))
	var strana_ = 0 if kolej(v) == 2 else 1
	var C = x["lide"].filter(func(c): return c[1] == strana_ and c[0].visible)
	var n = 0
	for q in a["ot"]:
		for c in C:
			if n >= 2 or not c[0].visible or c[0].global_position.distance_to(T * Vector3(q["d"], 0, q["z"] * 2.6)) > 14.0:
				continue
			n += 1
			c[2] = cas_r + randf_range(40.0, 70.0)
			c[0].visible = false
			var w = _chodec(x["lide"].find(c) % 3)
			w.global_transform = c[0].global_transform
			var pred = T * Vector3(q["d"], 0, q["z"] * 2.4)
			pred.y = 0.5
			var pod = _podlaha(a["q"][0], q["d"])
			get_tree().create_timer(1.2 + n).timeout.connect(func():
				if not is_instance_valid(w):
					return
				H._projdi(w, pred, func():
					if not is_instance_valid(b) or v["dvo"] < 0.75:      # nestihl to, ceka dal
						get_tree().create_timer(6.0).timeout.connect(w.queue_free)
						return
					H._projdi(w, T * Vector3(q["d"], pod, q["z"] * 1.3), func():
						H._projdi(w, T * Vector3(q["d"], pod, 0.0), func():
							w.queue_free()
							if is_instance_valid(b) and a.has("lu"):
								var m = _volne_misto(a)
								if m >= 0:
									_posad(a, m)))))

func _dvere_u(v, j, x, rez = 0.0):
	# otevrene dvere vozu j v miste x
	if v["dvo"] < 0.65 or not v["auta"][j].has("kr"):
		return null
	for q in v["auta"][j]["ot"]:
		if absf(x - q["d"]) < q["p"] - 0.12 + rez:
			return q
	return null

func nastup_chuzi(pohyb):
	H.osada.kolejov.tram.chuze_dovnitr(pohyb)
	# staci vejit otevrenymi dvermi
	if jedu != null or pohyb.length() < 0.2:
		return
	for v in vlaky:
		if v["dvo"] < 0.65 or v["stoji"] < 0:
			continue
		for j in range(v["auta"].size()):
			var a = v["auta"][j]
			if not a.has("kr") or not CELA.has(a["q"][0]):
				continue
			var T = a["m"].global_transform
			var o = T.affine_inverse() * H.hrac.global_position
			if absf(o.z) > 2.05 or absf(o.z) < 1.2 or signf(o.z) != a["st"] or o.y < -0.3 or o.y > 1.8:
				continue
			var q : Variant = _dvere_u(v, j, o.x, 0.15)
			var w = T.basis.inverse() * (Basis(Vector3.UP, H.hrac.yaw) * Vector3(pohyb.x, 0, pohyb.y))
			if q == null or w.z * a["st"] > -0.25:
				continue
			jedu = {"v": v, "j": j, "yaw": a["b"].global_rotation.y, "st": -1, "stoj": true, "x": o.x, "z": o.z, "od": H.hrac.global_position.y, "nt": 0.45}
			_uvitej(v)
			return

# prechody mezi vozy: [vuz, konec -1/1, soused, jeho konec]; CELA = kde konci skrin vozu a vyska podlahy
const CELA = {"panter": [13.1, 1.0], "v814": [7.0, 1.14], "v809": [6.6, 1.14], "sysel": [12.25, 1.22], "v854": [12.41, 1.15], "vagon_mb": [12.25, 1.15],
	"tdbt": [12.25, 1.22], "tdbdk": [12.25, 1.22], "tdjid": [12.25, 1.22], "tdspa": [12.25, 1.22], "td90": [12.25, 1.22], "td8": [7.1, 1.14], "td20": [7.2, 1.14], "td20b": [7.2, 1.14]}
const KABINA = {"panter": 9.6, "v814": 5.2, "v809": 5.1, "sysel": 8.6, "v854": 9.7, "vagon_mb": 20.0, "tdbt": 11.7, "tdbdk": 11.7, "tdjid": 11.7, "tdspa": 11.7, "td90": 7.2, "td8": 5.0, "td20": 4.4, "td20b": 4.4}

func _mech_pro(v):
	# vlnovcove prechody: jedna sit na spoj, body se prepocitavaji podle natoceni vozu
	var S = v["S"]
	v["mechy"] = []
	for i in range(S["vozy"].size() - 1):
		var a = S["vozy"][i]
		var b = S["vozy"][i + 1]
		if not CELA.has(a[0]) or not CELA.has(b[0]):      # k lokomotive se neprochazi
			continue
		var mi = MeshInstance3D.new()
		var m = H._barva(Color(0.2, 0.2, 0.22)).duplicate()
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 0.9
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		add_child(mi)
		v["mechy"].append({"m": mi, "a": i, "b": i + 1, "sa": 1.0 if a[4] else -1.0, "sb": -1.0 if b[4] else 1.0, "ca": CELA[a[0]], "cb": CELA[b[0]], "u": Vector3(99, 99, 99)})

func _mechy_krok(v):
	for q in v["mechy"]:
		var A = v["auta"][q["a"]]["m"].global_transform
		var B_ = v["auta"][q["b"]]["m"].global_transform
		var bl = H.hrac != null and A.origin.distance_to(H.mesto._kde()) < 110.0
		q["m"].visible = bl
		if not bl:
			continue
		var pa = A * Vector3(q["sa"] * q["ca"][0], 0, 0)
		var u = A.basis.inverse() * (B_ * Vector3(q["sb"] * q["cb"][0], 0, 0) - pa)
		q["m"].global_transform = Transform3D(A.basis, pa)
		if u.distance_to(q["u"]) < 0.004:
			continue
		q["u"] = u
		var M = Transform3D(A.basis, pa).affine_inverse()
		var T1 = M * A
		var T2 = M * B_
		# prurez: [vyska, sirka]; vnejsi a vnitrni plast, podlaha je hladka
		var P = [Vector2(-1, 0), Vector2(-1, 0.9), Vector2(-0.8, 1), Vector2(0.8, 1), Vector2(1, 0.9), Vector2(1, 0)]
		var V = PackedVector3Array()
		var N = PackedVector3Array()
		var I = PackedInt32Array()
		var n = 17
		for i in range(n):
			var t = clampf((i - 2.0) / (n - 5.0), 0.0, 1.0)
			var za = [0.16, 0.0][mini(i, 1)] if i < 2 else 0.0        # okraj sahajici do cela vozu
			var zb = [0.0, 0.16][maxi(i - n + 2, 0)] if i >= n - 2 else 0.0
			var vln = 0.07 if i % 2 == 0 and i > 1 and i < n - 2 else 0.0
			for vr in [0, 1]:
				var w = (0.78 - vln) if vr == 0 else (0.45 + vln * 0.5)
				var h = (3.34 - vln * 0.8) if vr == 0 else 3.13
				for c in P:
					var ya = lerpf((q["ca"][1] - 0.1) if vr == 0 else q["ca"][1] + 0.012, h, c.y)
					var yb = lerpf((q["cb"][1] - 0.1) if vr == 0 else q["cb"][1] + 0.012, h, c.y)
					var a = T1 * Vector3(q["sa"] * (q["ca"][0] - za), ya, c.x * w * -q["sa"])
					var b = T2 * Vector3(q["sb"] * (q["cb"][0] - zb), yb, c.x * w * q["sb"])
					V.append(a.lerp(b, t))
					N.append(Vector3(0, c.y * 2.0 - 1.0, c.x * (1.0 if absf(c.x) > 0.9 else 0.3) * -q["sa"]).normalized() * (1.0 if vr == 0 else -1.0))
		var k = P.size()
		for i in range(n - 1):
			for vr in [0, 1]:
				for j in range(k):
					var j2 = (j + 1) % k
					var a = i * 2 * k + vr * k + j
					var b = i * 2 * k + vr * k + j2
					I.append_array([a, b, a + 2 * k, b, b + 2 * k, a + 2 * k])
		var X = []
		X.resize(Mesh.ARRAY_MAX)
		X[Mesh.ARRAY_VERTEX] = V
		X[Mesh.ARRAY_NORMAL] = N
		X[Mesh.ARRAY_INDEX] = I
		var am = ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, X)
		q["m"].mesh = am

func _podlaha(typ, x):
	# vyska podlahy ve voze; RegioPanter ma uprostred nizkopodlazni cast s rampami
	if typ == "panter":
		return lerpf(0.62, 1.0, clampf(maxf(-6.4 - x, x - 5.4) / 1.2, 0.0, 1.0))
	return CELA[typ][1]

func _sirka(typ, x):
	# kolik mista je do stran: v ulicce mezi sedadly malo, u dveri vic, v prechodu nejmin
	var D = {"panter": [[-5.4, -3.8], [3.2, 4.8]], "v814": [[4.1, 5.2]], "v809": [[-5.2, -4.1], [4.1, 5.2]], "sysel": [[-11.3, -9.9], [6.9, 8.2]], "v854": [[-9.7, -8.95], [8.95, 9.7]], "vagon_mb": [[-11.8, -10.5], [10.5, 11.8]],
		"tdbt": [[-12.0, -10.5], [10.5, 12.0]], "tdbdk": [[-12.0, -10.5], [4.1, 6.3], [10.5, 12.0]], "tdjid": [[-12.0, -10.5], [10.5, 12.0]], "tdspa": [[-12.0, -10.4], [10.4, 12.0]],
		"td90": [[-12.0, -10.5], [5.4, 7.3]], "td8": [[-5.2, -4.6], [4.6, 5.2]], "td20": [[1.1, 2.4]], "td20b": [[1.1, 2.4]]}[typ]
	for d in D:
		if x > d[0] and x < d[1]:
			return 0.85
	return 0.16

func _osa(typ, x):
	# stred ulicky; v luzkovem voze vede chodba podel oken, v jidelnim kolem baru
	if typ == "tdspa":
		return 0.92 if absf(x) < 10.25 else 0.0
	return 0.14 if typ == "tdjid" and x > 0.4 and x < 6.0 else 0.0

func chuze_vlakem(pohyb, delta, bezi):
	if jedu != null and jedu.has("tram"):
		H.osada.kolejov.tram.chuze(pohyb, delta, bezi)
		return
	# prochazka celou soupravou, prechody vedou i pres Sysla a 854
	if jedu == null or jedu.has("n90") or H.zav != null and H.zav.spim:
		return
	var v = jedu["v"]
	if pohyb.length() < 0.15:
		if jedu.get("stoj", false) and absf(jedu["z"]) > 0.85 and _dvere_u(v, jedu["j"], jedu["x"]) == null:      # dvere se zaviraji, ustoupi dovnitr
			jedu["z"] = move_toward(jedu["z"], 0.8 * signf(jedu["z"]), delta * 2.0)
		return
	var S = v["S"]["vozy"]
	var T = v["auta"][jedu["j"]]["m"].global_transform
	if not jedu.get("stoj", false):
		var o = _oci(v, jedu["j"])
		jedu["stoj"] = true
		jedu["x"] = o.x
		jedu["z"] = _osa(v["S"]["vozy"][jedu["j"]][0], o.x)
	var w = T.basis.inverse() * (Basis(Vector3.UP, H.hrac.yaw) * Vector3(pohyb.x, 0, pohyb.y))
	var r = (3.6 if bezi else 1.9) * delta
	var typ = S[jedu["j"]][0]
	var x = jedu["x"] + w.x * r
	var c = CELA[typ][0]
	for e in [-1.0, 1.0]:
		var sp : Variant = null
		for m in v["mechy"]:
			if m["a"] == jedu["j"] and m["sa"] == e:
				sp = [m["b"], m["sb"], m["cb"][0]]
			elif m["b"] == jedu["j"] and m["sb"] == e:
				sp = [m["a"], m["sa"], m["ca"][0]]
		if sp == null:
			x = minf(x * e, KABINA[typ]) * e if typ != "vagon_mb" else x
		elif x * e > c + 0.45:              # uprostred mechu se prejde do vedlejsiho vozu
			var g = T * Vector3(x, 0, jedu["z"])
			jedu["j"] = sp[0]
			T = v["auta"][sp[0]]["m"].global_transform
			var l = T.affine_inverse() * g
			x = l.x
			jedu["z"] = l.z
			if jedu.has("sv"):
				jedu["sv"].queue_free()
				jedu.erase("sv")
			jedu["yaw"] = v["auta"][sp[0]]["b"].global_rotation.y
			typ = S[sp[0]][0]
			w.z = 0.0
			break
	var s = _sirka(typ, x) if absf(x) < CELA[typ][0] - 0.3 else 0.12
	var os = _osa(typ, x)
	var q : Variant = _dvere_u(v, jedu["j"], x)
	var od = os - s
	var do = os + s
	if q != null:                  # otevrenymi dvermi se da vyjit ven
		if q["z"] > 0.0:
			do = 1.6
		else:
			od = -1.6
	var z = jedu["z"] + w.z * r
	if absf(jedu["z"] - clampf(jedu["z"], od, do)) > 0.3 and typ.begins_with("td") and jedu["x"] != x:
		x = jedu["x"]              # nejdriv do ulicky, pak teprve dal
	jedu["x"] = x
	jedu["z"] = move_toward(jedu["z"], clampf(z, od, do), delta * 2.5)
	if q != null and jedu["z"] * q["z"] > 1.42 and w.z * q["z"] > 0.2:
		_ven("Vystoupil jsi: " + stanice[v["stoji"]]["jm"] if v["stoji"] >= 0 else "Vystoupil jsi na trati", T * Vector3(x, 0, q["z"] * 2.35))
		return
	jedu["krok"] = jedu.get("krok", 0.0) + absf(w.x) * r

func _ven(s, misto: Variant = null):
	var v = jedu["v"]
	var b = v["auta"][jedu["j"]]["b"]
	if jedu.has("sv"):
		jedu["sv"].queue_free()
	jedu = null
	var kam = b.global_transform * Vector3(0, 0, 4.0)
	if v["stoji"] >= 0:
		var x = stanice[v["stoji"]]
		var o = x["u"].transform.affine_inverse() * b.global_position
		kam = x["u"].transform * Vector3(clampf(o.x, -x["L"] * 0.5 + 1.0, x["L"] * 0.5 - 1.0), 0.6, 3.2 if kolej(v) == 2 else -KO - 3.2)
	else:
		kam.y = H.mesto.zem(kam.x, kam.z) + 0.2
	if misto != null:              # vysel dvermi, stoji hned pred nimi
		kam = Vector3(misto.x, kam.y, misto.z)
	H.hrac.global_position = kam
	H.hrac.velocity = Vector3.ZERO
	if v["stoji"] == 0 and s != "":
		hlas_rada(["n_19"])
	H.zprava(s, 4.0)
	H.uloz()

func vysad():
	if jedu != null and jedu.has("tram"):
		H.osada.kolejov.tram.ven("")
		return
	if jedu != null and jedu.has("n90"):
		_ven90("")
	elif jedu != null:
		_ven("")

# ------------------------------------------------------------ LINKA 90 (jezdi sama po cele mape, hrac se jen veze)
const DOMA90 = [150, 210, 270]                # 2:30, 3:30 a 4:30 ze sidliste v Hradejcine do prace
const PRATELE = ["Pepa", "Jirka", "Mirek", "Lenka", "Standa", "Radka", "Honza", "Věrka"]
var spoje = {}                # cislo linky -> {odj: [minuty], T: trasa, dest: text na panelu}
var n90s = []
var trasa90 : Variant = null
var odjel90 = {}
var trasa94 : Variant = null
var trasaA1 : Variant = null
var trasy90 = [null, null]   # linka 90 od autobusoveho nadrazi, od dne 14 uz od hlavniho nadrazi
var trasy24 = []             # linka 24: tam, zpet, o vikendu tam a zpet

func padla_ted():
	# smena: linka 24 (a moje dalsi) jezdi od 6:00 do 20:00, kdyz nemam volno
	return H.noc == 2 or (H.noc == 3 and (cas >= 1200.0 or cas < 360.0 or volno_dnes()))

func _oblouky(W):
	# lomena cara [x, z, polomer] -> body po metru se zaoblenymi rohy
	var R = []
	for i in range(W.size()):
		var b = Vector2(W[i][0], W[i][1])
		if i == 0 or i == W.size() - 1 or W[i][2] <= 0.0:
			R.append(b)
			continue
		var a = Vector2(W[i - 1][0], W[i - 1][1])
		var c = Vector2(W[i + 1][0], W[i + 1][1])
		var p = b + (a - b).normalized() * W[i][2]
		var q = b + (c - b).normalized() * W[i][2]
		for k in range(9):
			var u = k / 8.0
			R.append(p.lerp(b, u).lerp(b.lerp(q, u), u))
	return R

func _dalnice_body(x0, x1):
	var R = []
	var n = int(absf(x1 - x0) / 6.0)
	for i in range(n + 1):
		var x = lerpf(x0, x1, float(i) / n)
		R.append(Vector2(x, H.kraj.osa(x)))
	return R

func _cara90(nova = false):
	# autobusove nadrazi - dalnice - Hradejcin (nadrazi, sidliste, namesti) - dalnice - autobusove nadrazi
	var P = Array(H.mesto.P).filter(func(b): return b.x < -205.0 and b.y > 126.0 or b.y > 138.0 and b.x < -100.0)
	var Pz = P.duplicate()
	Pz.reverse()
	var A = _oblouky(([[30, -60, 0], [-75, -60, 15], [-75, 40, 7], [-95, 40, 12]] if nova else [[-95, 78, 0]]) + [[-95, 139.6, 8], [-106, 140, 0]])
	A.append_array(Pz)
	A.append_array(_dalnice_body(-240.0, -1286.0))
	A.append_array(_oblouky([[-1290, 240, 0], [-1300, 239, 8], [-1300, 150, 14], [-1560, 150, 14], [-1560, 330, 14], [-1300, 330, 14], [-1300, 241, 8], [-1290, 240, 0]]))
	A.append_array(_dalnice_body(-1286.0, -240.0))
	A.append_array(P)
	A.append_array(_oblouky([[-106, 140, 0], [-95, 139.4, 8]] + ([[-95, 40, 12], [-75, 40, 7], [-75, -60, 15], [30, -60, 0]] if nova else [[-95, 102, 0]])))
	return A

func _cara94():
	# Kamenice, nadrazi - dalnice - severni ulice - Vozovna
	var bx = H.kraj.BX
	var P = Array(H.mesto.P).filter(func(b): return b.x < -205.0 and b.y > 126.0 or b.y > 138.0 and b.x < -100.0)
	var A = _oblouky([[bx, 131, 0], [bx, H.kraj.osa(bx) - 0.5, 13], [bx + 16, H.kraj.osa(bx + 16), 0]])
	A.append_array(_dalnice_body(bx + 20.0, -240.0))
	A.append_array(P)
	A.append_array(_oblouky([[-106, 140, 0], [-95, 139.4, 8], [-95, 40, 14], [66, 40, 0]]))
	return A

func _caraA1():
	# Vozovna - Nadrazi - dalnice - Hradejcin - dalnice - Nadrazi - Vozovna
	var P = Array(H.mesto.P).filter(func(b): return b.x < -205.0 and b.y > 126.0 or b.y > 138.0 and b.x < -100.0)
	var Pz = P.duplicate()
	Pz.reverse()
	var A = _oblouky([[48, 40, 0], [-95, 40, 14], [-95, 139.6, 8], [-106, 140, 0]])
	A.append_array(Pz)
	A.append_array(_dalnice_body(-240.0, -1286.0))
	A.append_array(_oblouky([[-1290, 240, 0], [-1300, 239, 8], [-1300, 150, 14], [-1560, 150, 14], [-1560, 330, 14], [-1300, 330, 14], [-1300, 241, 8], [-1290, 240, 0]]))
	A.append_array(_dalnice_body(-1286.0, -240.0))
	A.append_array(P)
	A.append_array(_oblouky([[-106, 140, 0], [-95, 139.4, 8], [-95, 40, 14], [70, 40, 0]]))
	return A

const Z24 = [[95, 40.3, 9], [108.7, 27.3, 7], [104, 14, 0], [104, -56, 14], [165.6, -56, 14], [165.6, 16, 0], [170, 48, 0], [170, 112, 14], [114, 112, 14], [114, 200, 14], [152, 200, 8], [152, 246, 2], [130, 246, 19], [130, 290, 19], [163, 290, 0]]
func _cary24():
	# linka 24, kdyz mam volno: kruhak - Benzinka, Benzinka - kruhak (kolem Navsi, nikde se neotaci); o vikendu jen k Vozovne a zpet
	var tam = [[143, 290, 0], [174, 290, 21], [174, 246, 21], [152, 246, 2], [152, 200, 8], [114, 200, 14], [114, 112, 14], [170, 112, 14], [170, 48, 0], [165.6, 16, 0], [165.6, -56, 14], [104, -56, 14], [104, 14, 0], [108.7, 27.3, 7], [95.5, 40, 9]]
	var Pz = Array(H.mesto.P)
	Pz.reverse()
	var A = _oblouky(tam + [[-95, 40, 14], [-95, 139.6, 8], [-106, 140, 0]])
	A.append_array(Pz.filter(func(b): return b.x < -106.0 and b.y > 138.0 or b.x < -200.0 and b.y > 89.0))
	var B = Pz.filter(func(b): return b.x < -200.0 and b.y < 104.0 or b.y < 60.0)
	B.append_array(_oblouky([[-97, 64, 0], [-95, 74, 3], [-95, 150, 14], [95, 150, 14]] + Z24))
	# od dne 14 po nove silnici pred hlavnim nadrazim
	var sil = tam.slice(0, 11) + [[118, -56, 0], [110, -60, 0], [-75, -60, 15]]
	var AN = _oblouky(sil + [[-75, 40, 7], [-95, 40, 12], [-95, 139.6, 8], [-106, 140, 0]])
	AN.append_array(A.filter(func(b): return b.y > 138.0 and b.x < -106.0 and b.x > -300.0 or b.x < -200.0 and b.y > 89.0))
	var BN = Pz.filter(func(b): return b.x < -200.0 and b.y < 104.0 or b.y < 60.0)
	BN.append_array(_oblouky([[-97, 64, 0], [-95, 74, 3], [-95, 150, 14], [95, 150, 14], [95, 40, 14], [-75, 40, 9], [-75, -60, 15], [110, -60, 0], [118, -56, 0]] + Z24.slice(4)))
	return [AN, BN, _oblouky(sil + [[-75, 40, 9], [70, 40, 0]]), _oblouky([[46, 40, 0]] + Z24), _cara90(true), A, B, _oblouky(tam + [[4, 40, 0]]), _oblouky([[42, 40, 0], [-95, 40, 14], [-95, 150, 14], [95, 150, 14]] + Z24)]

func _cary_nove():
	# auta: Baracky a Za trati, okresni silnice do Bohumina, cizi vozovna v Hradejcine
	var bx = H.kraj.BX
	var C = []
	C.append(_oblouky([[-75, 177, 0], [-75, 204, 12], [20, 204, 6], [20, 296, 6], [2, 296, 11], [2, 352, 14], [20, 352, 3], [20, 452, 6], [5, 452, 8], [5, 486, 12], [35, 486, 12], [35, 452, 12], [20, 452, 2], [20, 352, 6], [38, 352, 11], [38, 296, 14], [20, 296, 3], [20, 204, 6], [75, 204, 12], [75, 150, 12], [-75, 150, 12], [-75, 176, 0]]))
	var ok = H.osada.osy[2]
	var kz = ok.duplicate()
	kz.reverse()
	var A = _oblouky([[2, 316, 0], [2, 325, 6], [-6, 325, 0]])
	A.append_array(ok.filter(func(b): return b.x < -8.0 and b.x > bx + 14.0))
	A.append_array(_oblouky([[bx + 12, 327, 0], [bx, 327, 9], [bx, 407.5, 10], [-505, 407.5, 12], [-505, 452, 6], [-520, 452, 8], [-520, 484, 12], [-490, 484, 12], [-490, 452, 12], [-505, 452, 2], [-505, 407.5, 12], [bx, 407.5, 10], [bx, 327, 9], [bx + 12, 327, 0]]))
	A.append_array(kz.filter(func(b): return b.x < -8.0 and b.x > bx + 14.0))
	A.append_array(_oblouky([[-6, 325, 0], [2, 325, 6], [2, 352, 14], [38, 352, 14], [38, 296, 14], [2, 296, 14], [2, 314, 0]]))
	C.append(A)
	C.append(_oblouky([[114, 156, 0], [114, 200, 14], [152, 200, 8], [152, 246, 2], [130, 246, 19], [130, 268, 2], [88, 277, 20], [20, 277, 8], [20, 296, 6], [2, 296, 11], [2, 352, 14], [38, 352, 14], [38, 296, 14], [20, 296, 3], [20, 277, 7], [88, 277, 20], [130, 268, 2], [130, 290, 19], [174, 290, 21], [174, 246, 21], [152, 246, 2], [152, 200, 8], [170, 200, 13], [170, 112, 14], [114, 112, 14], [114, 154, 0]]))
	C.append(_oblouky([[-1360, 150, 0], [-1430, 150, 14], [-1430, 330, 14], [-1300, 330, 14], [-1300, 150, 8], [-1250, 150, 12], [-1250, 70, 6], [-1234, 70, 9], [-1234, 24, 14], [-1266, 24, 14], [-1266, 70, 9], [-1250, 70, 6], [-1250, 150, 12], [-1358, 150, 0]]))
	return C

func _cara_dal():
	# okruh aut z Testa do Hradejcina a zpet
	var P = Array(H.mesto.P).filter(func(b): return b.x < -205.0 and b.y > 126.0 or b.y > 138.0 and b.x < -100.0)
	var Pz = P.duplicate()
	Pz.reverse()
	var A = _oblouky([[95, 60, 0], [95, 40, 14], [-95, 40, 14], [-95, 139.6, 8], [-106, 140, 0]])
	A.append_array(Pz)
	A.append_array(_dalnice_body(-240.0, -1286.0))
	A.append_array(_oblouky([[-1290, 240, 0], [-1300, 239, 8], [-1300, 150, 14], [-1430, 150, 14], [-1430, 330, 14], [-1300, 330, 14], [-1300, 241, 8], [-1290, 240, 0]]))
	A.append_array(_dalnice_body(-1286.0, -240.0))
	A.append_array(P)
	A.append_array(_oblouky([[-106, 140, 0], [-95.5, 139.6, 4], [-89.9, 144.9, 2], [-85.3, 147.8, 2], [-78, 149.4, 2], [-66, 150, 2], [95, 150, 14], [95, 62, 0]]))
	return A

func _profil(T, pobyt, vm = 11.5):
	# kolik sekund po odjezdu ma byt autobus kde: rozjezdy, zatacky, zastavky
	var P = T["P"]
	var n = P.size()
	var V = PackedFloat32Array()
	for i in range(n):
		var a = P[mini(i + 3, n - 1)] - P[i]
		var b = P[mini(i + 9, n - 1)] - P[mini(i + 6, n - 1)]
		var k = absf(Vector2(a.x, a.z).angle_to(Vector2(b.x, b.z))) if b.length() > 0.5 and a.length() > 0.5 else 0.0
		V.append(minf(24.0 if T["dal"][i] else vm, lerpf(24.0 if T["dal"][i] else vm + 1.5, 5.0, clampf(k * 1.3, 0.0, 1.0))))
	for z in T["zast"]:
		V[clampi(int(z / 2.0), 0, n - 1)] = 0.0
	V[0] = 0.0
	V[n - 1] = 0.0
	for i in range(1, n):
		V[i] = minf(V[i], sqrt(V[i - 1] * V[i - 1] + 2.0 * 2.2 * 2.0))
	for i in range(n - 2, -1, -1):
		V[i] = minf(V[i], sqrt(V[i + 1] * V[i + 1] + 2.0 * 1.7 * 2.0))
	var t = 0.0
	var C = PackedFloat32Array([0.0])
	T["prij"] = {}
	T["odj"] = {}
	for i in range(1, n):
		t += 2.0 / maxf(0.5, (V[i] + V[i - 1]) * 0.5)
		for z in T["zast"]:
			if int(z / 2.0) == i:
				T["prij"][z] = t
				t += pobyt
				T["odj"][z] = t
		C.append(t)
	for z in T["zast"]:
		if not T["odj"].has(z):
			T["prij"][z] = 0.0
			T["odj"][z] = 0.0
	# cas nula = odjezd z prvni zastavky
	var t0 = T["odj"][T["zast"][0]]
	for i in range(C.size()):
		C[i] -= t0
	for z in T["zast"]:
		T["prij"][z] -= t0
		T["odj"][z] -= t0
	T["prof"] = C

func _spoje_priprav():
	# odjezdy z vychozi zastavky; linka 90 je napasovana tak, aby ze sidliste jela presne podle jizdniho radu
	_profil(trasa90, 9.0)
	_profil(trasa94, 5.0, 14.0)
	_profil(trasaA1, 7.0)
	var sid = zast_s(trasa90, "Hradějčín, sídliště")
	var na = trasa90["odj"][zast_s(trasa90, "Nádraží")]      # z autobusoveho nadrazi jede porad stejne
	var L = [1230.0 - na, 1320.0 - na]
	for d in DOMA90:
		L.append(float(d) - trasa90["odj"][sid])
	var M = []
	for i in range(9):
		M.append(300.0 + i * 30.0)
	spoje = {90: {"odj": L, "T": trasa90, "dest": "HRADĚJČÍN"}, 91: {"odj": [330.0, 510.0, 690.0, 870.0, 1050.0], "T": trasaA1, "dest": "HRADĚJČÍN – VOZOVNA"}, 94: {"odj": M, "T": trasa94, "dest": "VOZOVNA"}}
	spoje24()
	spoje_linky()

func spoje24():
	# linka 24 jezdi s kamarady, jen kdyz mam volno; jinak ji mam na starosti ja
	var L24 = trasy24.slice(0, 4) if H.stavby.silnice else trasy24.slice(4)
	for T in L24:
		_profil(T, 7.0)
	for i in [0, 2]:
		var O = [360.0, 480.0, 600.0, 720.0, 840.0, 960.0, 1080.0]
		var z = ceil(L24[i]["prof"][-1]) + 14.0
		spoje[24 + i] = {"odj": O, "T": L24[i], "dest": "BENZINKA" if i == 0 else "VOZOVNA"}
		spoje[25 + i] = {"odj": O.map(func(o): return o + z), "T": L24[i + 1], "dest": "VELKÝ KRUHÁK"}

func nova_silnice(n):
	trasa90 = trasy90[1 if n else 0]
	if not n:
		for q in npc.filter(func(x): return x["tr"] != null and x["tr"].get("sil", false)):
			q["b"].queue_free()
			npc.erase(q)
	if not spoje.is_empty():
		var nb = spoje.get(95)
		_spoje_priprav()
		if nb != null:
			spoje[95] = nb
		H.mesto.vyvesky()

func spoj_jede(ln):
	if ln in [24, 25, 26, 27]:
		return volno_dnes() and vikend() == (ln >= 26)
	if ln > 100:
		return not spoje[ln]["T"].get("zavr", false)
	return true

func cis(ln):
	# jak se linka jmenuje na tabulich
	if ln > 100:
		return str(ln % 100)
	return {91: "A1", 95: "NB", 96: "NB", 97: "NB", 25: "24", 26: "24", 27: "24"}.get(ln, str(ln))

# ------------------------------------------------------------ LINKA NB: nahradni bus po nehode na prejezdu
var nb_do = -1e9
func nb_jede():
	return cas_r < nb_do

func nb_start(proc = "na trati"):
	if spoje.is_empty() or nb_jede():
		return
	nb_do = cas_r + 300.0
	var o = fposmod(ceil(cas) + 5.0, 1440.0)
	spoje[95] = {"odj": [o, fposmod(o + 45.0, 1440.0)], "T": trasa90, "dest": "NÁHRADNÍ BUS"}
	H.tel.napis("DISPEČINK", "Nehoda %s! Vlaky stojí, jede náhradní bus NB. Z autobusového nádraží v %s a %s. Kdo vezme linku NB svým vozem, má dvojnásobnou tržbu." % [proc, cas_text(o), cas_text(fposmod(o + 45.0, 1440.0))])
	get_tree().create_timer(9.0).timeout.connect(func(): if ticho(): hlas_rada(["gong", "nb_info"]))

func zast_jm(T, s):
	if T.has("jmena"):
		for z in T["jmena"]:
			if absf(z - s) < 8.0:
				return T["jmena"][z]
		return ""
	var q = na_trase(T, s)
	for z in H.zastavky:
		if z["p"].distance_to(q) < 8.0:
			return z["jm"]
	return ""

func zast_s(T, jm):
	for z in T["zast"]:
		if zast_jm(T, z) == jm:
			return z
	return -1.0

func stavi_u(ln, p):
	if not spoje.has(ln):
		return false
	var T = spoje[ln]["T"]
	return T["zast"].slice(0, -1).any(func(z): return Vector2(na_trase(T, z).x - p.x, na_trase(T, z).z - p.z).length() < 9.0)

func odjezdy_linky(ln, jm, vse = false):
	# [minuta odjezdu, zpozdeni v minutach, cislo spoje] ze zastavky, od nejblizsiho
	var S = spoje[ln]
	var z = zast_s(S["T"], jm)
	var R = []
	if z < 0.0 or z == S["T"]["zast"][-1] or not vse and not spoj_jede(ln):
		return R
	for o in S["odj"]:
		var t = o + S["T"]["odj"][z]
		var zp = 0.0
		for n in n90s:
			if n["l90"] == ln and n["odj_m"] == o and n["s"] < z + 4.0:
				zp = maxf(0.0, n["zpo"])
		R.append([t, zp, o])
	R.sort_custom(func(a, b): return fposmod(a[0] + a[1] - cas, 1440.0) < fposmod(b[0] + b[1] - cas, 1440.0))
	return R

func _linka90():
	for n in n90s.duplicate():
		var ja = jedu != null and jedu.has("n90") and jedu["n90"] == n
		var T = n["tr"]
		if not n in npc or n["stav"] != "":
			if ja:
				_ven90("Linka %s má nehodu, dál musíš pěšky" % cis(n["l90"]))
			n90s.erase(n)
			continue
		n["zpo"] = _zpozdeni(n)
		if n["l90"] > 100 and not ja and n["b"].global_position.distance_to(H.mesto._kde()) > 250.0:
			odjel90.erase(n["klic"])           # dal jede jen podle jizdniho radu, u hrace se zase objevi
			n["b"].queue_free()
			npc.erase(n)
			n90s.erase(n)
			continue
		if n["l90"] in [24, 26] and n["s"] > T["D"] - 7.0 and n["v"] < 0.6:      # na konecne se linka 24 vraci
			_zpatky24(n)
			continue
		if n["s"] > T["D"] - 7.0 and n["v"] < 0.6:        # konecna
			if ja:
				_ven90("Konečná linky %s. Prosíme, vystupte." % cis(n["l90"]))
			n["kon"] = n.get("kon", 0.0) + 0.1
			if n["kon"] > 6.0 or n["b"].global_position.distance_to(H.mesto._kde()) > 120.0:
				n["b"].queue_free()
				npc.erase(n)
				n90s.erase(n)
	if trasa90 == null or H.stavi or spoje.is_empty():
		return
	for ln in spoje:
		if not spoj_jede(ln):
			continue
		var S = spoje[ln]
		var T = S["T"]
		var celk = T["prof"][-1]
		for o in S["odj"]:
			var e = fposmod(cas - o + 720.0, 1440.0) - 720.0      # kolik minut uz ma spoj jet
			if e < -22.0 or e > celk - 12.0:
				continue
			if ln > 100 and (e < -8.0 or not doprava):
				continue
			var kl = "%d %d %d" % [ln, den + (1 if e < 0.0 and o < cas else 0) - (1 if e > 0.0 and o > cas else 0), int(round(o))]
			if odjel90.has(kl) or n90s.any(func(n): return n["l90"] == ln and n["odj_m"] == o):
				continue
			if ln in [25, 27] and n90s.any(func(n): return n["l90"] == ln - 1 and spoje[ln - 1]["odj"].find(n["odj_m"]) == S["odj"].find(o)):
				continue             # tenhle vuz teprve prijede na konecnou
			var i = 0
			while i < T["prof"].size() - 1 and T["prof"][i + 1] <= e:
				i += 1
			var s0 = maxf(T["zast"][0], i * 2.0)
			var p = na_trase(T, s0)
			if H.vozy.keys().any(func(m): return H.vozy[m].global_position.distance_to(p) < 13.0) or n90s.any(func(n): return n["b"].global_position.distance_to(p) < 14.0):
				continue
			if ln > 100:             # mestske linky jsou videt jen u hrace, a nesmi se mu zjevit pred ocima
				var m = p.distance_to(H.mesto._kde())
				if m > 200.0 or m < 85.0 and e > 0.0 and cas_r > 3.0:
					continue
				if not _misto_linky(m):
					continue
			odjel90[kl] = true
			npc_uvolni(p, 13.0)
			_novy_spoj(ln, S, o, s0, e)
			n90s[-1]["klic"] = kl
			return

func _misto_linky(m):
	# najednou jich jezdi jen par; kdyz je plno, uvolni misto ta nejdal ode me
	var L = n90s.filter(func(n): return n["l90"] > 100)
	if L.size() < (3 if H.easy else [3, 4, 6][H.kval]):
		return true
	var ja = H.mesto._kde()
	var d = func(n): return n["b"].global_position.distance_to(ja)
	L.sort_custom(func(a, b): return d.call(a) > d.call(b))
	for n in L:
		if d.call(n) < maxf(120.0, m + 40.0):
			return false
		if jedu == null or not jedu.has("n90") or jedu["n90"] != n:
			odjel90.erase(n["klic"])
			n["b"].queue_free()
			npc.erase(n)
			n90s.erase(n)
			return true
	return false

func _zpatky24(n):
	var i = spoje[n["l90"]]["odj"].find(n["odj_m"])
	var ln = n["l90"] + 1
	var T = spoje[ln]["T"]
	n["l90"] = ln
	n["odj_m"] = spoje[ln]["odj"][maxi(i, 0)]
	n["odj"] = cas_text(n["odj_m"])
	n["tr"] = T
	n["s"] = _nej3(T["P"], n["b"].global_position) * 2.0
	n["zpos"] = T["zast"][0]
	n["ceka"] = maxf(4.0, fposmod(n["odj_m"] - cas + 720.0, 1440.0) - 720.0)
	odjel90["%d %d %d" % [ln, den, int(round(n["odj_m"]))]] = true
	for l in n.get("cedule", []):
		l.text = "24  " + spoje[ln]["dest"]
	if jedu != null and jedu.has("n90") and jedu["n90"] == n:
		H.zprava("Konečná. Linka 24 jede zpátky v %s, můžeš zůstat sedět." % n["odj"], 5.0)

func _dej_prednost(n):
	# linka 94 vyjizdi z Kamenice na dalnici: pocka, dokud po dalnici neco jede
	var p = n["b"].global_position
	var zd = H.kraj.osa(H.kraj.BX)
	if absf(p.x - H.kraj.BX) > 9.0 or p.z > zd - 15.0 or p.z < zd - 60.0:
		return false
	var A = []
	for t in H.vozy:
		A.append([H.vozy[t].global_position, H.vozy[t].linear_velocity.x if not H.vozy[t].freeze else 0.0])
	if n["v"] < 0.5:
		n["pred"] = n.get("pred", 0.0) + get_physics_process_delta_time()
	for m in npc:
		if m != n and n.get("pred", 0.0) < 3.0:      # pocitacova auta ho pak pusti sama, na hrace ceka porad
			A.append([m["b"].global_position, -m["b"].global_basis.z.x * m["v"]])
	for a in A:
		var d = H.kraj.BX - a[0].x
		if absf(d) < 190.0 and H.kraj.od_dalnice(a[0].x, a[0].z) < 11.0 and a[1] * d > 0.0 and absf(d) < absf(a[1]) * 5.0 + 12.0:
			return true
	return false

func _zpozdeni(n):
	var T = n["tr"]
	if not T.has("prof"):
		return 0.0
	var e = fposmod(cas - n["odj_m"] + 720.0, 1440.0) - 720.0
	if n.get("ceka", 0.0) > 0.0 and T["odj"].has(n["zpos"]):
		return maxf(0.0, e - T["odj"][n["zpos"]])
	return e - T["prof"][clampi(int(n["s"] / 2.0), 0, T["prof"].size() - 1)]

func _novy_spoj(ln, S, o, s0, e):
	var n = _npc_novy("c10" if LINKY_J[ln % 100][0] == "t30" and H.sez.vyluka() else LINKY_J[ln % 100][0], BARVY_L[ln % 100]) if ln > 100 else _npc_novy("p20" if ln == 94 else ("autobus" if ln in [95, 96, 97] else ("c10" if H.sez.vyluka() else "t30")), {90: Color(0.08, 0.14, 0.4), 91: Color(0.05, 0.4, 0.3), 94: Color(0.75, 0.5, 0.08), 24: Color(0.1, 0.42, 0.16), 25: Color(0.1, 0.42, 0.16), 26: Color(0.1, 0.42, 0.16), 27: Color(0.1, 0.42, 0.16), 95: Color(0.75, 0.12, 0.1), 96: Color(0.85, 0.45, 0.05), 97: Color(0.85, 0.45, 0.05)}[ln])
	n["l90"] = ln
	n["odj_m"] = o
	n["zpo"] = 0.0
	n["tr"] = S["T"]
	n["s"] = s0
	n["v"] = 0.0 if e < 1.0 else 8.0
	n["vmax"] = 14.0 if ln == 94 else 11.5
	n["odj"] = cas_text(o)
	if s0 < S["T"]["zast"][0] + 1.0:
		n["zpos"] = S["T"]["zast"][0]
		n["ceka"] = maxf(1.0, -e)      # stoji az do odjezdu podle jizdniho radu
	var t3 = n["typ"] in ["t30", "c10"]
	if n["typ"] == "c10":
		var nd = H.mesto._lab(n["b"], "NÁHRADNÍ AUTOBUS", Vector3(1.24, 1.02, 0.2), PI * 0.5, 0.2, Color(1.0, 0.9, 0.3))
		nd.visibility_range_end = 60.0
	var cel = -4.72 if t3 else -Vozidlo.TYPY[n["typ"]]["box"][0][3] - 0.03
	for q in [[Vector3(0, 2.29 if t3 else 2.62, cel), PI, "%s  %s" % [cis(ln), S["dest"]], 0.24], [Vector3(1.225 if t3 else 1.24, 2.28 if t3 else 2.5, -1.8), PI * 0.5, "%s  %s" % [cis(ln), S["dest"]], 0.2]]:
		var l = H.mesto._lab(n["b"], q[2], q[0], q[1], q[3], Color(1.0, 0.7, 0.16))
		l.shaded = false
		n["cedule"] = n.get("cedule", []) + [l]
		l.visibility_range_end = 110.0
	npc.append(n)
	n90s.append(n)
	_npc_poloz(n, 0.0)
	if H.v_aute == null and H.hrac.global_position.distance_to(n["b"].global_position) < 150.0 and e < 0.0:
		H.zprava("Linka %s stojí na zastávce, odjezd v %s." % [cis(ln), n["odj"]], 5.0)

func n90_u_me() -> Variant:
	# autobus nebo trolejbus, ktery stoji u me a da se do nej nastoupit
	if jedu != null or H.v_aute != null:
		return null
	for n in npc:
		if not n["bus"] or n["stav"] != "" or absf(n["v"]) > 0.4:
			continue
		var o = n["b"].global_transform.affine_inverse() * H.hrac.global_position
		if absf(o.x) < 4.2 and absf(o.z) < 7.0 and absf(o.y) < 2.5:
			return n
	return null

func jm_spoje(n):
	if n.has("l90"):
		return "Linka " + cis(n["l90"])
	return "%s %s (%s)" % ["Trolejbus" if Vozidlo.DRUH[n["typ"]] == "trolejbus" else "Bus", n["b"].get_meta("evc", ""), n["jm"]]

func _nastup90():
	var n90 = n90_u_me()
	n90["ceka"] = maxf(n90.get("ceka", 0.0), 2.0)
	n90["host"] = 0.0
	jedu = {"v": null, "n90": n90, "yaw": n90["b"].global_rotation.y, "st": ""}
	H.hrac.yaw = jedu["yaw"]
	H.hrac.pit = -0.05
	hl_fronta.clear()
	if n90.has("l90"):
		H.zprava("Vezeš se linkou %s. Rozhlížej se tažením, na zastávce můžeš vystoupit." % cis(n90["l90"]), 5.0)
		hlas_rada(["gong", "n" + cis(n90["l90"])])
	else:
		H.zprava("%s: „%s“" % [n90["jm"], ["Ahoj! Pojď, svezu tě.", "Nazdar, kolego! Sedni si dopředu.", "Čau! To je dost, že jdeš."].pick_random()], 5.0)

func _ven90(s):
	var b = jedu["n90"]["b"]
	if jedu.has("sv"):
		jedu["sv"].queue_free()
	jedu = null
	var q = b.global_transform * Vector3(3.0, 0, -1.0)
	H.hrac.global_position = Vector3(q.x, H.mesto.zem(q.x, q.z) + 0.15, q.z)
	H.hrac.velocity = Vector3.ZERO
	H.zprava(s, 4.0)
	H.uloz()

# ------------------------------------------------------------ POVIDANI S KAMARADY ZA VOLANTEM
func hovor():
	if jedu != null and jedu.has("n90"):
		H.kam.menu(jedu["n90"]["jm"])

func _sedim90():
	var n = jedu["n90"]
	var b = n["b"]
	# misto na sedacce: oci sedoveho cloveka jsou asi 0,8 m nad sedakem, kamera je 1,6 m nad patou hrace
	var o = n["misto"]
	H.hrac.global_position = b.global_transform * (Vozidlo.MDL * (o + Vector3(0.05, 0.83 - 1.6, 0)))
	var y = b.global_rotation.y
	H.hrac.yaw += wrapf(y - jedu["yaw"], -PI, PI)
	jedu["yaw"] = y
	H.hrac.rotation.y = H.hrac.yaw
	H.hrac.kam.rotation.x = H.hrac.pit
	if not jedu.has("sv"):
		jedu["sv"] = OmniLight3D.new()
		jedu["sv"].omni_range = 7.0
		jedu["sv"].light_color = Color(1, 0.95, 0.85)
		jedu["sv"].light_energy = 1.3
		b.add_child(jedu["sv"])
		jedu["sv"].position = Vector3(0, 2.4, 0)
	# pristi zastavka na trase
	var T = n["tr"]
	var m = 1e9
	var x = 0.0
	var stoji = n.get("ceka", 0.0) > 0.0
	for z in T["zast"]:
		var d = fposmod(z - n["s"] - (0.0 if stoji else 3.0), T["D"])
		if stoji and absf(z - n["s"]) < 3.0:
			d = 0.0
		if d < m:
			m = d
			x = z
	if T["zast"].is_empty():
		H.hud.napis.text = "%s   %d km/h" % [jm_spoje(n), int(absf(n["v"]) * 3.6)]
		return
	var jm = zast_jm(T, x)
	var zp = "   +%d min" % int(n["zpo"]) if n.has("l90") and n["zpo"] >= 2.0 else ""
	if stoji:
		H.hud.napis.text = "%s   %s   odjezd za %d s" % [jm_spoje(n), jm, int(ceil(n["ceka"]))]
	else:
		H.hud.napis.text = "%s   příští: %s  %d m   %d km/h%s" % [jm_spoje(n), jm, int(m), int(absf(n["v"]) * 3.6), zp]
		if jm != jedu["st"] and n["v"] > 4.0:
			jedu["st"] = jm
			if H.HLZ.has(jm):
				hlas_rada(["gong", "p_" + H.hlk(jm)])

func sedim():
	if jedu == null:
		return
	if jedu.has("tram"):
		H.osada.kolejov.tram.sedim()
		return
	if jedu.has("n90"):
		_sedim90()
		return
	var v = jedu["v"]
	var a = v["auta"][jedu["j"]]
	var b = a["b"]
	var o = _oci(v, jedu["j"])
	if jedu.get("stoj", false):
		var typ = v["S"]["vozy"][jedu["j"]][0]
		var y0 = _podlaha(typ, jedu["x"])
		H.hrac.global_position = a["m"].global_transform * Vector3(jedu["x"], y0 + 0.06 + absf(sin(jedu.get("krok", 0.0) * 2.4)) * 0.03, jedu["z"])
		if jedu.get("nt", 0.0) > 0.0:      # schod z nastupiste do vozu
			jedu["nt"] -= get_physics_process_delta_time()
			H.hrac.global_position.y = lerpf(H.hrac.global_position.y, jedu["od"], clampf(jedu["nt"] / 0.45, 0.0, 1.0))
	else:
		H.hrac.global_position = a["m"].global_transform * o
	if H.zav != null and H.zav.spim:
		H.zav.lezim()
	var y = b.global_rotation.y
	H.hrac.yaw += wrapf(y - jedu["yaw"], -PI, PI)
	jedu["yaw"] = y
	H.hrac.rotation.y = H.hrac.yaw
	H.hrac.kam.rotation.x = H.hrac.pit
	if not jedu.has("sv"):
		jedu["sv"] = OmniLight3D.new()
		jedu["sv"].omni_range = 8.0
		jedu["sv"].light_color = Color(1, 0.95, 0.85)
		b.add_child(jedu["sv"])
		jedu["sv"].position = Vector3(0, 2.7, 0)
	jedu["sv"].light_energy = 1.6 * [0.0, 0.5, 1.0, tma][H.noc]
	var P = plan(v["i"])
	if v["stoji"] >= 0:
		H.hud.napis.text = "%s   odjezd %s" % [stanice[v["stoji"]]["jm"], cas_text(cas + P[4])]
	else:
		H.hud.napis.text = "Příští: %s   %s   %d km/h" % [kratce(P[2]), cas_text(cas + P[3]), int(v["v"] * 3.6)]
		# hlaseni pristi stanice; zastavky na znameni se hlasi, i kdyz se v nich nezastavi
		var t = cas_v(v)
		for z in v["zast"].slice(1):
			if z["arr"] > t:
				if jedu["st"] != z["st"] and v["v"] > 5.0:
					jedu["st"] = z["st"]
					hlas_rada(["n_12"] if z["st"] == 0 else ["gong", "vl_" + KLIC[z["st"]]] + (["znameni"] if z["zn"] else []))
				break

const KLIC = ["tovarna", "derby", "vrak", "naves", "ctvrt", "hradejcin", "tsever", "tderby", "hkam", "hsever", "kolejov"]
var hl_p = null
var hl_fronta = []
var hlaseno = []

func hlas_rada(L):
	# prehraje nekolik hlaseni za sebou
	if hl_p == null:
		hl_p = AudioStreamPlayer.new()
		add_child(hl_p)
	if hl_fronta.size() > 8:
		return
	hl_fronta.append_array(L)
	hlaseno.append_array(L)

var hl_kde: Variant = null     # nadrazi, kde se prave hlasi

func _hlas_krok():
	if hl_kde != null and jedu == null and hl_kde.distance_to(H.mesto._kde()) > 110.0:
		hl_kde = null
		hl_fronta.clear()
		if hl_p != null:
			hl_p.stop()
	if hl_p != null and not hl_p.playing and not hl_fronta.is_empty():
		var k = hl_fronta.pop_front()
		var w = load("res://sounds/nadrazi/" + k.substr(2) + ".mp3" if k.begins_with("n_") else "res://sounds/hlaseni/" + k + ".wav")
		hl_p.volume_db = 4.0 if k.begins_with("n_") else 0.0
		if w != null:
			hl_p.stream = w
			hl_p.play()

func rozhlas_rada(L, zn = "ini_start"):
	# nadrazni hlaseni: uvodni znelka, text, zaverecna znelka. Vlastni nahravka cele vety (vlastni_<casti>.wav) ma prednost
	var c = "vlastni_" + "_".join(L)
	hlas_rada([zn] + ([c] if ResourceLoader.exists("res://sounds/hlaseni/" + c + ".wav") else L) + ["ini_konec"])

# namluvena hlaseni od autora hry (sounds/nadrazi/01 az 19.mp3), uz v sobe maji znelku na zacatku i na konci
const NAHR = {0: {"R 801": "01", "R 803": "02", "Os 8141": "04", "Lo 8091": "07"}, 4: {"Os 8141": "05", "Lo 8091": "08"}, 3: {"Os 8141": "06", "Lo 8091": "09"}}
var vitani_i = 0
var vyluka_t = -999.0

func ticho():
	return hl_fronta.is_empty() and (hl_p == null or not hl_p.playing)

var vitano = -999.0

func _rozhlas(i):
	# stanicni rozhlas: prijezd, prujezd, odjezd
	var x = stanice[i]
	if jedu != null or x["u"].position.distance_to(H.mesto._kde()) > (75.0 if x["velka"] else 50.0):
		return
	hl_kde = x["u"].position
	# uvitani v hale hlavniho nadrazi, jen kdyz zrovna nic nejede
	if x["velka"] and cas_r - vitano > 300.0 and ticho():
		var o = x["u"].transform.affine_inverse() * H.hrac.global_position
		if absf(o.x) < 6.0 and o.z > 9.0 and o.z < 24.0 and H.v_aute == null and not vlaky.any(func(v): return aktivni(v).any(func(z): return z["st"] == i and absf(z["arr"] - cas_v(v) - 15.0) < 22.0)):
			vitano = cas_r
			hlas_rada(["n_18" if vitani_i % 2 == 0 else "n_16"])
			vitani_i += 1
	for v in vlaky:
		if v.get("skr_den", false):
			continue
		if v["stav"] != "":          # znicena souprava: zpozdeni a nahradni doprava
			if cas_r - vyluka_t > 150.0 and ticho():
				vyluka_t = cas_r
				hlas_rada(["n_13", "n_14"])
			continue
		var D = K[v["k"]]["DL"]
		var t = cas_v(v)
		var klic = str(v["i"])
		var stavi = false
		for z in aktivni(v):
			if z["st"] != i:
				continue
			stavi = true
			if z["arr"] - t > 8.0 and z["arr"] - t < 22.0 and z["arr"] > 0.0 and x["hl"].get(klic, -99.0) + 40.0 < cas_r:
				x["hl"][klic] = cas_r
				if NAHR.get(i, {}).has(v["cislo"]):
					hlas_rada(["n_" + NAHR[i][v["cislo"]]])
				else:
					var kl = "vs_%d_%s" % [i, v["cislo"].get_slice(" ", 1)] + ("z" if v["k"] == 2 and z["kk"] == 0 and i == 2 or v["k"] == 3 and z["kk"] == 0 and i in [7, 8] else "")
					if ResourceLoader.exists("res://sounds/hlaseni/" + kl + ".wav"):
						rozhlas_rada([kl])
				H.zprava("%s %s směr %s\npřijede na kolej %d" % [v["cislo"], v["jm"], smer_jm(v, i, z), kolej(v, z)], 6.0)
		if v["stoji"] == i:
			var P = plan(v["i"])
			if i == 3 and v["typ"] == "r" and x["hl"].get(klic + "s", -99.0) + 40.0 < cas_r and P[4] > 6.0 and P[4] < 22.0:
				x["hl"][klic + "s"] = cas_r
				hlas_rada(["n_03"])
			if P[4] < 13.0 and P[4] > 4.0 and ticho() and x["velka"] and x["hl"].get(klic + "o", -99.0) + 40.0 < cas_r:
				x["hl"][klic + "o"] = cas_r
				hlas_rada(["n_15"])
		if v["k"] >= 2 or x["nova"]:
			continue
		var d = fposmod(x["sk"][v["k"]] - v["s"], D)
		if not stavi and not v.get("skr", false) and d < 190.0 and d > 60.0 and v["v"] > 3.0 and x["hl"].get(klic, -99.0) + 40.0 < cas_r:
			x["hl"][klic] = cas_r
			hlas_rada(["n_17"])

# ------------------------------------------------------------ PREJEZDY
func prejezd_krok(p, delta):
	var zav = false
	for v in vlaky if H.zav == null else vlaky + H.zav.nakl():
		if v.get("skr", false):
			continue
		var D = K[v["k"]]["DL"]
		var s = v["s"] + v.get("pz", 0.0)
		if v["stav"] == "vrak" and v["v"] < 0.1:
			for y in psk(p, v["k"]):
				if absf(wrapf(s - y, -D * 0.5, D * 0.5)) < v["pul"] + 9.0:
					zav = true
			continue
		for y in psk(p, v["k"]):
			var d = fposmod(y - (s + v["pul"]), D)
			if v.get("zpet", false):       # pri vyluce couva
				d = fposmod(s - v["pul"] - y, D)
			if (d < maxf(120.0, v["v"] * 8.5) and (v["v"] > 0.5 or d < 14.0)) or d > D - v["pul"] * 2.0 - 7.0:
				zav = true
	if zav != p["zavreno"]:
		p["zavreno"] = zav
		if zav:
			p["cy"] = p.get("cy", 0) + 1
			p["zvon"].play()
		else:
			p["zvon"].stop()
			for z in p["zav"]:
				z["zlom"] = false
				z["ra"].visible = true
	p["zt"] = p.get("zt", 0.0) + delta if zav else 0.0
	if p["zt"] > 45.0 and p["zvon"].playing:       # kdyz na trati neco stoji, zvonek po chvili ztichne
		p["zvon"].stop()
	p["k"] = move_toward(p["k"], 0.0 if zav else 1.4, delta * 0.5)
	for z in p["zav"]:
		z["ra"].rotation.z = -p["k"]
		var bl = fmod(cas_r, 1.0) < 0.5
		z["sv"][0].emission_energy_multiplier = 5.0 if zav and bl else 0.0
		z["sv"][1].emission_energy_multiplier = 5.0 if zav and not bl else 0.0
		if z["zlom"] or p["k"] > 0.35 or z["ra"].global_position.distance_to(H.mesto._kde()) > 14.0:
			continue
		var v = H.v_aute
		if v == null or absf(v.rychlost()) < 1.0:
			continue
		var x = v.T["box"][0]
		var Ti = z["ra"].global_transform.affine_inverse()
		var a = Ti * (v.global_transform * Vector3(0, 0, -x[3]))
		var b = Ti * (v.global_transform * Vector3(0, 0, -x[0]))
		if a.z * b.z < 0.0 and (a.x + b.x) * 0.5 < 0.8 and (a.x + b.x) * 0.5 > -6.0:
			z["zlom"] = true
			z["ra"].visible = false
			H.zvuk3("naraz", z["ra"].global_position, -2.0, 1.5)
			H._castice(z["ra"].global_position - z["ra"].global_basis.x * 2.0, Color(0.85, 0.2, 0.15), 24, 6.0, Vector3(0.5, 0.08, 0.06), false)
			H.zprava("Přerazil jsi závoru! Pozor, jede vlak!", 3.0)

# ------------------------------------------------------------ DOPRAVA NPC
var doprava = true
var npc = []                  # {b, m, typ, tr, s, v, lat, stav, t, ...}
var trasy = []                # {P: body po 2 m [Vector3], zast: [s], prej: [s]}
const NPC_TYPY = ["auto", "zetax", "carosa", "lux", "lux2", "lux2000", "limo"]      # autobusy a trolejbusy jezdi jen podle jizdniho radu
var npc_t = 0.0
var npc_i = 0

func _trasy():
	var L = H.Pec.dej("trasy", _trasy_spocti)
	for i in range(L.size()):
		var T = L[i].duplicate()
		T["zast"] = T["zast"].duplicate()
		T["prej"] = T["prej"].map(func(q): return [q[0], prejezdy[q[1]]])
		var k = i - (L.size() - 12)
		if k < 0:
			trasy.append(T)
		elif k == 0:
			trasa90 = T
			trasy90[0] = T
		elif k == 1:
			trasa94 = T
		elif k == 2:
			trasaA1 = T
		elif k == 7:
			trasy90[1] = T
		else:
			trasy24.append(T)

func _trasy_spocti():
	var vse = []
	var C = []
	C.append(rovnomerne(H._okruh(0.0), 2.0))
	for k in H._okruhy_c() + [H.CT23, H.HR12]:      # i rovne pres spolecne krizovatky
		C.append(rovnomerne(H._okruh(0.0, 2.0, k), 2.0))
	var z = Array(H.mesto.P)
	for i in range(18):
		z.append(Vector2(-95, 138 - i * 4.2))
	C.append(rovnomerne(z, 2.0))
	C.append(rovnomerne(_cara_dal(), 2.0))
	var jen_tam = C.size() - 1          # odsud dal se jezdi jen jednim smerem
	for c in _cary_nove():
		C.append(rovnomerne(c, 2.0))
	var sil = C.size()          # okruh po nove silnici, jezdi se az od dne 14
	var os = _oblouky([[0, 40, 0], [-75, 40, 9], [-75, -60, 15], [110, -60, 0], [118, -56, 0], [165.6, -56, 14], [165.6, 32, 14], [113, 32, 3], [95.5, 40, 9], [2, 40, 0]])
	C.append(rovnomerne(os, 2.0))
	os.reverse()
	C.append(rovnomerne(os, 2.0))
	C.append(rovnomerne(_cara90(), 2.0, false))
	C.append(rovnomerne(_cara94(), 2.0, false))
	C.append(rovnomerne(_caraA1(), 2.0, false))
	var c24 = C.size()
	for c in _cary24():
		C.append(rovnomerne(c, 2.0, false))
	for ci in range(C.size()):
		var otev = ci >= c24 - 3       # linky 90, 94 a A1 maji zacatek a konec
		for sm in [1, -1]:
			var L = Array(C[ci])
			if ci >= jen_tam and sm < 0:
				continue
			if sm < 0:
				L.reverse()
			var n = L.size()
			var ix = func(i): return clampi(i, 0, n - 1) if otev else (i + n) % n
			for k in range(2):
				var N = []
				for i in range(n):
					N.append((L[ix.call(i - 2)] + L[ix.call(i - 1)] + L[i] + L[ix.call(i + 1)] + L[ix.call(i + 2)]) / 5.0)
				L = N
			var O = []
			for i in range(n):
				var d = (L[ix.call(i + 1)] - L[ix.call(i - 1)]).normalized()
				var o = 2.2
				if ci >= jen_tam and L[i].x < -230.0:      # na dalnici v pravem pruhu, prechod je plynuly
					o = 0.0
					for w in range(-10, 11, 2):
						o += H.kraj.pruh(L[ix.call(i + w)]) / 11.0
				var q = L[i] + Vector2(-d.y, d.x) * o
				O.append(q)
			var R = rovnomerne(O, 2.0, not otev)
			var P = PackedVector3Array()
			for q in R:
				P.append(Vector3(q.x, H.mesto.zem(q.x, q.y) + 0.02, q.y))
			var T = {"P": P, "zast": [], "prej": [], "D": P.size() * 2.0, "otev": otev, "dal": PackedByteArray()}
			for q in P:
				T["dal"].append(1 if H.kraj.na_dalnici(Vector2(q.x, q.z)) else 0)
			for x in H.zastavky:
				if otev and ci < c24 and x["jm"] in ["U Komína", "U Lomu"]:
					continue             # jen pro linku 24, nocni a ranni spoje by kvuli nim jezdily pozde
				var i = _nej3(P, x["p"])
				if x["proti"] and otev and ci == c24 + 4 and x["jm"] != "Nádraží":
					continue
				if x["proti"] and otev and ci < c24 and not (ci == c24 - 1 and x["jm"] in ["Vozovna", "Nádraží"]):
					continue             # linky s jizdnim radem stavi jen na hlavnich nastupistich
				if P[i].distance_to(x["p"]) < 6.0:
					T["zast"].append(i * 2.0)
			if ci in [sil, sil + 1]:
				T["sil"] = true
			if ci in [sil, sil + 1] or ci >= c24 and ci < c24 + 5:
				for q in H.stavby.HN:
					var i = _nej3(P, q[0])
					if P[i].distance_to(q[0]) < 6.0:
						T["zast"].append(i * 2.0)
			for x in prejezdy:
				var i = _nej3(P, Vector3(x["p"].x, 0, x["p"].y))
				if Vector2(P[i].x, P[i].z).distance_to(x["p"]) < 6.0:
					T["prej"].append([i * 2.0, prejezdy.find(x)])
			T["zast"].sort()
			vse.append(T)
	return vse

# ------------------------------------------------------------ LINKY 1-11 podle jizdniho radu
# linka: [vozy, vychozi minuta, zastavky tam, trasa tam, zastavky zpet, trasa zpet]; body [x, z, polomer]
const CT_TAM = [[95, 40.3, 9], [108.7, 27.3, 7], [104, 14, 0], [104, -56, 14], [165.6, -56, 14], [165.6, -2, 0]]
const CT_ZPET = [[165.6, -2, 0], [165.6, -56, 14], [104, -56, 14], [104, 14, 0], [108.7, 27.3, 7], [95.5, 40, 9]]
const CT_JIH = [[165.6, -2, 0], [165.6, -56, 14], [104, -56, 14], [104, 14, 0], [108.7, 27.3, 7], [96, 40, 6]]     # z Trolejbusove ctvrti k Sidlisti
const JIH_CT = [[96, 40, 6], [108.7, 27.3, 7], [104, 14, 0], [104, -56, 14], [165.6, -56, 14], [165.6, -2, 0]]
const BAR_TAM = [[-75, 204, 14], [20, 204, 6], [20, 296, 6], [2, 296, 11], [2, 352, 14], [38, 352, 14], [38, 316, 0]]
const BAR_ZPET = [[38, 330, 0], [38, 296, 14], [20, 296, 3], [20, 204, 6], [-75, 204, 12]]
const LINKY_J = {
	1: ["t30", 5, ["Nádraží", "Náves", "Sídliště", "Továrna"], ["Továrna", "Sídliště", "Náves", "Nádraží"]],
	2: ["t30", 59, ["Nádraží", "Továrna", "Činžáky", "Trolejbusová čtvrť"], ["Trolejbusová čtvrť", "Činžáky", "Továrna", "Nádraží"]],
	3: ["autobus", 95, ["Nádraží", "Náves", "Sídliště"], ["Sídliště", "Náves", "Nádraží"]],
	4: ["t30", 140, ["Továrna", "Sídliště", "Náves"], ["Náves", "Sídliště", "Továrna"]],
	5: ["t30", 28, ["Trolejbusová čtvrť", "Činžáky", "Sídliště", "Náves", "Nádraží"], ["Nádraží", "Náves", "Sídliště", "Činžáky", "Trolejbusová čtvrť"]],
	6: ["autobus", 73, ["Továrna", "Nádraží", "Vrakoviště"], ["Vrakoviště", "Derby aréna", "Offroad", "Nádraží", "Sídliště", "Továrna"]],
	7: ["t30", 118, ["Továrna", "Činžáky", "Trolejbusová čtvrť", "Nové sídliště", "Náměstí", "Jižní točna"], ["Jižní točna", "Náměstí", "Nové sídliště", "Trolejbusová čtvrť", "Činžáky", "Továrna"]],
	8: ["p20", 163, ["Trolejbusová čtvrť", "Činžáky", "Sídliště", "Náves", "Staré Město"], ["Staré Město", "Náves", "Sídliště", "Činžáky", "Trolejbusová čtvrť"]],
	9: ["autobus", 17, ["Nádraží", "Staré Město", "Baráčky"], ["Baráčky", "Staré Město", "Nádraží"]],
	10: ["century", 62, ["Trolejbusová čtvrť", "Činžáky", "Sídliště", "Náves", "Staré Město", "Baráčky"], ["Baráčky", "Staré Město", "Náves", "Sídliště", "Činžáky", "Trolejbusová čtvrť"]],
	11: ["century", 107, ["Nádraží", "Staré Město", "Baráčky", "Bohumín, náves"], ["Bohumín, náves", "Baráčky", "Staré Město", "Nádraží"]]}
const INTERVAL = 180.0       # po kolika minutach jezdi jeden smer
const BARVY_L = {1: Color(0.05, 0.4, 0.22), 2: Color(0.1, 0.45, 0.25), 3: Color(0.75, 0.62, 0.1), 4: Color(0.05, 0.4, 0.22), 5: Color(0.1, 0.45, 0.25), 6: Color(0.75, 0.62, 0.1), 7: Color(0.05, 0.4, 0.22), 8: Color(0.1, 0.42, 0.24), 9: Color(0.75, 0.62, 0.1), 10: Color(0.1, 0.42, 0.24), 11: Color(0.1, 0.42, 0.24)}

func _kruhy(W):
	# jako _oblouky, ale rohy jsou prave kruhove, presne jako vozovka
	var R = []
	for i in range(W.size()):
		var b = Vector2(W[i][0], W[i][1])
		if i == 0 or i == W.size() - 1 or W[i][2] <= 0.0:
			R.append(b)
			continue
		var u = (Vector2(W[i - 1][0], W[i - 1][1]) - b).normalized()
		var v = (Vector2(W[i + 1][0], W[i + 1][1]) - b).normalized()
		var pul = absf(u.angle_to(v)) * 0.5
		if pul > 1.5:
			R.append(b)
			continue
		var s = b + (u + v).normalized() * W[i][2] / cos(pul)
		var a = b + u * W[i][2] - s
		var uh = a.angle_to(b + v * W[i][2] - s)
		for k in range(13):
			R.append(s + a.rotated(uh * k / 12.0))
	return R

func _cary_linek():
	var NS = [[-95, 74, 0], [-95, 150, 14], [95, 150, 14]]          # od Nadrazi po Navsi k Sidlisti
	var SN = [[95, 150, 14], [-95, 150, 14], [-95, 76, 0]]
	var okr = [[-95, 40, 14], [-95, 139.6, 8], [-106, 140, 0]]
	var Pz = Array(H.mesto.P)
	Pz.reverse()
	var A6 = _kruhy([[84, 40, 0]] + okr)
	A6.append_array(Pz.filter(func(b): return b.x < -106.0 and b.y > 138.0 or b.x < -200.0 and b.y > 21.0))
	var B6 = Pz.filter(func(b): return b.x < -200.0 and b.y < 46.0 or b.x >= -200.0 and b.y < 60.0)
	B6.append_array(_kruhy([[-97, 64, 0], [-95, 74, 3], [-95, 150, 14], [95, 150, 14], [95, 40, 14], [-4, 40, 0]]))
	var bx = H.kraj.BX
	var ok = H.osada.osy[2].filter(func(b): return b.x < -8.0 and b.x > bx + 14.0)
	var kz = ok.duplicate()
	kz.reverse()
	var A11 = _kruhy([[-95, 74, 0], [-95, 150, 9], [-75, 150, 6]] + BAR_TAM.slice(0, 6) + [[38, 296, 14], [2, 296, 14], [2, 325, 6], [-6, 325, 0]])
	A11.append_array(ok)
	A11.append_array(_kruhy([[bx + 12, 327, 0], [bx, 327, 9], [bx, 376, 0]]))
	var B11 = _kruhy([[bx, 378, 0], [bx, 327, 9], [bx + 12, 327, 0]])
	B11.append_array(kz)
	B11.append_array(_kruhy([[-6, 325, 0], [2, 325, 6], [2, 352, 14], [38, 352, 14]] + BAR_ZPET.slice(1) + [[-75, 150, 6], [-95, 150, 9], [-95, 76, 0]]))
	return [
		_kruhy(NS + [[95, 40, 14], [-4, 40, 0]]), _kruhy([[8, 40, 0], [95, 40, 14]] + SN),
		_kruhy([[-95, 110, 0], [-95, 40, 14]] + CT_TAM), _kruhy(CT_ZPET + [[-95, 40, 14], [-95, 110, 0]]),
		_kruhy(NS + [[95, 74, 0]]), _kruhy([[95, 74, 0]] + SN),
		_kruhy([[8, 40, 0], [95, 40, 14], [95, 150, 14], [-14, 150, 0]]), _kruhy([[-12, 150, 0], [95, 150, 14], [95, 40, 14], [-4, 40, 0]]),
		_kruhy(CT_JIH + SN), _kruhy(NS + JIH_CT),
		A6, B6,
		_kruhy([[8, 40, 0]] + Z24.slice(0, 10) + [[154, 200, 0]]), _kruhy([[154, 200, 0], [114, 200, 14], [114, 112, 14], [170, 112, 14], [170, 48, 0], [165.6, 16, 0]] + CT_ZPET.slice(1) + [[-4, 40, 0]]),
		_kruhy(CT_JIH + [[95, 150, 14], [-75, 150, 12], [-75, 204, 14], [-14, 204, 0]]), _kruhy([[-14, 204, 0], [-75, 204, 14], [-75, 150, 12], [95, 150, 14]] + JIH_CT),
		_kruhy([[-95, 74, 0], [-95, 150, 9], [-75, 150, 6]] + BAR_TAM), _kruhy(BAR_ZPET + [[-75, 150, 6], [-95, 150, 9], [-95, 76, 0]]),
		_kruhy(CT_JIH + [[95, 150, 14], [-75, 150, 12]] + BAR_TAM), _kruhy(BAR_ZPET + [[-75, 150, 12], [95, 150, 14]] + JIH_CT),
		A11, B11]

func _linky_spocti():
	return _cary_linek().map(func(c):
		var L = Array(rovnomerne(c, 2.0, false))
		var n = L.size()
		for k in range(2):
			var N = []
			for i in range(n):
				N.append((L[maxi(i - 2, 0)] + L[maxi(i - 1, 0)] + L[i] + L[mini(i + 1, n - 1)] + L[mini(i + 2, n - 1)]) / 5.0)
			L = N
		var O = []
		for i in range(n):
			var d = (L[mini(i + 1, n - 1)] - L[maxi(i - 1, 0)]).normalized()
			O.append(L[i] + Vector2(-d.y, d.x) * 2.2)
		var P = PackedVector3Array()
		for q in rovnomerne(O, 2.0, false):
			P.append(Vector3(q.x, H.mesto.zem(q.x, q.y) + 0.02, q.y))
		var T = {"P": P, "zast": [], "prej": [], "D": P.size() * 2.0, "otev": true, "dal": PackedByteArray()}
		T["dal"].resize(P.size())
		for x in prejezdy:
			var i = _nej3(P, Vector3(x["p"].x, 0, x["p"].y))
			if Vector2(P[i].x, P[i].z).distance_to(x["p"]) < 6.0:
				T["prej"].append([i * 2.0, prejezdy.find(x)])
		return T)

var trasy_l = []             # linky 1 az 11, vzdy tam a zpet
func spoje_linky():
	if trasy_l.is_empty():
		for q in H.Pec.dej("linky", _linky_spocti):
			var T = q.duplicate()
			T["prej"] = q["prej"].map(func(x): return [x[0], prejezdy[x[1]]])
			trasy_l.append(T)
	for ln in LINKY_J:
		var Q = LINKY_J[ln]
		for sm in [0, 1]:
			var T = trasy_l[(ln - 1) * 2 + sm]
			T["zast"] = []
			var od = 0
			for jm in Q[2 + sm]:
				var kde = [1e9, 0]
				for z in H.zastavky:
					if z["jm"] != jm:
						continue
					for i in range(od, T["P"].size()):
						var m = Vector2(T["P"][i].x - z["p"].x, T["P"][i].z - z["p"].z).length()
						if m < kde[0] - 0.01:
							kde = [m, i]
				if kde[0] < 7.0:
					T["zast"].append(kde[1] * 2.0)
					od = kde[1]
			_profil(T, 6.0)
			var O = []
			for i in range(6):
				O.append(300.0 + Q[1] + (INTERVAL * 0.5 if sm == 1 else 0.0) + i * INTERVAL)
			spoje[100 + ln + sm * 100] = {"odj": O, "T": T, "dest": H.stavby.nazev(Q[2 + sm][-1].to_upper())}
	uzav_linky()

func uzav_linky():
	# pres rozkopanou ulici spoje dnes nejezdi
	for T in trasy_l:
		T.erase("zavr")
	if H.uzav == null or H.uzav.ted < 0:
		return
	var q = H.uzav.U[H.uzav.ted]
	for T in trasy_l:
		for p in T["P"]:
			var o = Vector2(p.x, p.z) - q[1]
			if absf(o.dot(q[2])) < q[3] and absf(o.dot(q[2].orthogonal())) < 6.0:
				T["zavr"] = true
				break

func je_linka(ln):
	return ln > 100

func _nej3(P, q):
	var m = 1e9
	var o = 0
	for i in range(P.size()):
		var d = Vector2(P[i].x - q.x, P[i].z - q.z).length_squared()
		if d < m:
			m = d
			o = i
	return o

func na_trase(T, s):
	var P = T["P"]
	if T.get("otev", false):
		var y = clampf(s / 2.0, 0.0, P.size() - 1.001)
		return P[int(y)].lerp(P[int(y) + 1], y - int(y))
	var x = fposmod(s, T["D"]) / 2.0
	var i = int(x)
	return P[i % P.size()].lerp(P[(i + 1) % P.size()], x - i)

func prepni_dopravu():
	doprava = not doprava
	if not doprava:
		_npc_pryc()
	popis_dopravy()
	H.uloz()

func popis_dopravy():
	H.hud.text("doprava", "DOPRAVA: " + ("ZAPNUTÁ" if doprava else "VYPNUTÁ"))

func _npc_pryc():
	for n in npc:
		n["b"].queue_free()
	npc.clear()

var kolo_m = {}

func _kolo_mista(typ):
	if not kolo_m.has(typ):
		kolo_m[typ] = H.Pec.dej("kola_" + typ, func(): return _kolo_spocti(typ))
	return kolo_m[typ]

func _kolo_spocti(typ):
		var m = load("res://models/" + typ + ".glb").instantiate()
		var R = {}
		for nm in ["Kolo_PL", "Kolo_PP", "Kolo_ZL", "Kolo_ZP"]:
			var q = m.find_child(nm, true, false)
			var x = Transform3D.IDENTITY
			while q != m:
				x = q.transform * x
				q = q.get_parent()
			R[nm] = x.origin
		m.free()
		return R

func npc_uvolni(p, d = 26.0):
	# na misto, kam se presouva vuz hrace, nesmi stat cizi auto
	for n in npc:
		if n.b.global_position.distance_to(p) < d:
			n["smaz"] = true
			n.b.queue_free()
	npc = npc.filter(func(n): return not n.has("smaz"))

func _volne_cislo():
	# zadne cislo na mape nesmi byt dvakrat; 25 je moje
	var uz = npc.filter(func(n): return is_instance_valid(n["b"])).map(func(n): return str(n["b"].get_meta("evc", "")))
	var c = 21
	while c == 25 or str(c) in uz:
		c += 1
	return c

# ------------------------------------------------------------ DVERE A LIDE U AUTOBUSU V PROVOZU
var dvere_d = {}

func _dvere_data(typ):
	if not dvere_d.has(typ):
		dvere_d[typ] = {}
		if ResourceLoader.exists("res://models/npc/" + typ + "_telo2.res"):
			var m = load("res://models/" + typ + ".glb").instantiate()
			for i in range(1, 6):
				for e in ["A", "B"]:
					var nm = "Dvere_%d%s" % [i, e]
					var q = m.find_child(nm, true, false)
					if q == null:
						continue
					var x = Transform3D.IDENTITY
					while q != m:
						x = q.transform * x
						q = q.get_parent()
					dvere_d[typ][nm] = [x, load("res://models/npc/" + typ + "_" + nm + ".res")]
			m.free()
	return dvere_d[typ]

func _dvere_postav(n):
	# az pri prvnim zastaveni u hrace: telo bez dveri a kridla na pantech (za jizdy se kresli puvodni jeden mesh)
	var t0 = n["m"].get_node_or_null("telo")
	if t0 == null:
		return
	var Q = {}
	for i in range(t0.mesh.get_surface_count()):
		var x = t0.mesh.surface_get_material(i)
		Q[x.resource_name] = t0.get_active_material(i)
	n["kridla"] = {}
	var D_ = _dvere_data(n["typ"])
	var L = [["telo2", Transform3D.IDENTITY, load("res://models/npc/" + n["typ"] + "_telo2.res")]]
	for nm in D_:
		L.append([nm, D_[nm][0], D_[nm][1]])
	for q in L:
		var mi = MeshInstance3D.new()
		mi.name = q[0]
		mi.mesh = q[2]
		mi.transform = q[1]
		mi.visible = false
		mi.visibility_range_end = 210.0
		for i in range(mi.mesh.get_surface_count()):
			var x = Q.get(mi.mesh.surface_get_material(i).resource_name)
			if x != null:
				mi.set_surface_override_material(i, x)
		n["m"].add_child(mi)
		if q[0] == "telo2":
			n["telo2"] = mi
		else:
			n["kridla"][q[0]] = mi

func _dvere_krok(n, delta):
	var cil = 1.0 if n.get("ceka", 0.0) > 1.3 and absf(n["v"]) < 0.2 and n["stav"] == "" else 0.0
	var k = n.get("dv", 0.0)
	if k == cil:
		return
	if _dvere_data(n["typ"]).is_empty():
		return
	if not n.has("telo2"):
		_dvere_postav(n)
	if not n.has("telo2"):
		return
	if n.get("dv_c", 0.0) != cil:
		n["dv_c"] = cil
		H.zvuk3("dvere", n["b"].global_position + Vector3(0, 1.5, 0), -6.0)
	k = move_toward(k, cil, delta * 1.6)
	n["dv"] = k
	n["m"].get_node("telo").visible = k <= 0.0
	n["telo2"].visible = k > 0.0
	for nm in n["kridla"]:
		var u = n["kridla"][nm]
		u.visible = k > 0.0
		u.transform = _dvere_data(n["typ"])[nm][0] * Transform3D(Basis(Vector3.UP, Vozidlo.PANT_BUS[nm][1] * smoothstep(0.0, 1.0, k)), Vector3.ZERO)

func _dvere_kde(n, nm):
	# misto na zemi pred dvermi
	var D_ = _dvere_data(n["typ"])
	var o = D_[nm][0].origin
	var e = nm.substr(0, 7) + "B"
	if D_.has(e):
		o = (o + D_[e][0].origin) * 0.5
	var p = n["b"].global_transform * (Vozidlo.MDL * Vector3(o.x, 0, o.z + 0.45 * signf(o.z)))
	p.y = H.mesto.zem(p.x, p.z)
	return p

func _lide_u_busu(n):
	# na zastavce par lidi vystoupi a nekdo z cekajicich nastoupi; vraci, jak dlouho to potrva
	var p = n["b"].global_position
	if p.distance_to(H.mesto._kde()) > 90.0 or _dvere_data(n["typ"]).is_empty() or n.get("prazdny", false):
		return 0.0
	var z: Variant = null
	for x in H.zastavky:
		if not x.get("zavr", false) and x["p"].distance_to(p) < 13.0 and (z == null or x["p"].distance_to(p) < z["p"].distance_to(p)):
			z = x
	if z == null:
		return 0.0
	var b = n["b"]
	var ven = mini(n["lidi"].size(), randi_range(1, 3))
	n["ven"] = n.get("ven", 0) + ven
	var zad = "Dvere_2A" if _dvere_data(n["typ"]).has("Dvere_2A") else "Dvere_1A"
	for i in range(ven):
		var s = n["lidi"].pop_at(randi() % n["lidi"].size())
		get_tree().create_timer(1.1 + i * 0.8).timeout.connect(func():
			if not is_instance_valid(b) or not is_instance_valid(s) or n["stav"] != "":
				return
			n["volno"].append(s.position)
			s.queue_free()
			var c = _chodec(randi() % 3)
			c.global_position = _dvere_kde(n, zad)
			var kam_ = z["p"] + Basis(Vector3.UP, randf() * TAU) * Vector3(1.6, 0, 0) + b.global_basis.z * (3.0 + i * 1.4)
			kam_.y = H.mesto.zem(kam_.x, kam_.z)
			H._projdi(c, kam_, func(): get_tree().create_timer(5.0).timeout.connect(c.queue_free)))
	# vuz hrace je u zastavky: cekajici patri jemu
	var muj = H.v_aute != null and H.v_aute.druh != "auto" and H.v_aute.global_position.distance_to(z["p"]) < 60.0
	var dov = 0
	if z["ceka"] == 3 and not muj:
		for l in z["lide"]:
			if dov >= 2 or dov >= n["volno"].size() + ven or not l.visible:
				continue
			var i = dov
			dov += 1
			get_tree().create_timer(1.4 + ven * 0.5 + i * 0.9).timeout.connect(func():
				if not is_instance_valid(b) or n["stav"] != "" or not l.visible or z["ceka"] < 3:
					return
				l.visible = false
				var c = _chodec(z["lide"].find(l))
				c.global_transform = l.global_transform
				n["nast"] = n.get("nast", 0) + 1
				H._projdi(c, _dvere_kde(n, "Dvere_1A"), func():
					c.queue_free()
					if is_instance_valid(b) and not n["volno"].is_empty():
						n["lidi"].append(Vozidlo.Lide.clovek(randi() % 8, n["volno"].pop_at(randi() % n["volno"].size()), n["m"])))
				get_tree().create_timer(15.0).timeout.connect(func():      # prijde dalsi cekajici
					if is_instance_valid(l) and z["ceka"] == 3:
						l.visible = true))
	return 1.1 + maxf(ven * 0.8, 0.3 + ven * 0.5 + dov * 0.9 + (2.2 if dov > 0 else 0.0)) + 1.6

func _chodec(i):
	var c = load("res://models/clovek_%d.glb" % (i % 3)).instantiate()
	add_child(c)
	for mi in c.find_children("*", "MeshInstance3D", true, false):
		mi.visibility_range_end = 100.0
	return c

var jm_i = 0

func _telo_ridice(jm, je_bus = true):
	var i = PRATELE.find(jm)
	if i >= 0:
		return "k%d_%s" % [i, "r" if je_bus else "a"]
	return "c%d_%s" % [[0, 2, 4, 6][absi(hash(jm)) % 4] if jm != "" else randi() % Vozidlo.Lide.CIZICH, "r" if je_bus else "a"]

func ridic_vymen(n, jm):
	n["jm"] = jm
	n["rid"].mesh = Vozidlo.Lide.telo(_telo_ridice(jm, n["bus"]))

func _npc_novy(typ, barva: Variant = null, prazdny = false):
	barva = H.nater.barva_npc(typ, barva, prazdny)
	var b = RigidBody3D.new()
	var T = Vozidlo.TYPY[typ]
	b.set_meta("typ", typ)
	b.mass = T["hmot"]
	b.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	b.freeze = true
	b.collision_layer = 4 | 2
	b.collision_mask = 1 | 4 | 8
	b.physics_material_override = PhysicsMaterial.new()
	b.physics_material_override.friction = 0.6
	for q in T["box"]:
		var cs = CollisionShape3D.new()
		cs.shape = BoxShape3D.new()
		cs.shape.size = Vector3(q[5] - q[2], q[4] - q[1], q[3] - q[0])
		cs.position = Vozidlo.MDL * Vector3((q[0] + q[3]) * 0.5, (q[1] + q[4]) * 0.5, (q[2] + q[5]) * 0.5)
		b.add_child(cs)
	var m = Node3D.new()
	m.transform = Transform3D(Vozidlo.MDL, Vector3.ZERO)
	b.add_child(m)
	var lak = StandardMaterial3D.new()
	lak.metallic = 0.2
	lak.roughness = 0.35
	lak.albedo_color = barva if barva != null else (T["lak"] if typ in ["t30", "c10"] or T.has("lak2") and barva == null and typ in H.NABIDKA["trolejbus"] else H.BARVY.pick_random())
	H.sez.lak_npc(lak)
	if H.nater.je_dp(typ, lak.albedo_color):
		lak.next_pass = H.nater.bus_mat(typ, lak.next_pass)
	var kola = []
	for nm in ["telo", "vnitrek", "Kolo_PL", "Kolo_PP", "Kolo_ZL", "Kolo_ZP"]:
		if not ResourceLoader.exists("res://models/npc/" + typ + "_" + nm + ".res"):
			continue
		var mi = MeshInstance3D.new()
		mi.name = "Sedadla" if nm == "vnitrek" else nm
		mi.mesh = load("res://models/npc/" + typ + "_" + nm + ".res")
		mi.visibility_range_end = 210.0 if nm == "telo" else (40.0 if nm == "vnitrek" else 110.0)
		if nm == "vnitrek":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.add_child(mi)
		if nm.begins_with("Kolo"):
			mi.position = _kolo_mista(typ)[nm]
			kola.append(mi)
			var cs = CollisionShape3D.new()
			cs.shape = SphereShape3D.new()
			cs.shape.radius = T["r"]
			cs.position = Vozidlo.MDL * mi.position
			b.add_child(cs)
		for i in range(mi.mesh.get_surface_count()):
			var x = mi.mesh.surface_get_material(i)
			if x.resource_name == "lak":
				if T.has("krehky"):          # rez je v texture
					lak.albedo_texture = x.albedo_texture
					lak.roughness = 0.9
				mi.set_surface_override_material(i, lak)
			elif x.resource_name == "lak2" and T.has("lak2"):
				if not npc_sv.has("lak2" + typ):
					var y = x.duplicate()
					y.albedo_color = T["lak2"]
					npc_sv["lak2" + typ] = y
				mi.set_surface_override_material(i, npc_sv["lak2" + typ])
			elif x.resource_name in ["svetlo_p", "svetlo_z"]:
				mi.set_surface_override_material(i, _sv_mat(x))
	var misto = T["oci"] + Vector3(-1.2, -0.4, 0)      # kam si sedne hrac, kdyz se veze
	# ridic: v autobusech a trolejbusech sedi kamarad, ktery ma prave sluzbu, v autech nekdo cizi
	var je_bus = Vozidlo.DRUH[typ] != "auto"
	var jm = (H.kam.ridic(jm_i) if H.kam != null else PRATELE[jm_i % PRATELE.size()]) if je_bus and not prazdny else ""
	var rid = Vozidlo.Lide.clovek(0, T["oci"], m, 70.0, _telo_ridice(jm, je_bus))
	rid.name = "Ridic"
	rid.visible = not prazdny
	var lidi = []
	var volno = []
	if Vozidlo.DRUH[typ] != "auto":      # par cestujicich na sedackach
		var M = Vozidlo.Lide.mista(typ)
		var nej = -1e9
		for sk in M:
			var P = M[sk]["p"]
			var od = randi() % 3
			for i in range(P.size()):
				if i % 4 != od % 4 and M[sk]["o"].x + P[i].x > nej:
					nej = M[sk]["o"].x + P[i].x
					misto = M[sk]["o"] + Vector3(P[i].x, 0.455, P[i].y)
			for i in range(od, P.size(), 4):
				if prazdny:
					break
				lidi.append(Vozidlo.Lide.clovek(randi() % 8, M[sk]["o"] + Vector3(P[i].x, 0.455, P[i].y), m))
			for i in range(P.size()):
				if i % 4 != od % 4:
					volno.append(M[sk]["o"] + Vector3(P[i].x, 0.455, P[i].y))
		volno.erase(misto)          # tam si sedne hrac, kdyz se veze
		if not b.has_meta("evc") and not prazdny:          # evidencni cislo jako v dopravnim podniku
			b.set_meta("evc", str(_volne_cislo()))
			var zx = -4.73 if typ in ["t30", "c10"] else -5.42
			for q in [[Vector3(0.22, 0.8, zx), PI], [Vector3(-1.24, 1.02, zx + 1.9), -PI * 0.5]]:
				var l = H.mesto._lab(b, b.get_meta("evc"), q[0], q[1], 0.17, Color.WHITE)
				l.visibility_range_end = 40.0
	jm_i += 1 if Vozidlo.DRUH[typ] != "auto" else 0
	b.position = Vector3(0, -60, 0)       # mimo mapu, nez dostane misto na silnici (jinak by v hale strcil do hrace)
	add_child(b)
	H.sez.vuz_npc(m, typ, lak)
	return {"b": b, "m": m, "lidi": lidi, "volno": volno, "prazdny": prazdny, "typ": typ, "kola": kola, "tr": null, "s": 0.0, "v": 0.0, "lat": 0.0, "lcil": 0.0, "lt": 0.0, "stav": "", "t": 0.0, "cil": 0.0, "blok": 0.0, "bus": Vozidlo.DRUH[typ] != "auto", "zpos": -999.0, "vmax": randf_range(9.5, 13.5), "pul": Vector2(T["box"][0][3], -T["box"][0][0]), "r": T["r"], "misto": misto, "jm": jm, "rid": rid}

var kand = []
var kand_t = -1.0

func _npc_misto(n, blizko):
	# najde volne misto na silnici 70 az 170 m od hrace, mimo jeho zorne pole kdyz je blizko
	var p = H.mesto._kde()
	if cas_r > kand_t:
		kand_t = cas_r + 0.5
		kand = []
		for T in trasy:
			if T.get("zavr", false) or T.get("sil", false) and not H.stavby.silnice:         # rozkopana nebo jeste nepostavena silnice
				continue
			for i in range(0, T["P"].size(), 4):
				var d = T["P"][i].distance_squared_to(p)
				if d < 170.0 * 170.0 and d > 625.0:
					kand.append([T, i * 2.0, d])
	if kand.is_empty():
		return false
	for k in range(14):
		var w = kand.pick_random()
		var T = w[0]
		var s = w[1] + randf() * 6.0
		var q = na_trase(T, s)
		if w[2] < 6400.0 and not blizko:
			continue
		var ok = true
		for m in npc:
			if m != n and m["b"].global_position.distance_to(q) < 18.0:
				ok = false
		for m in H.vozy:
			if H.vozy[m].global_position.distance_to(q) < 14.0:
				ok = false
		for x in T["prej"]:
			if absf(wrapf(s - x[0], -T["D"] * 0.5, T["D"] * 0.5)) < 14.0:
				ok = false
		if ok:
			n["tr"] = T
			n["s"] = s
			n["v"] = 8.0
			n["lat"] = 0.0
			n["lcil"] = 0.0
			n["blok"] = 0.0
			_npc_poloz(n, 0.0)
			return true
	return false

func _npc_poloz(n, delta):
	var T = n["tr"]
	var L = 1.4 if not n["bus"] else 2.8
	var a = na_trase(T, n["s"] + L)
	var b = na_trase(T, n["s"] - L)
	var d = (a - b).normalized()
	var r = Vector3(-d.z, 0, d.x).normalized()
	n["b"].global_transform = Transform3D(Basis(r, r.cross(d), -d), (a + b) * 0.5 + r * n["lat"])
	if delta > 0.0:
		for k in n["kola"]:
			k.rotate_object_local(Vector3.BACK, -n["v"] * delta / n["r"])

func _prekazky():
	var R = []
	for m in H.vozy:
		var v = H.vozy[m]
		var f = -v.global_basis.z
		var x = v.T["box"][0]
		for u in ([-1.4, 1.4] if v.druh == "auto" else [x[0], x[0] * 0.5, 0.0, x[3] * 0.5, x[3]]):
			R.append([v.global_position + f * u, null, v.linear_velocity.length(), 0.85 if v.druh == "auto" else 1.2])
		if v.cl2 != null:            # i zadni clanek kloubovych vozu
			for u in [-0.8, -2.8, -4.8, -6.6]:
				R.append([v.cl2.global_transform * Vector3(u, 0, 0), null, v.linear_velocity.length(), 1.2])
	for b in H.kopie:
		for u in [-4.0, 0.0, 4.0]:
			R.append([b.global_position + b.global_basis.z * u, b, 0.0, 1.2])
	for n in npc:
		var f = -n["b"].global_basis.z
		for u in ([-1.4, 1.4] if not n["bus"] else [-5.0, -2.5, 0.0, 2.5, 5.0]):
			R.append([n["b"].global_position + f * u, n, n["v"], 1.2 if n["bus"] else 0.85])
	if H.v_aute == null and jedu == null:
		R.append([H.hrac.global_position, null, 0.0, 0.7])
	H.uzav.prekazky(R)
	H.osada.kolejov.tram.prekazky(R)
	return R

func _npc_volno(n, R, od, do, lat, rez):
	# je pruh posunuty o lat volny mezi od a do metry od stredu auta?
	var w = (1.2 if n["bus"] else 0.85) + rez
	var u = od
	while u <= do:
		var q = na_trase(n["tr"], n["s"] + u)
		var t = na_trase(n["tr"], n["s"] + u + 1.0) - q
		q += Vector3(-t.z, 0, t.x).normalized() * lat
		for o in R:
			if typeof(o[1]) == TYPE_DICTIONARY and o[1] == n:
				continue
			var d = o[0] - q
			if absf(d.y) < 3.0 and Vector2(d.x, d.z).length() < o[3] + w:
				return false
		u += 1.5
	return true

func _jede_proti(n):
	# do protismeru se nevyjizdi, kdyz odtamtud neco jede (jinak by se oba zablokovali celem k sobe)
	var p = n["b"].global_position
	var sm = na_trase(n["tr"], n["s"] + 2.0) - na_trase(n["tr"], n["s"])
	sm = Vector3(sm.x, 0, sm.z).normalized()
	var A = npc.filter(func(m): return m != n and m["stav"] == "" and (m["v"] > 0.4 or m.get("ceka", 0.0) > 0.0 and m["ceka"] < 6.0)).map(func(m): return [m["b"].global_position, -m["b"].global_basis.z])
	for v in H.vozy.values():
		if not v.freeze and v.linear_velocity.length() > 1.0:
			A.append([v.global_position, v.linear_velocity.normalized()])
	for q in A:
		var o = q[0] - p
		var d = Vector3(o.x, 0, o.z).dot(sm)
		if d > 4.0 and d < 62.0 and absf(o.x * sm.z - o.z * sm.x) < 7.5 and q[1].dot(sm) < -0.6:
			return true
	return false

func _npc_objed(n, R):
	# vybere stranu, kudy se prekazka da objet s rezervou; kdyz to nejde, ceka dal
	var proti = _jede_proti(n)
	for l in [-3.6, -4.4, -5.2, 1.8]:
		if l < 0.0 and proti:
			continue
		if _npc_volno(n, R, n["pul"].x + 2.5, n["pul"].x + 24.0, l, 0.3):
			return l
	return 0.0

func _npc_mysli(n, R):
	# desetkrat za sekundu: jak rychle smim jet
	var T = n["tr"]
	var vm = n["vmax"] * (0.8 if H.sez.ted == 3 and not n.has("l90") else 1.0)
	var a = na_trase(T, n["s"] + 6.0) - na_trase(T, n["s"])
	var b = na_trase(T, n["s"] + 18.0) - na_trase(T, n["s"] + 12.0)
	# na dalnici se jede pres sto, pred koncem se vcas pribrzdi
	var ix = T["P"].size()
	var dal = T["dal"][int(n["s"] / 2.0) % ix] == 1 and T["dal"][mini(int((n["s"] + 34.0) / 2.0), ix - 1)] == 1
	if dal:
		vm = vm * 2.0
	vm = minf(vm, lerpf(26.0 if dal else 13.0, 5.0, clampf(absf(Vector2(a.x, a.z).angle_to(Vector2(b.x, b.z))) * 1.3, 0.0, 1.0)))
	var pred = n["pul"].x
	var stoji_kdo = false
	n["clovek"] = false
	n["couvej"] = false
	for u in [0.4, 1.5, 4.0, 7.0, 10.5, 14.5, 19.0] + ([25.0, 32.0, 40.0, 50.0, 62.0] if n["v"] > 14.0 else []):
		var q = na_trase(T, n["s"] + pred + u)
		var t = na_trase(T, n["s"] + pred + u + 1.0) - q
		q += Vector3(-t.z, 0, t.x).normalized() * (n["lat"] if u < 6.0 else n["lcil"])
		var bl = false
		for o in R:
			if typeof(o[1]) == TYPE_DICTIONARY and o[1] == n:
				continue
			var d = o[0] - q
			if absf(d.y) < 3.0 and Vector2(d.x, d.z).length() < o[3] + (1.2 if n["bus"] else 0.85) + (0.3 if n["lcil"] == 0.0 else 0.12):
				bl = true
				# vuz hrace je tesne pred nosem: uvolni mu misto a couvni
				if o[1] == null and u < 1.0 and n["blok"] < 3.5 and _npc_volno(n, R, -n["pul"].y - 5.0, -n["pul"].y - 1.0, n["lat"], 0.1):
					n["couvej"] = true
				stoji_kdo = stoji_kdo or o[2] < 0.6
		if bl:
			vm = minf(vm, sqrt(maxf(0.0, 5.0 * (u - 2.6))))
			if n["couvej"]:
				vm = -1.8
			break
	for x in T["prej"]:
		var d = fposmod(x[0] - (n["s"] + pred), T["D"]) - 10.0
		if x[1]["zavreno"] and d > -2.5 and d < 40.0 and _nezastavi(n, x[1], d):
			continue
		if x[1]["zavreno"] and d > -2.5 and d < 40.0:
			vm = minf(vm, sqrt(maxf(0.0, 5.0 * (d - 0.5))))
			stoji_kdo = false
	if n["bus"]:
		for x in T["zast"]:
			var d = fposmod(x - n["s"], T["D"]) if not T["otev"] else (x - n["s"] if x > n["s"] - 0.8 else 1e4)
			if d < 90.0 and absf(n["zpos"] - x) > 0.1:
				vm = minf(vm, sqrt(maxf(0.0, 3.5 * maxf(0.0, d - 0.3))) + 0.35)
				if d < 0.8:
					n["zpos"] = x
					n["ceka"] = 5.0
					if n.has("l90"):          # linka neodjede driv, nez ma v jizdnim radu
						n["ceka"] = maxf(4.0, T["odj"][x] - fposmod(cas - n["odj_m"], 1440.0))
					n["ceka"] = maxf(n["ceka"], _lide_u_busu(n))
	if n.get("l90", 0) == 94 and _dej_prednost(n):
		var h = 0.0
		while h < 40.0 and na_trase(T, n["s"] + h).z < H.kraj.osa(H.kraj.BX) - 17.0:
			h += 1.0
		vm = minf(vm, sqrt(maxf(0.0, 3.0 * (h - 1.0))))
	if T["otev"]:
		vm = minf(vm, sqrt(maxf(0.0, 3.5 * (T["D"] - 4.0 - n["s"]))))
	n["cil"] = vm
	n["stojici"] = stoji_kdo and vm < 3.4

var blazni = 0.05            # kolik ridicu osobnich aut to pod zavorami zkusi projet

func _nezastavi(n, p, d):
	if n["bus"]:
		return false
	var kl = p.get("cy", 0) * 10 + prejezdy.find(p)
	if not n.has("bl") or n["bl"][0] != kl:
		n["bl"] = [kl, d > 6.0 and randf() < blazni]
	return n["bl"][1]

func npc_krok(delta):
	npc_t -= delta
	var kolik = [4, 6, 8][H.kval]
	var ob = H.sez.ted
	if ob == 1:                  # leto: cesty jsou skoro plne
		kolik = [7, 11, 15][H.kval]
	if H.easy:
		kolik = 3
	if cas < 375.0 or cas > 1320.0:      # v noci a brzo rano je na silnicich malo aut
		kolik = maxi(2, kolik / 3)
	var linek = n90s.filter(func(n): return n["b"].global_position.distance_to(H.mesto._kde()) < 210.0).size()
	if doprava and npc.size() - n90s.size() < maxi(2, kolik - linek) and npc_t <= 0.0 and not H.stavi:
		npc_t = 0.6
		var pl = ob == 3 and not npc.any(func(x): return x.has("pluh"))
		var n = H.sez.pluh() if pl and npc.size() > 1 else _npc_novy(NPC_TYPY[npc_i % NPC_TYPY.size()] if npc_i < 40 else NPC_TYPY.pick_random())
		if ob == 1 and not n["bus"] and npc_i % 2 == 0:
			H.sez.kufry(n)
		npc_i += [1, 5, 3][npc_i % 3]
		if _npc_misto(n, npc.size() < 3):
			npc.append(n)
		else:
			n["b"].queue_free()
	if npc.is_empty():
		return
	var R = _prekazky()
	var ja = H.mesto._kde()
	var i = 0
	for n in npc:
		i += 1
		var b = n["b"]
		H.sez.npc_krok(n)
		var d = b.global_position.distance_to(ja)
		if n["stav"] == "havarie":
			n["t"] += delta
			if n["t"] > 14.0 and d < 40.0 and H.v_aute != null and not n.has("odtah"):
				n["odtah"] = true
				H.zprava("Odtahová služba odklidila nabourané auto z cesty.", 4.0)
			if n["t"] > 14.0 and (d > 60.0 or n.has("odtah")) or n["t"] > 70.0 or b.global_position.y < -4.0:
				b.queue_free()
				n["smaz"] = true
			continue
		if n.has("l90") and d > 210.0:       # daleko od hrace jede spoj presne podle jizdniho radu
			var e = fposmod(cas - n["odj_m"] + 720.0, 1440.0) - 720.0
			var pr = n["tr"]["prof"]
			var a = pr.bsearch(e)
			n["s"] = clampf(a * 2.0, n["tr"]["zast"][0], n["tr"]["D"] - 5.0)
			n["v"] = 8.0 if a < pr.size() - 2 else 0.0
			n["ceka"] = 0.0
			n["lat"] = 0.0
			_npc_poloz(n, 0.0)
			continue
		if (d > 210.0 or d > 60.0 and n["tr"].get("zavr", false)) and not n.has("l90"):
			_npc_misto(n, false)
			continue
		if (Engine.get_physics_frames() + i) % 6 == 0:
			_npc_mysli(n, R)
		if n.get("ceka", 0.0) > 0.0:
			n["ceka"] -= delta
			n["cil"] = 0.0
			# kamarad na me chvili pocka, kdyz stojim u jeho vozu
			if n["ceka"] < 0.6 and n["bus"] and H.v_aute == null and jedu == null and d < 9.0 and n.get("host", 0.0) < 22.0:
				n["ceka"] = 0.6
				n["host"] = n.get("host", 0.0) + delta
		n["v"] = move_toward(n["v"], n["cil"], delta * (2.4 if n["cil"] > n["v"] else 7.0))
		# stoji pred nim prekazka: zatroubi a po chvili ji objede
		if n.get("stojici", false) and n["v"] < 2.0:
			n["blok"] += delta
			if n["blok"] > 3.0 and n["blok"] - delta <= 3.0 and d < 60.0 and n.get("tro", 0) < 3:
				n["tro"] = n.get("tro", 0) + 1       # trikrat zatroubi a pak uz mlci
				H.zvuk3("klakson", b.global_position, -8.0, 1.1)
			if n["blok"] > 4.0:
				n["blok"] = 2.0
				var l = _npc_objed(n, R)
				if l != 0.0:
					n["lcil"] = l
					n["lt"] = 34.0
					n["blok"] = 0.0
		else:
			n["blok"] = maxf(0.0, n["blok"] - delta)
			if n["v"] > 5.0:
				n["tro"] = 0
		if n["lt"] > 0.0:
			n["lt"] -= maxf(0.0, n["v"]) * delta
			if n["lt"] <= 0.0:
				n["lcil"] = 0.0
		n["lat"] = move_toward(n["lat"], n["lcil"], delta * clampf(absf(n["v"]), 0.6, 3.0) * 0.8)
		if n["tr"]["otev"]:
			n["s"] = clampf(n["s"] + n["v"] * delta, 0.0, n["tr"]["D"] - 3.0)
		else:
			n["s"] = fposmod(n["s"] + n["v"] * delta, n["tr"]["D"])
		if n["v"] > 6.0:
			n["host"] = 0.0
		_npc_poloz(n, delta if d < 70.0 else 0.0)
		if d < 70.0 and H.stare.kocky(b.global_position):      # na dlazbe se kolebe
			n["m"].position.y = absf(sin(n["s"] * 2.9)) * 0.035
			n["m"].rotation.x = sin(n["s"] * 2.1) * 0.012
		elif n["m"].position.y != 0.0:
			n["m"].position.y = 0.0
			n["m"].rotation.x = 0.0
		if n["bus"] and (d < 80.0 or n.get("dv", 0.0) > 0.0):
			_dvere_krok(n, delta)
		if d < 30.0:
			_npc_kontakt(n)
	npc = npc.filter(func(n): return not n.has("smaz"))

func _body_meho(v):
	# rohy vozu hrace ve svete vcetne druheho clanku
	var L = []
	for q in _body_vozu(v.T["box"]):
		L.append(v.global_transform * q)
	if v.cl2 != null:
		var X = v.cl2.global_transform * Transform3D(Vozidlo.MDL.inverse(), Vector3.ZERO)
		for q in _body_vozu([[-6.9, 0.55, -1.2, -0.8, 2.6, 1.2]]):
			L.append(X * q)
	return L

func _npc_kontakt(n):
	var b = n["b"]
	var Ti = b.global_transform.affine_inverse()
	var x = Vozidlo.TYPY[n["typ"]]["box"][0]
	var vn = -b.global_basis.z * n["v"]
	for m in H.vozy:
		var v = H.vozy[m]
		if v.freeze or v.global_position.distance_squared_to(b.global_position) > (170.0 if v.cl2 == null else 420.0):
			continue
		var rel = (v.minv if v.minv.length() > v.linear_velocity.length() else v.linear_velocity) - vn
		if rel.length() < 1.3:
			continue
		var zas: Variant = null
		for q in _body_meho(v):
			var p = Ti * q
			if p.x > x[2] - 0.12 and p.x < x[5] + 0.12 and p.z > -x[3] - 0.12 and p.z < -x[0] + 0.12 and absf(p.y - 0.8) < 1.6:
				zas = p
		if zas == null:                # nebo naopak roh NPC uvnitr meho vozu
			var y = v.T["box"][0]
			var Tv = v.global_transform.affine_inverse()
			for q in _body_vozu(Vozidlo.TYPY[n["typ"]]["box"]):
				var p = Tv * (b.global_transform * q)
				if p.x > y[2] - 0.12 and p.x < y[5] + 0.12 and p.z > -y[3] - 0.12 and p.z < -y[0] + 0.12 and absf(p.y - 0.8) < 1.6:
					zas = q
		if zas != null:
			var k = minf(0.9, v.mass / (v.mass + b.mass) * 1.2)
			nabouraj(n, zas, rel.length(), vn * (1.0 - k) + (vn + rel) * k)
			if v.naraz_cd <= 0.0 and rel.length() > 2.0:
				var dv = rel * (b.mass / (v.mass + b.mass)) * 0.9
				v.linear_velocity -= dv
				v.minv = v.linear_velocity
				v.naraz_cd = 0.4
				# kdyz stojim nebo se sotva ploužim, muze za to to auto: jen promackne plech, motor bezi dal
				var vina = (v.linear_velocity + dv).length() < 4.0
				var mz = v.dily["motor"]["zdravi"]
				v.naraz(v.global_transform.affine_inverse() * (b.global_transform * zas), minf(dv.length(), 2.0) if vina else dv.length(), 0.6)
				v.dily["motor"]["zdravi"] = maxf(v.dily["motor"]["zdravi"], minf(mz, v.dily["motor"]["max"] * 0.4))
				v.nouze = 90.0
			return

func nabouraj(n, p, sila, rych):
	var b = n["b"]
	if n["stav"] != "havarie":
		n["stav"] = "havarie"
		n["t"] = 0.0
		b.freeze = false
	b.linear_velocity = rych
	b.angular_velocity = Vector3(0, clampf(p.x * p.z * 0.25, -1.5, 1.5), 0) * minf(1.0, sila * 0.1) + (Vector3(randf_range(-1, 1), 0, randf_range(-2, 2)) if sila > 11.0 else Vector3.ZERO)
	H.zvuk3("naraz", b.global_transform * p, clampf(-14.0 + sila * 1.8, -14.0, 2.0), randf_range(0.8, 1.1))
	if sila > 2.5:
		var x = Vozidlo.TYPY[n["typ"]]["box"][0]
		var s = Vector3(-signf(p.x) * pow(absf(p.x / x[5]), 3.0), 0, -signf(p.z) * pow(absf(p.z) / maxf(x[3], -x[0]), 5.0))
		s = s.normalized() if s.length() > 0.05 else Vector3(0, 0, 1)
		var inv = Vozidlo.MDL.inverse()
		pomackej(n["m"], inv * p, inv * s, clampf(0.7 + sila * 0.07, 0.7, 1.6), clampf(sila * 0.055, 0.08, 0.7))
	if sila > 8.0 and not n.has("kour"):
		var o = _ohen()
		o.get_child(0).queue_free()
		b.add_child(o)
		o.position = Vector3(0, 0.9, -x_predek(n))
		n["kour"] = true

func x_predek(n):
	return n["pul"].x - 0.7

# ------------------------------------------------------------ SMYCKA
var cas_r = 0.0
var hod_t = 0.0

func krok(delta, _m):
	cas_r += delta
	cas += delta
	if cas >= 1440.0:
		cas -= 1440.0
		den += 1
	osvetleni(delta)
	_navesti_krok(delta)
	for v in vlaky:
		vlak_krok(v, delta)
	for p in prejezdy:
		prejezd_krok(p, delta)
	_hlas_krok()
	_linka90()
	npc_krok(delta)
	H.osada.kolejov.krok(delta)
	H.stavby.krok(delta)
	if H.zel != null:
		H.zel.krok(delta)
		H.zel.hybej(delta)
	if H.pan != null:
		H.pan.krok(delta)
	if H.sml != null:
		H.sml.krok(delta)
	if H.kus != null:
		H.kus.krok(delta)
	if H.vyp != null:
		H.vyp.krok(delta)
		H.tvs.krok()
	if H.zav != null:
		H.zav.krok(delta)
	pomackej_krok()
	hod_t -= delta
	if hod_t <= 0.0:
		hod_t = 0.5
		for x in stanice:
			if x["p"].distance_to(H.mesto._kde()) < 110.0:
				for l in x["hod"]:
					l.text = cas_text()
			_tabule(x)
		H.hud.cas(cas_text())
		for sv in lampy_st:
			var n = [0.0, 0.5, 1.0, tma][H.noc]
			sv.light_energy = 1.8 * n
			sv.visible = n > 0.1 and sv.global_position.distance_to(H.mesto._kde()) < 60.0
		if hala_sv != null:
			var n = [0.0, 0.5, 1.0, tma][H.noc]
			hala_sv.light_energy = 2.5 * n
			hala_sv.visible = n > 0.1 and hala_sv.global_position.distance_to(H.mesto._kde()) < 90.0
		for v in vlaky:
			if v["auta"][0]["b"].global_position.distance_to(H.mesto._kde()) < 90.0:
				led_vlaku(v)
		for i in range(stanice.size()):
			var x = stanice[i]
			for c in x["lide"]:               # kdo nastoupil, toho za chvili vystrida dalsi cekajici
				c[0].visible = cas_r > c[2]
			_rozhlas(i)

func volno_dnes():
	return H.tel != null and H.tel.volno(den)

func uloz():
	return {"cas": cas, "den": den, "doprava": doprava}

func nacti(s):
	if s is Dictionary:
		cas = clampf(float(s.get("cas", cas)), 0.0, 1439.0)
		den = int(s.get("den", 1))
		doprava = bool(s.get("doprava", true))
	skok_casu()
