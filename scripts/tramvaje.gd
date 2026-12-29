extends Node3D
# TRAMVAJE V KOLEJOVE: linky 1 a 2 krouzi proti smeru hodin, stavi v zastavkach, otviraji dvere a lide nastupuji i vystupuji.
const MISTA = preload("res://scripts/mista_tram.gd").M
const Vozidlo = preload("res://scripts/vozidlo.gd")
# kruhy linek: zapadni kolej, vychodni kolej, severni kolej, jizni kolej (rohy maji polomer 25 m)
const KRUH = [[-381.7, -268.3, 260.3, 399.7], [-491.7, -378.3, 260.3, 399.7]]
const R = 25.0
const DS = 0.5
# vsech 19 vozu dopravniho podniku: model, zvuk, podlaha, kabina vpredu, kam az jde vzadu, pulka delky, evidencni cislo
const VOZY = [["tram_1975", "1975", 0.9, 5.1, -5.6, 7.05, "301"], ["tram_1995", "1990", 0.9, 5.1, -5.6, 7.23, "603"],
	["tram_1989", "1989", 0.9, 13.2, -13.2, 15.2, "801"], ["tram_2010", "2010", 0.35, 12.8, -13.2, 15.7, "1505"],
	["tram_1976", "1975", 0.9, 5.1, -5.6, 7.05, "318"], ["tram_2000", "1990", 0.9, 5.1, -5.6, 7.23, "634"],
	["tram_1983", "1989", 0.9, 9.0, -9.0, 11.0, "701"], ["tram_2002", "2010", 0.35, 12.8, -13.2, 15.7, "1501"],
	["tram_1978", "1975", 0.9, 12.5, -13.0, 14.5, "342"], ["tram_1990", "1990", 0.9, 5.1, -5.6, 7.23, "561"],
	["tram_1980", "1989", 0.9, 5.1, -5.6, 7.23, "410"], ["tram_2006", "2010", 0.35, 12.8, -13.2, 15.7, "1503"],
	["tram_1986", "1989", 0.9, 9.0, -9.0, 11.0, "722"], ["tram_1977", "1975", 0.9, 5.1, -5.6, 7.05, "327"],
	["tram_1992", "1990", 0.9, 5.1, -5.6, 7.23, "577"], ["tram_2004", "2010", 0.35, 12.8, -13.2, 15.7, "1502"],
	["tram_1979", "1975", 0.9, 5.1, -5.6, 7.05, "355"], ["tram_1998", "1990", 0.9, 5.1, -5.6, 7.23, "618"],
	["tram_2008", "2010", 0.35, 12.8, -13.2, 15.7, "1504"]]
const LINKA = [0, 0, 1, 1]   # ctyri vozy na trati; kazdy den vyjedou jine
# zastavky: jmeno, linka, kde (bod u koleje)
const ZAST = [["Kolejov, střed", 0, Vector2(-381.7, 355)], ["Kolejov, nádraží", 0, Vector2(-325, 399.7)], ["Kolejov, Pekárna", 0, Vector2(-268.3, 308)], ["Kolejov, náměstí", 0, Vector2(-325, 260.3)],
	["Kolejov, vozovna", 1, Vector2(-378.3, 304)], ["Kolejov, sídliště", 1, Vector2(-435, 260.3)], ["Kolejov, západ", 1, Vector2(-491.7, 353)], ["Kolejov, U Vily", 1, Vector2(-435, 399.7)]]
const LISTEK = 20
var H = null
var P = [[], []]             # body drahy po pul metru
var D = 0.0                  # delka kruhu (oba stejne)
var VM = [[], []]            # nejvyssi rychlost v kazdem bode
var zast = []
var tr = []
var zony = [null, null]      # krizeni obou linek na severu a na jihu: jen jedna tramvaj naraz
var jezdi = false
var kr = 0
var nabeh = 0.0
var prek = []

func delka(l):
	return [KRUH[l][3] - KRUH[l][2] - 2.0 * R, KRUH[l][1] - KRUH[l][0] - 2.0 * R]

