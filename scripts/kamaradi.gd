extends Node3D
# KAMARADI: Jirka a ostatni ridici. Prijedou na zavolani na odpocivadlo, vecer sedi u ohne na Barackach,
# povidaji si, ptaji se, chodi s hracem na prochazku a kouri venku.
const P = preload("res://scripts/povidani.gd")
var H = null
var lide = {}                # jmeno -> {u, uz, stav, ...}
var auta = []
var kde_ohen = Vector3.ZERO
var ohen : Variant = null
var svetlo : Variant = null
var otazka : Variant = null  # {jm, i, t} kamarad se na neco zepta a ceka na odpoved
var ticho_t = 12.0
var citac = {}
var cig : Variant = null     # moje cigareta
var cig_t = 0.0
var uhlik : Variant = null

func jmena():
	return H.vlaky.PRATELE

func smena(i, d):
	return (i * 2 + int(d)) % 3      # 0 ranni 5-13, 1 odpoledni 13-21, 2 volno

func ma_volno(jm):
	var c = H.vlaky.cas
	var s = smena(jmena().find(jm), H.vlaky.den)
	return s == 2 or (s == 0 and (c >= 780.0 or c < 300.0)) or (s == 1 and (c < 780.0 or c >= 1260.0))

func ridic(i):
	# za volantem sedi jen ten, kdo ma zrovna sluzbu
	# kazdy muze byt jen v jednom voze; kdyz kamaradi dojdou, ridi nekdo z ostatnich
	var ma = H.vlaky.npc.filter(func(n): return n["bus"]).map(func(n): return n["jm"])
	var L = jmena().filter(func(j): return not ma_volno(j) and not venku(j) and not j in ma)
	if L.is_empty():
		L = OSTATNI.filter(func(j): return not j in ma)
	return L[i % L.size()] if not L.is_empty() else OSTATNI[i % OSTATNI.size()]

const OSTATNI = ["Karel", "Tonda", "Luboš", "Zdeněk", "Milan", "Olda", "Vašek", "Bohouš"]

func venku(j):
	return lide.has(j) or auta.any(func(a): return a["jm"] == j)

var stridani_t = 0.0
func _stridani(d):
	# konec smeny: za volant si sedne nekdo jiny, ale ne pred ocima
	stridani_t -= d
	if stridani_t > 0.0:
		return
	stridani_t = 2.0
	for n in H.vlaky.npc:
		if n["bus"] and n.get("jm", "") in jmena() and (ma_volno(n["jm"]) or venku(n["jm"])) and n["b"].global_position.distance_to(H.mesto._kde()) > 80.0:
			H.vlaky.ridic_vymen(n, ridic(randi() % 8))

func popis_smeny(jm):
	return ["ranní 5–13", "odpolední 13–21", "celý den volno"][smena(jmena().find(jm), H.vlaky.den)]

# ------------------------------------------------------------ POSTAVA
func postava(jm, p, ry):
	var m = load("res://models/k_kamarad_%d.glb" % jmena().find(jm)).instantiate()
	m.position = p
	m.rotation.y = ry
	add_child(m)
	var U = {}
	for n in ["Telo", "Hlava", "PazeL", "PazeP", "PredL", "PredP", "StehnoL", "StehnoP", "LytkoL", "LytkoP"]:
		U[n] = m.find_child(n, true, false)
	for x in m.find_children("*", "MeshInstance3D", true, false):
		x.visibility_range_end = 110.0
	var c = _cigareta()
	U["PredP"].add_child(c)
	c.position = Vector3(0.01, -0.36, 0.03)
	c.visible = false
	return {"u": m, "U": U, "jm": jm, "stav": "stoji", "cesta": [], "sed": null, "cil": null, "kour": 0.0, "dalsi": randf_range(15.0, 50.0), "f": randf() * 9.0, "cig": c, "dym": _dym(U["Hlava"], Vector3(0, 0.06, 0.13)), "jde": 0.0, "vy": 0.0, "do": 1e9, "mluvi": 0.0}

