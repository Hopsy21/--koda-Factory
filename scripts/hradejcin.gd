extends Node3D
# HRADEJCIN: dalnice pres kopce, vzdalene mesto, muj domek, odbocka do Bohumina a krajina kolem
var H = null
var hory_m : Variant = null
const X0 = -236.0             # odkud a kam vede dalnice (jde porad na zapad, takze ji popisuje funkce x)
const X1 = -1300.0
const OSA = [[-236.0, 127.0], [-262.0, 158.0], [-310.0, 190.0], [-400.0, 215.0], [-574.0, 209.0], [-740.0, 214.0], [-902.0, 250.0], [-1112.0, 245.0], [-1300.0, 240.0]]
const BX = -574.0             # krizovatka: na sever Kamenice, na jih Bohumin
const DUM = Vector3(-1596, 0, 284)
const POSTEL = Vector3(-1592.6, 0.06, 283.0)
const LEDNICE = Vector3(-1601.0, 0.06, 286.0)
const GAUC = Vector3(-1599.6, 0.06, 281.6)
const SPRCHA = Vector3(-1592.8, 0.06, 287.0)
const DVERE = Vector3(-1596.6, 0, 279.5)
var zc = PackedFloat32Array()
var cs_ = PackedFloat32Array()
var sum: Variant = null
var u: Variant = null

# ------------------------------------------------------------ DALNICE: osa, vyska, sirka
func priprav():
	var n = OSA.size()
	var sm = []
	for i in range(n):
		var a = OSA[maxi(i - 1, 0)]
		var b = OSA[mini(i + 1, n - 1)]
		sm.append((b[1] - a[1]) / (b[0] - a[0]))
	sm[n - 1] = 0.0
	var j = 0
	for k in range(int(X0 - X1) + 1):
		var x = X0 - k
		while j < n - 2 and x < OSA[j + 1][0]:
			j += 1
		var h = OSA[j + 1][0] - OSA[j][0]
		var t = (x - OSA[j][0]) / h
		var t2 = t * t
		var t3 = t2 * t
		zc.append((2 * t3 - 3 * t2 + 1) * OSA[j][1] + (t3 - 2 * t2 + t) * h * sm[j] + (-2 * t3 + 3 * t2) * OSA[j + 1][1] + (t3 - t2) * h * sm[j + 1])
	for k in range(zc.size()):
		var d = (zc[mini(k + 1, zc.size() - 1)] - zc[maxi(k - 1, 0)]) * (0.5 if k > 0 and k < zc.size() - 1 else 1.0)
		cs_.append(1.0 / sqrt(1.0 + d * d))
	sum = FastNoiseLite.new()
	sum.seed = 12
	sum.frequency = 0.011
	sum.fractal_octaves = 2

func osa(x):
	var k = clampf(X0 - x, 0.0, zc.size() - 1.001)
	var i = int(k)
	return lerpf(zc[i], zc[i + 1], k - i)

func sirka(x):
	# polovina sirky vozovky: na koncich obycejna silnice, uprostred ctyri pruhy
	return lerpf(4.5, 8.4, minf(smoothstep(-275.0, -315.0, x), smoothstep(-1248.0, -1164.0, x)))

func hrb(x):
	var t = clampf((-330.0 - x) / 976.0, 0.0, 1.0)
	return 5.6 * pow(sin(PI * t * 4.0), 2.0)

func od_dalnice(x, z):
	if x > X0 + 4.0 or x < X1 - 4.0:
		return 1e4
	var c = clampf(x, X1, X0)
	return absf(z - osa(c)) * cs_[int(X0 - c)]

func na_dalnici(q):
	return q.x < -318.0 and q.x > -1158.0 and od_dalnice(q.x, q.y) < 9.0

func pruh(q):
	# jak daleko od osy se jezdi vpravo
	return 2.2 if od_dalnice(q.x, q.y) > 1.5 else lerpf(2.2, 6.1, (sirka(q.x) - 4.5) / 3.9)

func zem(x, z):
	if x > X0 or x < X1 - 4.0:
		return hora(x, z)
	var d = od_dalnice(x, z)
	var w = sirka(x) + 1.3
	var h = hrb(x)
	if d < w:
		return h
	return maxf(hora(x, z), h - (d - w) / 2.2)

const OBL = [[Rect2(-1283, 130, 973, 290), 17.0, 8.0], [Rect2(-1860, -318, 1510, 420), 34.0, 16.0], [Rect2(-440, 228, 625, 190), 12.0, 10.0], [Rect2(-1860, 440, 2070, 112), 26.0, 16.0], [Rect2(-1752, 126, 84, 296), 14.0, 12.0], [Rect2(-1866, 60, 92, 430), 30.0, 14.0]]

func hora(x, z):
	# zelene kopce mimo silnice, trat a domy
	var q = Vector2(x, z)
	var A = 0.0
	for o in OBL:
		if o[0].has_point(q):
			var p = o[0].position
			var e = o[0].end
			var kr = minf(minf(q.x - p.x, e.x - q.x), minf(q.y - p.y, e.y - q.y))
			A = maxf(A, o[1] * smoothstep(0.0, 26.0, kr))
	if A <= 0.0:
		return 0.0
	A *= smoothstep(18.0, 50.0, H.vlaky.od_trati(x, z))
	A *= smoothstep(26.0, 64.0, od_dalnice(x, z))
	A *= smoothstep(26.0, 55.0, absf(x - BX) - 12.0)
	if x < -1260.0:
		A *= smoothstep(30.0, 60.0, _od_rect(q, Rect2(-1675, 124, 390, 220)))
	if x > -360.0:
		A *= smoothstep(12.0, 45.0, _od_rect(q, Rect2(-360, -100, 420, 250))) * smoothstep(10.0, 40.0, _od_rect(q, Rect2(-250, 100, 440, 130)))
	if A > 0.0:
		A *= H.osada.rovina(x, z)
	return A * clampf(sum.get_noise_2d(x, z) * 1.5 + 0.5, 0.0, 1.0)

func _od_rect(q, r):
	return Vector2(maxf(maxf(r.position.x - q.x, q.x - r.end.x), 0.0), maxf(maxf(r.position.y - q.y, q.y - r.end.y), 0.0)).length()

func volno_na_strom(x, z):
	return not H.osada.zabrano(x, z) and od_dalnice(x, z) > 15.0 and (absf(x - BX) > 34.0 or z < 124.0 or z > 424.0) and _od_rect(Vector2(x, z), Rect2(-1675, 128, 390, 216)) > 4.0 and _od_rect(Vector2(x, z), Rect2(-1150, 400, 100, 60)) > 0.0

# ------------------------------------------------------------ STAVBA
func _kra(st, V, m, dvoj = false):
	var mi = MeshInstance3D.new()
	mi.mesh = st if st is Mesh else st.commit()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	if V != null:
		var s = ConcavePolygonShape3D.new()
		s.backface_collision = true
		s.set_faces(V)
		var c = CollisionShape3D.new()
		c.shape = s
		H.pevne.add_child(c)
	return mi

func _pruh(o1, o2, dy, m, xa, xb, srazka = false, cara = 0, krok = 4.0):
	# pas podel dalnice; o1, o2 jsou funkce x -> odsazeni
	pec_n += 1
	var pc = H.Pec.dej("d%d" % pec_n, func(): return _pruh_mesh(o1, o2, dy, xa, xb, srazka, cara, krok))
	var mm = m.duplicate()
	mm.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _kra(pc[0], pc[1], mm)

var pec_n = 0
func _pruh_mesh(o1, o2, dy, xa, xb, srazka, cara, krok):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var V = PackedVector3Array()
	var n = int((xa - xb) / krok)
	var d = 5 if srazka else 1
	var P = []
	for i in range(n + 1):
		var x = xa - (xa - xb) * i / n
		var t = Vector2(-1.0, (osa(maxf(x - 1.0, X1)) - osa(minf(x + 1.0, X0))) * 0.5).normalized()
		var r = Vector2(-t.y, t.x)
		var R = []
		for k in range(d + 1):
			var q = Vector2(x, osa(x)) + r * lerpf(o1.call(x), o2.call(x), float(k) / d)
			R.append(Vector3(q.x, _vys(x, q) + dy, q.y))
		P.append(R)
	for i in range(n):
		if cara > 0 and i % cara >= cara / 2:
			continue
		for k in range(d):
			var T = [P[i][k], P[i + 1][k], P[i][k + 1], P[i + 1][k], P[i + 1][k + 1], P[i][k + 1]]
			if (T[1] - T[0]).cross(T[2] - T[0]).y > 0.0:
				T = [T[0], T[2], T[1], T[3], T[5], T[4]]
			var nn = -(T[1] - T[0]).cross(T[2] - T[0]).normalized()
			for v in T:
				st.set_normal(nn)
				st.add_vertex(v)
				if srazka:
					V.append(v)
	return [st.commit(), V if srazka else null]