func _draha(l):
	var k = KRUH[l]
	var L = delka(l)
	var B = [Vector2(k[0], k[2] + R)]
	var d = Vector2(0, 1)
	var p = B[0]
	for i in range(4):
		var q = p + d * L[i % 2]
		B.append(q)
		p = q
		var vl = Vector2(d.y, -d.x)         # vlevo ve smeru jizdy
		var c = q + vl * R
		for j in range(1, 40):
			var a = PI * 0.5 * j / 39.0
			B.append(c - vl * R * cos(a) + d * R * sin(a))
		p = c + d * R
		d = vl
	return B

func priprav():
	for l in [0, 1]:
		var B = _draha(l)
		var s = [0.0]
		for i in range(1, B.size()):
			s.append(s[-1] + B[i].distance_to(B[i - 1]))
		D = s[-1]
		var n = int(D / DS)
		var j = 0
		for i in range(n):
			var x = D * i / n
			while s[j + 1] < x:
				j += 1
			P[l].append(B[j].lerp(B[j + 1], (x - s[j]) / maxf(s[j + 1] - s[j], 0.0001)))
		var L = delka(l)
		for i in range(n):
			var x = fposmod(D * i / n, D * 0.5)
			var ob = x > L[0] and x < L[0] + R * PI * 0.5 or x > D * 0.5 - R * PI * 0.5
			VM[l].append(5.0 if ob else 9.5)
		for k in range(2):       # brzdit se musi vcas
			for i in range(n - 1, -1, -1):
				VM[l][i] = minf(VM[l][i], sqrt(VM[l][(i + 1) % n] * VM[l][(i + 1) % n] + 2.0 * 0.8 * DS))
	for z in ZAST:
		var s = nej(z[1], z[2])
		var d = smer(z[1], s)
		var pr = Vector2(-d.y, d.x)          # vpravo ve smeru jizdy
		var p = z[2] + pr * 4.6
		zast.append({"jm": z[0], "l": z[1], "s": s, "d": d, "p": Vector3(p.x, 0, p.y), "n": Vector3(pr.x, 0, pr.y), "lide": []})
	for i in range(LINKA.size()):
		tr.append(_vuz(i, VOZY[i]))

func nej(l, q):
	var m = 1e9
	var o = 0
	for i in range(P[l].size()):
		var x = P[l][i].distance_squared_to(q)
		if x < m:
			m = x
			o = i
	return D * o / P[l].size()

func bod(l, s):
	var n = P[l].size()
	var x = fposmod(s, D) / D * n
	var i = int(x)
	return P[l][i % n].lerp(P[l][(i + 1) % n], x - i)

func smer(l, s):
	return (bod(l, s + 0.4) - bod(l, s - 0.4)).normalized()

func _baze(d):
	return Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x))

# ------------------------------------------------------------ VOZY

func vuz_dne(i):
	return VOZY[(int(maxf(H.stavby.den(), 1.0) - 1.0) * LINKA.size() + i) % VOZY.size()]

func _stridej():
	# rano vyjedou z vozovny jine vozy; vymeni se jen ten, ktery hrac nevidi
	for i in range(tr.size()):
		var t = tr[i]
		var q = vuz_dne(i)
		if t["q"] == q or t["stoji"] >= 0 or H.vlaky.jedu != null and H.vlaky.jedu.get("tram") == t:
			continue
		if t["cl"][0]["n"].global_position.distance_to(H.mesto._kde()) < 130.0:
			continue
		vymen(i, q)
		return

func vymen(i, q):
	var t = tr[i]
	var n = _vuz(i, q)
	for k in ["s", "v", "stoji", "t", "ot"]:
		n[k] = t[k]
	for c in t["cl"]:
		c["tel"].queue_free()
	t["m"].queue_free()
	t.clear()                    # stejny slovnik: ukazuji na nej zony na krizeni i cestujici
	t.merge(n)
	for c in t["cl"]:
		c["tel"].collision_layer = 1 if jezdi else 0
		c["tel"].collision_mask = 1 if jezdi else 0
	t["zv"].playing = jezdi
	_poloz(t, 0.0)