func _cigareta():
	var c = Node3D.new()
	for q in [[0.042, Color(0.96, 0.95, 0.92), 0.021], [0.02, Color(0.85, 0.55, 0.25), -0.01], [0.006, Color(1, 0.35, 0.08), 0.045]]:
		var m = MeshInstance3D.new()
		m.mesh = CylinderMesh.new()
		m.mesh.top_radius = 0.0042
		m.mesh.bottom_radius = 0.0042
		m.mesh.height = q[0]
		m.mesh.radial_segments = 8
		var t = StandardMaterial3D.new()
		t.albedo_color = q[1]
		if q[0] < 0.01:
			t.emission_enabled = true
			t.emission = Color(1, 0.3, 0.05)
			t.emission_energy_multiplier = 2.0
			m.name = "Uhlik"
		m.material_override = t
		m.rotation.x = PI * 0.5
		m.position.z = q[2]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		c.add_child(m)
	return c

func _dym(kde, p):
	var c = CPUParticles3D.new()
	var q = QuadMesh.new()
	q.size = Vector2(0.16, 0.16)
	c.mesh = q
	c.material_override = H.mat_kour
	c.amount = 14
	c.lifetime = 2.2
	c.one_shot = true
	c.emitting = false
	c.explosiveness = 0.35
	c.local_coords = false
	c.direction = Vector3(0, 0.25, 1)
	c.spread = 14.0
	c.gravity = Vector3(0, 0.25, 0)
	c.initial_velocity_min = 0.3
	c.initial_velocity_max = 0.6
	c.scale_amount_min = 0.7
	c.scale_amount_max = 2.2
	var g = Gradient.new()
	g.set_color(0, Color(0.85, 0.86, 0.88, 0.4))
	g.set_color(1, Color(0.85, 0.86, 0.88, 0.0))
	c.color_ramp = g
	c.visibility_range_end = 45.0
	kde.add_child(c)
	c.position = p
	return c

func _poza(k, d):
	# cilove uhly kloubu, kazdy snimek se k nim plynule priblizi
	var U = k["U"]
	k["f"] += d
	var f = k["f"]
	var Q = {"StehnoL": Vector3.ZERO, "StehnoP": Vector3.ZERO, "LytkoL": Vector3.ZERO, "LytkoP": Vector3.ZERO, "PazeL": Vector3(0.05, 0, 0.09), "PazeP": Vector3(0.05, 0, -0.09), "PredL": Vector3(-0.18, 0, 0), "PredP": Vector3(-0.18, 0, 0), "Telo": Vector3(0.012 * sin(f * 1.3), 0, 0)}
	k["vy"] = move_toward(k["vy"], -0.43 if k["stav"] == "sedi" else 0.0, d * 1.2)
	if k["stav"] == "sedi":
		for s in ["L", "P"]:
			Q["Stehno" + s] = Vector3(-1.5, 0, 0.1 if s == "L" else -0.1)
			Q["Lytko" + s] = Vector3(1.5, 0, 0)
			Q["Paze" + s] = Vector3(-0.55, 0, 0.06 if s == "L" else -0.06)
			Q["Pred" + s] = Vector3(-0.75, 0, -0.25 if s == "L" else 0.25)
	elif k["jde"] > 0.1:
		var w = sin(f * (4.6 + k["jde"] * 1.5))
		var a = 0.32 + 0.09 * k["jde"]
		Q["StehnoL"].x = -w * a
		Q["StehnoP"].x = w * a
		Q["LytkoL"].x = maxf(0.0, w) * 0.2 + maxf(0.0, cos(f * (4.6 + k["jde"] * 1.5))) * 0.8
		Q["LytkoP"].x = maxf(0.0, -w) * 0.2 + maxf(0.0, -cos(f * (4.6 + k["jde"] * 1.5))) * 0.8
		Q["PazeL"].x = w * a * 0.9
		Q["PazeP"].x = -w * a * 0.9
	if k["mluvi"] > 0.0:         # pri reci rozklada rukou
		k["mluvi"] -= d
		Q["PazeL"] = Vector3(-0.5 + 0.18 * sin(f * 3.1), 0, 0.2)
		Q["PredL"] = Vector3(-1.1 + 0.3 * sin(f * 4.3), 0, 0)
	k["cig"].visible = k["kour"] > 0.0
	if k["kour"] > 0.0:
		k["kour"] -= d
		var t = fmod(k["kour"], 8.0)
		if t < 2.4 and t > 0.3:
			Q["PazeP"] = Vector3(-1.34, 0, 0)
			Q["PredP"] = Vector3(-2.18, 0, 0.5)
		else:
			Q["PazeP"] = Vector3(-0.45, 0, -0.12)
			Q["PredP"] = Vector3(-1.25, 0, 0.2)
		if t < 0.3 and not k.get("vyd", false):
			k["dym"].restart()
		k["vyd"] = t < 0.3
		k["cig"].get_node("Uhlik").material_override.emission_energy_multiplier = 6.0 if t < 2.0 and t > 0.9 else 1.5
	else:
		k["dalsi"] -= d
		if k["dalsi"] < 0.0:
			k["dalsi"] = randf_range(60.0, 150.0)
			if k["jde"] < 0.1 and k["jm"] != "Lenka":        # Lenka nekouri
				k["kour"] = 48.0
	for n in Q:
		U[n].rotation = U[n].rotation.lerp(Q[n], 1.0 - exp(-d * (12.0 if k["jde"] > 0.1 else 5.0)))
	# hlava se otaci za hracem, kdyz je blizko
	var h = U["Hlava"]
	var o = k["u"].global_transform.affine_inverse() * (H.hrac.global_position + Vector3(0, 1.6, 0))
	var uh = Vector3(0.05 * sin(f * 0.7), 0.25 * sin(f * 0.31), 0)
	if o.length() < 6.0 and k["jde"] < 0.1:
		uh = Vector3(-clampf(atan2(o.y - 1.6 - k["vy"], Vector2(o.x, o.z).length()), -0.4, 0.4), clampf(atan2(o.x, o.z), -1.1, 1.1), 0)
	if k["mluvi"] > 0.0:
		uh.x += 0.05 * sin(f * 7.0)
	h.rotation = h.rotation.lerp(uh, 1.0 - exp(-d * 4.0))