func _vys(_x, q):
	return zem(q.x, q.y)

func _dalnice():
	var asf = H._mat("zem_asfalt", 0.25)
	var be = H._mat("zem_beton", 0.3)
	var tr = H._mat("zem_trava", 0.22)
	var bi = H._barva(Color(0.92, 0.92, 0.9))
	H._roviny([Vector2(-247, 118.5), Vector2(-222, 124), Vector2(-206, 135), Vector2(-206, 145), Vector2(-226, 148), Vector2(-250, 142)], -0.011, asf)
	for q in [[X0, -442.0], [-442.0, -860.0], [-860.0, X1]]:
		_pruh(func(x): return -sirka(x), func(x): return sirka(x), 0.01, asf, q[0], q[1], true, 0, 3.0)
	# nasep
	for s in [-1.0, 1.0]:
		for q in [[-322.0, -563.0], [-585.0, -902.0], [-902.0, -1220.0]]:
			_pruh(func(x): return s * (sirka(x) - 0.1), func(x): return s * (sirka(x) + 1.6 + 2.25 * hrb(x)), -0.012, tr, q[0], q[1], true, 0, 3.0)
	for s in [-1.0, 1.0]:
		_pruh(func(x): return s * (sirka(x) - 0.45), func(x): return s * (sirka(x) - 0.3), 0.03, bi, -262.0, -561.0)
		_pruh(func(x): return s * (sirka(x) - 0.45), func(x): return s * (sirka(x) - 0.3), 0.03, bi, -587.0, -1283.0)
		_pruh(func(x): return s * 4.3, func(x): return s * 4.45, 0.03, bi, -318.0, -1158.0, false, 4)
		_pruh(func(x): return s * 0.55, func(x): return s * 0.7, 0.03, bi, -305.0, -561.0)
		_pruh(func(x): return s * 0.55, func(x): return s * 0.7, 0.03, bi, -587.0, -1185.0)
	_pruh(func(_x): return -0.07, func(_x): return 0.07, 0.03, bi, -250.0, -300.0, false, 2)
	_pruh(func(_x): return -0.07, func(_x): return 0.07, 0.03, bi, -1195.0, -1287.0, false, 2)
	# svodidla: stredni a na naspech krajni
	var S = []
	for q in [[0.0, -306.0, -559.0], [0.0, -589.0, -1183.0], [1.0, -340.0, -557.0], [-1.0, -340.0, -557.0], [-1.0, -591.0, -1195.0], [1.0, -591.0, -1195.0]]:
		var x = q[1]
		while x - 4.0 > q[2]:
			var a = _bod(x, q[0])
			var b = _bod(x - 4.0, q[0])
			var d = b - a
			var bas = Basis.looking_at(d.normalized(), Vector3.UP)
			S.append(Transform3D(bas * Basis.from_scale(Vector3(1, 1, d.length() / 4.0)), (a + b) * 0.5))
			var c = CollisionShape3D.new()
			c.shape = BoxShape3D.new()
			c.shape.size = Vector3(0.2, 1.0, d.length())
			c.transform = Transform3D(bas, (a + b) * 0.5 + Vector3(0, 0.5, 0))
			H.pevne.add_child(c)
			x -= 4.0
	for k in [[Vector3(0.09, 0.32, 4.02), 0.68], [Vector3(0.12, 0.75, 0.12), 0.35]]:
		_multi(S, k[0], Vector3(0, k[1], 0), H._barva(Color(0.62, 0.65, 0.67)), 260.0)
	# velke modre cedule
	for q in [[-290.0, 1.0, "HRADĚJČÍN  ↑\nBohumín, Kamenice 1. výjezd"], [-484.0, 1.0, "BOHUMÍN ↰  KAMENICE ↱\nHRADĚJČÍN  ↑"], [-1028.0, 1.0, "HRADĚJČÍN\ncentrum, nádraží  ↑"], [-1216.0, -1.0, "TĚSTO  ↑\nBohumín, Kamenice 1. výjezd"], [-672.0, -1.0, "BOHUMÍN ↱  KAMENICE ↰\nTĚSTO  ↑"], [-330.0, -1.0, "TĚSTO\nVrakoviště ↰   centrum ↱"]]:
		_portal(q[0], q[1], q[2])
	_multi_hrana()

func _bod(x, s):
	# misto pro svodidlo ve vysce vozovky
	var z = osa(x) + s * (sirka(x) + 0.75) / cs_[int(X0 - x)]
	return Vector3(x, zem(x, z) - 0.02, z)

func _multi(S, v, o, m, dal):
	var C = {}
	for t in S:
		var k = Vector2i(int(t.origin.x / 140.0), int(t.origin.z / 140.0))
		if not C.has(k):
			C[k] = []
		C[k].append(t)
	for k in C:
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = BoxMesh.new()
		mm.mesh.size = v
		mm.instance_count = C[k].size()
		for i in range(C[k].size()):
			mm.set_instance_transform(i, C[k][i] * Transform3D(Basis.IDENTITY, o))
		var mi = MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = m
		mi.visibility_range_end = dal
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)

func _multi_hrana():
	# smerove sloupky na koncich, kde nejsou svodidla
	var S = []
	for r in [[-250.0, -334.0], [-1204.0, -1271.0]]:
		var x = r[0]
		while x > r[1]:
			for s in [-1.0, 1.0]:
				S.append(Transform3D(Basis.IDENTITY, _bod(x, s)))
			x -= 12.0
	_multi(S, Vector3(0.12, 0.95, 0.12), Vector3(0, 0.47, 0), H._barva(Color(0.95, 0.95, 0.93)), 130.0)