func _vuz(i, q):
	var m = load("res://models/%s.glb" % q[0]).instantiate()
	add_child(m)
	var t = {"i": i, "q": q, "l": LINKA[i], "m": m, "cl": [], "kl": [], "dv": [], "kola": [], "s": D * (0.5 if i % 2 else 0.0) + (0.0 if i < 2 else D * 0.08), "v": 0.0, "stoji": -1, "t": 0.0, "ot": 0.0, "pul": q[5], "lidi": [], "volno": [], "z": [], "zvon": 0.0, "stop": false, "u": 0.0}
	var cl = m.find_children("Clanek_*", "Node3D", true, false)
	var kl = m.find_children("Kloub_*", "Node3D", true, false)
	t["dvoj"] = cl.is_empty() and m.find_child("Vuz_A", true, false) != null
	if t["dvoj"]:
		cl = [m.find_child("Vuz_A", true, false), m.find_child("Vuz_B", true, false)]
	if cl.is_empty():
		t["cl"].append({"n": m, "x0": 0.0, "a": 2.85, "b": -2.85})
	else:
		var K = kl.map(func(k): return k.position.x)
		for j in range(cl.size()):
			var pod = cl[j].find_children("Podvozek_*", "Node3D", true, false)
			var x = cl[j].position.x
			t["cl"].append({"n": cl[j], "x0": x, "a": K[j - 1] if j > 0 and not t["dvoj"] else x + pod[0].position.x, "b": K[j] if j < K.size() else x + pod[-1].position.x})
		for k in kl:
			t["kl"].append([k, k.position.x])
		for k in m.find_children("Sprahlo*", "Node3D", true, false):
			if k.get_parent() == cl[0].get_parent():
				t["kl"].append([k, k.position.x])
	for c in t["cl"]:
		c["pod"] = c["n"].find_children("Podvozek_*", "Node3D", true, false)
		var mn = 99.0
		var mx = -99.0
		for k in c["n"].find_children("Karoserie*", "MeshInstance3D", true, false):
			mn = minf(mn, k.get_aabb().position.x + k.position.x)
			mx = maxf(mx, k.get_aabb().end.x + k.position.x)
		var b = AnimatableBody3D.new()
		b.sync_to_physics = false
		var cs = CollisionShape3D.new()
		cs.shape = BoxShape3D.new()
		cs.shape.size = Vector3(mx - mn, 2.9, 2.9)
		cs.position = Vector3((mn + mx) * 0.5, 1.75, 0)
		b.add_child(cs)
		add_child(b)
		c["tel"] = b
	for d in m.find_children("Dvere_P?", "Node3D", true, false):
		var j = 0
		for k in range(t["cl"].size()):
			if t["cl"][k]["n"] == d.get_parent():
				j = k
		var ab = d.get_children()
		t["dv"].append({"n": d, "a": ab[0], "b": ab[1], "j": j, "x": d.position.x, "u": d.position.x + t["cl"][j]["x0"]})
	t["kola"] = m.find_children("Naprava_*", "Node3D", true, false)
	for g in m.find_children("*", "MeshInstance3D", true, false):
		var nm = str(g.name)
		g.visibility_range_end = 60.0 if nm.begins_with("Vnitrek") or nm.begins_with("Naprava") else (110.0 if nm.begins_with("Podvozek") or nm.begins_with("Sberac") else (150.0 if nm.begins_with("Dvere") else 300.0))
		if not nm.begins_with("Karoserie"):
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# ridic a cestujici na skutecnych sedackach
	var r = m.find_child("Ridic", true, false)
	if r != null:
		Vozidlo.Lide.clovek(i + 3, Vector3(r.position.x, r.position.y - 0.8, 0), r.get_parent(), 70.0)
	t["volno"] = range(MISTA[q[0]].size())
	t["volno"].shuffle()
	for k in range(int(MISTA[q[0]].size() * 0.3)):
		_posad(t)
	var z = AudioStreamPlayer3D.new()
	z.stream = load("res://sounds/tram/%s_jede.wav" % q[1])
	z.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	z.stream.loop_end = int(z.stream.get_length() * z.stream.mix_rate)
	z.unit_size = 7.0
	z.max_distance = 110.0
	z.volume_db = -60.0
	t["cl"][0]["n"].add_child(z)
	t["zv"] = z
	for n in ["dvere", "zavira", "zvon"]:
		H.zvuky["tram_%s_%s" % [q[1], n]] = load("res://sounds/tram/%s_%s.wav" % [q[1], n])
	return t

func _zahraj(t, n, db):
	if t["cl"][0]["n"].global_position.distance_to(H.mesto._kde()) < 90.0:
		H.zvuk3("tram_%s_%s" % [t["q"][1], n], t["cl"][0]["n"].global_position + Vector3(0, 2, 0), db)