func _nasedni(k):
	# kamarad si sedne ke mne: v aute vedle, v autobusu na prvni volnou sedacku
	var v = H.v_aute
	var i = jmena().find(k["jm"])
	var p : Variant = null
	var kam : Variant = null
	var uz = lide.values().filter(func(x): return x["stav"] == "veze").size()
	if v.druh == "auto":
		if uz > 0:
			return false
		p = v.T["oci"] * Vector3(1, 1, -1) + Vector3(-0.12, -0.845, 0)
	else:
		v.posad()
		var L = v.sed_mista
		var j = -1                  # nejprednejsi sedacka, na ktere nikdo nesedi
		for q in range(mini(v.cestujici, L.size()), L.size() - uz):
			if j < 0 or L[q][1].x > L[j][1].x:
				j = q
		if j < 0:
			return false
		var t = L[j]
		L[j] = L[L.size() - 1 - uz]
		L[L.size() - 1 - uz] = t
		kam = t[0]
		p = t[1]
	var m = Vozidlo_L.clovek(0, Vector3.ZERO, v if kam == null else kam, 60.0, "k%d_s" % i)
	m.transform = Transform3D(v.MDL, v.MDL * p) if kam == null else Transform3D(Basis.IDENTITY, p)
	k["stav"] = "veze"
	k["veze"] = m
	k["cesta"] = []
	k["u"].visible = false
	rekni(k["jm"], P.NASEDL)
	return true

const Vozidlo_L = preload("res://scripts/lide.gd")

