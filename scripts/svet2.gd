extends Node3D
const Sluc = preload("res://scripts/sluc.gd")
# ZAPAD MAPY: autobusova silnice pres offroad, vrakoviste s lisem a bazarem, benzinka, bahnite derby.
# Dale penize, noseni dilu, sklad a navigace sipkou.
var H = null
const Vozidlo = preload("res://scripts/vozidlo.gd")

const TRASA = [[-97, 64], [-105, 48], [-110, 30], [-110, 12], [-115, -4], [-127, -11], [-146, -12], [-163, -19], [-184, -22], [-212, -22], [-233, -9], [-242, 16], [-242, 60], [-242, 100], [-235, 128], [-214, 140], [-150, 140], [-97, 139]]
const VRAK = Rect2(-306, 34, 52, 64)
const DERBY = Vector2(-300, -25)
const DR = Vector2(42, 42)
const LIS = Vector3(-280, 0, 88)
const BAZAR = Vector3(-262, 0, 50)
const PUMPA = Vector3(-226, 0, 76)

var P = PackedVector2Array()  # stred silnice po 2 m
var penize = 5000
var sklad = []                # [{id, typ, z}]
var nese : Variant = null
var nese_u : Variant = null

# ------------------------------------------------------------ TEREN A SILNICE
func trasa():
	var c = Curve2D.new()
	for i in range(TRASA.size()):
		var a = Vector2(TRASA[maxi(0, i - 1)][0], TRASA[maxi(0, i - 1)][1])
		var b = Vector2(TRASA[mini(TRASA.size() - 1, i + 1)][0], TRASA[mini(TRASA.size() - 1, i + 1)][1])
		var p = Vector2(TRASA[i][0], TRASA[i][1])
		var t = (b - a).normalized()
		c.add_point(p, -t * p.distance_to(a) * 0.32, t * p.distance_to(b) * 0.32)
	c.bake_interval = 1.0
	var n = int(c.get_baked_length() / 2.0)
	for i in range(n + 1):
		P.append(c.sample_baked(c.get_baked_length() * i / n))

func od_silnice(x, z):
	var q = Vector2(x, z)
	var m = 1e9
	for p in P:
		m = minf(m, q.distance_squared_to(p))
	return sqrt(m)

func vyska_silnice(x, z):
	return 0.75 + 0.55 * sin(x * 0.09) + 0.2 * sin(z * 0.11)

func ell(x, z):
	return Vector2((x - DERBY.x) / DR.x, (z - DERBY.y) / DR.y).length()

func zem(x, z):
	if H.OFF.has_point(Vector2(x, z)):
		return maxf(0.0, H.vyska(x, z) - 0.03)
	var e = ell(x, z)
	if e < 1.08:
		return _derby_h(x, z, e)
	return H.kraj.zem(x, z)

func _derby_h(x, z, e):
	# rozjezdene bahno, na kraji val (na vychode je vjezd)
	var h = 0.09 + 0.07 * sin(x * 1.3 + z * 0.4) * sin(z * 1.1) + 0.05 * sin(x * 0.5) * cos(z * 0.45)
	h *= clampf((0.9 - e) * 8.0, 0.0, 1.0)
	var vjezd = x > DERBY.x and absf(z - DERBY.y) < 9.0
	if not vjezd:
		h += 1.3 * smoothstep(0.86, 0.96, e) * (1.0 - smoothstep(0.98, 1.07, e))
	return maxf(0.0, h)

func bahno(p):
	# jak hluboko v bahne je tohle misto (0 sucho, 1 derby)
	if ell(p.x, p.z) < 0.9:
		return 1.0
	if p.x < H.OFF.end.x and p.x > H.OFF.position.x and p.z < H.OFF.end.y and H._cesta_off(p.x, p.z) < 3.5 and p.y < 2.2 and od_silnice(p.x, p.z) > 4.8:
		return 0.45
	return 0.0

func _pruh(a, b, dy, m, cara = 0):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n = P.size()
	var O = [a, b] if b - a < 2.0 else [a, lerpf(a, b, 0.34), lerpf(a, b, 0.66), b]
	var R = []
	for i in range(n):
		var t = (P[mini(n - 1, i + 1)] - P[maxi(0, i - 1)]).normalized()
		var r = []
		for o in O:
			var q = P[i] + Vector2(-t.y, t.x) * o
			r.append(Vector3(q.x, zem(q.x, q.y) + dy, q.y))
		R.append(r)
	for i in range(n - 1):
		if cara > 0 and i % cara >= cara / 2 or b - a < 2.0 and absf(P[i].x) < 99.8 and P[i].y > 43.0:
			continue
		for k in range(O.size() - 1):
			for v in [R[i][k], R[i + 1][k], R[i][k + 1], R[i + 1][k], R[i + 1][k + 1], R[i][k + 1]]:
				st.set_normal(Vector3.UP)
				st.add_vertex(v)
	var mi = MeshInstance3D.new()
	mi.mesh = st.commit()
	var mm = m.duplicate()
	mm.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

func kvadr(p, v, m, pevny = true, ry = 0.0, rod = null):
	var mi = MeshInstance3D.new()
	mi.mesh = BoxMesh.new()
	mi.mesh.size = v
	mi.material_override = m
	mi.position = p
	mi.rotation.y = ry
	mi.visibility_range_end = 260.0
	(self if rod == null else rod).add_child(mi)
	Sluc.L.append(mi)
	if pevny:
		var cs = CollisionShape3D.new()
		cs.shape = BoxShape3D.new()
		cs.shape.size = v
		cs.transform = mi.transform
		H.pevne.add_child(cs)
	return mi

func napis(s, p, ry, vel, c = Color(1, 1, 1), dal = 160.0):
	var l = Label3D.new()
	l.text = s
	l.font_size = 96
	l.pixel_size = vel / 96.0
	l.outline_size = 0
	l.modulate = c
	l.position = p
	l.rotation.y = ry
	l.double_sided = false
	l.visibility_range_end = dal
	add_child(l)
	return l

func postav():
	var asf = H._mat("zem_asfalt", 0.25)
	var beton = H._mat("zem_beton", 0.2)
	var hlina = H._mat("zem_beton", 0.35, Color(0.52, 0.4, 0.28))
	var bila = H._barva(Color(0.92, 0.92, 0.9))
	_pruh(-4.4, 4.4, 0.02, asf)
	_pruh(-4.15, -4.0, 0.035, bila)
	_pruh(4.0, 4.15, 0.035, bila)
	_pruh(-0.07, 0.07, 0.035, bila, 4)
	# odbocky k mistum
	H._plocha(-254.5, 60.5, -245, 71.5, -0.012, hlina)
	H._plocha(-260, -31, -224, -19, -0.03, hlina)
	_vrakoviste(hlina)
	H.stavby.skupina("benzinka", [self], func():
		H._plocha(-238.5, 58, -216, 94, -0.012, beton)
		_benzinka()
		_odpocivadlo())
	_derby(hlina)
	_stromy()
	_sipky()

func _vrakoviste(hlina):
	var a = VRAK.position
	var b = VRAK.end
	H._plocha(a.x, a.y, b.x, b.y, -0.015, hlina)
	var plech = H._barva(Color(0.36, 0.3, 0.26))
	var sloup = H._barva(Color(0.2, 0.2, 0.21))
	kvadr(Vector3((a.x + b.x) * 0.5, 1.2, a.y), Vector3(b.x - a.x, 2.4, 0.12), plech)
	kvadr(Vector3((a.x + b.x) * 0.5, 1.2, b.y), Vector3(b.x - a.x, 2.4, 0.12), plech)
	kvadr(Vector3(a.x, 1.2, (a.y + b.y) * 0.5), Vector3(0.12, 2.4, b.y - a.y), plech)
	kvadr(Vector3(b.x, 1.2, (a.y + 60) * 0.5), Vector3(0.12, 2.4, 60 - a.y), plech)
	kvadr(Vector3(b.x, 1.2, (b.y + 72) * 0.5), Vector3(0.12, 2.4, b.y - 72), plech)
	for z in [60.0, 72.0]:
		kvadr(Vector3(b.x, 2.6, z), Vector3(0.4, 5.2, 0.4), sloup)
	kvadr(Vector3(b.x, 4.8, 66), Vector3(0.2, 1.1, 12), H._barva(Color(0.55, 0.3, 0.05)), false)
	napis("VRAKOVIŠTĚ", Vector3(b.x + 0.12, 4.8, 66), PI * 0.5, 0.9)
	# bazar: bouda s vydejnim oknem
	var zed = H._barva(Color(0.62, 0.56, 0.44))
	kvadr(BAZAR + Vector3(0, 1.35, 0), Vector3(6, 2.7, 4), zed)
	kvadr(BAZAR + Vector3(0, 2.8, 0.4), Vector3(6.8, 0.18, 5.2), H._barva(Color(0.3, 0.12, 0.09)), false)
	kvadr(BAZAR + Vector3(-0.6, 1.55, 2.0), Vector3(3.0, 1.1, 0.06), H._barva(Color(0.1, 0.14, 0.16)), false)
	kvadr(BAZAR + Vector3(-0.6, 0.95, 2.25), Vector3(3.2, 0.08, 0.5), H._barva(Color(0.5, 0.36, 0.2)), false)
	kvadr(BAZAR + Vector3(2.1, 1.05, 2.02), Vector3(0.9, 2.0, 0.06), H._barva(Color(0.24, 0.3, 0.2)), false)
	napis("BAZAR DÍLŮ", BAZAR + Vector3(-0.4, 2.4, 2.06), 0.0, 0.42, Color(0.5, 0.1, 0.05))
	# lis
	var zl = H._barva(Color(0.8, 0.58, 0.06))
	kvadr(LIS + Vector3(0, 0.02, 0), Vector3(4.2, 0.05, 8.4), sloup, false)
	for x in [-2.1, 2.1]:
		for z in [-3.6, 3.6]:
			kvadr(LIS + Vector3(x, 2.3, z), Vector3(0.35, 4.6, 0.35), zl)
	kvadr(LIS + Vector3(0, 4.7, 0), Vector3(4.7, 0.5, 7.8), zl, false)
	for z in [-2.0, 2.0]:
		kvadr(LIS + Vector3(0, 5.3, z), Vector3(0.7, 0.9, 0.7), sloup, false)
	lis_d = kvadr(LIS + Vector3(0, 3.9, 0), Vector3(3.7, 0.45, 7.0), sloup, false)
	napis("LIS", LIS + Vector3(2.38, 4.7, 0), PI * 0.5, 0.45, Color(0.1, 0.1, 0.1))
	napis("LIS", LIS + Vector3(0, 4.7, -3.93), PI, 0.45, Color(0.1, 0.1, 0.1))
	# hromady slisovanych kostek
	seed(77)
	for h in [[-300, 90], [-300, 84], [-294, 93], [-300, 40]]:
		for i in range(5):
			var v = Vector3(randf_range(1.5, 1.8), 0.8, randf_range(2.0, 2.6))
			kvadr(Vector3(h[0] + randf_range(-0.4, 0.4), 0.4 + i * 0.8, h[1] + randf_range(-0.3, 0.3)), v, H._barva([Color(0.4, 0.13, 0.08), Color(0.15, 0.25, 0.35), Color(0.45, 0.42, 0.36), Color(0.32, 0.2, 0.12)][randi() % 4]), i < 4, randf_range(-0.25, 0.25))
	H.mnoho("bedna", [H._tr(-258, 45, 0.3), H._tr(-257, 46.4, 0.9)], 90.0)

const ODP = Rect2(-236, 8, 26, 49)        # odpocivadlo trolejbusu vedle benzinky
const ODP_X = [-232.0, -226.0, -220.0]    # tri prujezdna stani, jede se od Vrakoviste k benzince

func na_odpocivadle(p):
	return H.stavby.na_odpocivadle(p)