func _posad(t):
	if t["volno"].is_empty():
		return
	var k = t["volno"].pop_back()
	var q = MISTA[t["q"][0]][k]
	var c = Vozidlo.Lide.clovek(randi() % 8, Vector3(q[1], q[2], q[3]), t["cl"][q[0]]["n"], 45.0)
	if q[4] < 0:
		c.rotation.y = PI
	t["lidi"].append([c, k])

func zapni(a):
	jezdi = a
	visible = a
	for t in tr:
		for c in t["cl"]:
			c["tel"].collision_layer = 1 if a else 0
			c["tel"].collision_mask = 1 if a else 0
		t["zv"].playing = a
		_poloz(t, 0.0)
	for z in zast:
		for c in z["lide"]:
			c.visible = a

func _poloz(t, delta):
	var l = t["l"]
	for c in t["cl"]:
		var p = bod(l, t["s"] + c["a"])
		var q = bod(l, t["s"] + c["b"])
		var d = (p - q).normalized()
		var o = p - d * (c["a"] - c["x0"])
		var T = Transform3D(_baze(d), Vector3(o.x, 0.012, o.y))
		c["n"].global_transform = T
		c["tel"].global_transform = T
		for b in c["pod"]:
			var e = T.basis.inverse() * _baze(smer(l, t["s"] + c["x0"] + b.position.x)).x
			b.rotation.y = atan2(-e.z, e.x)
	for k in t["kl"]:
		var p = bod(l, t["s"] + k[1])
		k[0].global_transform = Transform3D(_baze(smer(l, t["s"] + k[1])), Vector3(p.x, 0.012, p.y))
	if delta > 0.0:
		for k in t["kola"]:
			k.rotation.z -= t["v"] * delta / 0.35

func _dvere(t):
	var a = smoothstep(0.0, 1.0, t["ot"]) * deg_to_rad(84.0)
	for d in t["dv"]:
		d["a"].rotation.y = -a
		d["b"].rotation.y = a

# ------------------------------------------------------------ JIZDA
func krok(delta):
	if not jezdi:
		return
	kr += 1
	var ja = H.mesto._kde()
	var dal = Vector2(ja.x + 380.0, ja.z - 330.0).length()
	nabeh += delta
	if dal > 420.0 and kr % 12 != 0:
		return
	var dt = nabeh
	nabeh = 0.0
	if kr % 4 == 0 or dt > 0.1:
		_sber_prekazky(dal)
	for t in tr:
		_jed(t, dt, dal)

func _sber_prekazky(dal):
	prek.clear()
	if dal > 420.0:
		return
	if H.v_aute == null and H.vlaky.jedu == null:
		prek.append([Vector2(H.hrac.global_position.x, H.hrac.global_position.z), 0.4])
	for m in H.vozy:
		var v = H.vozy[m]
		var f = -v.global_basis.z
		for u in ([-1.6, 0.0, 1.6] if v.druh == "auto" else [-5.0, -2.5, 0.0, 2.5, 5.0]):
			var p = v.global_position + f * u
			prek.append([Vector2(p.x, p.z), 0.9])
	for n in H.vlaky.npc:
		var f = -n["b"].global_basis.z
		for u in ([-1.4, 1.4] if not n["bus"] else [-5.0, -2.5, 0.0, 2.5, 5.0]):
			var p = n["b"].global_position + f * u
			prek.append([Vector2(p.x, p.z), 0.9])

func prekazky(L):
	# aby cizi auta dala tramvaji prednost
	if not jezdi:
		return
	for t in tr:
		var x = -t["pul"] + 0.5
		while x < t["pul"] + (5.0 if t["v"] > 1.0 else 0.0):
			var p = bod(t["l"], t["s"] + x)
			L.append([Vector3(p.x, 0, p.y), null, t["v"], 1.5])
			x += 2.5

func _v_ceste(t):
	var cl = t["s"] + t["pul"]
	var p0 = bod(t["l"], cl)
	var kam = t["v"] * t["v"] / 2.4 + 3.5
	for q in prek:
		if q[0].distance_squared_to(p0) > 1000.0:
			continue
		var x = 0.3
		while x < kam:
			if bod(t["l"], cl + x).distance_to(q[0]) < 1.45 + q[1]:
				return x
			x += 1.2
	return 1e9