func _krok_k(k, d):
	if k["stav"] == "veze":
		var h = H.mesto._kde()
		k["u"].position = Vector3(h.x, H.mesto.zem(h.x, h.z), h.z)
		if H.v_aute == null or not is_instance_valid(k["veze"]) or not H.v_aute.is_ancestor_of(k["veze"]):
			if is_instance_valid(k["veze"]):
				k["veze"].queue_free()
			k.erase("veze")
			var b = H.hrac.global_position + H.hrac.global_basis * Vector3(0.9, 0, 0.9)
			k["u"].position = Vector3(b.x, H.mesto.zem(b.x, b.z), b.z)
			k["u"].visible = true
			k["stav"] = "se mnou"
		return
	# chuze po bodech, nebo za hracem
	var u = k["u"]
	var cil : Variant = null
	var rych = 1.45
	if k["stav"] == "se mnou":
		var h = H.hrac.global_position
		var v = Vector3(h.x - u.position.x, 0, h.z - u.position.z)
		if H.v_aute != null and v.length() < 12.0 and _nasedni(k):
			return
		if v.length() > 45.0 or H.v_aute != null or H.vlaky.jedu != null:
			k["stav"] = "stoji"
			rekni(k["jm"], P.CEKAM)
		else:
			var bok = 0.75 * (1.0 if lide.keys().find(k["jm"]) % 2 == 0 else -1.0)
			var za = Vector3(h.x, 0, h.z) + H.hrac.global_basis * Vector3(bok, 0, 1.2)
			var q = Vector3(za.x - u.position.x, 0, za.z - u.position.z)
			if q.length() > (0.35 if k["jde"] > 0.1 else 1.1):
				cil = Vector3(za.x, 0, za.z)
				rych = clampf(q.length() * 1.3, 1.0, 4.6)
	elif not k["cesta"].is_empty():
		cil = k["cesta"][0]
	if cil == null:
		k["jde"] = move_toward(k["jde"], 0.0, d * 6.0)
		if k["stav"] == "jde":
			var s : Variant = k["sed"]
			if s != null:
				k["stav"] = "sedi" if s[2] else "stoji"
				u.position = Vector3(s[0].x, H.mesto.zem(s[0].x, s[0].z), s[0].z)
				k["ry"] = s[1]
			else:
				k["stav"] = "stoji"
		if k.has("ry"):
			u.rotation.y = lerp_angle(u.rotation.y, k["ry"], minf(1.0, d * 6.0))
		elif k["stav"] in ["stoji", "se mnou"]:
			var o = H.hrac.global_position - u.position
			if Vector2(o.x, o.z).length() < 5.0:
				u.rotation.y = lerp_angle(u.rotation.y, atan2(o.x, o.z), minf(1.0, d * 3.0))
		if k["stav"] != "sedi":
			u.position.y = H.mesto.zem(u.position.x, u.position.z)
		u.position.y = H.mesto.zem(u.position.x, u.position.z) + k["vy"]
		return
	k.erase("ry")
	var v = Vector3(cil.x - u.position.x, 0, cil.z - u.position.z)
	var l = v.length()
	if l < 0.12 or l < rych * d:
		if not k["cesta"].is_empty() and k["stav"] != "se mnou":
			k["cesta"].pop_front()
		return
	var s = v / l
	if k["stav"] == "se mnou":        # zed pred nim obejde
		var sv = get_world_3d().direct_space_state
		for a in [0.0, 0.7, -0.7, 1.35, -1.35]:
			var z = s.rotated(Vector3.UP, a)
			var o = u.global_position + Vector3(0, 0.9, 0)
			if sv.intersect_ray(PhysicsRayQueryParameters3D.create(o, o + z * 0.7, 1 | 4)).is_empty():
				s = z
				break
	k["jde"] = move_toward(k["jde"], rych, d * 5.0)
	u.position += s * minf(l, k["jde"] * d)
	u.position.y = H.mesto.zem(u.position.x, u.position.z) + k["vy"]
	u.rotation.y = lerp_angle(u.rotation.y, atan2(s.x, s.z), minf(1.0, d * 8.0))

# ------------------------------------------------------------ OHEN NA BARACKACH
func vecer():
	return H.vlaky.cas >= 1080.0 and H.vlaky.cas < 1350.0

func _parta():
	var L = jmena().filter(func(j): return ma_volno(j) and (not lide.has(j) or lide[j].get("u_ohne", false)))
	if "Jirka" in L:
		L.erase("Jirka")
		L.push_front("Jirka")
	return L.slice(0, 4)

func _ohen_krok(d):
	kde_ohen = H.osada.OHEN
	var bl = H.mesto._kde().distance_to(kde_ohen) < 170.0
	var hori = vecer() and bl
	if hori and ohen == null:
		ohen = H.vlaky._ohen()
		ohen.scale = Vector3(0.45, 0.6, 0.45)
		for c in ohen.get_children():
			c.emission_box_extents = Vector3(0.35, 0.1, 0.35)
			c.scale_amount_max *= 0.5
		add_child(ohen)
		ohen.position = kde_ohen + Vector3(0, 0.35, 0)
		svetlo = OmniLight3D.new()
		svetlo.light_color = Color(1, 0.6, 0.25)
		svetlo.omni_range = 11.0
		ohen.add_child(svetlo)
		svetlo.position.y = 1.4
	elif not hori and ohen != null:
		ohen.queue_free()
		ohen = null
	if ohen != null:
		svetlo.light_energy = (0.7 + 2.0 * H.vlaky.tma) * (0.9 + 0.1 * sin(H.vlaky.cas_r * 11.0) + 0.08 * sin(H.vlaky.cas_r * 23.0))
	if hori and not lide.values().any(func(k): return k.get("u_ohne", false)):
		var L = _parta()
		for i in range(L.size()):
			var a = i * TAU / 5.0 + 0.3
			var p = kde_ohen + Vector3(cos(a), 0, sin(a)) * 2.42
			var k = postava(L[i], p, atan2(-cos(a), -sin(a)))
			k["ry"] = k["u"].rotation.y
			k["stav"] = "sedi"
			k["vy"] = -0.43
			k["u_ohne"] = true
			k["sed"] = [p, k["ry"], true]
			lide[L[i]] = k
	elif not hori:
		for j in lide.keys():
			var k = lide[j]
			if not k.get("u_ohne", false):
				continue
			if k["u"].position.distance_to(H.mesto._kde()) > 90.0 or k.get("domu", false) and k["cesta"].is_empty():
				_pryc(j)
			elif not k.get("domu", false):       # je pozde: rozlouci se a jde domu
				k["domu"] = true
				k["odchazi"] = true
				k["stav"] = "jde"
				k["sed"] = null
				var p = k["u"].position
				k["cesta"] = [p + (Vector3(-8, 0, 304) - p).normalized() * minf(30.0, p.distance_to(Vector3(-8, 0, 304)))]