func _odpocivadlo():
	var asf = H._mat("zem_asfalt", 0.25)
	var be = H._mat("zem_beton", 0.3)
	var bila = H._barva(Color(0.92, 0.92, 0.9))
	var kov = H._barva(Color(0.3, 0.34, 0.38))
	var zel = H._barva(Color(0.15, 0.55, 0.25))
	H._plocha(-238.2, 8, -214, 21, 0.004, asf)
	H._plocha(-238.2, 43, -214, 58, 0.004, asf)
	H._plocha(-235, 21, -217, 43, 0.004, asf)
	H._plocha(-217, 19, -205, 45, 0.006, be)
	for x in [-235.0, -229.0, -223.0, -217.0]:
		H._plocha(x - 0.07, 21, x + 0.07, 43, 0.012, bila)
	for i in range(3):
		var x = ODP_X[i]
		var l = _lab(self, str(i + 1), Vector3(x, 0.03, 23.4), 0.0, 1.5, Color.WHITE)
		l.rotation = Vector3(-PI * 0.5, PI, 0)
		l.visibility_range_end = 60.0
		for k in range(2):      # sipky smeru
			H._roviny([Vector2(x - 0.7, 13.5 + k * 37), Vector2(x + 0.7, 13.5 + k * 37), Vector2(x, 15.6 + k * 37)], 0.012, bila)
	var u = Node3D.new()
	add_child(u)
	# nabijecky mezi stanimi
	for x in [-229.0, -223.0]:
		H.vlaky._kv(u, Vector3(x, 0.09, 40.4), Vector3(0.9, 0.18, 2.6), be, true)
		H.vlaky._kv(u, Vector3(x, 1.1, 40.8), Vector3(0.6, 1.9, 0.7), H._barva(Color(0.93, 0.95, 0.94)), true)
		H.vlaky._kv(u, Vector3(x, 1.5, 40.44), Vector3(0.44, 0.42, 0.04), H._barva(Color(0.05, 0.3, 0.12)), false)
		H.vlaky._kv(u, Vector3(x, 2.9, 39.6), Vector3(0.24, 5.8, 0.24), zel, true)
		for s in [-1.0, 1.0]:
			H.vlaky._kv(u, Vector3(x + s * 1.5, 5.7, 39.6), Vector3(3.0, 0.16, 0.16), zel, false)
			H.vlaky._kv(u, Vector3(x + s * 2.7, 5.4, 39.6), Vector3(0.9, 0.12, 2.2), kov, false)
	# denni mistnost ridicu
	var c = Vector3(-208.5, 0, 31)
	var krem = H._barva(Color(0.9, 0.86, 0.76))
	H.vlaky._kv(u, c + Vector3(0, 1.6, 0), Vector3(5, 3.2, 14), krem, true)
	H.vlaky._kv(u, c + Vector3(-0.4, 3.3, 0), Vector3(7.0, 0.22, 15), H._barva(Color(0.12, 0.42, 0.24)), false)
	H.vlaky._kv(u, c + Vector3(0, 0.25, 0), Vector3(5.08, 0.5, 14.08), H._barva(Color(0.45, 0.43, 0.42)), false)
	for z in [-5.2, -3.0, 3.0]:
		H.vlaky._kv(u, c + Vector3(-2.5, 1.75, z), Vector3(0.1, 1.2, 1.7), H.vlaky._okno_mat(), false)
	H.vlaky._kv(u, c + Vector3(-2.52, 1.1, 0), Vector3(0.1, 2.2, 1.2), H._barva(Color(0.15, 0.4, 0.3)), false)
	H.vlaky._kv(u, c + Vector3(-2.52, 1.1, 5.6), Vector3(0.1, 2.1, 1.0), H._barva(Color(0.2, 0.35, 0.6)), false)
	napis("ODPOČÍVADLO", c + Vector3(-2.62, 2.75, -2.4), -PI * 0.5, 0.5, Color(0.1, 0.4, 0.2))
	napis("WC", c + Vector3(-2.62, 2.45, 5.6), -PI * 0.5, 0.3, Color(0.2, 0.35, 0.6))
	# lavicky se stolem, automat a kos
	var dr = H._barva(Color(0.55, 0.36, 0.2))
	for z in [22.5, 40.5]:
		H.vlaky._kv(u, Vector3(-214.2, 0.74, z), Vector3(0.9, 0.08, 2.2), dr, true)
		H.vlaky._kv(u, Vector3(-214.2, 0.37, z), Vector3(0.12, 0.7, 1.6), kov, false)
		for s in [-0.85, 0.85]:
			H.vlaky._kv(u, Vector3(-214.2 + s, 0.45, z), Vector3(0.36, 0.07, 2.2), dr, false)
			H.vlaky._kv(u, Vector3(-214.2 + s, 0.22, z), Vector3(0.1, 0.42, 1.8), kov, false)
	H.vlaky._kv(u, c + Vector3(-2.9, 0.95, 1.7), Vector3(0.7, 1.9, 0.9), H._barva(Color(0.7, 0.12, 0.1)), true)
	H.vlaky._kv(u, c + Vector3(-2.9, 0.45, -1.6), Vector3(0.45, 0.9, 0.45), kov, true)
	# cedule u vjezdu, z obou smeru
	for z in [-1.4, 1.4]:
		H.vlaky._kv(u, Vector3(-230.6 + z, 1.6, 6.4), Vector3(0.14, 3.2, 0.14), kov, true)
	H.vlaky._kv(u, Vector3(-230.6, 3.5, 6.4), Vector3(3.6, 1.3, 0.14), H._barva(Color(0.08, 0.26, 0.5)), false)
	for r in [0.0, PI]:
		var l = _lab(self, "ODPOČÍVADLO\nTROLEJBUSY", Vector3(-230.6, 3.5, 6.4 + (0.13 if r == 0.0 else -0.13)), r, 0.42, Color.WHITE)
		l.visibility_range_end = 110.0
	H.vlaky._sluc(u)
	H.mnoho("lampa", [H._tr(-216.6, 20.0, PI), H._tr(-216.6, 44.0, PI)], 150.0)

func prestavka():
	# 20 minut pauza: hodiny poskoci, baterie se dobije a ridic si odpocine
	var W = H.vlaky
	W.cas += 20.0
	if W.cas >= 1440.0:
		W.cas -= 1440.0
		W.den += 1
	W.nebe_t = 0.0
	var v = H.v_aute
	if v != null and v.druh == "trolejbus" and v.bat_pohon:
		v.aku = 100.0
	H.stare.sila = maxf(H.stare.sila, 60.0)
	H.zprava("Přestávka 20 minut. Teď je %d:%02d." % [int(W.cas) / 60, int(W.cas) % 60] + (" Baterie je nabitá." if v != null and v.druh == "trolejbus" and v.bat_pohon else ""), 5.0)

func _benzinka():
	var s = load("res://models/d_benzinka.glb").instantiate()
	s.transform = Transform3D(Basis(Vector3.UP, PI), PUMPA)
	add_child(s)
	for b in [[-7.2, -5.2, -0.9, 5.2, 3.6], [4.4, -3.7, 5.8, -2.5, 1.8], [4.4, -0.6, 5.8, 0.6, 1.8], [4.4, 2.5, 5.8, 3.7, 1.8]]:
		H._zed(PUMPA.x - b[2], PUMPA.z - b[3], PUMPA.x - b[0], PUMPA.z - b[1], b[4])
	for x in [2.1, 8.0]:
		for z in [-4.2, 4.2]:
			H._zed(PUMPA.x - x - 0.12, PUMPA.z + z - 0.12, PUMPA.x - x + 0.12, PUMPA.z + z + 0.12, 4.0)
	# cedule se jmenem a cenou
	var c = H._barva(Color(0.7, 0.08, 0.06))
	kvadr(Vector3(-236.6, 2.6, 92), Vector3(0.25, 5.2, 0.25), H._barva(Color(0.8, 0.8, 0.8)))
	kvadr(Vector3(-236.6, 4.6, 92), Vector3(2.6, 1.9, 0.3), c, false)
	for r in [0.0, PI]:
		napis("BENZINKA\nBenzin i nafta\n%d Kč / litr" % CENA_L, Vector3(-236.6, 4.6, 92 + (0.17 if r == 0.0 else -0.17)), r, 0.34)

func _derby(hlina):
	var x0 = DERBY.x - 46
	var z0 = DERBY.y - 46
	var n = 93
	var V = PackedFloat32Array()
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(n):
		for i in range(n):
			var e = ell(x0 + i, z0 + j)
			V.append(_derby_h(x0 + i, z0 + j, e) if e < 1.08 else 0.0)
	for j in range(n):
		for i in range(n):
			var k = j * n + i
			var e = ell(x0 + i, z0 + j)
			var h = V[k]
			st.set_color(Color(0.3, 0.2, 0.12).lerp(Color(0.2, 0.13, 0.08), clampf(1.0 - h * 7.0, 0.0, 1.0)) if e < 0.88 else Color(0.36, 0.26, 0.16).lerp(Color(0.4, 0.5, 0.28), smoothstep(0.98, 1.06, e)))
			st.set_normal(Vector3(V[maxi(k - 1, 0)] - V[mini(k + 1, n * n - 1)], 1.2, V[maxi(k - n, 0)] - V[mini(k + n, n * n - 1)]).normalized())
			st.add_vertex(Vector3(x0 + i, h - 0.01 if e < 1.08 else -0.15, z0 + j))
	for j in range(n - 1):
		for i in range(n - 1):
			var a = j * n + i
			for k in [a, a + 1, a + n, a + 1, a + n + 1, a + n]:
				st.add_index(k)
	var mi = MeshInstance3D.new()
	mi.mesh = st.commit()
	var m = H._mat("zem_beton", 0.35)
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = Color(1.5, 1.5, 1.5)
	m.roughness = 0.45
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var cs = CollisionShape3D.new()
	var hs = HeightMapShape3D.new()
	hs.map_width = n
	hs.map_depth = n
	hs.map_data = V
	cs.shape = hs
	cs.position = Vector3(DERBY.x, 0, DERBY.y)
	H.pevne.add_child(cs)
	# betonove zabrany na valu
	var A = [H._barva(Color(0.75, 0.1, 0.07)), H._barva(Color(0.9, 0.9, 0.88))]
	var kus = 44
	for i in range(kus):
		var u = TAU * i / kus
		if absf(wrapf(u, -PI, PI)) < 0.26:
			continue
		kvadr(Vector3(DERBY.x + cos(u) * DR.x, 1.75, DERBY.y + sin(u) * DR.y), Vector3(0.4, 1.4, 6.1), A[i % 2], true, -u)
	var sl = H._barva(Color(0.2, 0.2, 0.22))
	for z in [-9.5, 9.5]:
		kvadr(Vector3(DERBY.x + 43, 2.8, DERBY.y + z), Vector3(0.4, 5.6, 0.4), sl)
	kvadr(Vector3(DERBY.x + 43, 5.2, DERBY.y), Vector3(0.25, 1.2, 19), H._barva(Color(0.12, 0.12, 0.14)), false)
	napis("DERBY ARÉNA", Vector3(DERBY.x + 43.15, 5.2, DERBY.y), PI * 0.5, 1.0, Color(1, 0.75, 0.1))
	napis("DERBY ARÉNA", Vector3(DERBY.x + 42.85, 5.2, DERBY.y), -PI * 0.5, 1.0, Color(1, 0.75, 0.1))
	# tribuna s divaky
	for i in range(4):
		kvadr(Vector3(DERBY.x, 1.5 + i * 0.5, DERBY.y + 47 + i * 1.1), Vector3(26, 0.25, 1.1), H._barva(Color(0.5, 0.52, 0.55)), false)
	kvadr(Vector3(DERBY.x, 1.0, DERBY.y + 49), Vector3(26, 2.0, 5), sl)
	var L = [[], [], []]
	for i in range(22):
		var r = i % 4
		L[i % 3].append(Transform3D(Basis(Vector3.UP, PI * 0.5 + randf_range(-0.2, 0.2)), Vector3(DERBY.x - 12 + (i / 4) * 4.4 + r * 0.9, 1.63 + r * 0.5, DERBY.y + 47 + r * 1.1)))
	for i in range(3):
		H.mnoho("clovek_%d" % i, L[i], 120.0, false)

