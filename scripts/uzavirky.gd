extends Node3D
# UZAVIRKY: nektere dny je rozkopana jedna silnice. Sef posle objizdku a nahradni zastavky pro linky.
var H = null
# [kde, stred, smer, pulka delky, zrusene zastavky, nahradni zastavka]
const U = [
	["ulice u Návsi", Vector2(5, 150), Vector2(1, 0), 13.0, ["Náves"], "Staré Město"],
	["ulice na Sídlišti", Vector2(95, 90), Vector2(0, 1), 13.0, ["Sídliště"], "Náměstí"],
	["ulice u Činžáků", Vector2(104, -31), Vector2(0, 1), 10.0, ["Činžáky"], ""],
	["ulice na Novém sídlišti", Vector2(170, 72), Vector2(0, 1), 13.0, ["Nové sídliště"], ""],
	["ulice na Baráčky", Vector2(20, 236), Vector2(0, 1), 11.0, [], ""],
	["dlažba ve Starém Městě", Vector2(-30, 204), Vector2(1, 0), 13.0, ["Staré Město"], "Náves"],
	["okresní silnice do Bohumína", Vector2(-541, 327), Vector2(1, 0), 11.0, [], ""]]
var ted = -1                 # ktera uzavirka prave stoji
var stoji_den = -1
var u : Variant = null
var majaky = []
var prijato = -1             # pro ktery den mam nastavene zastavky podle sefa
var psal = -1
var body = []                # vypnute uzly navigace

func plan(d):
	# asi kazdy treti den, stale stejne pro dany den
	if d < 2:
		return -1
	var G = RandomNumberGenerator.new()
	G.seed = hash("uzavirka%d" % int(d))
	return G.randi() % U.size() if G.randf() < 0.36 else -1

func zrusena(jm):
	return ted >= 0 and jm in U[ted][4]

func uprav(L, d = null):
	# zastavky linky podle objizdky pro den d
	var i = plan(d) if d != null else (ted if prijato == stoji_den else -1)
	if i < 0:
		return L
	var R = []
	for j in L:
		if j in U[i][4]:
			if U[i][5] != "" and not U[i][5] in L:
				R.append(U[i][5])
		else:
			R.append(j)
	return R

func linky_zmena(d):
	var R = []
	var V = H.vlaky.Vozidlo
	for i in range(V.LINKY.size() - 1):
		var L = V.zast_l(i, H.vlaky.vikend(d))
		var N = uprav(L, d)
		if N != L:
			R.append([V.LINKY[i][0], N])
	return R

func nabidka():
	# den, pro ktery jde prave ted prijmout objizdku
	var d = H.vlaky.den
	for q in [d, d + 1]:
		if plan(q) >= 0 and prijato < q and psal >= q and not linky_zmena(q).is_empty():
			return q
	return -1

func prijmi():
	var d = nabidka()
	if d < 0:
		return
	prijato = d
	H.mesto.l_klic = ""
	_tabule()
	H.tel.napis("ŠÉF", "Výborně, zastávky pro %s máš nastavené podle objížďky. Díky a opatrně kolem dělníků!" % ("dnešek" if d == H.vlaky.den else "zítřek"))

func _tabule():
	for v in H.vozy.values():
		if v.druh != "auto":
			v._popis_linky()

func _zprava(d):
	psal = d
	var q = U[plan(d)]
	var s = "%s je rozkopaná a uzavřená %s. Jezdi objížďkou, navigace tě povede." % ["Dneska" if d == H.vlaky.den else "Zítra", q[0]]
	var L = linky_zmena(d)
	if not q[4].is_empty():
		s += " Zastávka %s se ruší%s." % [", ".join(q[4]), ", místo ní jezdi na " + q[5] if q[5] != "" else ""]
	if not L.is_empty():
		s += " Nastav si pro linku tyto zastávky: "
		for x in L.slice(0, 2):
			s += "\nLinka %s: %s" % [x[0], " – ".join(x[1])]
		if L.size() > 2:
			s += "\nPlatí i pro linky " + ", ".join(L.slice(2).map(func(x): return x[0])) + "."
		s += "\n(Telefon → ZPRÁVY → NASTAVIT)"
	H.tel.napis("ŠÉF", s)

func krok(_d):
	var W = H.vlaky
	if W.cas > 1110.0 and plan(W.den + 1) >= 0 and psal < W.den + 1:
		_zprava(W.den + 1)
	elif W.cas > 200.0 and plan(W.den) >= 0 and psal < W.den:
		_zprava(W.den)
	if stoji_den != W.den:
		var ja = H.mesto._kde()
		var n = plan(W.den)
		# stavba se nesmi objevit ani zmizet hraci pred ocima
		for i in [ted, n]:
			if i >= 0 and i != (n if ted == n else -2) and Vector2(ja.x, ja.z).distance_to(U[i][1]) < 75.0:
				return
		for v in H.vozy.values():
			if n >= 0 and Vector2(v.global_position.x, v.global_position.z).distance_to(U[n][1]) < 26.0:
				return
		stoji_den = W.den
		if n != ted:
			zrus()
			if n >= 0:
				postav(n)
		H.mesto.l_klic = ""
		_tabule()
	if u != null:
		var a = fmod(W.cas_r, 1.0) < 0.5
		for i in range(majaky.size()):
			majaky[i].visible = a == (i % 2 == 0)