func _zona(t):
	# krizeni linek: pred obloukem na severu a na jihu pocka, az je volno
	var L = delka(t["l"])
	var ob = R * PI * 0.5
	var Z = [[D - ob, ob + 4.0], [L[0], ob]] if t["l"] == 0 else [[D * 0.5 + L[0], ob], [D * 0.5 - ob, ob + 4.0]]
	var nejd = 1e9
	for i in [0, 1]:
		var z0 = Z[i][0] - 1.0
		var do_ = fposmod(z0 - (t["s"] + t["pul"]) + D * 0.5, D) - D * 0.5
		var uvnitr = fposmod(t["s"] + t["pul"] - z0, D) < Z[i][1] + 2.0 * t["pul"] + 2.0
		if zony[i] == t:
			if not uvnitr and do_ > 25.0 or not uvnitr and do_ < 0.0:
				zony[i] = null
		elif uvnitr and zony[i] == null:
			zony[i] = t
		elif do_ >= 0.0 and do_ < 22.0 and not (t["stoji"] >= 0 and t["t"] > 1.0):
			if zony[i] == null:
				zony[i] = t
			else:
				nejd = minf(nejd, do_)
	return nejd

func pristi(t):
	var m = 1e9
	var o = 0
	for i in range(zast.size()):
		if zast[i]["l"] == t["l"]:
			var d = fposmod(zast[i]["s"] - t["s"] - (0.6 if t["stoji"] < 0 else 0.0), D)
			if i == t["stoji"]:
				d = 0.0
			if d < m:
				m = d
				o = i
	return [o, m]

func _jed(t, delta, dal):
	t["zvon"] -= delta
	if t["stoji"] >= 0:
		t["v"] = 0.0
		t["t"] -= delta
		var cil = 1.0 if t["t"] > 2.4 else 0.0
		if cil == 0.0 and _ve_dverich(t):         # nikoho neprivrit
			t["t"] = 3.6
			cil = 1.0
		if cil == 0.0 and t["ot"] >= 1.0:
			_zahraj(t, "zavira", -8.0)
		var o = move_toward(t["ot"], cil, delta / 1.3)
		if o != t["ot"]:
			t["ot"] = o
			if dal < 260.0 or o == 0.0 or o == 1.0:
				_dvere(t)
		if t["t"] <= 0.0 and t["ot"] <= 0.0 and _zona(t) > 1e8:
			t["od"] = t["stoji"]
			t["stoji"] = -1
			t["s"] += 0.7
			_zahraj(t, "zvon", -9.0)
		return
	var n = P[t["l"]].size()
	var vm = VM[t["l"]][int(fposmod(t["s"] + t["pul"] * 0.5, D) / D * n) % n]
	vm = minf(vm, VM[t["l"]][int(fposmod(t["s"], D) / D * n) % n])
	var z = pristi(t)
	vm = minf(vm, sqrt(maxf(0.0, 2.0 * 0.8 * (z[1] - 0.05))) + 0.12)
	# prekazka, tramvaj prede mnou a krizeni
	if kr % 4 == t["i"] or delta > 0.1:
		var c = _v_ceste(t)
		for q in tr:
			if q != t and q["l"] == t["l"]:
				c = minf(c, fposmod(q["s"] - t["s"], D) - q["pul"] - t["pul"] - 3.0)
		t["volna"] = minf(c - 2.2, 1e8)
		t["zakaz"] = _zona(t)
		if c < 1e8 and t["zvon"] <= 0.0 and c < 14.0 and dal < 200.0:
			t["zvon"] = 5.0
			_zahraj(t, "zvon", -4.0)
	var st = minf(t.get("volna", 1e8), t.get("zakaz", 1e9) - 0.5)
	if st < 60.0:
		vm = minf(vm, sqrt(maxf(0.0, 2.0 * 1.2 * st)))
	t["v"] = move_toward(t["v"], vm, delta * (0.8 if vm > t["v"] else 1.6))
	if st <= 0.0 and t["v"] < 0.5:
		t["v"] = 0.0
	var ds = minf(t["v"] * delta, maxf(0.0, z[1]))
	t["s"] = fposmod(t["s"] + ds, D)
	if z[1] - ds < 0.12:
		t["s"] = zast[z[0]]["s"]
		t["stoji"] = z[0]
		t["v"] = 0.0
		t["t"] = 9.0
		_zahraj(t, "dvere", -8.0)
		t["t"] = maxf(9.0, 4.0 + _vymena(t, zast[z[0]]))
	if dal < 420.0:
		_poloz(t, delta if dal < 120.0 else 0.0)
	if dal < 160.0:
		t["zv"].volume_db = lerpf(-34.0, -9.0, clampf(t["v"] / 5.0, 0.0, 1.0))
		t["zv"].pitch_scale = 0.4 + 0.65 * t["v"] / 9.5