func _pryc(j):
	if otazka != null and otazka["jm"] == j:
		otazka = null
	lide[j]["u"].queue_free()
	lide.erase(j)

# ------------------------------------------------------------ NA ZAVOLANI NA ODPOCIVADLO
const STANI = [-213.6, -210.6, -207.6]
const STUL = [[Vector3(-215.05, 0, 40.0), PI * 0.5], [Vector3(-213.35, 0, 40.0), -PI * 0.5], [Vector3(-215.05, 0, 41.1), PI * 0.5]]

func zavolej(jm):
	var c = H.vlaky.cas
	if H.stavby.stav["benzinka"] >= 6 and not lide.has(jm):
		return "Benzinka je rozkopaná, není tam kde zaparkovat. Uvidíme se večer u ohně na Baráčkách!" if H.stavby.stav["nova_benzinka"] < 10 else "Nová benzinka je pěkná, ale teď mám práci. Uvidíme se večer u ohně na Baráčkách!"
	if lide.has(jm) or auta.any(func(a): return a["jm"] == jm):
		return "Vždyť už tu jsem, stačí se rozhlédnout!" if lide.has(jm) else "Už jedu, za chvíli jsem u tebe!"
	if not ma_volno(jm):
		return "Teď nemůžu, mám směnu (%s). Zavolej, až budu mít volno." % popis_smeny(jm)
	if c >= 1290.0 or c < 420.0:
		return "Takhle v noci? Zítra odpoledne, ano?"
	if c < 720.0:
		return "Dopoledne něco zařizuju. Zavolej odpoledne a přijedu na benzinku!"
	var V = range(3).filter(func(i): return not auta.any(func(a): return a["i"] == i))
	if V.is_empty():
		return "Slyším, že už tam máte plno. Tak příště!"
	var a = {"jm": jm, "i": V[0], "stav": "ceka", "t": randf_range(8.0, 16.0), "b": null, "s": 0.0, "v": 0.0}
	auta.append(a)
	return P.rod(P.ANO.pick_random(), jm)

func _cesta_auta(i):
	return H.vlaky.rovnomerne(H.osada._obl([[-239.7, 112, 0], [-239.7, 54.6, 7], [STANI[i], 54.6, 3.5], [STANI[i], 47.8, 0]]), 0.5, false)

func _jizda(a, stav, W):
	a["n"]["rid"].visible = true
	a["stav"] = stav
	a["L"] = H.vlaky.rovnomerne(H.osada._obl(W), 0.5, false)
	a["s"] = 0.0
	a["v"] = 0.0

func _bod_c(L, s):
	var y = clampf(s / 0.5, 0.0, L.size() - 1.001)
	return L[int(y)].lerp(L[int(y) + 1], y - int(y))

func _auto_poloz(a, zad = false):
	var L = a["L"]
	var p = _bod_c(L, a["s"])
	var d = (_bod_c(L, a["s"] + 1.4) - _bod_c(L, a["s"] - 1.4)).normalized() * (-1.0 if zad else 1.0)
	a["b"].global_transform = Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.y)), Vector3(p.x, H.mesto.zem(p.x, p.y) + 0.02, p.y))