func _portal(x, s, t):
	# s = 1: ctou ho ridici jedouci na zapad
	var a = _bod(x, 1.0)
	var b = _bod(x, -1.0)
	var c = Vector3(x, minf(a.y, b.y), osa(x))
	var uh = Node3D.new()
	var d = (a - b)
	d.y = 0.0
	d = d.normalized()
	uh.transform = Transform3D(Basis(d, Vector3.UP, d.cross(Vector3.UP)), c)
	add_child(uh)
	var L = sirka(x) + 1.7
	var kov = H._barva(Color(0.4, 0.44, 0.47))
	for q in [-L, L]:
		H.vlaky._kv(uh, Vector3(q, 3.4, 0), Vector3(0.28, 6.8, 0.28), kov, true)
	H.vlaky._kv(uh, Vector3(0, 6.6, 0), Vector3(L * 2.0, 0.3, 0.3), kov, false)
	# prave pruhy ve smeru jizdy
	var f = uh.basis.z.x                   # kam kouka +z ceduloveho uzlu
	var ry = 0.0 if f * s > 0.0 else PI
	var px = (L * 0.5) * (1.0 if (uh.basis.x.z < 0.0) == (s > 0.0) else -1.0)
	H.vlaky._kv(uh, Vector3(px, 6.7, 0), Vector3(minf(7.6, L), 2.0, 0.14), H._barva(Color(0.05, 0.2, 0.5)), false)
	var l = H.mesto._lab(uh, t, Vector3(px, 6.7, 0.24 if ry == 0.0 else -0.24), ry, 0.6, Color.WHITE)
	l.pixel_size = minf(0.6 / 48.0, minf(7.2, L - 0.4) / ThemeDB.fallback_font.get_string_size(t.split("\n")[0 if t.split("\n")[0].length() > t.split("\n")[1].length() else 1], HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
	l.visibility_range_end = 150.0

func _kopce():
	var tr = H._mat("zem_trava", 0.22)
	var pc = H.Pec.dej("kopce", _kopce_spocti)
	for q in pc[0]:
		_kra(q[0], q[1], tr)
	# hory na obzoru (za okrajem mapy)
	hory_m = StandardMaterial3D.new()
	hory_m.vertex_color_use_as_albedo = true
	hory_m.roughness = 1.0
	hory_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_kra(pc[1], null, hory_m)
	H.mnoho("strom", pc[2], 260.0, false)

func _kopce_spocti():
	var kusy = []
	for o in OBL:
		var r = o[0]
		var kr = o[2]
		var nx = int(r.size.x / kr)
		var nz = int(r.size.y / kr)
		var Y = []
		for j in range(nz + 1):
			for i in range(nx + 1):
				var x = r.position.x + i * kr
				var z = r.position.y + j * kr
				Y.append(hora(x, z))
		# po dilech, aby se kreslilo jen to, co je videt
		var D = int(ceil(130.0 / kr))
		for j0 in range(0, nz, D):
			for i0 in range(0, nx, D):
				var st = SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				var V = PackedVector3Array()
				for j in range(j0, mini(j0 + D, nz)):
					for i in range(i0, mini(i0 + D, nx)):
						var h = []
						for q in [[i, j], [i + 1, j], [i, j + 1], [i + 1, j + 1]]:
							h.append(Vector3(r.position.x + q[0] * kr, Y[q[1] * (nx + 1) + q[0]] , r.position.y + q[1] * kr))
						if maxf(maxf(h[0].y, h[1].y), maxf(h[2].y, h[3].y)) < 0.05:
							continue
						for k in range(4):
							h[k].y = h[k].y if h[k].y > 0.02 else -0.12
						for k in [0, 1, 2, 1, 3, 2]:
							V.append(h[k])
							var qi = [[i, j], [i + 1, j], [i, j + 1], [i + 1, j + 1]][k]
							var a = Y[qi[1] * (nx + 1) + maxi(qi[0] - 1, 0)] - Y[qi[1] * (nx + 1) + mini(qi[0] + 1, nx)]
							var b = Y[maxi(qi[1] - 1, 0) * (nx + 1) + qi[0]] - Y[mini(qi[1] + 1, nz) * (nx + 1) + qi[0]]
							st.set_normal(Vector3(a, 2.0 * kr, b).normalized())
							st.add_vertex(h[k])
				if V.is_empty():
					continue
				kusy.append([st.commit(), V])
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var okr = []
	var W = Rect2(-1870, -330, 2200, 890)
	var n = 190
	for i in range(n):
		var f = float(i) / n * 2.0 * (W.size.x + W.size.y)
		var p = Vector2.ZERO
		if f < W.size.x:
			p = Vector2(W.position.x + f, W.position.y)
		elif f < W.size.x + W.size.y:
			p = Vector2(W.end.x, W.position.y + f - W.size.x)
		elif f < 2 * W.size.x + W.size.y:
			p = Vector2(W.end.x - (f - W.size.x - W.size.y), W.end.y)
		else:
			p = Vector2(W.position.x, W.end.y - (f - 2 * W.size.x - W.size.y))
		var ven = (p - p.clamp(W.position + Vector2(300, 300), W.end - Vector2(300, 300))).normalized()
		var R = []
		for k in range(5):
			var h = [-0.3, 9.0, 34.0, 62.0, 40.0][k] * (0.75 + 0.9 * absf(sum.get_noise_2d(i * 9.0, k * 31.0)) * 2.0 if k > 0 else 1.0)
			var q = p + ven * [6.0, 40.0, 100.0, 170.0, 250.0][k]
			R.append(Vector3(q.x, h, q.y))
		okr.append(R)
	for i in range(n):
		var j = (i + 1) % n
		for k in range(4):
			for v in [okr[i][k], okr[j][k], okr[i][k + 1], okr[j][k], okr[j][k + 1], okr[i][k + 1]]:
				st.set_color(Color(0.2, 0.33, 0.13).lerp(Color(0.1, 0.2, 0.12), clampf(v.y / 60.0, 0.0, 1.0)))
				st.add_vertex(v)
	st.generate_normals()
	var hory = st.commit()
	# lesy na kopcich
	var G = RandomNumberGenerator.new()
	G.seed = 5
	var T = []
	for o in OBL:
		for i in range(int(o[0].size.x * o[0].size.y / 900.0)):
			var x = G.randf_range(o[0].position.x, o[0].end.x)
			var z = G.randf_range(o[0].position.y, o[0].end.y)
			if sum.get_noise_2d(x * 0.8 + 900.0, z * 0.8) < -0.02:
				continue
			var y = hora(x, z)
			if y < 0.6 or H.osada.zabrano(x, z):
				continue
			var t = H._tr(x, z, G.randf() * TAU, G.randf_range(0.8, 1.7))
			t.origin.y = y - 0.25
			T.append(t)
	return [kusy, hory, T]

func _bohumin():
	var asf = H._mat("zem_asfalt", 0.25)
	var bi = H._barva(Color(0.92, 0.92, 0.9))
	var be = H._mat("zem_beton", 0.3)
	var z0 = osa(BX) + 6.0
	H._plocha(BX - 4.4, z0, BX + 4.4, 404, -0.004, asf)
	H._roviny([Vector2(BX - 13, z0 + 0.6), Vector2(BX + 13, z0 + 0.6), Vector2(BX + 4.4, z0 + 12), Vector2(BX - 4.4, z0 + 12)], -0.003, asf)
	H._plocha(BX - 24, 400, BX + 26, 415, -0.002, asf)
	for s in [-4.1, 3.95]:
		H._plocha(BX + s, z0 + 13, BX + s + 0.15, 400, 0.012, bi)
	for i in range(int((396 - z0) / 6.0)):
		H._plocha(BX - 0.07, z0 + 8 + i * 6, BX + 0.07, z0 + 11 + i * 6, 0.012, bi)
	for q in [["d_rodinny", BX - 19, 300, 0.0], ["d_vila", BX + 17, 312, PI], ["d_rodinny", BX + 18, 342, PI], ["d_vila", BX - 20, 345, 0.0], ["d_rodinny", BX - 19, 376, 0.0], ["d_rodinny", BX + 18, 374, PI]]:
		H._dum(q[0], q[1], q[2], q[3])
	u = Node3D.new()
	add_child(u)
	# kaplicka na navsi
	var c = Vector3(BX - 16, 0, 262)
	var bl = Color(0.95, 0.93, 0.86)
	_k(c + Vector3(0, 2.2, 0), Vector3(5, 4.4, 7), bl, true)
	for s in [-1.0, 1.0]:
		var r = _k(c + Vector3(s * 1.45, 5.35, 0), Vector3(3.6, 0.16, 7.6), Color(0.55, 0.22, 0.14))
		r.rotation = Vector3(0, 0, -s * 0.72)
	_k(c + Vector3(0, 4.6, -2.6), Vector3(2.2, 9.2, 2.2), bl, true)
	for k in range(4):
		_k(c + Vector3(0, 9.5 + k * 0.7, -2.6), Vector3(2.3 - k * 0.6, 0.7, 2.3 - k * 0.6), Color(0.3, 0.45, 0.38))
	_k(c + Vector3(2.5, 1.3, 1.4), Vector3(0.12, 2.6, 1.3), Color(0.36, 0.22, 0.12))
	H.vlaky._sluc(u)
	H.mnoho("lampa", [H._tr(BX + 5.6, 290, PI), H._tr(BX + 5.6, 330, PI), H._tr(BX + 5.6, 370, PI)], 170.0)

func _kamenice():
	# silnice od dalnice k nadrazi, tocna linky 94 a par domku
	var asf = H._mat("zem_asfalt", 0.25)
	var bi = H._barva(Color(0.92, 0.92, 0.9))
	var z0 = osa(BX) - 6.0
	H._plocha(BX - 4.4, 140, BX + 4.4, z0, -0.004, asf)
	H._roviny([Vector2(BX - 4.4, z0 - 12), Vector2(BX + 4.4, z0 - 12), Vector2(BX + 13, z0 - 0.6), Vector2(BX - 13, z0 - 0.6)], -0.003, asf)
	H._plocha(BX - 26, 128, BX + 26, 143, -0.002, asf)
	for s in [-4.1, 3.95]:
		H._plocha(BX + s, 143, BX + s + 0.15, z0 - 13, 0.012, bi)
	for i in range(int((z0 - 156) / 6.0)):
		H._plocha(BX - 0.07, 146 + i * 6, BX + 0.07, 149 + i * 6, 0.012, bi)
	for q in [["d_vila", BX - 20, 162, 0.0], ["d_rodinny", BX + 19, 160, PI], ["d_rodinny", BX - 19, 184, 0.0], ["d_vila", BX + 19, 184, PI]]:
		H._dum(q[0], q[1], q[2], q[3])
	H.mnoho("lampa", [H._tr(BX + 5.6, 152, PI), H._tr(BX + 5.6, 176, PI), H._tr(BX - 21, 144.5, PI * 0.5), H._tr(BX + 22, 144.5, PI * 0.5)], 170.0)

func _znacka(p, ry, jm, konec):
	# zacatek obce, nebo skrtnuty nazev na konci obce
	var z = Node3D.new()
	z.transform = Transform3D(Basis(Vector3.UP, ry), p)
	add_child(z)
	var L = 0.9 + jm.length() * 0.15
	for x in [-L * 0.36, L * 0.36]:
		H.vlaky._kv(z, Vector3(x, 1.25, -0.05), Vector3(0.08, 2.5, 0.08), H._barva(Color(0.6, 0.62, 0.64)), true)
	H.vlaky._kv(z, Vector3(0, 2.1, 0), Vector3(L, 0.62, 0.05), H._barva(Color(0.05, 0.05, 0.06)), false)
	H.vlaky._kv(z, Vector3(0, 2.1, 0.01), Vector3(L - 0.07, 0.55, 0.05), H._barva(Color(0.97, 0.97, 0.95)), false)
	var l = H.mesto._lab(z, jm, Vector3(0, 2.1, 0.045), 0.0, 0.3, Color(0.03, 0.03, 0.04))
	l.visibility_range_end = 110.0
	if konec:
		var k = H.vlaky._kv(z, Vector3(0, 2.1, 0.06), Vector3(sqrt((L - 0.1) * (L - 0.1) + 0.25), 0.075, 0.012), H._barva(Color(0.85, 0.05, 0.05)), false)
		k.rotation.z = atan2(0.5, L - 0.1)
	znacky.append([jm, konec, p])

var znacky = []

func _obce():
	# u kazde obce znacka na zacatku a skrtnuta na konci, vzdy vpravo ve smeru jizdy
	for q in [[-272.0, 1.0, "TĚSTO", true], [-262.0, -1.0, "TĚSTO", false], [-1272.0, 1.0, "HRADĚJČÍN", false], [-1262.0, -1.0, "HRADĚJČÍN", true]]:
		# 1 = jede se na zapad, vpravo je sever
		var zz = osa(q[0]) - q[1] * (sirka(q[0]) + 1.7) / cs_[int(X0 - q[0])]
		_znacka(Vector3(q[0], zem(q[0], zz), zz), PI * 0.5 if q[1] > 0.0 else -PI * 0.5, q[2], q[3])
	for q in [["BOHUMÍN nad Ještědem", 252.0, 1.0], ["KAMENICE", 193.0, -1.0]]:
		_znacka(Vector3(BX - 6.0 * q[2] - 1.0 * q[2], 0, q[1]), PI if q[2] > 0.0 else 0.0, q[0], false)
		_znacka(Vector3(BX + 7.0 * q[2], 0, q[1] + 5.0 * q[2]), 0.0 if q[2] > 0.0 else PI, q[0], true)

func _k(p, v, c, pev = false, rx = 0.0):
	return H.vlaky._kv(u, p, v, c if c is Material else H._barva(c), pev, rx)

func _mesto():
	# sidliste (zapadni okruh), centrum s namestim (vychodni) a nova ctvrt s domky
	for q in [[-1532, 186], [-1500, 186], [-1468, 186], [-1532, 286], [-1500, 286], [-1468, 286]]:
		H._dum("d_panelak_a" if (q[0] + q[1]) % 3 != 0 else "d_panelak_b", q[0], q[1], 0.0)
	for q in [["d_panelak_b", -1534, 236, 0.0], ["d_panelak_b", -1468, 236, 0.0], ["d_cinzak", -1410, 216, 0.0], ["d_cinzak", -1410, 262, 0.0], ["d_cinzak", -1320, 214, PI], ["d_cinzak", -1320, 268, PI]]:
		H._dum(q[0], q[1], q[2], q[3])
	for q in [["d_vila", -1628, 283, -PI * 0.5], ["d_rodinny", -1660, 283, -PI * 0.5], ["d_rodinny", -1596, 240, PI * 0.5], ["d_vila", -1628, 239, PI * 0.5], ["d_rodinny", -1660, 240, PI * 0.5]]:
		H._dum(q[0], q[1], q[2], q[3])
	var asf = H._mat("zem_asfalt", 0.25)
	var be = H._mat("zem_beton", 0.2)
	H._plocha(-1674, 258.6, -1560, 265.4, -0.017, asf)
	H._roviny([Vector2(-1565.5, 252), Vector2(-1560, 252), Vector2(-1560, 272), Vector2(-1565.5, 272), Vector2(-1571, 265.4), Vector2(-1571, 258.6)], -0.0165, asf)
	for z in [[256.8, 258.6], [265.4, 267.2]]:
		H._plocha(-1674, z[0], -1571, z[1], -0.004, be)
	# napojeni dalnice na vychodni ulici
	H._roviny([Vector2(-1301, 226), Vector2(-1292, 235.4), Vector2(-1292, 244.6), Vector2(-1301, 254)], -0.0125, asf)
	# namesti
	H._plocha(-1396, 206, -1332, 268, -0.016, H._mat("zem_kocky", 0.5, Color(1.0, 0.93, 0.84)))
	u = Node3D.new()
	add_child(u)
	var su = H.stare.u
	H.stare.u = u
	var F = [Color(0.86, 0.7, 0.5), Color(0.72, 0.8, 0.86), Color(0.93, 0.86, 0.66), Color(0.82, 0.55, 0.45), Color(0.7, 0.82, 0.68), Color(0.93, 0.9, 0.82), Color(0.88, 0.7, 0.72)]
	for i in range(11):
		var x = -1413.0 + i * 9.6
		H.stare._dum(x, 176.0, 9.2, 9.0, [9.6, 7.6, 9.6, 12.6][(i * 3) % 4], F[(i * 3) % 7], 1.0, i)
		H.stare._dum(x, 304.0, 9.2, 9.0, [7.6, 12.6, 9.6, 9.6][(i * 5) % 4], F[(i * 5 + 2) % 7], -1.0, i + 1)
	H.stare._radnice(Vector3(-1364, 0, 279))
	H.stare.u = su
	H.vlaky._sluc(u)
	u = Node3D.new()
	add_child(u)
	var kam = Color(0.64, 0.61, 0.56)
	for i in range(8):
		var a = TAU * i / 8.0
		H.mesto.kvadr(Vector3(-1364 + cos(a) * 4.4, 0.4, 236 + sin(a) * 4.4), Vector3(0.45, 0.8, 3.75), H._barva(kam), true, -a, u)
	_k(Vector3(-1364, 0.35, 236), Vector3(7.0, 0.1, 7.0), Color(0.25, 0.5, 0.65))
	for q in [[2.4, 1.2, 1.4], [3.9, 0.4, 0.6], [1.2, 2.4, 0.9]]:
		_k(Vector3(-1364, q[0] * 0.5, 236), Vector3(q[1], q[0], q[1]), kam, true)
	var T = []
	for x in [-1388.0, -1376.0, -1352.0, -1340.0]:
		for z in [214.0, 258.0]:
			T.append(H._tr(x, z, x, 0.8))
			H._zed(x - 0.2, z - 0.2, x + 0.2, z + 0.2, 4.0)
			_k(Vector3(x, 0.45, z + 2.6), Vector3(2.0, 0.08, 0.5), Color(0.5, 0.33, 0.18), true)
			_k(Vector3(x, 0.2, z + 2.6), Vector3(1.5, 0.4, 0.1), Color(0.2, 0.22, 0.22))
	# park a hriste v sidlisti
	for q in [[-1510, 222], [-1492, 224], [-1506, 250], [-1490, 248], [-1516, 236], [-1484, 236], [-1582, 226], [-1610, 268.6], [-1642, 270], [-1614, 252], [-1646, 252], [-1578, 300]]:
		T.append(H._tr(q[0], q[1], q[0], 1.0))
		H._zed(q[0] - 0.2, q[1] - 0.2, q[0] + 0.2, q[1] + 0.2, 4.0)
	H.mnoho("strom", T, 260.0)
	H._plocha(-1508, 229, -1492, 243, -0.014, H._mat("zem_beton", 0.4, Color(0.85, 0.72, 0.5)))
	_k(Vector3(-1500, 1.0, 236), Vector3(0.9, 0.12, 4.0), Color(0.85, 0.2, 0.15))
	for q in [[-1.6, 0], [1.6, 0]]:
		_k(Vector3(-1505 + q[0], 1.1, 236), Vector3(0.1, 2.2, 0.1), Color(0.15, 0.4, 0.7), true)
	_k(Vector3(-1505, 2.2, 236), Vector3(3.3, 0.1, 0.1), Color(0.15, 0.4, 0.7))
	H.vlaky._sluc(u)
	var L = []
	for i in range(5):
		L.append(H._tr(-1578.0 - i * 21.0, 256.0, PI * 0.5))
	H.mnoho("lampa", L, 170.0)

# ------------------------------------------------------------ MUJ DOMEK
var dv_u: Variant = null
var tv_m: Variant = null
var sv_ : Variant = null
var tv = false
var d_t = 0.0

func _muj_dum():
	u = Node3D.new()
	u.position = DUM
	add_child(u)
	var om = Color(0.95, 0.89, 0.74)          # fasada
	var vn = Color(0.95, 0.94, 0.9)           # stena uvnitr
	var so = Color(0.5, 0.42, 0.36)
	var st = Color(0.62, 0.24, 0.15)
	var dr = Color(0.52, 0.34, 0.2)
	var dt = Color(0.36, 0.22, 0.13)
	var bl = Color(0.96, 0.96, 0.95)
	var kov = Color(0.7, 0.73, 0.75)
	var zel = Color(0.16, 0.42, 0.26)
	H._plocha(DUM.x - 13, DUM.z - 16.7, DUM.x + 14, DUM.z + 13, -0.02, H._mat("zem_trava", 0.4, Color(1.1, 1.15, 0.9)))
	_k(Vector3(0, 0.0, 0), Vector3(12.0, 0.12, 9.0), H._mat("zem_beton", 0.4, Color(0.86, 0.68, 0.5)), true)
	# obvodove zdi: [x0, x1, z, okna] celni a zadni, pak bocni
	var zed = func(a, b, y0, y1, pev = true):      # a, b = Vector2 rohy, zed 0.24
		var c = (a + b) * 0.5
		var v = Vector3(absf(b.x - a.x) + (0.24 if absf(b.x - a.x) < 0.01 else 0.0), y1 - y0, absf(b.y - a.y) + (0.24 if absf(b.y - a.y) < 0.01 else 0.0))
		_k(Vector3(c.x, (y0 + y1) * 0.5, c.y), v, om, pev)
		# svetla vnitrni strana
		var d = Vector2(0, 0.13 if c.y < 0 else -0.13) if absf(b.y - a.y) < 0.01 else Vector2(0.13 if c.x < 0 else -0.13, 0)
		var w = v
		if absf(d.x) > 0.0:
			w.x = 0.02
		else:
			w.z = 0.02
		_k(Vector3(c.x + d.x, (y0 + y1) * 0.5, c.y + d.y), w, vn)
	var okna = []
	var stena = func(a, b, O):
		# O = otvory [od, do, parapet] v metrech od a; zbytek je zed
		var d = (b - a).normalized()
		var L = a.distance_to(b)
		var x = 0.0
		for o in O:
			zed.call(a + d * x, a + d * o[0], 0.0, 2.8)
			if o[2] > 0.0:
				zed.call(a + d * o[0], a + d * o[1], 0.0, o[2])
				okna.append([a + d * (o[0] + o[1]) * 0.5, o[1] - o[0], absf(d.x) > 0.5, o[2]])
				H._zed(DUM.x + minf((a + d * o[0]).x, (a + d * o[1]).x) - 0.08, DUM.z + minf((a + d * o[0]).y, (a + d * o[1]).y) - 0.08, DUM.x + maxf((a + d * o[0]).x, (a + d * o[1]).x) + 0.08, DUM.z + maxf((a + d * o[0]).y, (a + d * o[1]).y) + 0.08, 2.8)
			zed.call(a + d * o[0], a + d * o[1], 2.2, 2.8, false)
			x = o[1]
		zed.call(a + d * x, b, 0.0, 2.8)
	stena.call(Vector2(-5.9, -4.4), Vector2(5.9, -4.4), [[1.2, 3.4, 0.8], [4.7, 5.9, 0.0], [8.4, 10.4, 0.85]])
	stena.call(Vector2(-5.9, 4.4), Vector2(5.9, 4.4), [[1.0, 2.6, 1.1], [3.4, 5.6, 0.5], [9.0, 9.9, 1.4]])
	stena.call(Vector2(-5.9, -4.4), Vector2(-5.9, 4.4), [[1.6, 3.8, 0.8]])
	stena.call(Vector2(5.9, -4.4), Vector2(5.9, 4.4), [[1.4, 3.2, 0.85]])
	# vnitrni pricky: loznice vpredu vpravo, koupelna vzadu vpravo
	for q in [[1.6, -4.3, 1.6, -2.4], [1.6, -1.4, 1.6, 2.2], [1.6, 3.2, 1.6, 4.3], [1.6, 1.0, 5.8, 1.0]]:
		_k(Vector3((q[0] + q[2]) * 0.5, 1.4, (q[1] + q[3]) * 0.5), Vector3(maxf(0.12, q[2] - q[0]), 2.8, maxf(0.12, q[3] - q[1])), vn, true)
	for z in [-1.9, 2.7]:
		_k(Vector3(1.6, 2.5, z), Vector3(0.12, 0.6, 1.0), vn)
		for s in [-0.52, 0.52]:
			_k(Vector3(1.6, 1.1, z + s), Vector3(0.2, 2.2, 0.07), dr)
	_k(Vector3(0, 2.84, 0), Vector3(12.0, 0.08, 9.0), bl)
	# okna: ramy a parapety s kvetinami
	var sk = StandardMaterial3D.new()
	sk.albedo_color = Color(0.75, 0.88, 0.95, 0.2)
	sk.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sk.roughness = 0.08
	for o in okna:
		var p = o[0]
		var vy = 2.2 - o[3]
		var yy = (2.2 + o[3]) * 0.5
		var B = Basis.IDENTITY if o[2] else Basis(Vector3.UP, PI * 0.5)
		for r in [[Vector3(0, -vy * 0.5, 0), Vector3(o[1], 0.09, 0.3)], [Vector3(0, vy * 0.5, 0), Vector3(o[1], 0.09, 0.3)], [Vector3(-o[1] * 0.5, 0, 0), Vector3(0.09, vy, 0.3)], [Vector3(o[1] * 0.5, 0, 0), Vector3(0.09, vy, 0.3)], [Vector3.ZERO, Vector3(0.06, vy, 0.1)]]:
			var m = _k(Vector3(p.x, yy, p.y) + B * r[0], r[1], bl)
			m.basis = B
		var g = MeshInstance3D.new()
		g.mesh = BoxMesh.new()
		g.mesh.size = Vector3(o[1], vy, 0.03)
		g.material_override = sk
		g.transform = Transform3D(B, DUM + Vector3(p.x, yy, p.y))
		g.visibility_range_end = 120.0
		add_child(g)
		var ven = Vector3(0, 0, signf(p.y)) if o[2] else Vector3(signf(p.x), 0, 0)
		if o[3] < 1.0:
			var tk = _k(Vector3(p.x, o[3] - 0.02, p.y) + ven * 0.24, Vector3(o[1] - 0.2, 0.2, 0.22), dr)
			tk.basis = B
			for k in range(int(o[1] / 0.3)):
				_k(Vector3(p.x, o[3] + 0.16, p.y) + ven * 0.24 + B * Vector3(-o[1] * 0.5 + 0.28 + k * 0.29, 0, 0), Vector3(0.17, 0.2, 0.17), [Color(0.86, 0.14, 0.16), Color(0.96, 0.55, 0.7), Color(0.97, 0.82, 0.25)][k % 3])
		for s in [-1.0, 1.0]:                  # okenice
			var ok_ = _k(Vector3(p.x, yy, p.y) + ven * 0.15 + B * Vector3(s * (o[1] * 0.5 + 0.28), 0, 0), Vector3(0.44, vy, 0.05), zel)
			ok_.basis = B
	# sokl, strecha se stity, okap, komin
	for z in [-4.53, 4.53]:
		for q in ([[-6.02, -1.2], [0.0, 6.02]] if z < 0.0 else [[-6.02, 6.02]]):
			_k(Vector3((q[0] + q[1]) * 0.5, 0.25, z), Vector3(q[1] - q[0], 0.5, 0.06), so)
	for x in [-6.03, 6.03]:
		_k(Vector3(x, 0.25, 0), Vector3(0.06, 0.5, 9.1), so)
	for s in [-1.0, 1.0]:
		_k(Vector3(0, 4.32, s * 2.55), Vector3(13.4, 0.18, 6.35), st, false, s * 0.6)
		for k in range(9):          # rady tasek
			_k(Vector3(0, 4.45 + (4 - k) * 0.4 - 0.02, s * (2.55 - (4 - k) * 0.585)), Vector3(13.44, 0.06, 0.1), st.darkened(0.25), false, s * 0.6)
		_k(Vector3(0, 2.66, s * 5.2), Vector3(13.4, 0.12, 0.14), kov)
	_k(Vector3(0, 6.12, 0), Vector3(13.5, 0.2, 0.35), st.darkened(0.3))
	for x in [-5.9, 5.9]:
		for k in range(7):
			_k(Vector3(x, 3.1 + k * 0.45, 0), Vector3(0.24, 0.46, 8.3 - k * 1.27), om)
		_k(Vector3(x * 1.004, 4.1, 0), Vector3(0.3, 1.0, 1.0), H.vlaky._okno_mat())
		_k(Vector3(x * 1.002, 4.1, 0), Vector3(0.28, 1.2, 1.2), bl)
	_k(Vector3(3.4, 6.2, 1.2), Vector3(0.7, 2.0, 0.7), Color(0.6, 0.32, 0.24))
	_k(Vector3(3.4, 7.25, 1.2), Vector3(0.9, 0.14, 0.9), so)
	# zavetri u vchodu
	for x in [-1.75, 0.55]:
		_k(Vector3(x, 1.2, -6.1), Vector3(0.14, 2.4, 0.14), dt, true)
	_k(Vector3(-0.6, 2.5, -5.35), Vector3(2.9, 0.12, 2.0), st, false, -0.18)
	_k(Vector3(-0.6, 0.03, -5.5), Vector3(2.6, 0.05, 2.0), H._mat("zem_beton", 0.6))
	_k(Vector3(-0.6, 0.075, -4.9), Vector3(1.0, 0.03, 0.55), Color(0.35, 0.25, 0.2))
	H.stare._k(Vector3.ZERO, Vector3.ONE * 0.001, bl)
	var l = H.mesto._lab(u, "25", Vector3(0.3, 1.75, -4.56), PI, 0.34, Color(0.15, 0.25, 0.5))
	l.visibility_range_end = 60.0
	# ---- obyvak a kuchyn
	_k(Vector3(-3.6, 0.075, -1.9), Vector3(3.4, 0.03, 2.6), Color(0.55, 0.16, 0.16))      # koberec
	_k(Vector3(-3.6, 0.09, -1.9), Vector3(2.8, 0.03, 2.0), Color(0.82, 0.7, 0.5))
	var ga = Color(0.25, 0.36, 0.5)                                                        # pohovka
	_k(Vector3(-3.6, 0.3, -3.55), Vector3(2.4, 0.4, 0.9), ga, true)
	_k(Vector3(-3.6, 0.72, -3.95), Vector3(2.4, 0.55, 0.25), ga)
	for s in [-1.0, 1.0]:
		_k(Vector3(-3.6 + s * 1.25, 0.45, -3.55), Vector3(0.22, 0.55, 0.95), ga.darkened(0.2))
		_k(Vector3(-3.6 + s * 0.75, 0.66, -3.7), Vector3(0.48, 0.4, 0.16), [Color(0.9, 0.7, 0.2), Color(0.8, 0.3, 0.2)][int(s > 0)], false, 0.25)
	_k(Vector3(-3.6, 0.42, -1.9), Vector3(1.2, 0.06, 0.65), dr, true)                       # stolek
	_k(Vector3(-3.6, 0.24, -1.9), Vector3(1.0, 0.3, 0.1), dt)
	_k(Vector3(-3.3, 0.5, -1.85), Vector3(0.1, 0.12, 0.1), Color(0.9, 0.9, 0.9))
	_k(Vector3(-5.35, 0.35, -0.2), Vector3(0.5, 0.55, 1.9), dt, true)                       # televizni stolek
	_k(Vector3(-5.35, 1.15, -0.2), Vector3(0.08, 0.95, 1.6), Color(0.05, 0.05, 0.06))
	tv_m = StandardMaterial3D.new()
	tv_m.albedo_color = Color(0.03, 0.03, 0.04)
	tv_m.emission_enabled = true
	tv_m.emission = Color(0.25, 0.5, 0.9)
	tv_m.emission_energy_multiplier = 0.0
	var ob = MeshInstance3D.new()
	ob.mesh = BoxMesh.new()
	ob.mesh.size = Vector3(0.02, 0.84, 1.48)
	ob.material_override = tv_m
	ob.position = DUM + Vector3(-5.3, 1.15, -0.2)
	add_child(ob)
	tv_l = H.mesto._lab(self, "", DUM + Vector3(-5.28, 1.15, -0.2), PI * 0.5, 0.12, Color.WHITE)
	tv_l.shaded = false
	# knihovna s modely trolejbusu
	for y in [0.1, 0.65, 1.2, 1.75]:
		_k(Vector3(1.3, y, 0.4), Vector3(0.4, 0.05, 1.5), dr)
		for k in range(8 if y > 0.2 else 0):
			if y > 1.7:
				break
			_k(Vector3(1.32, y + 0.17, -0.2 + k * 0.1), Vector3(0.24, 0.3, 0.08), [Color(0.7, 0.2, 0.15), Color(0.15, 0.35, 0.6), Color(0.85, 0.7, 0.3), Color(0.2, 0.45, 0.3)][k % 4])
	for z in [-0.35, 1.15]:
		_k(Vector3(1.3, 0.95, z), Vector3(0.4, 1.8, 0.05), dr, true)
	_k(Vector3(1.3, 1.9, 0.4), Vector3(0.16, 0.18, 0.85), Color(0.16, 0.52, 0.24))
	_k(Vector3(1.3, 1.95, 0.4), Vector3(0.17, 0.07, 0.75), Color(0.1, 0.12, 0.15))
	_k(Vector3(1.3, 1.82, 0.4), Vector3(0.14, 0.05, 0.6), Color(0.05, 0.05, 0.05))
	# kuchynska linka
	_k(Vector3(-3.0, 0.45, 3.95), Vector3(3.4, 0.86, 0.62), Color(0.9, 0.88, 0.82), true)
	_k(Vector3(-3.0, 0.91, 3.95), Vector3(3.5, 0.05, 0.68), dt)
	for k in range(4):
		_k(Vector3(-4.28 + k * 0.85, 0.48, 3.63), Vector3(0.78, 0.7, 0.03), Color(0.62, 0.75, 0.66))
		_k(Vector3(-4.28 + k * 0.85, 0.74, 3.6), Vector3(0.24, 0.03, 0.03), kov)
	_k(Vector3(-3.9, 0.945, 3.95), Vector3(0.6, 0.02, 0.5), Color(0.08, 0.08, 0.09))      # varna deska
	for q in [[-4.05, 3.82], [-3.75, 3.82], [-4.05, 4.08], [-3.75, 4.08]]:
		_k(Vector3(q[0], 0.957, q[1]), Vector3(0.2, 0.012, 0.2), Color(0.35, 0.1, 0.08))
	_k(Vector3(-3.72, 1.03, 4.06), Vector3(0.24, 0.16, 0.24), kov)                         # hrnec
	_k(Vector3(-2.0, 0.945, 3.95), Vector3(0.55, 0.02, 0.42), kov)                         # drez
	_k(Vector3(-2.0, 1.1, 4.18), Vector3(0.04, 0.3, 0.04), kov)
	_k(Vector3(-5.35, 1.0, 3.9), Vector3(0.75, 1.9, 0.72), bl, true)                       # lednice
	_k(Vector3(-5.35, 1.35, 3.53), Vector3(0.7, 0.02, 0.02), Color(0.4, 0.42, 0.44))
	_k(Vector3(-5.08, 1.15, 3.51), Vector3(0.03, 0.4, 0.04), kov)
	_k(Vector3(-5.4, 1.62, 3.53), Vector3(0.16, 0.12, 0.02), Color(0.9, 0.3, 0.2))
	# jidelni stul
	_k(Vector3(-1.1, 0.75, 1.7), Vector3(1.3, 0.06, 0.85), dr, true)
	for x in [-0.55, 0.55]:
		_k(Vector3(-1.1 + x, 0.4, 1.7), Vector3(0.08, 0.7, 0.7), dr)
		for s in [-1.0, 1.0]:
			_k(Vector3(-1.1 + x * 0.6, 0.47, 1.7 + s * 0.72), Vector3(0.42, 0.05, 0.42), dt, true)
			_k(Vector3(-1.1 + x * 0.6, 0.27, 1.7 + s * 0.72), Vector3(0.34, 0.4, 0.34), dt.darkened(0.2))
			_k(Vector3(-1.1 + x * 0.6, 0.78, 1.7 + s * 0.92), Vector3(0.42, 0.55, 0.05), dt)
	_k(Vector3(-1.1, 0.86, 1.7), Vector3(0.28, 0.14, 0.28), Color(0.85, 0.85, 0.8))
	for q in [[-0.06, 0.04, Color(0.8, 0.15, 0.1)], [0.07, -0.03, Color(0.9, 0.65, 0.1)], [0.0, 0.08, Color(0.45, 0.65, 0.2)]]:
		_k(Vector3(-1.1 + q[0], 0.96, 1.7 + q[1]), Vector3(0.1, 0.1, 0.1), q[2])
	# vesak, botnik, obrazy, kvetina
	_k(Vector3(1.45, 1.6, -3.4), Vector3(0.06, 0.12, 1.0), dr)
	_k(Vector3(1.36, 1.25, -3.6), Vector3(0.16, 0.75, 0.35), Color(0.12, 0.2, 0.38))
	_k(Vector3(1.36, 1.3, -3.1), Vector3(0.14, 0.7, 0.3), Color(0.75, 0.6, 0.15))
	_k(Vector3(-5.74, 1.75, -3.2), Vector3(0.05, 0.7, 1.0), dt)
	_k(Vector3(-5.71, 1.75, -3.2), Vector3(0.04, 0.58, 0.88), Color(0.4, 0.6, 0.75))
	_k(Vector3(-5.69, 1.62, -3.2), Vector3(0.04, 0.3, 0.88), Color(0.3, 0.5, 0.25))
	_k(Vector3(-5.4, 0.25, -4.0), Vector3(0.36, 0.38, 0.36), Color(0.65, 0.35, 0.22), true)
	for k in range(5):
		_k(Vector3(-5.4 + sin(k * 1.9) * 0.14, 0.75 + k * 0.13, -4.0 + cos(k * 1.9) * 0.14), Vector3(0.3, 0.3, 0.3), Color(0.15, 0.4 + k * 0.03, 0.17))
	# ---- loznice
	_k(Vector3(4.55, 0.25, -1.0), Vector3(2.1, 0.32, 1.7), dr, true)                       # postel, hlava u vychodni zdi
	_k(Vector3(4.55, 0.48, -1.0), Vector3(2.05, 0.2, 1.62), bl)
	_k(Vector3(4.1, 0.6, -1.0), Vector3(1.3, 0.1, 1.68), Color(0.25, 0.42, 0.62))
	_k(Vector3(5.66, 0.7, -1.0), Vector3(0.1, 0.9, 1.8), dt)
	for s in [-0.4, 0.4]:
		_k(Vector3(5.25, 0.65, -1.0 + s), Vector3(0.42, 0.14, 0.62), Color(0.98, 0.97, 0.94))
	_k(Vector3(5.45, 0.32, 0.25), Vector3(0.45, 0.5, 0.45), dr, true)
	_k(Vector3(5.45, 0.66, 0.25), Vector3(0.08, 0.2, 0.08), kov)
	_k(Vector3(5.45, 0.84, 0.25), Vector3(0.24, 0.2, 0.24), H.vlaky.lampa_m)
	_k(Vector3(3.2, 1.1, 0.62), Vector3(1.9, 2.1, 0.6), dt, true)                          # skrin
	for s in [-0.48, 0.48]:
		_k(Vector3(3.2 + s, 1.12, 0.3), Vector3(0.9, 1.95, 0.03), dr)
		_k(Vector3(3.2 + s * 0.25, 1.1, 0.27), Vector3(0.03, 0.2, 0.03), kov)
	_k(Vector3(3.0, 0.075, -1.4), Vector3(0.9, 0.03, 1.6), Color(0.8, 0.76, 0.66))
	# ---- koupelna
	_k(Vector3(3.75, 0.07, 2.7), Vector3(4.1, 0.03, 3.2), Color(0.55, 0.68, 0.74))
	_k(Vector3(3.75, 0.8, 1.08), Vector3(4.1, 1.5, 0.03), Color(0.72, 0.85, 0.9))
	_k(Vector3(5.25, 0.12, 3.65), Vector3(1.0, 0.1, 1.2), bl)
	_k(Vector3(4.73, 1.05, 3.65), Vector3(0.04, 1.9, 1.2), H._barva(Color(0.8, 0.88, 0.9)))
	_k(Vector3(5.7, 1.5, 3.65), Vector3(0.05, 1.3, 0.05), kov)
	_k(Vector3(5.55, 2.1, 3.65), Vector3(0.3, 0.05, 0.22), kov)
	_k(Vector3(3.6, 0.28, 4.0), Vector3(0.4, 0.42, 0.55), bl, true)
	_k(Vector3(3.6, 0.7, 4.2), Vector3(0.42, 0.42, 0.18), bl)
	_k(Vector3(2.4, 0.8, 4.05), Vector3(0.6, 0.16, 0.46), bl, true)
	_k(Vector3(2.4, 0.4, 4.1), Vector3(0.18, 0.7, 0.18), bl)
	_k(Vector3(2.4, 1.6, 4.25), Vector3(0.6, 0.8, 0.03), Color(0.7, 0.8, 0.86))
	_k(Vector3(5.3, 0.5, 1.5), Vector3(0.62, 0.86, 0.6), bl, true)
	_k(Vector3(4.97, 0.5, 1.5), Vector3(0.03, 0.4, 0.4), Color(0.2, 0.25, 0.3))
	# ---- lampy u stropu
	for q in [[-3.4, -1.2], [-1.4, 1.7], [3.8, -1.6], [3.7, 2.6]]:
		_k(Vector3(q[0], 2.68, q[1]), Vector3(0.42, 0.12, 0.42), H.vlaky.lampa_m)
	# ---- zahrada: plot, branka, cesticka, pristresek na auto, schranka, zahony, posezeni
	var pl = Color(0.86, 0.84, 0.78)
	var plot = func(a, b):
		var L = a.distance_to(b)
		var d = (b - a) / L
		var ax = absf(d.x) > 0.5
		for y in [0.35, 0.8]:
			_k(Vector3((a.x + b.x) * 0.5, y, (a.y + b.y) * 0.5), Vector3(L if ax else 0.05, 0.08, 0.05 if ax else L), pl)
		for i in range(int(L / 0.36) + 1):
			var p = a + d * i * 0.36
			_k(Vector3(p.x, 0.5, p.y), Vector3(0.1, 1.0, 0.03) if ax else Vector3(0.03, 1.0, 0.1), pl)
		H._zed(DUM.x + minf(a.x, b.x) - 0.05, DUM.z + minf(a.y, b.y) - 0.05, DUM.x + maxf(a.x, b.x) + 0.05, DUM.z + maxf(a.y, b.y) + 0.05, 1.1)
	plot.call(Vector2(-13, -15.6), Vector2(-1.6, -15.6))
	plot.call(Vector2(0.4, -15.6), Vector2(7.4, -15.6))
	plot.call(Vector2(-13, -15.6), Vector2(-13, 12.6))
	plot.call(Vector2(13.4, -15.6), Vector2(13.4, 12.6))
	plot.call(Vector2(-13, 12.6), Vector2(13.4, 12.6))
	H._plocha(DUM.x - 1.6, DUM.z - 16.8, DUM.x + 0.4, DUM.z - 4.5, 0.006, H._mat("zem_beton", 0.6))
	H._plocha(DUM.x + 7.6, DUM.z - 16.8, DUM.x + 12.8, DUM.z + 2.6, 0.004, H._mat("zem_beton", 0.4))
	for x in [7.7, 12.7]:
		for z in [-3.4, 2.3]:
			_k(Vector3(x, 1.25, z), Vector3(0.16, 2.5, 0.16), dt, true)
	_k(Vector3(10.2, 2.6, -0.55), Vector3(5.8, 0.14, 6.6), st)
	_k(Vector3(0.8, 0.55, -15.9), Vector3(0.1, 1.1, 0.1), dt, true)
	_k(Vector3(0.8, 1.2, -15.9), Vector3(0.36, 0.3, 0.5), Color(0.15, 0.3, 0.6))
	for q in [[-6.4, -6.2, 8.0], [3.6, -5.6, 4.4]]:
		_k(Vector3(q[0], 0.06, q[1]), Vector3(q[2], 0.14, 1.0), Color(0.3, 0.2, 0.13))
		for k in range(int(q[2] / 0.4)):
			_k(Vector3(q[0] - q[2] * 0.5 + 0.25 + k * 0.4, 0.3, q[1] + sin(k * 2.3) * 0.25), Vector3(0.22, 0.36, 0.22), [Color(0.85, 0.2, 0.25), Color(0.95, 0.8, 0.25), Color(0.6, 0.35, 0.7), Color(0.95, 0.95, 0.95), Color(0.2, 0.45, 0.2)][k % 5])
	_k(Vector3(-3.0, 0.02, 7.2), Vector3(6.4, 0.06, 4.0), H._mat("zem_beton", 0.6, Color(0.9, 0.75, 0.6)))
	_k(Vector3(-3.0, 0.74, 7.4), Vector3(1.8, 0.07, 0.9), dr, true)
	_k(Vector3(-3.0, 0.38, 7.4), Vector3(0.14, 0.7, 0.7), dt)
	for s in [-1.0, 1.0]:
		_k(Vector3(-3.0, 0.44, 7.4 + s * 0.85), Vector3(1.8, 0.06, 0.34), dr, true)
		_k(Vector3(-3.0, 0.22, 7.4 + s * 0.85), Vector3(1.4, 0.4, 0.08), dt)
	_k(Vector3(0.6, 0.55, 8.2), Vector3(0.8, 0.5, 0.55), Color(0.12, 0.12, 0.13), true)     # gril
	_k(Vector3(0.6, 0.2, 8.2), Vector3(0.08, 0.4, 0.4), kov)
	H.vlaky._sluc(u)
	var T = []
	for q in [[-9.5, -10.5, 0.8], [-9.5, 8.5, 0.9], [9.6, 8.6, 0.85]]:
		T.append(H._tr(DUM.x + q[0], DUM.z + q[1], q[0], q[2]))
		H._zed(DUM.x + q[0] - 0.2, DUM.z + q[1] - 0.2, DUM.x + q[0] + 0.2, DUM.z + q[1] + 0.2, 4.0)
	H.mnoho("strom", T, 260.0)
	# vchodove dvere: samy se otevrou, kdyz jdu k nim
	dv_u = Node3D.new()
	dv_u.position = DUM + Vector3(-1.18, 0.06, -4.4)
	add_child(dv_u)
	for q in [[Vector3(0.58, 1.06, 0), Vector3(1.14, 2.1, 0.07), zel], [Vector3(0.58, 1.6, 0), Vector3(0.6, 0.6, 0.09), Color(0.6, 0.75, 0.82)], [Vector3(1.03, 1.0, 0), Vector3(0.05, 0.16, 0.16), kov]]:
		H.mesto.kvadr(q[0], q[1], H._barva(q[2]), false, 0.0, dv_u)
	sv_ = []
	for q in [Vector3(-2.6, 2.3, 0), Vector3(3.8, 2.3, -1.6), Vector3(3.7, 2.3, 2.6), Vector3(-0.6, 2.1, -5.4)]:
		var o = OmniLight3D.new()
		o.position = DUM + q
		o.omni_range = 6.0 if q.x < -2.0 else 4.0
		o.light_color = Color(1, 0.88, 0.7)
		o.visible = false
		add_child(o)
		sv_.append(o)

var tv_l: Variant = null
const PORADY = ["POČASÍ\nZítra polojasno,\n14 stupňů", "ZPRÁVY\nNová dálnice\nTěsto – Hradějčín", "SPORT\nHradějčín – Těsto\n2 : 2", "DOKUMENT\nHistorie trolejbusů"]

func co():
	# co se da v dome delat
	if H.v_aute != null:
		return ""
	var p = H.hrac.global_position
	if p.distance_to(DUM) > 14.0:
		return ""
	for q in [[POSTEL, "domu", 1.5], [LEDNICE, "lednice", 1.3], [SPRCHA, "sprcha", 1.5], [GAUC, "gauc", 1.5]]:
		if p.distance_to(q[0]) < q[2]:
			return q[1]
	return ""

func udelej(k):
	var W = H.vlaky
	if k == "lednice":
		H.zvuk3("cvak", H.hrac.global_position)
		H.stare.sila = maxf(H.stare.sila, 90.0)
		H.zprava(["Chleba se sýrem a čaj. To bodlo!", "Zbytek guláše od včerejška. Mňam!", "Míchaná vajíčka a kafe, může se do práce."][W.den % 3] + " Chvíli budeš chodit rychleji.", 4.0)
	elif k == "sprcha":
		H.zvuk3("hasicak", H.hrac.global_position, -14.0)
		posun_cas(10.0)
		H.zprava("Osprchováno, jsi jako znovuzrozený člověk. Je %s." % W.cas_text(), 4.0)
	elif k == "gauc":
		tv = true
		posun_cas(30.0)
		H.zprava("Půl hodiny u televize. Teď je %s." % W.cas_text(), 4.0)

func posun_cas(m):
	var W = H.vlaky
	W.cas += m
	if W.cas >= 1440.0:
		W.cas -= 1440.0
		W.den += 1
	W.nebe_t = 0.0
	W.skok_casu()

func _process(delta):
	if dv_u == null or H.hrac == null:
		return
	d_t -= delta
	var p = H.hrac.global_position
	var bl = H.v_aute == null and p.distance_to(DVERE) < 2.4
	dv_u.rotation.y = move_toward(dv_u.rotation.y, -1.65 if bl else 0.0, delta * 3.5)
	if d_t > 0.0:
		return
	d_t = 0.5
	var W = H.vlaky
	var n = [0.0, 0.5, 1.0, W.tma][H.noc]
	var u_ = p.distance_to(DUM)
	for i in range(sv_.size()):
		sv_[i].visible = u_ < 45.0 and (n > 0.15 or i < 3)
		sv_[i].light_energy = 0.55 + 0.7 * n
	if u_ > 16.0:
		tv = false
	tv_m.emission_energy_multiplier = (0.5 + 0.15 * sin(W.cas_r * 5.0)) if tv else 0.0
	tv_l.text = PORADY[int(W.cas_r / 9.0) % PORADY.size()] if tv else ""

func postav():
	_dalnice()
	_kopce()
	_bohumin()
	_kamenice()
	_obce()
	_mesto()
	_muj_dum()