func _ve_dverich(t):
	if H.v_aute != null or H.vlaky.jedu != null:
		return false
	for d in t["dv"]:
		if d["n"].global_position.distance_to(H.hrac.global_position + Vector3(0, 0.4, 0)) < 1.1:
			return true
	return false

func _vymena(t, z):
	# par lidi vystoupi, cekajici nastoupi; vraci, jak dlouho to trva
	if z["p"].distance_to(H.mesto._kde()) > 90.0:
		return 0.0
	var ven = mini(t["lidi"].size(), randi_range(1, 3))
	var W = H.vlaky
	for i in range(ven):
		var q = t["lidi"].pop_at(randi() % t["lidi"].size())
		get_tree().create_timer(1.6 + i * 0.8).timeout.connect(func():
			t["volno"].push_front(q[1])
			if is_instance_valid(q[0]):
				q[0].queue_free()
			if t["ot"] < 0.5:
				return
			var c = W._chodec(randi() % 3)
			var d = t["dv"][i % t["dv"].size()]
			c.global_position = _u_dveri(d, 0.9)
			var kam = z["p"] + z["n"] * randf_range(1.5, 2.6) + Vector3(z["d"].x, 0, z["d"].y) * randf_range(-9.0, 9.0)
			H._projdi(c, kam, func(): get_tree().create_timer(5.0).timeout.connect(c.queue_free)))
	var dov = 0
	for l in z["lide"]:
		if not l.visible or dov >= t["volno"].size():
			continue
		var i = dov
		dov += 1
		get_tree().create_timer(2.0 + ven * 0.6 + i * 0.9).timeout.connect(func():
			if t["ot"] < 0.5 or not jezdi:
				return
			l.visible = false
			var c = W._chodec(z["lide"].find(l))
			c.global_transform = l.global_transform
			var kam = _u_dveri(_nej_dvere(t, l.global_position), 0.9)
			H._projdi(c, kam, func():
				c.queue_free()
				_posad(t))
			get_tree().create_timer(16.0).timeout.connect(func(): if is_instance_valid(l): l.visible = jezdi))
	return 2.6 + ven * 0.8 + dov * 0.9 + (3.4 if dov > 0 else 0.0)

func _u_dveri(d, o):
	var p = d["n"].global_transform * Vector3(0, 0, o)
	return Vector3(p.x, 0.05, p.z)

func _nej_dvere(t, p):
	var o = t["dv"][0]
	for d in t["dv"]:
		if d["n"].global_position.distance_to(p) < o["n"].global_position.distance_to(p):
			o = d
	return o

# ------------------------------------------------------------ HRAC
func u_me() -> Variant:
	if not jezdi or H.v_aute != null or H.vlaky.jedu != null:
		return null
	for t in tr:
		if t["stoji"] >= 0 and t["ot"] > 0.6:
			var d = _nej_dvere(t, H.hrac.global_position)
			if _u_dveri(d, 1.0).distance_to(H.hrac.global_position) < 3.0:
				return t
	return null

func nastup(t):
	var d = _nej_dvere(t, H.hrac.global_position)
	var y = t["cl"][d["j"]]["n"].global_rotation.y
	H.vlaky.jedu = {"v": null, "tram": t, "u": d["u"], "z": 0.35, "yaw": y, "st": "", "nt": 0.5, "krok": 0.0}
	H.hrac.velocity = Vector3.ZERO
	var pl = "Na jízdenku nemáš, řidič mávl rukou."
	if H.mesto.penize >= LISTEK:
		H.mesto.plat(-LISTEK)
		pl = "Jízdenka za %d Kč je zaplacená." % LISTEK
	H.zprava("Linka %d, vůz %s. %s Joystickem se projdeš vozem." % [t["l"] + 1, t["q"][6], pl], 5.0)