func _volno_pred(a, zpet):
	var b = a["b"]
	var f = -b.global_basis.z * (-1.0 if zpet else 1.0)
	var L = H.vozy.values().map(func(v): return v.global_position) + H.vlaky.npc.map(func(n): return n["b"].global_position)
	for w in auta:
		if w != a and w["b"] != null:
			L.append(w["b"].global_position)
	if H.v_aute == null:
		L.append(H.hrac.global_position)
	for p in L:
		var o = p - b.global_position
		var l = o.dot(f)
		if l > 0.5 and l < 4.4 and (o - f * l).length() < 1.7:
			return false
	return true

func _auta_krok(d):
	for a in auta.duplicate():
		if a["stav"] == "ceka":
			a["t"] -= d
			if a["t"] <= 0.0 and not auta.any(func(o): return o["stav"] in ["couva", "ven"]):
				a["L"] = _cesta_auta(a["i"])
				var typ = ["lux", "zetax", "lux2"][jmena().find(a["jm"]) % 3]
				a["n"] = H.vlaky._npc_novy(typ, [Color(0.15, 0.3, 0.55), Color(0.6, 0.12, 0.1), Color(0.75, 0.75, 0.72), Color(0.12, 0.35, 0.22)][jmena().find(a["jm"]) % 4])
				a["b"] = a["n"]["b"]
				H.vlaky.ridic_vymen(a["n"], a["jm"])
				a["stav"] = "jede"
				_auto_poloz(a)
		elif a["stav"] in ["jede", "couva", "ven"]:
			var D = (a["L"].size() - 1) * 0.5
			var zad = a["stav"] == "couva"
			var zb = D - a["s"]
			var cil = minf(2.4 if zad else 8.0, sqrt(maxf(0.02, 3.0 * zb))) if a["stav"] != "ven" else minf(8.0, 3.0 + a["s"] * 0.2)
			if a["stav"] == "jede" and zb < 26.0:
				cil = minf(cil, 4.0)
			if not _volno_pred(a, zad):
				cil = 0.0
			a["v"] = move_toward(a["v"], cil, d * 4.0)
			a["s"] += a["v"] * d
			_auto_poloz(a, zad)
			for w in a["n"]["kola"]:
				w.rotate_object_local(Vector3.BACK, (a["v"] if zad else -a["v"]) * d / a["n"]["r"])
			if zb < 0.25:
				var x = STANI[a["i"]]
				if a["stav"] == "jede":
					_vystup(a)
				elif zad:
					_jizda(a, "ven", [[x + 4.0, 54.6, 0], [-244.2, 54.6, 7], [-244.2, 112, 0]])
				else:
					a["b"].queue_free()
					auta.erase(a)
		elif a["stav"] == "stoji":
			var j = a["jm"]
			var k : Variant = lide.get(j)
			var dal = a["b"].global_position.distance_to(H.mesto._kde())
			if k != null and (k["stav"] == "veze" or dal > 60.0 and k["u"].position.distance_to(H.mesto._kde()) < 40.0):
				continue             # je se mnou na ceste, auto na nej pocka
			if k == null:
				if auta.any(func(o): return o != a and (o["stav"] in ["jede", "couva"] or o["stav"] == "ven" and o["s"] < 22.0)):
					continue             # parkoviste je uzke, vyjizdi se po jednom
				var x = STANI[a["i"]]
				_jizda(a, "couva", [[x, 47.8, 0], [x, 54.6, 3.5], [x + 4.0, 54.6, 0]])
			elif k.get("odchazi", false):
				if k["cesta"].is_empty():
					_pryc(j)
			elif H.vlaky.cas > 1325.0 or H.vlaky.cas < 400.0 or a["t"] < H.vlaky.cas_r - 420.0 and dal > 60.0:
				rozluc(j)
			elif dal > 420.0:
				_pryc(j)
				a["b"].queue_free()
				auta.erase(a)

func _vystup(a):
	a["n"]["rid"].visible = false
	a["stav"] = "stoji"
	a["t"] = H.vlaky.cas_r
	var b = a["b"].global_position
	H.zvuk3("dvere", b, -4.0)
	var k = postava(a["jm"], Vector3(b.x - 1.35, 0, b.z), 0.0)
	var s = STUL[a["i"]]
	var ko = s[0] + Vector3(-0.55 if s[1] > 0.0 else 0.55, 0, 1.6)
	k["stav"] = "jde"
	k["cesta"] = [Vector3(b.x - 1.35, 0, 44.9), Vector3(ko.x, 0, 43.4), Vector3(ko.x, 0, s[0].z), s[0]]
	k["sed"] = [s[0], s[1], true]
	k["auto"] = a
	lide[a["jm"]] = k
	if b.distance_to(H.mesto._kde()) < 80.0:
		rekni(a["jm"], P.PRIJEL)
	else:
		H.tel.napis(a["jm"], "Už jsem na odpočívadle u benzinky. Kde jsi?")