func zrus():
	if ted < 0:
		return
	for i in body:
		H.mesto.sit.set_point_disabled(i, false)
	body.clear()
	for z in H.zastavky:
		if z.get("zavr", false):
			z["zavr"] = false
			z["ceka"] = 3
			for l in z["lide"]:
				l.visible = true
	for T in H.vlaky.trasy:
		T.erase("zavr")
	H.vlaky.uzav_linky.call_deferred()
	u.queue_free()
	u = null
	majaky.clear()
	ted = -1
	H.mesto.nav_t = 0.0

func na_stavbe(p):
	# lezi bod uvnitr uzavrene casti?
	if ted < 0:
		return false
	var o = p - U[ted][1]
	return absf(o.dot(U[ted][2])) < U[ted][3] + 1.5 and absf(o.cross(U[ted][2])) < 6.0

func postav(i):
	ted = i
	var q = U[i]
	for k in H.mesto.sit.get_point_ids():
		if na_stavbe(H.mesto.sit.get_point_position(k)):
			H.mesto.sit.set_point_disabled(k, true)
			body.append(k)
	for z in H.zastavky:
		if z["jm"] in q[4]:
			z["zavr"] = true
			for l in z["lide"]:
				l.visible = false
	for T in H.vlaky.trasy:
		for b in T["P"]:
			if na_stavbe(Vector2(b.x, b.z)):
				T["zavr"] = true
				break
	for n in H.vlaky.npc.duplicate():
		if n["tr"].get("zavr", false) and not n.has("l90") and n["b"].global_position.distance_to(H.mesto._kde()) > 70.0:
			n["b"].queue_free()
			H.vlaky.npc.erase(n)
	_stavba(q)
	H.mesto.nav_t = 0.0

func prekazky(R):
	# zavory videt i pro auta z dopravy
	if ted < 0:
		return
	var q = U[ted]
	var n = Vector2(-q[2].y, q[2].x)
	for s in [-1.0, 1.0]:
		for o in [-2.4, 2.4]:
			var p = q[1] + q[2] * s * q[3] + n * o
			R.append([Vector3(p.x, H.mesto.zem(p.x, p.y), p.y), u, 0.0, 1.6])

func _kvadr(p, v, c, ry = 0.0, sviti = false):
	var m = MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	m.mesh.size = v
	m.material_override = H._barva(c)
	if sviti:
		m.material_override.emission_enabled = true
		m.material_override.emission = c
		m.material_override.emission_energy_multiplier = 3.0
	m.position = p
	m.rotation.y = ry
	m.visibility_range_end = 170.0
	u.add_child(m)
	return m