func co():
	var j = H.vlaky.jedu
	return "vlak_tramven" if j["tram"]["stoji"] >= 0 and j["tram"]["ot"] > 0.6 else ""

func ven(s = "Vystoupil jsi z tramvaje"):
	var j = H.vlaky.jedu
	var t = j["tram"]
	if j.has("sv"):
		j["sv"].queue_free()
	var o = t["dv"][0]
	for d in t["dv"]:
		if absf(d["u"] - j["u"]) < absf(o["u"] - j["u"]):
			o = d
	H.vlaky.jedu = null
	H.hrac.global_position = _u_dveri(o, 1.5) + Vector3(0, 0.1, 0)
	H.hrac.velocity = Vector3.ZERO
	if s != "":
		H.zprava(s, 3.0)
	H.uloz()

func chuze_dovnitr(p):
	# kdo jde primo do otevrenych dveri, ten nastoupi
	if p.length() < 0.3:
		return
	var t = u_me()
	if t == null:
		return
	var d = _nej_dvere(t, H.hrac.global_position)
	var o = d["n"].global_transform.affine_inverse() * H.hrac.global_position
	var s = d["n"].global_basis.inverse() * (Basis(Vector3.UP, H.hrac.yaw) * Vector3(p.x, 0, p.y))
	if absf(o.x) < 0.9 and o.z < 1.35 and s.z < -0.3:
		nastup(t)

func _clanek(t, u):
	for c in t["cl"]:
		if u >= c["b"] or c == t["cl"][-1]:
			return c

func chuze(p, delta, bezi):
	var j = H.vlaky.jedu
	var t = j["tram"]
	if p.length() < 0.1:
		return
	var c = _clanek(t, j["u"])
	var s = c["n"].global_basis.inverse() * (Basis(Vector3.UP, H.hrac.yaw) * Vector3(p.x, 0, p.y)) * delta * (3.2 if bezi else 1.9)
	j["krok"] += s.length()
	var q = t["q"]
	j["u"] = clampf(j["u"] + s.x, q[4], q[3])
	if t["dvoj"]:                # mezi dvema spojenymi vozy se neprochazi
		j["u"] = clampf(j["u"], c["x0"] - 5.6, c["x0"] + 5.05)
	var u_dv = t["dv"].any(func(d): return absf(d["u"] - j["u"]) < 0.55)
	j["z"] = clampf(j["z"] + s.z, -0.3, 0.85 if u_dv else maxf(0.3, j["z"] - delta * 2.0))
	if u_dv and j["z"] > 0.8 and s.z > 0.0 and t["ot"] > 0.6 and j["nt"] <= 0.0:
		ven()

func sedim():
	var j = H.vlaky.jedu
	var t = j["tram"]
	var c = _clanek(t, j["u"])
	j["nt"] -= get_physics_process_delta_time()
	H.hrac.global_position = c["n"].global_transform * Vector3(j["u"] - c["x0"], t["q"][2] + absf(sin(j["krok"] * 2.4)) * 0.03, j["z"])
	var y = c["n"].global_rotation.y
	H.hrac.yaw += wrapf(y - j["yaw"], -PI, PI)
	j["yaw"] = y
	H.hrac.rotation.y = H.hrac.yaw
	H.hrac.kam.rotation.x = H.hrac.pit
	if not j.has("sv"):
		j["sv"] = OmniLight3D.new()
		j["sv"].omni_range = 8.0
		j["sv"].light_color = Color(1, 0.95, 0.85)
		add_child(j["sv"])
	j["sv"].global_position = H.hrac.global_position + Vector3(0, 1.8, 0)
	j["sv"].light_energy = 1.5 * [0.0, 0.5, 1.0, H.vlaky.tma][H.noc]
	var z = pristi(t)
	var jm = zast[z[0]]["jm"]
	if t["stoji"] >= 0:
		H.hud.napis.text = "Linka %d   %s   %s" % [t["l"] + 1, jm, "dveře se zavírají" if t["t"] < 2.4 else "odjezd za %d s" % int(ceil(t["t"]))]
	else:
		H.hud.napis.text = "Linka %d   příští: %s  %d m   %d km/h" % [t["l"] + 1, jm, int(z[1]), int(t["v"] * 3.6)]
		if j["st"] != jm and t["v"] > 3.0:
			j["st"] = jm
			H.vlaky.hlas_rada(["gong", "tr_%d" % z[0]])