func rozluc(j):
	var k = lide[j]
	if k["u"].position.distance_to(H.mesto._kde()) < 25.0:
		rekni(j, P.SBOHEM)
	if not k.has("auto"):
		if k.get("u_ohne", false):
			k["stav"] = "jde"
			k["cesta"] = [k["sed"][0]]
		return
	var b = k["auto"]["b"].global_position
	k["odchazi"] = true
	k["stav"] = "jde"
	k["sed"] = null
	var p = k["u"].position
	var L = [] if p.z > 45.0 else [Vector3(p.x - (0.6 if p.x < -214.2 else -0.6), 0, p.z), Vector3(-215.8 if p.x < -214.2 else -212.6, 0, 43.4)]
	k["cesta"] = L + [Vector3(b.x - 1.35, 0, 45.2), Vector3(b.x - 1.35, 0, b.z)]

# ------------------------------------------------------------ REC
func rekni(jm, L):
	var s = L
	if L is Array:
		var kl = jm + str(L[0]).left(12)
		citac[kl] = citac.get(kl, randi() % L.size()) + 1
		s = L[citac[kl] % L.size()]
	s = P.rod(s, jm)
	posledni = s
	H.zprava("%s: „%s“" % [jm, s], 4.0 + s.length() * 0.045)
	if lide.has(jm):
		lide[jm]["mluvi"] = 1.5 + s.length() * 0.05
	ticho_t = randf_range(16.0, 28.0)

var posledni = ""

func u_me() -> Variant:
	if H.vlaky.jedu != null and H.vlaky.jedu.has("n90"):
		return H.vlaky.jedu["n90"]["jm"]
	if H.v_aute != null:
		return null
	var m = 2.9
	var o : Variant = null
	for j in lide:
		var d = lide[j]["u"].position.distance_to(H.hrac.global_position)
		if d < m and not lide[j].get("odchazi", false):
			m = d
			o = j
	return o

func popis(jm):
	return "ODPOVĚDĚT\n%s se ptá" % jm if otazka != null and otazka["jm"] == jm else "POVÍDAT SI\n%s" % jm

func menu(jm):
	if jm == null:
		return
	if otazka != null and otazka["jm"] == jm:
		_odpovedi()
		return
	var R = []
	var mo = Color(0.12, 0.35, 0.6)
	if lide.has(jm):
		var ze = Color(0.12, 0.42, 0.25)
		R.append(["ZAPÁLIT SI CIGARETU" if cig == null else "TÍPNOUT CIGARETU", zapal.bind(jm), ze])
		if lide[jm]["stav"] == "se mnou":
			R.append(["POČKEJ TADY", _stuj.bind(jm), ze])
		else:
			R.append(["POJĎ SE SE MNOU PROJÍT", _pojd.bind(jm), ze])
		if lide[jm].has("sed") and lide[jm]["sed"] != null and lide[jm]["stav"] != "sedi":
			R.append(["BĚŽ SI SEDNOUT", _sedni.bind(jm), ze])
	R.append(["ZEPTEJ SE TY MĚ", _zeptej.bind(jm), Color(0.5, 0.35, 0.08)])
	for i in range(P.TEMATA.size() if R.size() < 3 else 10):
		var t = (i + int(H.vlaky.den) * 3 * int(R.size() > 2)) % P.TEMATA.size()
		if R.size() < 14:
			R.append([P.TEMATA[t][0], _tema.bind(jm, t), mo])
	R.append(["ROZLOUČIT SE", _nashle.bind(jm), Color(0.42, 0.14, 0.1)])
	H.hud.seznam("POVÍDÁNÍ: %s  (%s)" % [jm, popis_smeny(jm)], R)

func _tema(jm, t):
	H.hud.sez_zavri()
	rekni(jm, P.TEMATA[t][1])
	citac["r"] = citac.get("r", 0) + 1
	if citac["r"] % 2 == 0:      # po dvou odpovedich se zepta i on
		get_tree().create_timer(5.5).timeout.connect(func(): if u_me() == jm and otazka == null: _zeptej(jm))