func _stavba(q):
	u = Node3D.new()
	add_child(u)
	var y = H.mesto.zem(q[1].x, q[1].y)
	u.transform = Transform3D(Basis(Vector3.UP, atan2(q[2].x, q[2].y)), Vector3(q[1].x, y, q[1].y))
	var G = RandomNumberGenerator.new()
	G.seed = 5
	var L = q[3]
	var hl = Color(0.36, 0.25, 0.16)
	_kvadr(Vector3(0, 0.0, 0), Vector3(8.6, 0.07, L * 2 - 5.0), hl)
	_kvadr(Vector3(1.2, 0.02, 0), Vector3(2.0, 0.07, L * 2 - 9.0), Color(0.16, 0.11, 0.08))      # vykop s trubkou
	var tr = _kvadr(Vector3(1.2, 0.12, 0), Vector3(0.5, 0.3, L * 2 - 10.0), Color(0.75, 0.4, 0.15))
	tr.mesh = CylinderMesh.new()
	tr.mesh.top_radius = 0.24
	tr.mesh.bottom_radius = 0.24
	tr.mesh.height = L * 2 - 10.0
	tr.rotation.x = PI * 0.5
	for k in range(9):               # hromady hliny a kry asfaltu
		var h = _kvadr(Vector3(G.randf_range(-3.6, -1.2), 0.05, G.randf_range(-L + 4.0, L - 4.0)), Vector3.ONE, hl.lightened(G.randf() * 0.12))
		h.mesh = SphereMesh.new()
		h.mesh.radius = G.randf_range(0.6, 1.25)
		h.mesh.height = h.mesh.radius * 1.3
		h.mesh.radial_segments = 10
		h.mesh.rings = 5
	for k in range(10):
		var h = _kvadr(Vector3(G.randf_range(2.6, 4.0), 0.12, G.randf_range(-L + 4.0, L - 4.0)), Vector3(G.randf_range(0.5, 1.0), 0.16, G.randf_range(0.4, 0.9)), Color(0.2, 0.2, 0.21), G.randf() * 3.0)
		h.rotation.x = G.randf_range(-0.4, 0.4)
	# bagr
	var zl = Color(0.95, 0.68, 0.08)
	var b = Vector3(-1.4, 0, 1.5)
	for x in [-0.95, 0.95]:
		_kvadr(b + Vector3(x, 0.4, 0), Vector3(0.5, 0.75, 3.0), Color(0.12, 0.12, 0.13))
	_kvadr(b + Vector3(0, 1.25, 0.2), Vector3(2.0, 0.95, 2.4), zl)
	_kvadr(b + Vector3(-0.5, 2.2, -0.2), Vector3(1.0, 1.3, 1.3), Color(0.2, 0.28, 0.34))
	_kvadr(b + Vector3(-0.5, 2.9, -0.2), Vector3(1.1, 0.1, 1.4), zl)
	var r = _kvadr(b + Vector3(0.45, 2.5, -2.0), Vector3(0.3, 0.4, 3.2), zl)
	r.rotation.x = 0.6
	r = _kvadr(b + Vector3(0.45, 2.3, -3.9), Vector3(0.26, 0.32, 2.4), zl)
	r.rotation.x = -1.1
	_kvadr(b + Vector3(0.45, 1.0, -4.3), Vector3(0.8, 0.6, 0.6), Color(0.3, 0.3, 0.32))
	# zabrany na obou koncich
	for s in [-1.0, 1.0]:
		var z = s * L
		for h in [0.55, 1.05]:
			for k in range(12):
				_kvadr(Vector3(-4.4 + k * 0.8, h, z), Vector3(0.8, 0.28, 0.08), Color(0.85, 0.1, 0.08) if k % 2 == 0 else Color(0.95, 0.95, 0.95))
		for x in [-4.6, -1.6, 1.6, 4.6]:
			_kvadr(Vector3(x, 0.6, z), Vector3(0.1, 1.2, 0.5), Color(0.3, 0.3, 0.32))
			majaky.append(_kvadr(Vector3(x, 1.32, z), Vector3(0.2, 0.22, 0.2), Color(1.0, 0.55, 0.05), 0.0, true))
		for x in [-3.4, -1.1, 1.1, 3.4]:       # kuzele pred zabranou
			var k = _kvadr(Vector3(x, 0.32, z + s * 3.2), Vector3.ONE, Color(0.95, 0.35, 0.05))
			k.mesh = CylinderMesh.new()
			k.mesh.top_radius = 0.03
			k.mesh.bottom_radius = 0.2
			k.mesh.height = 0.64
		_kvadr(Vector3(0, 1.95, z), Vector3(4.2, 1.1, 0.1), Color(0.95, 0.75, 0.1))
		for x in [-1.6, 1.6]:
			_kvadr(Vector3(x, 1.0, z - s * 0.06), Vector3(0.08, 2.0, 0.08), Color(0.3, 0.3, 0.32))
		var l = H.mesto._lab(u, "SILNICE UZAVŘENA\nOBJÍŽĎKA", Vector3(0, 1.95, z + s * 0.07), 0.0 if s > 0.0 else PI, 0.36, Color(0.08, 0.08, 0.08))
		l.visibility_range_end = 120.0
	var B = StaticBody3D.new()
	u.add_child(B)
	for w in [[Vector3(0, 0.8, L), Vector3(10.0, 1.6, 0.6)], [Vector3(0, 0.8, -L), Vector3(10.0, 1.6, 0.6)], [Vector3(0, 0.6, 0), Vector3(8.4, 1.2, L * 2 - 5.0)]]:
		var c = CollisionShape3D.new()
		c.shape = BoxShape3D.new()
		c.shape.size = w[1]
		c.position = w[0]
		B.add_child(c)
	# dva delnici ve vestach
	for w in [[Vector3(3.3, 0.04, -L + 3.4), 2.0], [Vector3(-3.4, 0.04, L - 3.2), -0.7]]:
		var c = load("res://models/clovek_%d.glb" % (1 if w[1] > 0.0 else 2)).instantiate()
		c.position = w[0]
		c.rotation.y = w[1]
		u.add_child(c)
		_kvadr(w[0] + Vector3(0, 1.24, 0), Vector3(0.44, 0.5, 0.3), Color(1.0, 0.45, 0.05), w[1])

func uloz():
	return [prijato, psal]

func nacti(s):
	if s is Array and s.size() == 2:
		prijato = int(s[0])
		psal = int(s[1])