func _stromy():
	seed(2001)
	var T = []
	var k = 0
	while T.size() < 110 and k < 1500:
		k += 1
		var x = randf_range(-420, -84)
		var z = randf_range(-76, 244)
		if H.osada.zabrano(x, z) or H.vlaky.od_trati(x, z) < 9.0 or H.kraj.od_dalnice(x, z) < 13.5:
			continue
		if x > -190 and (z < 14 or z > 145 and z < 185):
			continue
		if x > -125 and z < 135 or VRAK.grow(4).has_point(Vector2(x, z)) or ell(x, z) < 1.3 or Rect2(-262, -36, 44, 24).has_point(Vector2(x, z)) or Rect2(-242, 54, 28, 46).has_point(Vector2(x, z)) or Rect2(-240, 4, 40, 56).has_point(Vector2(x, z)) or od_silnice(x, z) < 11.0:
			continue
		T.append(H._tr(x, z, randf() * TAU, randf_range(0.8, 1.8)))
		H._zed(x - 0.2, z - 0.2, x + 0.2, z + 0.2, 4.0)
	H.mnoho("strom", T, 0.0)

# ------------------------------------------------------------ ZASTAVKY A JIZDNI RADY
const LINKY_Z = {"Hlavní nádraží": [24, 90], "Květinová": [24], "U Komína": [24], "U Lomu": [24], "Velký kruhák": [24], "Nádraží": [1, 2, 3, 5, 6, 9, 11, 24, 90, 91], "Náves": [1, 3, 4, 5, 8, 10, 24], "Sídliště": [1, 3, 4, 5, 6, 8, 10, 24], "Továrna": [1, 2, 4, 6, 7, 24], "Činžáky": [2, 5, 7, 8, 10, 24], "Trolejbusová čtvrť": [2, 5, 7, 8, 10, 24], "Staré Město": [8, 9, 10, 11], "Baráčky": [9, 10, 11], "Bohumín, náves": [11], "Offroad": [6, 24], "Derby aréna": [6, 24], "Vrakoviště": [6, 24], "Nové sídliště": [7, 24], "Náměstí": [7, 24], "Jižní točna": [7, 24], "Benzinka": [24], "Vozovna": [24, 91, 94], "Kamenice, nádraží": [94], "Hradějčín, nádraží": [90, 91], "Hradějčín, sídliště": [90, 91], "Hradějčín, náměstí": [90, 91]}
const CIL_L = {1: "TOVÁRNA", 2: "TROLEJBUSOVÁ ČTVRŤ", 3: "SÍDLIŠTĚ", 4: "NÁVES", 5: "NÁDRAŽÍ", 6: "VRAKOVIŠTĚ", 7: "JIŽNÍ TOČNA", 8: "STARÉ MĚSTO", 24: "BENZINKA", 9: "BARÁČKY", 10: "BARÁČKY", 11: "BOHUMÍN", 90: "HRADĚJČÍN", 91: "HRADĚJČÍN", 94: "VOZOVNA"}
var vyv = []                  # jizdni rady linek 90 a 94, doplni se, az jsou znamy casy

func zastavky_zapad():
	# [jmeno, x, z, natoceni]; stoji po prave strane ve smeru z mesta
	var R = []
	for z in [["U Lomu", Vector2(-110, 22)], ["Offroad", Vector2(-140, -12)], ["Derby aréna", Vector2(-214, -21)], ["Vrakoviště", Vector2(-242, 42)], ["Benzinka", Vector2(-242, 95)]]:
		var i = _nej(P, z[1])
		var d = (P[i + 1] - P[i]).normalized()
		var r = Vector2(-d.y, d.x)
		var q = P[i] + r * 6.6
		R.append([z[0], q.x, q.y, atan2(-r.y, r.x)])      # celem k silnici
	return R

func proti_zapad():
	# protejsi zastavky na zapadni silnici (vpravo ve smeru do mesta)
	var R = []
	for z in [["U Lomu", Vector2(-110, 26), 6.6], ["Offroad", Vector2(-140, -12), 6.6], ["Derby aréna", Vector2(-214, -21), 6.6], ["Vrakoviště", Vector2(-242, 31), 5.5], ["Benzinka", Vector2(-242, 98), 6.6]]:
		var i = _nej(P, z[1])
		var d = (P[i + 1] - P[i]).normalized()
		var r = Vector2(d.y, -d.x)
		var q = P[i] + r * z[2]
		R.append([z[0], q.x, q.y, atan2(-r.y, r.x)])
	return R

func sloupek(tr, jm):
	var u = Node3D.new()
	u.transform = tr
	add_child(u)
	kvadr(Vector3(0, 1.4, 0.9), Vector3(0.08, 2.8, 0.08), H._barva(Color(0.3, 0.33, 0.36)), false, 0.0, u)
	kvadr(Vector3(0, 2.5, 0.9), Vector3(0.06, 0.6, 0.9), H._barva(Color(0.08, 0.26, 0.5)), false, 0.0, u)
	for s in [1.0, -1.0]:
		_lab(u, jm, Vector3(0.04 * s, 2.5, 0.9), PI * 0.5 * s, 0.14, Color.WHITE).visibility_range_end = 40.0

func nastupiste(p, ry):
	# dlazdene nastupiste od kraje silnice az za pristresek, obrubnik a zluty pas BUS v pruhu
	var k = Vector2(-cos(ry), sin(ry))            # smer k silnici
	var zapad = p.x < -110.0 and p.x > -560.0
	var be = H._mat("zem_beton", 0.4, Color(0.95, 0.93, 0.9))
	var ob = H._barva(Color(0.72, 0.71, 0.68))
	var zl = H._barva(Color(0.95, 0.72, 0.08))
	var C = []                                    # osa silnice u zastavky, po 1 m
	var i0 = _nej(P, p) if zapad else 0
	for j in range(-8, 11):
		var a = Vector2(k.y, -k.x)
		if zapad:
			var i = clampi(i0 + j / 2, 1, P.size() - 2)
			var t = (P[i + 1] - P[i - 1]).normalized()
			var s = -1.0 if Vector2(-t.y, t.x).dot(k) > 0.0 else 1.0
			C.append([P[i], Vector2(-t.y, t.x) * s])
		else:
			C.append([p + k * 7.4 + a * j, -k])
	for q in [[4.42 if zapad else 4.72, 9.3, 0.02, be], [4.36 if zapad else 4.68, 4.62 if zapad else 4.95, 0.035, ob], [3.95, 4.15, 0.03, zl]]:
		var st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var N = maxi(1, int((q[1] - q[0]) / 1.0))
		for j in range(0, C.size() - 1):
			if zapad and C[j][0] == C[j + 1][0]:
				continue
			for n in range(N):
				var V = []
				for w in [[j, n], [j + 1, n], [j, n + 1], [j + 1, n + 1]]:
					var b = C[w[0]][0] + C[w[0]][1] * lerpf(q[0], q[1], float(w[1]) / N)
					V.append(Vector3(b.x, zem(b.x, b.y) + q[2], b.y))
				var T = [V[0], V[1], V[2], V[1], V[3], V[2]] if (V[1] - V[0]).cross(V[2] - V[0]).y < 0.0 else [V[0], V[2], V[1], V[1], V[2], V[3]]
				for v in T:
					st.set_normal(Vector3.UP)
					st.add_vertex(v)
		var mi = MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = q[3]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 180.0
		add_child(mi)

func _nej(L, q):
	var m = 1e9
	var o = 0
	for i in range(L.size()):
		var d = L[i].distance_squared_to(q)
		if d < m:
			m = d
			o = i
	return o

func odjezdy(jm, ln):
	# minuty odjezdu v kazde hodine, stale stejne pro zastavku a linku
	var s = 0
	for ch in jm:
		s += ch.unicode_at(0)
	var o = (s + ln * 7) % 20
	return [o, o + 20, o + 40]