func _zeptej(jm):
	H.hud.sez_zavri()
	citac["o"] = citac.get("o", randi() % P.OTAZKY.size()) + 1
	otazka = {"jm": jm, "i": citac["o"] % P.OTAZKY.size(), "t": 40.0}
	rekni(jm, P.OTAZKY[otazka["i"]][0])

func _odpovedi():
	var q = P.OTAZKY[otazka["i"]]
	var R = []
	for i in range(q[1].size()):
		R.append([q[1][i][0], odpovez.bind(i), Color(0.12, 0.42, 0.25)])
	H.hud.seznam("%s: %s" % [otazka["jm"], P.rod(q[0], otazka["jm"])], R)

func odpovez(i):
	H.hud.sez_zavri()
	if otazka == null:
		return
	var q = otazka
	otazka = null
	rekni(q["jm"], P.OTAZKY[q["i"]][1][i][1])

func _nashle(jm):
	H.hud.sez_zavri()
	if lide.has(jm):
		rozluc(jm)
	else:
		rekni(jm, P.SBOHEM)

func _pojd(jm):
	H.hud.sez_zavri()
	lide[jm]["stav"] = "se mnou"
	lide[jm]["cesta"] = []
	rekni(jm, P.POJDEME)

func _stuj(jm):
	H.hud.sez_zavri()
	lide[jm]["stav"] = "stoji"
	rekni(jm, P.CEKAM)

func _sedni(jm):
	H.hud.sez_zavri()
	lide[jm]["stav"] = "jde"
	lide[jm]["cesta"] = [lide[jm]["sed"][0]]

# ------------------------------------------------------------ MOJE CIGARETA
func zapal(jm = ""):
	H.hud.sez_zavri()
	if cig != null:
		_tipni()
		return
	cig = _cigareta()
	H.hrac.kam.add_child(cig)
	cig.position = Vector3(0.16, -0.17, -0.34)
	cig.rotation = Vector3(-0.25, PI + 0.5, 0)
	uhlik = cig.get_node("Uhlik").material_override
	cig.set_meta("dym", _dym(H.hrac.kam, Vector3(0, -0.07, -0.25)))
	cig.get_meta("dym").direction = Vector3(0, 0.2, -1)
	cig_t = 60.0
	for j in lide:
		if lide[j]["u"].position.distance_to(H.hrac.global_position) < 7.0 and j != "Lenka":
			lide[j]["kour"] = 56.0 + randf() * 6.0
	if jm != "":
		rekni(jm, P.KOUR if jm != "Lenka" else ["Já nekouřím, ale ráda tu s vámi postojím."])

func _tipni():
	if cig != null:
		cig.get_meta("dym").queue_free()
		cig.queue_free()
	cig = null

func _cig_krok(d):
	if cig == null:
		return
	cig_t -= d
	if cig_t <= 0.0 or H.v_aute != null or H.vlaky.jedu != null:
		_tipni()
		return
	var t = fmod(cig_t, 7.0)
	var u = t < 2.4 and t > 0.4
	cig.position = cig.position.lerp(Vector3(0.012, -0.085, -0.2) if u else Vector3(0.16, -0.17, -0.34), 1.0 - exp(-d * 6.0))
	uhlik.emission_energy_multiplier = 7.0 if u and t < 1.8 else 1.6
	if t < 0.4 and not cig.has_meta("v"):
		cig.set_meta("v", true)
		cig.get_meta("dym").restart()
	elif t > 0.4:
		cig.remove_meta("v")

func _physics_process(d):
	if H == null or H.stavi or H.osada == null or H.vlaky.spoje.is_empty():
		return
	_stridani(d)
	_ohen_krok(d)
	_auta_krok(d)
	_cig_krok(d)
	var ja = H.mesto._kde()
	for j in lide.keys():
		var k = lide[j]
		_krok_k(k, d)
		if k["u"].position.distance_to(ja) < 80.0:
			_poza(k, d)
	if otazka != null:
		otazka["t"] -= d
		if otazka["t"] < 0.0 or u_me() != otazka["jm"] and otazka["t"] < 30.0:
			otazka = null
	# kdyz stojim u kamarada, sam neco prohodi nebo se zepta
	var jm : Variant = u_me()
	if jm != null and lide.has(jm) and not H.hud.skup["seznam"].visible:
		ticho_t -= d
		if ticho_t < 0.0 and otazka == null:
			if randf() < 0.55:
				_zeptej(jm)
			else:
				rekni(jm, P.REKNE)