var smery = []                # napisy "smer Tovarna", od dne 14 se meni
func jizdni_rad(jm, tr, nazev = ""):
	if nazev == "":
		nazev = jm
	var u = Node3D.new()
	u.transform = tr
	add_child(u)
	var L = LINKY_Z.get(jm, [1])
	var kov = H._barva(Color(0.25, 0.27, 0.3))
	var w = 0.62 * L.size() + 0.1
	var z0 = 4.1 + w * 0.5
	for z in [z0 - w * 0.5, z0 + w * 0.5]:
		kvadr(Vector3(0.2, 1.05, z), Vector3(0.05, 2.1, 0.05), kov, false, 0.0, u)
	kvadr(Vector3(0.2, 1.45, z0), Vector3(0.05, 1.2, w), H._barva(Color(0.08, 0.26, 0.5)), false, 0.0, u)
	for st in [0.0, 1.0]:
		var tit = _lab(u, nazev.to_upper(), Vector3(0.2 + (0.028 if st == 0.0 else -0.028), 1.98, z0), PI * 0.5 if st == 0.0 else -PI * 0.5, 0.075, Color.WHITE)
		tit.pixel_size = minf(tit.pixel_size, w * 0.95 / maxf(1.0, ThemeDB.fallback_font.get_string_size(nazev.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x))
	for i in range(L.size()):
		var z = z0 - w * 0.5 + 0.36 + i * 0.62
		kvadr(Vector3(0.2, 1.4, z), Vector3(0.056, 1.02, 0.57), H._barva(Color(0.96, 0.95, 0.9)), false, 0.0, u)
		var od = odjezdy(jm, L[i]) if L[i] < 90 else [0, 0, 0]
		var s = ""
		for h in range(5, 23):
			s += "%2d │ %02d  %02d  %02d\n" % [h, od[0], od[1], od[2]]
		for st in [0.0, 1.0]:
			var x = 0.2 + (0.031 if st == 0.0 else -0.031)
			var ry = PI * 0.5 if st == 0.0 else -PI * 0.5
			_lab(u, "LINKA %s" % H.vlaky.cis(L[i]), Vector3(x, 1.85, z), ry, 0.07, Color(0.65, 0.08, 0.05))
			var sm = _lab(u, "směr " + CIL_L[L[i]].capitalize() + ((" (So–Ne nejede)" if jm in ["U Lomu", "Offroad", "Derby aréna", "Vrakoviště", "Benzinka"] else " (So–Ne Vozovna)") if L[i] == 24 else ""), Vector3(x, 1.775, z), ry, 0.036, Color(0.1, 0.1, 0.1))
			sm.pixel_size = minf(sm.pixel_size, 0.53 / ThemeDB.fallback_font.get_string_size(H.mesto.text_lab(sm), HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
			if L[i] == 1:
				smery.append(sm)
			var ra = _lab(u, s.strip_edges(false, true) if L[i] < 90 else "", Vector3(x, 1.325, z), ry, 0.0345, Color(0.08, 0.08, 0.1))
			if L[i] >= 90 or L[i] <= 11:
				vyv.append([ra, jm, L[i], sm, tr.origin])

func vyvesky():
	for q in vyv:
		var R = []
		if q[2] <= 11:               # vyveska plati pro svou stranu silnice
			var K = [100 + q[2], 200 + q[2]].filter(func(k): return H.vlaky.stavi_u(k, q[4]))
			for k in K:
				R.append_array(H.vlaky.odjezdy_linky(k, q[1], true).map(func(x): return fposmod(x[0], 1440.0)))
			if K.is_empty():
				_dej_text(q[0], "staví na\ndruhé straně\nsilnice")
				q[0].pixel_size *= 1.5
				continue
			_dej_text(q[3], "směr " + " / ".join(K.map(func(k): return H.vlaky.spoje[k]["dest"].capitalize())))
			q[3].pixel_size = 0.53 / maxf(330.0, ThemeDB.fallback_font.get_string_size(H.mesto.text_lab(q[3]), HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
		else:
			R = H.vlaky.odjezdy_linky(q[2], q[1]).map(func(x): return fposmod(x[0], 1440.0))
		R.sort()
		_dej_text(q[0], "\n".join(R.map(func(x): return H.vlaky.cas_text(x + 0.01))) if not R.is_empty() else "KONEČNÁ\npouze\nvýstup")
		q[0].pixel_size *= 1.5
		if q[2] in [90, 91] and q[1].begins_with("Hrad"):
			_dej_text(q[3], "směr Těsto, aut. nádraží" if q[2] == 90 else "směr Nádraží, Vozovna")
			q[3].pixel_size = 0.53 / ThemeDB.fallback_font.get_string_size(H.mesto.text_lab(q[3]), HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x

func _lab(u, s, p, ry, vel, c):
	var l = Label3D.new()
	l.text = " "                 # skutecny text dostane az u hrace, viz _process
	l.font_size = 48
	l.pixel_size = vel / 48.0
	l.outline_size = 0
	l.line_spacing = -10.0
	l.modulate = c
	l.position = p
	l.rotation.y = ry
	l.double_sided = false
	l.shaded = true
	l.visibility_range_end = 14.0
	l.set_meta("text", s)
	labky.append([l, u])
	return l

# popisky se do sveta pridaji, az kdyz je hrac pobliz (kresleni vsech naraz protahovalo start o nekolik sekund)
var labky = []
var labky_i = 0

func _process(_d):
	var cam = get_viewport().get_camera_3d()
	if cam == null:
		return
	var k = cam.global_position
	var nove = 0
	for j in range(mini(30 if H.easy else 80, labky.size())):
		if labky.is_empty() or nove >= (1 if H.easy else 5):
			return
		labky_i = labky_i % labky.size()
		var l = labky[labky_i][0]
		var u = labky[labky_i][1]
		if not is_instance_valid(l) or not is_instance_valid(u):
			if is_instance_valid(l):
				l.free()
		elif not u.is_inside_tree() or (u.global_transform * l.position).distance_to(k) > l.visibility_range_end + 15.0 and l.visibility_range_end > 0.0:
			labky_i += 1
			continue
		else:
			if l.text == " ":
				l.text = l.get_meta("text")
			u.add_child(l)
			nove += 1
		labky[labky_i] = labky[-1]
		labky.pop_back()

func _exit_tree():
	for q in labky:
		if is_instance_valid(q[0]):
			q[0].free()
	labky.clear()

# ------------------------------------------------------------ NAVIGACE SIPKOU
var sit = AStar2D.new()
var cile = []                 # poradi zastavek, kam me sipka vede
var nav_cesta = PackedVector2Array()
var nav_t = 0.0
var nav_u = null
var nav_mir = Vector2.ZERO    # misto, na ktere sipka prave ukazuje
var nav_m = 0.0               # kolik metru zbyva

func priprav_sit():
	var n = 0
	var kon = []
	for q in [[H._okruh(0.0, 4.0), true], [H._ctvrt(0.0), true], [Array(P), false], [H._okruh(0.0, 2.0, H.CT2), true], [H._okruh(0.0, 2.0, H.CT3), true], [Array(H._okruh(0.0, 2.0, H.CT4)).filter(func(b): return b.y > 151.0), false], [H.vlaky._dalnice_body(-242.0, -1298.0), false], [H._okruh(0.0, 2.0, H.HR1), true], [H._okruh(0.0, 2.0, H.HR2), true]]:
		var z = n
		for i in range(q[0].size()):
			sit.add_point(n, q[0][i])
			if i > 0:
				sit.connect_points(n - 1, n)
			n += 1
		if q[1]:
			sit.connect_points(n - 1, z)
		kon.append([z, n - 1])
	var hl = range(kon[0][0], kon[0][1] + 1)
	for a in [Vector2(-97, 64), Vector2(-97, 139)]:      # napojeni autobusove silnice
		sit.connect_points(_uzel(a, kon[2]), _uzel(a, kon[0]))
	var spoj = func(n, a, ra, b, rb):      # spojka s body po 3 m, at sipka vede po silnici
		var pred = _uzel(a, ra)
		var k = int(a.distance_to(b) / 3.0)
		for i in range(1, k):
			sit.add_point(n, a.lerp(b, float(i) / k))
			sit.connect_points(pred, n)
			pred = n
			n += 1
		if rb != null:
			sit.connect_points(pred, _uzel(b, rb))
		return n
	n = spoj.call(n, Vector2(88.5, 46.5), kon[0], Vector2(108.7, 27.3), kon[1])
	n = spoj.call(n, Vector2(104, -17), kon[1], Vector2(36, -17), null)      # trolejbusove parkoviste
	for sg in [-1, 1]:      # odbocky do Stareho Mesta ze spolecne ulice, z obou stran
		sit.connect_points(_uzel(Vector2(62 * sg, 150), kon[0]), _uzel(Vector2(69 * sg, 152.4), kon[5]))
		sit.connect_points(_uzel(Vector2(80 * sg, 149.3), kon[0]), _uzel(Vector2(75 * sg, 159), kon[5]))
	# dalnice: napojeni v Testu i v Hradejcine, odbocky do Kamenice a do Bohumina, ulice k domku
	sit.connect_points(_uzel(Vector2(-242, 127), kon[6]), _uzel(Vector2(-235, 128), kon[2]))
	sit.connect_points(_uzel(Vector2(-1298, 240), kon[6]), _uzel(Vector2(-1300, 240), kon[7]))
	for z in range(160, 324, 4):
		sit.connect_points(_uzel(Vector2(-1430, z), kon[7]), _uzel(Vector2(-1430, z), kon[8]))
	var bx = H.kraj.BX
	n = spoj.call(n, Vector2(bx, H.kraj.osa(bx)), kon[6], Vector2(bx, 134), null)
	n = spoj.call(n, Vector2(bx, H.kraj.osa(bx)), kon[6], Vector2(bx, 408), null)
	n = spoj.call(n, Vector2(-1560, 262), kon[8], Vector2(-1660, 262), null)
	# Baracky, okresni silnice, osady za prejezdy a cizi vozovna
	var ko2 = []
	for q in H.osada.osy.map(func(o): return [o, false]) + H.osada.okruhy().map(func(o): return [H._okruh(0.0, 2.0, o), true]):
		var z = n
		for i in range(q[0].size()):
			sit.add_point(n, q[0][i])
			if i > 0:
				sit.connect_points(n - 1, n)
			n += 1
		if q[1]:
			sit.connect_points(n - 1, z)
		ko2.append([z, n - 1])
	var nr = H.osada.osy.size()
	for q in [[8, 0, ko2[2]], [8, 1, ko2[2]], [6, 0, kon[4]], [6, 1, ko2[nr + 5]], [7, 0, ko2[nr + 5]], [7, 1, ko2[0]], [0, 0, kon[5]], [0, 1, ko2[nr]], [1, 0, ko2[nr]], [1, 1, ko2[nr + 1]], [2, 0, ko2[nr]], [2, 1, [kon[8][1] + 1, ko2[0][0] - 1]], [3, 0, [kon[8][1] + 1, ko2[0][0] - 1]], [3, 1, ko2[nr + 2]], [4, 0, kon[7]], [4, 1, ko2[nr + 3]], [5, 0, [kon[8][1] + 1, ko2[0][0] - 1]], [5, 1, ko2[nr + 4]]]:
		var b = ko2[q[0]][q[1]]
		sit.connect_points(b, _uzel(sit.get_point_position(b), q[2]))
	for x in range(124, 152, 4):      # spolecne ulice okruhu ctvrti
		sit.connect_points(_uzel(Vector2(x, 32), kon[1]), _uzel(Vector2(x, 32), kon[3]))
	for x in range(130, 156, 4):
		sit.connect_points(_uzel(Vector2(x, 112), kon[3]), _uzel(Vector2(x, 112), kon[4]))
	for q in [[Vector2(114, 97), kon[3], Vector2(114, 127), kon[4]], [Vector2(170, 97), kon[3], Vector2(170, 127), kon[4]], [Vector2(-1415, 150), kon[7], Vector2(-1445, 150), kon[8]], [Vector2(-1415, 330), kon[7], Vector2(-1445, 330), kon[8]]]:
		sit.connect_points(_uzel(q[0], q[1]), _uzel(q[2], q[3]))      # rovne pres krizovatku
	# vjezdy k halam, vrakovisti, derby
	for a in [[Vector2(-18, 22), 0], [Vector2(0, 22), 0], [Vector2(18, 22), 0], [Vector2(-256, 66), 2], [Vector2(-260, -25), 2], [Vector2(-105, 25), 2]]:
		sit.add_point(n, a[0])
		sit.connect_points(n, _uzel(a[0], kon[a[1]]))
		n += 1
	for a in [["Těsto hl. n.", 0], ["Nádraží Eko", -1], ["Nádraží Kamenice", -1], ["Bohumín nad Ještědem", -1], ["Těsto město", 1], ["Hradějčín", 8]]:
		var q = _zast(a[0])["p"]
		sit.add_point(n, Vector2(q.x, q.z))
		sit.connect_points(n, _uzel(Vector2(q.x, q.z), kon[a[1]] if a[1] >= 0 else [kon[8][1] + 1, n - 1]))
		n += 1
	silnice_sit(H.stavby.silnice)

var sil_uz = []              # uzly nove silnice pred hlavnim nadrazim
func silnice_sit(n):
	if sit.get_point_count() == 0:
		return
	# do dne 14 je silnice zavrena, sipky po ni nesmi vest
	if sil_uz.is_empty():
		var id = 0
		for i in sit.get_point_ids():
			id = maxi(id, i + 1)
		var L = H.vlaky._oblouky([[-75, 36, 0], [-75, -60, 13], [112, -60, 0]])
		var R = H.vlaky.rovnomerne(L, 3.0, false)
		var a = sit.get_closest_point(Vector2(-75, 40))
		var b = sit.get_closest_point(Vector2(121, -56))
		for i in range(R.size()):
			sit.add_point(id + i, R[i])
			sil_uz.append(id + i)
			if i > 0:
				sit.connect_points(id + i - 1, id + i)
		sit.connect_points(sil_uz[0], a)
		sit.connect_points(sil_uz[-1], b)
	for i in sil_uz:
		sit.set_point_disabled(i, not n)

func _uzel(q, r):
	var m = 1e9
	var o = r[0]
	for i in range(r[0], r[1] + 1):
		var d = sit.get_point_position(i).distance_squared_to(q)
		if d < m:
			m = d
			o = i
	return o

func _sipky():
	nav_u = MultiMeshInstance3D.new()
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for t in [[Vector3(0, 0, -1.1), Vector3(1.1, 0, 0.5), Vector3(0, 0, -0.1)], [Vector3(0, 0, -1.1), Vector3(0, 0, -0.1), Vector3(-1.1, 0, 0.5)]]:
		for v in t:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = st.commit()
	mm.instance_count = 10
	mm.visible_instance_count = 0
	nav_u.multimesh = mm
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.1, 0.95, 0.45, 0.85)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	nav_u.material_override = m
	nav_u.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nav_u.custom_aabb = AABB(Vector3(-600, -5, -600), Vector3(1200, 30, 1200))
	add_child(nav_u)

var strana = {}              # zastavka -> 0 nebo 1: ktera z dvojice lezi vpravo ve smeru jizdy
func _zast(jm) -> Variant:
	var k = strana.get(jm, 0)
	var prvni : Variant = null
	for z in H.zastavky + H.vlaky.stanice:
		if z["jm"] == jm:
			if k == 0:
				return z
			if prvni == null:
				prvni = z
			k -= 1
	return prvni

func _zast_blizko(jm, p):
	# nejblizsi z obou nastupist te jmena
	var o : Variant = _zast(jm)
	for z in H.zastavky:
		if z["jm"] == jm and z["p"].distance_squared_to(p) < o["p"].distance_squared_to(p):
			o = z
	return o

func _vyber_stranu(jm):
	# cesta k zastavce skoncila: lezi po prave ruce? jinak plati ta naproti
	var z : Variant = _zast(jm)
	if z == null or not z.has("proti") or _kde().distance_to(z["p"]) < 26.0 or nav_cesta.size() < 4:
		return
	if H.zastavky.filter(func(q): return q["jm"] == jm).size() < 2:
		return
	var n = nav_cesta.size()
	var d = nav_cesta[n - 2] - nav_cesta[n - 4]
	var o = Vector2(z["p"].x, z["p"].z) - nav_cesta[n - 2]
	if d.length() > 0.5 and Vector2(-d.y, d.x).normalized().dot(o) < -2.0:
		strana[jm] = 1 - strana.get(jm, 0)
		nav_t = 0.0

# --- vedeni po lince: kdyz sedim v trolejbusu nebo autobusu, sipka me sama vede od zastavky k zastavce
var l_zap = true
var l_cil = ""
var l_klic = ""              # vuz + linka + smer, pro ktere je cil vybrany
var l_u = false              # uz stojim nebo projizdim zastavkou
var l_obs = false            # zastavka obslouzena (otevrene dvere)

func cil_ted():
	return cile[0] if not cile.is_empty() else (l_cil if H.v_aute != null else "")

func linka_znovu():
	l_klic = ""
	nav_t = 0.0

func linka_prepni():
	l_zap = not l_zap
	l_cil = ""
	linka_znovu()
	H.uloz()
	nav_panel(H.hud.sez_str)

func _l_zastavky(v):
	# zastavky, na ktere vuz dojede (bez baterie jen ty pod trolejemi)
	var L = v.zastavky_linky()
	if L.is_empty() and v.led["vlastni"]:
		L = v.zast_ted()
	return L.filter(func(j):
		var z : Variant = _zast(j)
		return z != null and not H.uzav.zrusena(j) and (v.druh != "trolejbus" or v.bat_pohon or H.trolej_blizko(z["p"]) < 14.0))

var l_dojezd = false         # jede se teprve na prvni zastavku
func _linka_krok():
	var v = H.v_aute
	if not l_zap or v == null or v.druh == "auto" or v.mimo():
		l_cil = ""
		return
	var kl = "%s %d %s" % [v.typ, v.linka, v.bat_pohon]
	if kl != l_klic:             # nasedl jsem nebo prepnul linku: zacne se nejblizsi zastavkou pred vozem
		l_klic = kl
		var L = _l_zastavky(v)
		l_cil = ""
		l_dojezd = false
		var m = 1e9
		if v.has_meta("l_kam") and v.get_meta("l_kam")[0] == v.linka and v.get_meta("l_kam")[1] == H.vlaky.den and v.get_meta("l_kam")[2] in L:
			l_cil = v.get_meta("l_kam")[2]          # vystoupil jsem uprostred linky a zase nastoupil
			l_dojezd = v.get_meta("l_kam")[3]
		elif v.cislo() == "24" and not v.led["vlastni"] and not H.trasa_plati() and not L.is_empty():
			if v.zpatky:
				v.otoc_linku()
				L = _l_zastavky(v)
			l_cil = L[0]                     # linka 24 zacina u Velkeho kruhaku, ven se jede bez cestujicich
			l_dojezd = true
		for j in (L if l_cil == "" else []):
			var s = _zast_blizko(j, v.global_position)["p"] - v.global_position
			var d = s.length() * (1.0 if s.length() < 13.0 or s.dot(-v.global_basis.z) > -4.0 else 2.0)
			if d < m:
				m = d
				l_cil = j
		l_u = false
		l_obs = false
		nav_t = 0.0
		if l_cil != "":
			H.zprava(("Linka %s: " % v.cislo() if v.cislo() != "" else "") + "jeď podle zelených šipek na zastávku " + H.stavby.nazev(l_cil) + (". Tam linka začíná." if l_dojezd else ""), 5.0)
	if l_cil == "":
		return
	v.set_meta("l_kam", [v.linka, H.vlaky.den, l_cil, l_dojezd])
	var d = v.global_position.distance_to(_zast_blizko(l_cil, v.global_position)["p"])
	if d < 13.0:
		if not l_u:
			H.sef.u_zastavky(l_cil, v)
		l_u = true
		if v.otevreno("d1") and absf(v.rychlost()) < 1.0:
			l_obs = true
		elif l_obs:              # zavrel jsem dvere, jede se dal
			_l_dalsi(v)
	elif l_u and d > 17.0:
		_l_dalsi(v)

func _l_dalsi(v):
	if not l_obs:
		H.zprava("Zastávku %s jsi projel" % l_cil, 3.0)
	l_u = false
	l_obs = false
	l_dojezd = false
	nav_t = 0.0
	var L = _l_zastavky(v)
	var i = L.find(l_cil)
	if L.size() < 2 or i < 0:
		l_klic = ""
		return
	if i == L.size() - 1:        # konecna: linka se otoci a jede zpatky
		if v.led["vlastni"] or H.trasa_plati():
			l_cil = L[0]
			return
		v.otoc_linku()
		var Z = _l_zastavky(v)       # zpatky muze linka jet jinudy
		var k = Z.find(l_cil)
		l_cil = Z[k + 1] if k >= 0 and k + 1 < Z.size() else L[i - 1]
		H.zprava("Konečná! Jedeš zpátky, směr %s. Další zastávka: %s" % [H.stavby.nazev(Z[-1]), l_cil], 5.0)
		return
	l_cil = L[i + 1]
	H.zprava("Další zastávka: " + l_cil, 3.5)

# Ve voze se cesta vybere jednou a pak se drzi. Kdyby se hledala porad znovu, u krizovatky a na kruhaku
# by si ji sipky rozmyslely a vodily by dokola. Nova cesta je az pri novem cili, nebo kdyz z ni sjedu.
var nav_kl = ""
var nav_mimo = 0
var nav_zad = Vector2.ZERO

func _drz_cestu(ct, p):
	var kl = "%s|%d|%s|%s" % [ct, H.v_aute.get_instance_id(), cile.is_empty(), H.v_aute.bat_pohon]
	if kl == nav_kl and nav_cesta.size() > 1:
		# kde na ceste jsem: hleda se jen kousek dopredu, co je za mnou, se zahodi
		var m = 1e9
		var kde = 0
		var ujeto = 0.0
		var C = [nav_zad] + Array(nav_cesta)      # nav_zad = bod, ktery uz mam za sebou
		for i in range(C.size() - 1):
			var d = Geometry2D.get_closest_point_to_segment(p, C[i], C[i + 1]).distance_to(p)
			if d < m - 0.01:
				m = d
				kde = i
			ujeto += (p if i == 0 else C[i]).distance_to(C[i + 1])
			if ujeto > 45.0:
				break
		nav_mimo = nav_mimo + 1 if m > 13.0 else 0
		if nav_mimo < 3:
			for i in range(mini(kde, nav_cesta.size() - 1)):
				nav_zad = nav_cesta[0]
				nav_cesta.remove_at(0)
			return
	nav_mimo = 0
	nav_kl = kl
	nav_zad = p
	for k in range(2):
		var z = _zast(ct)
		var c = Vector2(z["p"].x, z["p"].z)
		nav_cesta = _cesta(p, c)
		nav_cesta.append(c)
		var s = strana.get(ct, 0)
		if k == 0:
			_vyber_stranu(ct)
		if strana.get(ct, 0) == s:
			break
	while nav_cesta.size() > 2 and p.distance_to(nav_cesta[1]) < nav_cesta[0].distance_to(nav_cesta[1]) + 1.0:
		nav_zad = nav_cesta[0]
		nav_cesta.remove_at(0)

func _cesta(p, c):
	# cesta po silnici; dlouhy vuz se neotaci na miste a bez baterie musi zustat pod trolejemi
	var v = H.v_aute
	var trol = v != null and v.druh == "trolejbus" and not v.bat_pohon
	if trol != sit_trol:
		sit_trol = trol
		for i in sit.get_point_ids():
			var q = sit.get_point_position(i)
			sit.set_point_weight_scale(i, 12.0 if trol and H.trolej_blizko(Vector3(q.x, 0, q.y)) > 4.0 else 1.0)
	var o = p
	if v != null:               # jede se pravym pruhem, uzly jsou na ose silnice vlevo
		o -= Vector2(v.global_basis.x.x, v.global_basis.x.z) * 2.2
	if v != null and cile.is_empty():
		var f = Vector2(-v.global_basis.z.x, -v.global_basis.z.z)
		for r in [18.0, 9.0, 5.0]:      # silnice hned za vozem neni; kdyz pak cil nejde dojet, staci kratsi kus
			var vyp = []
			for i in sit.get_point_ids():
				var s = sit.get_point_position(i) - p
				if s.length() < r and s.dot(f) < -1.0 and not sit.is_point_disabled(i):
					sit.set_point_disabled(i, true)
					vyp.append(i)
			var R = sit.get_point_path(sit.get_closest_point(o), sit.get_closest_point(c))
			for i in vyp:
				sit.set_point_disabled(i, false)
			if not R.is_empty():
				return R
	return sit.get_point_path(sit.get_closest_point(o), sit.get_closest_point(c))

var sit_trol = false

func _kde():
	return H.v_aute.global_position if H.v_aute != null else H.hrac.global_position

func _navigace(delta):
	var hud = H.hud
	_linka_krok()
	var ct = cil_ted()
	if ct == "" or hud.skup["menu"].visible:
		nav_u.multimesh.visible_instance_count = 0
		hud.sipka_ukaz(false)
		return
	var z : Variant = _zast(ct)
	var p3 = _kde()
	var p = Vector2(p3.x, p3.z)
	var c = Vector2(z["p"].x, z["p"].z)
	var stoji = H.v_aute == null or absf(H.v_aute.rychlost()) < 1.5
	var bz = _zast_blizko(ct, p3)["p"]
	if not cile.is_empty() and p.distance_to(Vector2(bz.x, bz.z)) < 10.9 and stoji:
		var jm = cile.pop_front()
		H.zvuk3("cvak", p3)
		H.zprava("Jsi v cíli: " + jm + (". Další: " + cile[0] if not cile.is_empty() else ". To byla poslední vybraná zastávka."), 5.0)
		nav_t = 0.0
		H.uloz()
		return
	nav_t -= delta
	if nav_t <= 0.0:
		nav_t = 0.3
		if H.v_aute == null:
			nav_cesta = _cesta(p, c)
			nav_cesta.append(c)
			nav_kl = ""
			while nav_cesta.size() > 2 and p.distance_to(nav_cesta[1]) < nav_cesta[0].distance_to(nav_cesta[1]) + 1.0:
				nav_cesta.remove_at(0)
		else:
			_drz_cestu(ct, p)
			z = _zast(ct)
			c = Vector2(z["p"].x, z["p"].z)
		nav_m = p.distance_to(nav_cesta[0])
		for i in range(nav_cesta.size() - 1):
			nav_m += nav_cesta[i].distance_to(nav_cesta[i + 1])
	# sipky na silnici po 5 m a smerova sipka na displeji
	var B = [p]
	B.append_array(Array(nav_cesta))
	var mm = nav_u.multimesh
	var k = 0
	var dal = 7.0
	var ujeto = 0.0
	var mir = c
	var mam = false
	for i in range(B.size() - 1):
		var d = B[i].distance_to(B[i + 1])
		while dal <= ujeto + d and k < 10 and d > 0.01:
			var q = B[i].lerp(B[i + 1], (dal - ujeto) / d)
			var s = (B[i + 1] - B[i]).normalized()
			if i > 0 and i < B.size() - 2 and ct != "" and cile.is_empty():      # sipky v pravem pruhu, pod spravnou troleji
				q += Vector2(-s.y, s.x) * 2.2
			if not mam and dal >= 12.0:
				mir = q
				mam = true
			mm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, atan2(-s.x, -s.y)), Vector3(q.x, zem(q.x, q.y) + 0.12, q.y)))
			k += 1
			dal += 5.0
		ujeto += d
		if k >= 10:
			break
	mm.visible_instance_count = k
	nav_mir = mir
	var kam = get_viewport().get_camera_3d()
	var f = -kam.global_basis.z
	var s2 = (mir - p)
	hud.sipka_ukaz(true, wrapf(atan2(s2.x, -s2.y) - atan2(f.x, -f.z), -PI, PI), _l_popis(stoji) if cile.is_empty() else "%s  %d m%s" % [cile[0], int(nav_m), "" if cile.size() < 2 else "   (další: %s)" % cile[1]])

func _l_popis(stoji):
	var v = H.v_aute
	var s = ("Linka %s   " % v.cislo() if v.cislo() != "" else "") + l_cil
	if l_u and stoji:
		return s + ("   zavři dveře a jeď" if l_obs else "   OTEVŘI DVEŘE")
	return s + "  %d m" % int(nav_m)

func nav_panel(s = 0):
	var R = [["VÉST PO LINCE: " + ("ZAPNUTO" if l_zap else "VYPNUTO"), linka_prepni, Color(0.1, 0.45, 0.2, 0.95) if l_zap else Color(0.3, 0.3, 0.32, 0.95)]]
	for z in H.zastavky.filter(func(q): return not q["proti"]) + H.vlaky.stanice:
		var i = cile.find(z["jm"])
		R.append([("%d.  " % (i + 1) if i >= 0 else "") + z["jm"], nav_klik.bind(z["jm"]), Color(0.1, 0.45, 0.2, 0.95) if i >= 0 else (Color(0.12, 0.2, 0.24, 0.95) if z.has("ceka") else Color(0.36, 0.16, 0.06, 0.95))])
	H.hud.seznam("KAM TĚ MÁ VÉST ŠIPKA? Ťukni na zastávky v pořadí, jak je chceš projet.", R, ["ZRUŠIT VÝBĚR", nav_smaz], s)

func nav_klik(jm):
	if jm in cile:
		cile.erase(jm)
	else:
		cile.append(jm)
	nav_t = 0.0
	nav_panel(H.hud.sez_str)

func nav_smaz():
	cile.clear()
	nav_panel()

# ------------------------------------------------------------ PENIZE, DILY, SKLAD, OBCHOD
const UNIV = ["motor", "chladic", "baterie", "vyfuk", "kolo_pl", "kolo_pp", "kolo_zl", "kolo_zp"]
const CENA = {"motor": 9000, "chladic": 1500, "baterie": 900, "vyfuk": 1100, "kolo": 800, "sklo": 1300, "dvere": 2400, "kapota": 1900, "kufr": 1700, "palubka": 2600, "sed": 1800, "svetla": 950, "naraz": 1000, "napravy": 4200}
const CENA_L = 38
const SKLAD_MAX = 200

func plat(kc):
	penize = maxi(0, penize + kc)
	H.hud.penize(penize)

func jm_dilu(q):
	var jm = q["id"]
	for d in Vozidlo.seznam_dilu(q["typ"]):
		if d[0] == q["id"]:
			jm = d[1]
	if q["id"] == "motor":
		jm = Vozidlo.TYPY[q["typ"]].get("motor", jm)
	elif q["id"].begins_with("kolo_"):
		jm = "Kolo"
	return jm + " (" + H.KRATCE[q["typ"]].capitalize() + ")"

func cena(q, prodej = false):
	if q["typ"] == "t89":
		return int(round(H.kus.cena(q["id"]) * (0.3 + 0.7 * q["z"]) * (0.45 if prodej else 1.0) / 10.0)) * 10
	var c = 1200
	for k in CENA:
		if q["id"].begins_with(k):
			c = CENA[k]
			break
	if q["id"] == "motor":
		c = int(CENA["motor"] * Vozidlo.TYPY[q["typ"]]["sila"] / 4300.0)
	return int(round(c * (0.3 + 0.7 * q["z"]) * (0.45 if prodej else 1.0) / 10.0)) * 10

func sedi(q, v):
	# jde tenhle dil do tohohle vozu?
	if q != null and v != null and v.typ == "t89" and q["id"] == "motor" and q["typ"] == "c10":
		return true              # do vlastni T89 patri motor z Rys City 10
	if q == null or v == null or Vozidlo.DRUH[q["typ"]] != v.druh or not v.dily.has(q["id"]):
		return false
	return q["typ"] == v.typ or q["id"] in UNIV

func do_ruky(q):
	nese = q
	if nese_u != null:
		nese_u.queue_free()
		nese_u = null
	if q == null:
		return
	var uz = null
	for d in Vozidlo.seznam_dilu(q["typ"]):
		if d[0] == q["id"]:
			uz = d[2][0]
	var s = load("res://models/" + q["typ"] + ".glb").instantiate()
	var u = s.find_child(uz, true, false) if uz != null else null
	nese_u = Node3D.new()
	if u != null:
		u.get_parent().remove_child(u)
		u.owner = null
		u.transform = Transform3D.IDENTITY
		var b = AABB()
		var prvni = true
		var L = u.find_children("*", "MeshInstance3D", true, false)
		if u is MeshInstance3D:
			L.append(u)
		for mi in L:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var x = Transform3D.IDENTITY
			var r = mi
			while r != u:
				x = r.transform * x
				r = r.get_parent()
			b = x * mi.get_aabb() if prvni else b.merge(x * mi.get_aabb())
			prvni = false
		var k = minf(1.0, 0.62 / maxf(b.size.x, maxf(b.size.y, b.size.z)))
		u.transform = Transform3D(Basis(Vector3.UP, 0.6).scaled(Vector3.ONE * k), Vector3.ZERO)
		u.position = -(u.basis * b.get_center())
		nese_u.add_child(u)
	s.free()
	nese_u.position = Vector3(0.12, -0.42, -0.85)
	H.hrac.kam.add_child(nese_u)

func uloz_do_skladu(q):
	if sklad.size() >= SKLAD_MAX:
		H.zprava("Sklad je plný. Něco prodej v bazaru.")
		return false
	sklad.append(q)
	return true

func vezmi(v, id):
	# dil z vraku do ruky
	if nese != null:
		H.zprava("Máš plné ruce. Dones díl ke svému autu a nalož ho.")
		return
	var d = v.dily[id]
	d["je"] = false
	for u in d["uzly"]:
		u.visible = false
	do_ruky({"id": id, "typ": d.get("typ", v.typ), "z": v.stav_dilu(id)})
	H.zvuk3("utah", v.global_position)
	H.zprava("Máš v ruce: " + jm_dilu(nese) + ", stav %d %%" % int(nese["z"] * 100))
	H.uloz()

func nalozit():
	if nese != null and uloz_do_skladu(nese):
		H.zprava(jm_dilu(nese) + " je naložený. Najdeš ho v hale pod tlačítkem SKLAD DÍLŮ.")
		do_ruky(null)
		H.zvuk3("dvere", H.hrac.global_position)
		H.uloz()

func vlozit():
	var v = H.vuz_v_dilne()
	if not sedi(nese, v):
		return
	var id = nese["id"]
	if id.begins_with("kolo_"):         # kolo sedi kamkoliv: nejdriv prazdne misto, pak nejhorsi
		var m = 9.0
		for k in ["kolo_pl", "kolo_pp", "kolo_zl", "kolo_zp"]:
			var s = v.stav_dilu(k) if v.dily[k]["je"] else -1.0
			if s < m:
				m = s
				id = k
	var c = v.jde_na(id)
	if c != "":
		H.zprava("Nejdřív namontuj: " + c)
		return
	var d = v.dily[id]
	var stary = null
	if d["je"]:
		stary = {"id": id, "typ": d.get("typ", v.typ), "z": v.stav_dilu(id)}
	elif v.typ == "t89" and not d.get("pryc", false):          # lezel na podlaze
		stary = {"id": id, "typ": d.get("typ", v.typ), "z": v.stav_dilu(id)}
	v.vymen_dil(id, nese["typ"], nese["z"])
	H.zprava("Namontováno: " + jm_dilu(nese) + (". Starý díl je ve skladu." if stary != null else ""), 4.5)
	if stary != null:
		uloz_do_skladu(stary)
	do_ruky(null)
	H.zvuk3("utah", v.global_position)
	H.uloz()

func sklad_panel(s = 0):
	var R = []
	for i in range(sklad.size()):
		R.append(["%s  %d %%" % [jm_dilu(sklad[i]), int(sklad[i]["z"] * 100)], sklad_vem.bind(i), Color(0.12, 0.2, 0.24, 0.95)])
	H.hud.seznam("SKLAD DÍLŮ: ťukni a vezmeš díl do ruky" if not R.is_empty() else "SKLAD JE PRÁZDNÝ. Díly najdeš na vrakovišti nebo koupíš v bazaru.", R, null, s)

func sklad_vem(i):
	var q = sklad[i]
	sklad.remove_at(i)
	if nese != null:
		sklad.append(nese)
	do_ruky(q)
	H.hud.sez_zavri()
	H.zprava("V ruce: " + jm_dilu(q) + ". Dojdi k vozu a zmáčkni NAMONTOVAT.")

func obchod(_s = 0):
	var R = []
	for t in H.KRATCE:
		if t == "t89":
			R.append(["DÍLY T89\nskelet a všechny součástky", H.kus.obchod, Color(0.55, 0.12, 0.1, 0.95)])
		if Vozidlo.DRUH[t] != "trolejbus":
			R.append([H.KRATCE[t], obchod_typ.bind(t, 0), Color(0.4, 0.1, 0.07, 0.95) if Vozidlo.DRUH[t] == "auto" else Color(0.4, 0.24, 0.07, 0.95)])
	H.hud.seznam("BAZAR DÍLŮ: z jakého vozu chceš díl?   Máš %d Kč" % penize, R, ["PRODAT ZE SKLADU", prodej])

func obchod_typ(t, s):
	var R = []
	var D = Vozidlo.DILY_AUTO if Vozidlo.DRUH[t] == "auto" else Vozidlo.EXTRA["autobus"] + Vozidlo.DILY_BUS
	var L = []
	for d in D:
		if d[0] in ["kolo_pp", "kolo_zl", "kolo_zp"] or (d[0] == "sklo_z" and t in ["zetax", "carosa"]):
			continue
		var q = {"id": d[0], "typ": t, "z": 1.0}
		if d[0] in UNIV:
			L.push_front(q)
		else:
			L.append(q)
	for q in L:
		R.append(["%s\n%d Kč" % [jm_dilu(q).get_slice(" (", 0), cena(q)], kup.bind(q), Color(0.1, 0.36, 0.2, 0.95) if cena(q) <= penize else Color(0.25, 0.25, 0.25, 0.95)])
	H.hud.seznam("%s: nové díly   Máš %d Kč   (motor, chladič, baterie, výfuk a kola sedí i do jiných vozů)" % [H.KRATCE[t], penize], R, ["JINÝ VŮZ", obchod], s)

func kup(q):
	var c = cena(q)
	if c > penize:
		H.zprava("Nemáš dost peněz. Vyděláš vožením cestujících, v derby nebo prodejem dílů.")
		return
	if nese != null and sklad.size() >= SKLAD_MAX:
		H.zprava("Máš plné ruce i sklad.")
		return
	plat(-c)
	H.zvuk3("kasa", H.hrac.global_position)
	if nese == null:
		do_ruky(q.duplicate())
		H.zprava("Koupeno: " + jm_dilu(q) + ". Máš ho v ruce, dones ho k autu.")
	else:
		sklad.append(q.duplicate())
		H.zprava("Koupeno: " + jm_dilu(q) + ". Ruce máš plné, jede rovnou do skladu.")
	obchod_typ(q["typ"], H.hud.sez_str)
	H.uloz()

func prodej_t89():
	var kc = 0
	var n = 0
	for q in sklad:
		if q["typ"] == "t89":
			kc += cena(q, true)
			n += 1
	sklad = sklad.filter(func(q): return q["typ"] != "t89")
	plat(kc)
	H.zvuk3("kasa", H.hrac.global_position)
	H.zprava("Prodáno %d dílů z T89 za %d Kč." % [n, kc], 5.0)
	prodej()
	H.uloz()

func prodej(s = 0):
	var R = []
	var T = sklad.filter(func(q): return q["typ"] == "t89")
	if T.size() > 1:
		var kc = 0
		for q in T:
			kc += cena(q, true)
		R.append(["VŠECHNY DÍLY T89 (%d)\nza %d Kč" % [T.size(), kc], prodej_t89, Color(0.55, 0.12, 0.1, 0.95)])
	if nese != null:
		R.append(["Z RUKY: %s  %d %%\nza %d Kč" % [jm_dilu(nese), int(nese["z"] * 100), cena(nese, true)], prodat.bind(-1), Color(0.42, 0.3, 0.02, 0.95)])
	for i in range(sklad.size()):
		R.append(["%s  %d %%\nza %d Kč" % [jm_dilu(sklad[i]), int(sklad[i]["z"] * 100), cena(sklad[i], true)], prodat.bind(i), Color(0.42, 0.24, 0.02, 0.95)])
	H.hud.seznam("PRODAT: ťukni na díl   Máš %d Kč" % penize, R, ["KOUPIT", obchod], s)

func prodat(i):
	var q : Variant = nese
	if i >= 0:
		q = sklad[i]
	plat(cena(q, true))
	H.zvuk3("kasa", H.hrac.global_position)
	if i < 0:
		do_ruky(null)
	else:
		sklad.remove_at(i)
	prodej(H.hud.sez_str)
	H.uloz()

# ------------------------------------------------------------ VRAKY
# [typ, x, z, natoceni, naklon, chybejici dily, stav motoru, narazy]
const VRAKY = [
	["zeta", "auto", -296, 48, 0.4, 0.0, ["kolo_pl", "kapota", "sklo_p", "svetla_p"], 0.55, [[0, 0.5, -2, 9, 0.5]]],
	["zetax", "zetax", -288, 47, 2.6, 0.05, ["dvere_pl", "kolo_zp"], 0.72, [[0.8, 0.6, -0.4, 10, 0.4]]],
	["carosa", "carosa", -280, 46, -0.5, 0.0, ["kolo_pp", "kolo_zp", "naraz_p"], 0.4, [[-0.4, 0.6, -1.9, 12, 0.8]]],
	["lux", "lux", -297, 62, 1.7, -0.04, ["sklo_z", "kufr", "kolo_zl"], 0.66, [[0, 0.6, 2.2, 11, 0.7]]],
	["lux2", "lux2", -286, 63, 0.2, 0.0, ["dvere_pp", "svetla_p", "baterie"], 0.8, [[-0.8, 0.6, 0.3, 12, 0.5]]],
	["zeta2", "auto", -297, 74, 3.0, PI, ["kolo_pl", "kolo_pp", "sklo_p", "sklo_z"], 0.35, [[0, 1.4, 0, 9, 0.8]]],
	["lux2000", "lux2000", -272, 76, -2.2, 0.0, ["naraz_z", "kolo_zl", "sklo_p"], 0.62, [[0.3, 0.6, -2.1, 14, 0.7]]]]
var vraky = {}                # klic -> Vozidlo
var vraky_s = {}              # klic -> seznam dilu, ktere uz jsem vzal
var vr_t = 0.0

func _vraky(delta):
	vr_t -= delta
	if vr_t > 0.0:
		return
	vr_t = 0.35
	var p = _kde()
	var d = Vector2(p.x + 280, p.z - 66).length()
	if d > 190.0:
		for k in vraky:
			vraky[k].queue_free()
		if not vraky.is_empty():
			vraky.clear()
			H.cil = null
			H.cil_v = null
		return
	if d > 130.0:
		return
	for w in VRAKY + H.zav.na_prodej():
		if not vraky.has(w[0]):
			_vrak(w)
			return

func _vrak(w):
	var v = Vozidlo.new()
	add_child(v)
	v.vrak = true
	v.freeze = true
	v.priprav(w[1], H)
	var hn = -0.14 if w[5] < 1.0 else 1.42
	v.global_transform = Transform3D(Basis(Vector3.UP, w[4]) * Basis(Vector3.BACK, w[5]), Vector3(w[2], hn, w[3]))
	v.force_update_transform()
	var vzato = vraky_s.get(w[0], [])
	seed(hash(w[0]))
	for id in v.dily:
		var q = v.dily[id]
		q["zdravi"] = q["max"] * (w[7] if id == "motor" else randf_range(0.3, 0.9))
		if id in w[6] or id in vzato:
			q["je"] = false
			for u in q["uzly"]:
				u.visible = false
	v.lakuj(v.T["lak"].lerp(Color(0.36, 0.2, 0.1), 0.35))
	v.set_overlay(H.mat_rez)
	v._nacti_bouly(w[8])
	if v.druh != "auto":
		v.cislo_vozu(H.zav.VR[w[1]][0])
	vraky[w[0]] = v

func vsechny_cile():
	return H.vozy.values() + vraky.values()

func vzato(v, id):
	for k in vraky:
		if vraky[k] == v:
			if not vraky_s.has(k):
				vraky_s[k] = []
			vraky_s[k].append(id)

# ------------------------------------------------------------ LIS
var lis_d = null
var lisuje = false
var drzeni = 0.0

func v_lisu():
	var v = H.v_aute
	return v != null and v.druh == "auto" and not lisuje and Vector2(v.global_position.x - LIS.x, v.global_position.z - LIS.z).length() < 2.6 and absf(v.rychlost()) < 1.0

func slisuj():
	var v = H.v_aute
	lisuje = true
	H.vystoupit(true)
	H.hrac.global_position = LIS + Vector3(6.5, 0.1, 0)
	H.hrac.yaw = PI * 0.5
	v.bezi = false
	v.freeze = true
	v.vrak = true
	var kde = v.global_transform
	H.zvuk3("lis", LIS, 2.0)
	var tw = create_tween()
	tw.tween_property(lis_d, "position:y", 1.6, 1.2)
	tw.tween_callback(func():
		H.zvuk3("naraz", LIS, 4.0, 0.7)
		H.zvuk3("sklo", LIS, 2.0)
		H.strepy(LIS + Vector3(0, 1, 0))
		H.otres = 0.6)
	tw.tween_method(func(k):
		lis_d.position.y = lerpf(1.6, 0.62, k)
		if is_instance_valid(v):
			v.mdl.scale = Vector3(1.0 - 0.1 * k, 1.0 - 0.74 * k, 1.0)
			for w in v.kola.values():
				w.get_child(0).scale = Vector3(1, 1.0 - 0.6 * k, 1), 0.0, 1.0, 1.8)
	tw.tween_interval(0.6)
	tw.tween_property(lis_d, "position:y", 3.9, 1.4)
	tw.tween_callback(_slisovano.bind(v))

func _slisovano(v):
	var n = 0
	var L = []
	for id in v.poradi:
		if v.typ == "t89" and not id in ["motor", "baterie", "kapota", "naraz_z", "kolo_pl", "kolo_pp", "kolo_zl", "kolo_zp"]:
			continue             # drobnosti z T89 lis neseti
		if v.dily[id]["je"] and v.stav_dilu(id) > 0.3 and id != "napravy" and not id.begins_with("sklo"):
			L.append(id)
	L.shuffle()
	for id in L.slice(0, 7):
		if sklad.size() < SKLAD_MAX:
			sklad.append({"id": id, "typ": v.dily[id].get("typ", v.typ), "z": v.stav_dilu(id) * 0.9})
			n += 1
	var kc = int(v.T["hmot"] * 1.6 / 10.0) * 10
	plat(kc)
	kvadr(Vector3(-292.0 + (kostek % 4) * 2.6, 0.4 + (kostek / 4 % 4) * 0.8, 82), Vector3(1.6, 0.8, 2.3), H._barva(v.barva.darkened(0.25)), true, randf_range(-0.15, 0.15))
	kostek += 1
	# v hale ceka stejny vuz znovu rozlozeny na dily
	H.novy_po_lisu(v.druh)
	lisuje = false
	H.zvuk3("kasa", LIS)
	H.zprava("Slisováno! Šrot vynesl %d Kč a do skladu přišlo %d dílů. V hale 1 čeká nová stavebnice." % [kc, n], 7.0)
	H.uloz()

var kostek = 0

# ------------------------------------------------------------ BENZINKA
var pumpa_zv = null

func u_pumpy() -> Variant:
	var v = H.v_aute
	if v == null:
		for m in H.vozy:
			if H.vozy[m].global_position.distance_to(H.hrac.global_position) < 6.0:
				v = H.vozy[m]
	if v == null or v.druh == "trolejbus" or absf(v.rychlost()) > 0.8:
		return null
	return v if H.stavby.v_pumpe(v.global_position) else null

func _tankuj(v, delta):
	var litr = delta * 6.0
	var c = litr * CENA_L
	if v.palivo >= 100.0 or penize < 1 or v.bezi:
		return false
	v.palivo = minf(100.0, v.palivo + litr / (0.5 if v.druh == "auto" else 2.0))
	dluh += c
	if dluh >= 1.0:
		plat(-int(dluh))
		dluh -= int(dluh)
	return true

var dluh = 0.0

# ------------------------------------------------------------ DERBY V BLATE
const SOUPERI = ["auto", "zetax", "carosa", "lux"]
var souperi = []              # [{v, t_stoji, couva, cil, ven}]
var derby = 0                 # 0 nic, 1 odpocet, 2 jede se, 3 konec
var derby_t = 0.0
var poradi = 0

func v_derby():
	return ell(_kde().x, _kde().z) < 0.95

func derby_start():
	var v = H.v_aute
	if v == null or v.druh != "auto" or derby in [1, 2]:
		return
	_derby_uklid()
	derby = 1
	derby_t = 4.0
	v.global_transform = Transform3D(Basis(Vector3.UP, PI), Vector3(DERBY.x, 0.35, DERBY.y + 28))
	v.linear_velocity = Vector3.ZERO
	v.angular_velocity = Vector3.ZERO
	v.minv = Vector3.ZERO
	v.naraz_cd = 1.0
	H.zprava("DERBY! Vyřaď soupeře nárazy, ale šetři si motor.", 4.0)

func _derby_uklid():
	for s in souperi:
		if is_instance_valid(s["v"]):
			for x in s["v"].volne:
				if is_instance_valid(x):
					x.queue_free()
			s["v"].queue_free()
	souperi.clear()
	derby = 0

func _derby_krok(delta):
	if derby == 0:
		return
	var hr = H.v_aute
	if not v_derby() and ell(_kde().x, _kde().z) > 2.6:
		_derby_uklid()
		return
	derby_t -= delta
	if derby == 1:
		var n = SOUPERI.size() if H.kval > 0 else 3
		if souperi.size() < n and derby_t < 3.6 - souperi.size() * 0.5:
			var i = souperi.size()
			var u = PI * 0.5 + TAU * (i + 1) / (n + 1)
			var v = Vozidlo.new()
			add_child(v)
			v.priprav(SOUPERI[i], H)
			v.ai = true
			v.global_transform = Transform3D(Basis(Vector3.UP, PI * 0.5 - u), Vector3(DERBY.x + cos(u) * 28, 0.35, DERBY.y + sin(u) * 28))
			v.lakuj(H.BARVY[(i * 3 + 1) % H.BARVY.size()])
			v.bezi = true
			v.naraz_cd = 1.0
			souperi.append({"v": v, "stoji": 0.0, "couva": 0.0, "cil": null, "ven": false, "ct": 0.0})
		if derby_t <= 0.0:
			derby = 2
			derby_t = 240.0
			for s in souperi:
				s["v"].rucka = false
			H.zvuk3("klakson", _kde(), 0.0)
			H.zprava("START!", 2.0)
		else:
			H.hud.napis.text = "DERBY ZA %d" % ceili(derby_t)
		return
	if derby != 2:
		return
	var zive = souperi.filter(func(s): return not s["ven"])
	for s in zive:
		_ridi(s, zive, hr, delta)
	zive = souperi.filter(func(s): return not s["ven"])
	var ja = hr != null and (hr.prevraceny or hr.proc_nejede() == "")
	H.hud.napis.text = "Soupeři ve hře: %d     %d:%02d" % [zive.size(), int(derby_t) / 60, int(derby_t) % 60]
	if zive.is_empty() or not ja or derby_t <= 0.0:
		derby = 3
		var misto = zive.size() + 1 if (not ja or derby_t <= 0.0) else 1
		var c = [8000, 4000, 2000, 1000, 500][clampi(misto - 1, 0, 4)]
		plat(c)
		H.zvuk3("kasa", _kde())
		H.zprava(("VYHRÁL JSI DERBY! " if misto == 1 else "Konec derby, jsi %d. " % misto) + "Odměna %d Kč." % c, 7.0)
		for s in souperi:
			s["v"].rucka = true
			s["v"].plyn = 0.0
			s["v"].brzdi = 0.0
		H.uloz()

func _ridi(s, zive, hr, delta):
	var v = s["v"]
	var p = Vector2(v.global_position.x, v.global_position.z)
	s["stoji"] = s["stoji"] + delta if v.linear_velocity.length() < 0.7 else 0.0
	if v.proc_nejede() != "" or s["stoji"] > 11.0:
		s["ven"] = true
		v.rucka = true
		v.bezi = false
		v.plyn = 0.0
		v.brzdi = 0.0
		H.zprava(v.T["jm"].split(" ", true, 1)[1].get_slice(" (", 0) + " je vyřazen!", 2.5)
		return
	if not v.bezi:
		v.bezi = true
		v.rucka = false
	s["ct"] -= delta
	if s["ct"] <= 0.0 or not is_instance_valid(s["cil"]):
		s["ct"] = randf_range(3.0, 6.0)
		var K = []
		if hr != null:
			K.append_array([hr, hr])
		for q in zive:
			if q != s:
				K.append(q["v"])
		s["cil"] = K.pick_random() if not K.is_empty() else null
	var c = DERBY
	if s["cil"] != null and is_instance_valid(s["cil"]) and ell(p.x, p.y) < 0.8:
		var w = s["cil"]
		c = Vector2(w.global_position.x, w.global_position.z) + Vector2(w.linear_velocity.x, w.linear_velocity.z) * 0.5
	var f = Vector2(-v.global_basis.z.x, -v.global_basis.z.z)
	var u = f.angle_to(c - p)
	if s["couva"] > 0.0:
		s["couva"] -= delta
		v.plyn = 0.0
		v.brzdi = 1.0
		v.volant = -signf(u)
	else:
		if s["stoji"] > 1.0:
			s["couva"] = randf_range(1.0, 1.8)
		v.brzdi = 0.0
		v.volant = clampf(u * 1.6, -1.0, 1.0)
		v.plyn = 1.0 if v.rychlost() < 11.5 else 0.2

# ------------------------------------------------------------ KONTEXTOVE TLACITKO A SMYCKA
func tukni():
	var k = _co()
	if k == "domu":
		H.stare.spat()
		return
	if H.zav != null and k in ["stanek", "darek", "montaz", "vrak_kup"]:
		H.zav.udelej(k)
		return
	if H.pan != null and H.pan.POPIS.has(k):
		H.pan.udelej(k)
		return
	if k in ["lednice", "sprcha", "gauc"]:
		H.kraj.udelej(k)
		return
	if k == "prestavka":
		prestavka()
		return
	if k == "kamarad":
		H.kam.menu(H.kam.u_me())
		return
	if k == "cizi":
		H.osada.zamceno()
		return
	if k == "potraviny":
		H.hud.pust_vse()
		H.stare.nakup()
		return
	if k.begins_with("vlak"):
		H.vlaky.tukni()
	elif k == "obchod":
		H.hud.pust_vse()
		obchod()
	elif k == "derby":
		derby_start()
	elif k == "myt":
		var v = H.v_aute
		plat(-100)
		v.spina = 0.0
		H.zvuk3("hasicak", v.global_position, -6.0)
		H._castice(v.global_position + Vector3(0, 1.6, 0), Color(0.75, 0.88, 1.0), 60, 5.0, Vector3(0.05, 0.05, 0.05), false)
		H.zprava("Vůz je umytý (100 Kč)")

func _co():
	var vl = H.vlaky.co()
	if vl != "" or H.vlaky.jedu != null:
		return vl
	if H.v_aute == null:
		var p = H.hrac.global_position
		if p.distance_to(BAZAR + Vector3(0, 0, 3)) < 4.5 or H.stavby.v_obchode(p):
			return "obchod"
		var pn = H.pan.co() if H.pan != null else ""
		if pn == "" and H.zav != null:
			pn = H.zav.co()
		if pn != "":
			return pn
		var dm = H.kraj.co()
		if dm != "":
			return dm
		if p.distance_to(H.stavby.pult()) < 2.6:
			return "potraviny"
		if H.kam.u_me() != null:
			return "kamarad"
		if H.osada.co() != "":
			return "cizi"
		if H.stavby.u_prestavky(p):
			return "prestavka"
		return "tank" if u_pumpy() != null else ""
	if v_lisu():
		return "lis"
	var v = u_pumpy()
	if v != null:
		return "tank" if v.palivo < 99.0 else ("myt" if v.spina > 0.12 and penize >= 100 else "")
	if v_derby() and derby in [0, 3] and H.v_aute.druh == "auto" and H.v_aute.proc_nejede() == "" and H.v_aute.bezi:
		return "derby"
	if H.v_aute.druh != "auto" and absf(H.v_aute.rychlost()) < 0.3 and na_odpocivadle(H.v_aute.global_position):
		return "prestavka"
	return ""

func _nastup_popis():
	var n = H.vlaky.n90_u_me()
	if n == null:
		return ""
	return "NASTOUPIT DO LINKY %s" % H.vlaky.cis(n["l90"]) if n.has("l90") else "NASTOUPIT\n(řídí %s)" % n["jm"]

func krok(delta, m):
	_vraky(delta)
	_navigace(delta)
	var hud = H.hud
	hud.penize(penize)
	hud.videt("nalozit", false)
	hud.videt("hovor", H.vlaky.jedu != null and H.vlaky.jedu.has("n90"))
	if H.vlaky.jedu != null and H.vlaky.jedu.has("n90"):
		hud.text("hovor", H.kam.popis(H.vlaky.jedu["n90"]["jm"]))
	hud.videt("vlozit", false)
	if m:
		hud.videt("misto", false)
		return
	_derby_krok(delta)
	var k = _co()
	hud.videt("misto", k != "" and H.prevraceny_vuz() == null and H.horici_vuz() == null)
	if k != "":
		var v = u_pumpy()
		hud.text("misto", {"kamarad": H.kam.popis(H.kam.u_me()) if H.kam.u_me() != null else "", "cizi": "OTEVŘÍT DVEŘE", "potraviny": "NAKUPOVAT", "prestavka": "PŘESTÁVKA\n20 minut", "domu": "JÍT SPÁT\n(budík %s)" % H.vlaky.cas_text(H.tel.budik), "lednice": "LEDNICE\nněco sníst", "sprcha": "SPRCHA", "gauc": "GAUČ A TELEVIZE", "vlak_sed": "SEDNOUT SI", "vlak90": _nastup_popis(), "vlak90ven": "VYSTOUPIT", "vlak_tram": "NASTOUPIT DO TRAMVAJE\n20 Kč", "vlak_tramven": "VYSTOUPIT", "vlak": "NASTOUPIT DO VLAKU\n40 Kč", "vlak_ven": "VYSTOUPIT Z VLAKU", "vlak_znam": "ZASTAVIT NA ZNAMENÍ", "obchod": "BAZAR DÍLŮ", "derby": "START DERBY", "myt": "UMÝT VŮZ (100 Kč)", "lis": "DRŽ: SLISOVAT VŮZ", "tank": "" if v == null else ("VYPNI MOTOR A TANKUJ" if v.bezi else "DRŽ: TANKOVAT  %d %%" % int(v.palivo))}.get(k, H.pan.POPIS.get(k, H.zav.POPIS.get(k, ""))))
	var dr = hud.drzi("misto") or Input.is_physical_key_pressed(KEY_T)
	drzeni = drzeni + delta if dr and k == "lis" else 0.0
	if drzeni > 1.2:
		drzeni = 0.0
		hud.pust_vse()
		slisuj()
	var tk = k == "tank" and dr and _tankuj(u_pumpy(), delta)
	if pumpa_zv == null:
		pumpa_zv = AudioStreamPlayer.new()
		pumpa_zv.stream = H.zvuky["pumpa"]
		pumpa_zv.volume_db = -12.0
		add_child(pumpa_zv)
	if tk and not pumpa_zv.playing:
		pumpa_zv.play()
	elif not tk and pumpa_zv.playing:
		pumpa_zv.stop()
	# dil v ruce
	if H.v_aute != null:
		if nese != null:
			nalozit()
			if nese != null:
				do_ruky(null)
		return
	if nese != null:
		var dl = H.vuz_v_dilne()
		if sedi(nese, dl):
			hud.videt("vlozit", true)
			hud.text("vlozit", "NAMONTOVAT:\n" + jm_dilu(nese))
		var blizko = dl != null
		for x in H.vozy:
			if H.vozy[x].global_position.distance_to(H.hrac.global_position) < (4.5 if x == "auto" else 8.0):
				blizko = true
		hud.videt("nalozit", true)
		hud.text("nalozit", ("ULOŽIT DO SKLADU" if dl != null else "NALOŽIT DO VOZU") if blizko else "V RUCE: " + jm_dilu(nese))
		hud.tl["nalozit"]["fn"] = nalozit if blizko else odloz_rada

func odloz_rada():
	H.zprava("Dones díl ke svému vozu, tam ho naložíš.")

func uloz():
	return {"penize": penize, "sklad": sklad, "nese": nese, "vraky": vraky_s, "cile": cile, "l_zap": l_zap, "kostek": kostek, "batoh": H.stare.batoh}

func _ok(q):
	return q is Dictionary and H.KRATCE.has(q.get("typ", "")) and q.get("id", "") is String and q.get("id", "") != ""

func nacti(s):
	if not s is Dictionary:
		return
	penize = maxi(0, int(s.get("penize", 5000)))
	kostek = int(s.get("kostek", 0))
	if s.get("batoh") is Dictionary:
		for k in H.stare.ZBOZI:
			if int(s["batoh"].get(k, 0)) > 0:
				H.stare.batoh[k] = mini(99, int(s["batoh"][k]))
	l_zap = bool(s.get("l_zap", true))
	for q in s.get("sklad", []):
		if _ok(q) and sklad.size() < SKLAD_MAX:
			sklad.append({"id": q["id"], "typ": q["typ"], "z": clampf(float(q.get("z", 1.0)), 0.0, 1.0)})
	var n = s.get("nese", null)
	if _ok(n):
		do_ruky({"id": n["id"], "typ": n["typ"], "z": clampf(float(n.get("z", 1.0)), 0.0, 1.0)})
	if s.get("vraky") is Dictionary:
		vraky_s = s["vraky"]
	for c in s.get("cile", []):
		if _zast(c) != null and not c in cile:
			cile.append(c)

func text_lab(l):
	# text popisku, i kdyz jeste ceka na pridani do sveta
	return l.get_meta("text", " ") if l.text == " " else l.text

func _dej_text(l, s):
	if l.text == " ":
		l.set_meta("text", s)
	else:
		l.text = s
