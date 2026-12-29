extends Node3D
# ZAVERECNE VECI: nakladni vlak s Medvedem, bar a luzko ve vlaku, opravdovy snih a Vanoce
var H = null
var W = null
const POPIS = {"vlak_bar": "BAR\nněco si dát", "vlak_spi": "LEHNOUT SI\nna lůžko", "vlak_vstan": "VSTÁT", "stanek": "VÁNOČNÍ STÁNEK", "darek": "ROZBALIT DÁREK",
	"montaz": "MONTOVAT TRAMVAJ", "vrak_kup": "KOUPIT VRAK"}

func postav():
	W = H.vlaky
	_vanoce_postav()

func krok(d):
	_naklad(d)
	_spanek(d)
	_snih(d)
	_vanoce(d)
	_dilna(d)
	st_t -= d
	if st_t < 0.0:
		st_t = 1.0
		if H.osada != null and H.osada.get("kolejov") != null and H.osada.kolejov.tram.jezdi:
			H.osada.kolejov.tram._stridej()
		_oprava_vraku()

var st_t = 0.0

func co():
	if H.v_aute != null:
		return ""
	if _u_montaze():
		return "montaz"
	if u_vraku() != "":
		return "vrak_kup"
	return _vanoce_co()

func udelej(k):
	if k == "stanek":
		_stanek()
	elif k == "darek":
		_darek()
	elif k == "montaz":
		montuj()
	elif k == "vrak_kup":
		kup_vrak()

func uloz():
	return {"darek": darek_rok, "mont": mont, "vr": vr}

func nacti(s):
	if s is Dictionary:
		darek_rok = int(s.get("darek", 0))
		if s.get("mont") is Array and s["mont"].size() == 2:
			mont = [maxi(0, int(s["mont"][0])), clampi(int(s["mont"][1]), 0, 5)]
		vr = {}
		if s.get("vr") is Dictionary:
			for k in s["vr"]:
				if (VR.has(k) or k == "t89") and s["vr"][k] is Dictionary:
					vr[k] = {"ted": bool(s["vr"][k].get("ted", false)), "hot": bool(s["vr"][k].get("hot", false)), "jiny": s["vr"][k].get("jiny", {}) if s["vr"][k].get("jiny", {}) is Dictionary else {}}

# ------------------------------------------------------------ NAKLADNI VLAK
# Medved TD 60 s kontejnery a cisternami. Projede kolem hrace, kdyz je mezi osobnimi vlaky dost mista.
const NA_VM = 15.0
const DRUHY = [["vuz", "vuz", "cis", "cis", "vuz"], ["cis", "cis", "cis", "cis"], ["vuz", "vuz", "vuz", "vuz"], ["cis", "vuz", "cis", "vuz"]]
const LOZE = [["td_kontejner_40", "td_kontejner_20"], ["td_kontejner_uhli", "td_kontejner_uhli", "td_kontejner_uhli"], ["td_kontejner_20", "td_kontejner_cisterna", "td_kontejner_20"], ["td_kontejner_20", "td_kontejner_40"]]
var na : Variant = null      # vlak ve stejnem tvaru jako vlaky v doprava.gd, at na nej funguji prejezdy a srazky
var na_t = 20.0              # za jak dlouho se zkusi dalsi
var na_do = 0.0              # kam jeste dojede
var na_poc = 0
var na_sc = {}

func _na_u(nm):
	if not na_sc.has(nm):
		na_sc[nm] = load("res://models/z/%s.scn" % nm)
	var u = na_sc[nm].instantiate()
	for mi in u.find_children("*", "MeshInstance3D", true, false):
		mi.visibility_range_end = 340.0
		if str(mi.name).begins_with("Podvozek"):
			mi.visibility_range_end = 130.0
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for k in range(mi.mesh.get_surface_count()):
			if mi.mesh.surface_get_name(k) == "b":
				mi.set_surface_override_material(k, H.stavby._barevny())
	return u

func na_volno(k, s0, s1, doba):
	# na koleji k nesmi mezi s0 a s1 po celou dobu nikdo jet ani stat; hlida se i souseni ze severni trati
	var DL = W.K[k]["DL"]
	var S = s1 - s0
	for i in range(0, int(S), 40):
		var p = W.kbod(k, s0 + i)
		var u = W.pismeno(p)
		if H.zel != null and (H.zel.vyl == u or H.zel.stav.get(u, 0) in [1, 2]):
			return false
		if H.stavby.vyluka_k() == 2 - k and Vector2(p.x, p.y + 92.0).length() < 90.0:
			return false
	if H.zel != null and H.zel.nv != null and H.zel.nv["stav"] != "naklada":
		return false
	var c0 = W.cas
	var stred = W.kbod(k, (s0 + s1) * 0.5)
	var R = []
	for i in range(0, int(S) + 1, 14):
		R.append(W.kbod(k, s0 + i))
	var ok = true
	for v in W.vlaky:
		if v.get("skr", false):
			continue
		var x0 = v["s"]
		for dt in range(0, int(doba) + 1, 5):
			if dt > 0:
				if v["stav"] != "":
					break
				W.cas = c0 + dt
				v["s"] = W.plan(v["i"])[0]
			if v["k"] == k:
				var x = fposmod(v["s"] - s0 + 90.0, DL)
				if x < S + 180.0:
					ok = false
			elif v["k"] >= 2:
				for q in [-v["pul"], 0.0, v["pul"]]:
					var b = W.poloha(v, q)
					if b.distance_to(stred) > S * 0.5 + 60.0:
						continue
					for r in R:
						if r.distance_squared_to(b) < 81.0:
							ok = false
							break
			if not ok:
				break
		W.cas = c0
		v["s"] = x0
		if not ok:
			return false
	return true

func na_postav(k, s0, s1, druh):
	var x = 0.0
	var P = [["td60_medved", 10.1, 5.8, []]]
	for i in range(druh.size()):
		P.append(["td_cisterna", 7.6, 4.7, []] if druh[i] == "cis" else ["td_kontejner_vuz", 10.1, 7.0, LOZE[(na_poc + i) % LOZE.size()]])
	var dl = 0.0
	for q in P:
		dl += q[1] * 2.0 + 1.1
	na = {"i": -7, "typ": "nakl", "k": k, "cislo": "Nákladní vlak", "jm": "Medvěd", "S": {"vozy": []}, "pul": dl * 0.5, "s": s0, "v": NA_VM, "auta": [], "stav": "", "t": 0.0, "posk": -999.0, "stoji": -1, "pz": 0.0}
	x = dl * 0.5
	for q in P:
		var b = AnimatableBody3D.new()
		b.sync_to_physics = false
		b.collision_layer = 4 | 2
		b.collision_mask = 0
		var cs = CollisionShape3D.new()
		cs.shape = BoxShape3D.new()
		cs.shape.size = Vector3(q[1] * 2.0, 3.4, 2.8)
		cs.position.y = 2.1
		b.add_child(cs)
		var m = _na_u(q[0])
		b.add_child(m)
		var lx = -9.15
		for n in q[3]:
			var h = 6.1 if n == "td_kontejner_40" else 3.0
			var c = _na_u(n)
			b.add_child(c)
			c.position = Vector3(lx + h, 1.2, 0)
			lx += h * 2.0 + 0.1
		add_child(b)
		x -= q[1] + 0.55
		na["auta"].append({"b": b, "m": m, "q": [q[0], x, q[1], q[2]]})
		x -= q[1] + 0.55
		na["S"]["vozy"].append([q[0], 0, q[1], q[2], false])
	na_do = s1
	for r in [["zi", "r_idle"], ["zv", "r_run"]]:
		var z = AudioStreamPlayer3D.new()
		z.stream = H.zvuky[r[1]]
		z.unit_size = 14.0
		z.max_distance = 200.0
		z.pitch_scale = 0.62
		z.volume_db = -4.0
		na["auta"][0]["b"].add_child(z)
		z.play()
		na[r[0]] = z
	var sv = MeshInstance3D.new()
	sv.mesh = BoxMesh.new()
	sv.mesh.size = Vector3(0.06, 0.2, 1.9)
	sv.material_override = H._barva(Color(1, 0.97, 0.85))
	sv.material_override.emission_enabled = true
	sv.material_override.emission = Color(1, 0.95, 0.8)
	sv.material_override.emission_energy_multiplier = 3.0
	sv.position = Vector3(10.12, 1.75, 0)
	na["auta"][0]["b"].add_child(sv)
	na_poc += 1
	_na_poloz()

func _na_poloz():
	var k = na["k"]
	for a in na["auta"]:
		var q = a["q"]
		var p1 = W.kbod(k, na["s"] + q[1] + q[3])
		var p2 = W.kbod(k, na["s"] + q[1] - q[3])
		var d = (p1 - p2).normalized()
		var c = (p1 + p2) * 0.5
		a["b"].global_transform = Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(c.x, W.TEMENO, c.y))

func na_konec():
	if na != null:
		for a in na["auta"]:
			a["b"].queue_free()
	na = null
	na_t = randf_range(70.0, 150.0)

func nakl():
	return [na] if na != null else []

func obsad(U):
	# navestidla o nem musi vedet
	if na != null:
		var q = -na["pul"]
		while q <= na["pul"] + 0.1:
			U.append([na, na["k"], fposmod(na["s"] + q, W.K[na["k"]]["DL"])])
			q += na["pul"] * 0.25

var na_k = 0
func na_zkus(ja, jen_jednu = false):
	na_k = 1 - na_k
	var k = na_k
	for j in range(1 if jen_jednu else 2):
		var s = W.nej_k(k, Vector2(ja.x, ja.z))
		if W.kbod(k, s).distance_to(Vector2(ja.x, ja.z)) < 110.0:
			var s0 = s - 360.0
			var s1 = s + 470.0
			if na_volno(k, s0 - 120.0, s1 + 40.0, (s1 - s0) / NA_VM + 12.0):
				na_postav(k, s0, s1, DRUHY[na_poc % DRUHY.size()])
				return true
		k = 1 - k
	return false

func _naklad(d):
	if H.hrac == null:
		return
	var ja = H.mesto._kde()
	if na == null:
		if H.stavby.den() < 22.0 or H.easy and H.kval < 0:
			return
		na_t -= d
		if na_t < 0.0:
			na_t = 6.0
			na_zkus(ja, true)
		return
	# pojistka: kdyby pred nim preci jen nekdo byl, zastavi
	var vm = NA_VM
	for u in W.useky:
		if u[1] == na["k"] and u[0]["i"] != -7:
			var z = fposmod(u[2] - na["s"] - na["pul"], W.K[na["k"]]["DL"])
			if z < 160.0:
				vm = minf(vm, sqrt(maxf(0.0, 1.4 * (z - 25.0))))
	if na["stav"] != "":
		na["t"] -= d
		vm = 0.0
		if na["t"] <= 0.0:
			na["stav"] = ""
	na["v"] = move_toward(na["v"], vm, d * (0.5 if vm > na["v"] else (2.6 if na["stav"] != "" else 1.2)))
	na["s"] += na["v"] * d
	_na_poloz()
	if na["v"] > 0.5:
		W._srazky(na)
	na["zv"].volume_db = linear_to_db(0.12 + 0.6 * na["v"] / NA_VM)
	na["zv"].pitch_scale = 0.35 + na["v"] * 0.022
	for p in W.prejezdy:
		var z = fposmod(p["sk"][na["k"]] - na["s"] - na["pul"], W.K[na["k"]]["DL"])
		if z < 75.0 and z > 60.0 and p.get("hn", -99.0) + 20.0 < W.cas_r:
			p["hn"] = W.cas_r
			H.zvuk3("r_houk", na["auta"][0]["b"].global_position + Vector3(0, 3, 0), 6.0, 0.72)
	var dal = na["auta"][na["auta"].size() / 2]["b"].global_position.distance_to(ja)
	if na["s"] > na_do or dal > 560.0:
		na_konec()

# ------------------------------------------------------------ BAR A LUZKO VE VLAKU
const JIDLA = {"kafe": ["Káva s sebou", 40, 80.0, "Horká káva a za oknem krajina."], "polevka": ["Hovězí polévka", 65, 120.0, "Polévka zůstala v talíři i v oblouku."], "svickova": ["Svíčková na smetaně", 169, 300.0, "Svíčková s pěti knedlíky. Paráda!"],
	"parek": ["Párek v rohlíku", 45, 90.0, "Klasika, ta nikdy nezklame."], "rizek": ["Řízek s bramborem", 145, 260.0, "Křupavý řízek. Vydržíš až do večera."], "limo": ["Malinovka", 35, 60.0, "Studená malinovka ze skla."], "dort": ["Větrník", 55, 90.0, "Větrník s karamelem, pozor na kravatu."]}
var noc_c : Variant = null   # zatmaveni pri spanku
var spim = false

func vlak_co(jedu):
	if jedu == null or not jedu.has("v") or jedu["v"] == null or jedu.has("n90"):
		return ""
	if spim:
		return "vlak_vstan"
	if not jedu.get("stoj", false):
		return ""
	var typ = jedu["v"]["S"]["vozy"][jedu["j"]][0]
	if typ == "tdjid" and jedu["x"] > 0.7 and jedu["x"] < 5.8:
		return "vlak_bar"
	if typ == "tdspa" and absf(jedu["x"]) < 8.8 and jedu["v"]["stoji"] < 0:
		return "vlak_spi"
	return ""

func vlak_udelej(k):
	if k == "vlak_bar":
		bar()
	elif k == "vlak_spi":
		var j = W.jedu
		spim = true
		j["kupe"] = clampf(snappedf(j["x"] + 0.55, 2.0) - 0.55, -8.55, 7.45)
		H.hrac.pit = 0.12
		H.hrac.yaw = j["yaw"] + PI
		H.zprava("Dobrou noc. Vlak tě vzbudí v příští stanici.", 4.0)
	else:
		vstan("Vstáváš. Kolem jen tiše klapou koleje.")

func vstan(s):
	spim = false
	Engine.time_scale = 1.0
	if noc_c != null:
		noc_c.color.a = 0.0
	if s != "":
		H.zprava(s, 4.0)

func bar(_s = 0):
	var R = []
	for k in JIDLA:
		var c = JIDLA[k][1]
		R.append(["%s\n%d Kč" % [JIDLA[k][0], c], _snez.bind(k), Color(0.45, 0.08, 0.1, 0.95) if c <= H.mesto.penize else Color(0.25, 0.25, 0.25, 0.95)])
	H.hud.pust_vse()
	H.hud.seznam("JÍDELNÍ VŮZ TD   Máš %d Kč" % H.mesto.penize, R)

func _snez(k):
	var q = JIDLA[k]
	if q[1] > H.mesto.penize:
		H.zprava("Na to nemáš dost peněz.")
		return
	H.mesto.plat(-q[1])
	H.stare.sila = maxf(H.stare.sila, 0.0) + q[2]
	H.zvuk3("kasa", H.hrac.global_position)
	H.hud.sez_zavri()
	H.zprava(q[3] + " Chvíli budeš chodit rychleji.", 4.0)

func _spanek(d):
	if not spim:
		return
	var j = W.jedu
	if j == null or not j.has("v") or j["v"] == null:
		vstan("")
		return
	if noc_c == null:
		noc_c = ColorRect.new()
		noc_c.set_anchors_preset(Control.PRESET_FULL_RECT)
		noc_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		noc_c.color = Color(0.01, 0.01, 0.04, 0.0)
		var cl = CanvasLayer.new()
		cl.layer = 0
		add_child(cl)
		cl.add_child(noc_c)
	noc_c.color.a = move_toward(noc_c.color.a, 0.9, d * 0.18)
	Engine.time_scale = 3.0 if noc_c.color.a > 0.7 and DisplayServer.get_name() != "headless" else 1.0
	if j["v"]["stoji"] >= 0:
		H.stare.sila = maxf(H.stare.sila, 120.0)
		vstan("Dobré ráno! Vlak stojí ve stanici %s. Jsi vyspaný dorůžova." % W.stanice[j["v"]["stoji"]]["jm"])

func lezim():
	# oci na spodnim luzku, vola se po doprava.sedim()
	var j = W.jedu
	var a = j["v"]["auta"][j["j"]]
	H.hrac.global_position = a["m"].global_transform * Vector3(j["kupe"] - 0.85, 0.5, -0.75)

# ------------------------------------------------------------ OPRAVDOVY SNIH
# Kolem hrace lezi vrstva snehu s vyskou po 25 cm. Kola i boty do ni vyjedou koleje, snih brzdi a pri snezeni zase narusta.
const SN = 128
const SB = 0.25
const M_X0 = -1800.0         # maska travy z tools/snih.gd: 1 bod = pul metru
const M_Z0 = -150.0
const S_SNIH = "shader_type spatial;
render_mode cull_back;
uniform sampler2D vyska : filter_linear, repeat_enable;
uniform vec2 stred;
varying vec2 w;
varying float hh;
float hv(vec2 q) { return textureLod(vyska, q / 32.0, 0.0).r * 0.3; }
float hr(vec2 q) { return smoothstep(15.6, 13.0, max(abs(q.x - stred.x), abs(q.y - stred.y))); }
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	hh = hv(w);
	VERTEX.y = hh * hr(w) - 0.02;
	float e = 0.25;
	NORMAL = normalize(vec3(hv(w - vec2(e, 0.0)) - hv(w + vec2(e, 0.0)), 0.26, hv(w - vec2(0.0, e)) - hv(w + vec2(0.0, e))));
}
void fragment() {
	if (hh < 0.012) discard;
	float t = sin(w.x * 91.0) * sin(w.y * 83.0) * sin((w.x + w.y) * 37.0);
	ALBEDO = mix(vec3(0.4, 0.45, 0.54), vec3(0.67, 0.69, 0.73), smoothstep(0.02, 0.07, hh)) * (0.985 + 0.015 * t);
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
}"
var sn_u : Variant = null
var sn_m : Variant = null
var sn_h = PackedFloat32Array()
var sn_c = PackedFloat32Array()   # kolik snehu ma v bode lezet (1 = plna vrstva, 0 = silnice, strecha)
var sn_b = PackedByteArray()      # totez pro obrazek, meni se jen dotcene body
var sn_im : Variant = null
var sn_t : Variant = null
var sn_od = Vector2i(1 << 20, 0)
var sn_fr = []
var sn_zm = false
var sn_mask : Variant = null
var sn_r = 0
var sn_kr = 0.0
var hloubka = 0.0
var sn_vuz = 0.0             # kolik snehu je pod koly meho vozu

func _snih_priprav():
	sn_mask = load("res://models/snih_maska.res") if ResourceLoader.exists("res://models/snih_maska.res") else null
	sn_h.resize(SN * SN)
	sn_c.resize(SN * SN)
	sn_b.resize(SN * SN)
	sn_u = MeshInstance3D.new()
	var p = PlaneMesh.new()
	p.size = Vector2(SN * SB, SN * SB)
	var n = 63 if H.kval == 0 else 127
	p.subdivide_width = n
	p.subdivide_depth = n
	sn_u.mesh = p
	sn_u.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sn_u.custom_aabb = AABB(Vector3(-17, -0.1, -17), Vector3(34, 0.6, 34))
	sn_m = ShaderMaterial.new()
	sn_m.shader = Shader.new()
	sn_m.shader.code = S_SNIH
	sn_u.material_override = sn_m
	add_child(sn_u)
	sn_im = Image.create(SN, SN, false, Image.FORMAT_R8)
	sn_t = ImageTexture.create_from_image(sn_im)
	sn_m.set_shader_parameter("vyska", sn_t)

func plna():
	# jak vysoko dnes snih lezi
	var den = int(W.den)
	return 0.07 + 0.02 * ((den * 3) % 4)

func maska(x, z):
	if sn_mask == null:
		return 0.0
	var i = int((x - M_X0) * 2.0)
	var j = int((z - M_Z0) * 2.0)
	if i < 0 or j < 0 or i >= sn_mask.get_width() or j >= sn_mask.get_height():
		return 0.0
	return 1.0 if sn_mask.get_pixel(i, j).r > 0.5 else 0.0

func _bod(i, j):
	# i, j = cislo policka ve svete
	var x = (i + 0.5) * SB
	var z = (j + 0.5) * SB
	var c = maska(x, z)
	if c > 0.0:
		c = 0.78 + 0.22 * sin(x * 0.7 + sin(z * 0.45) * 1.3) * sin(z * 0.6 - x * 0.2)
	var k = posmod(j, SN) * SN + posmod(i, SN)
	sn_c[k] = c
	sn_h[k] = c * hloubka
	sn_b[k] = int(sn_h[k] * 850.0)

func vyska_snehu(p):
	if sn_u == null or not sn_u.visible:
		return 0.0
	var i = floori(p.x / SB)
	var j = floori(p.z / SB)
	if absi(i - sn_od.x) > SN / 2 - 8 or absi(j - sn_od.y) > SN / 2 - 8:
		return 0.0
	return sn_h[posmod(j, SN) * SN + posmod(i, SN)]

func vytlac(p, r, na_h = 0.012):
	# kolo nebo bota udusi snih; po stranach vznikne maly val
	var i0 = floori(p.x / SB)
	var j0 = floori(p.z / SB)
	var m = int(ceil(r / SB))
	for j in range(j0 - m, j0 + m + 1):
		for i in range(i0 - m, i0 + m + 1):
			if absi(i - sn_od.x) >= SN / 2 or absi(j - sn_od.y) >= SN / 2:
				continue
			var d = Vector2((i + 0.5) * SB - p.x, (j + 0.5) * SB - p.z).length()
			var k = posmod(j, SN) * SN + posmod(i, SN)
			if sn_c[k] <= 0.0:
				continue
			if d < r * 0.75 + 0.06:
				if sn_h[k] > na_h:
					sn_h[k] = na_h
					sn_b[k] = int(na_h * 850.0)
					sn_zm = true
			elif d < r + 0.2 and sn_h[k] > na_h and sn_h[k] < hloubka * 1.35:
				sn_h[k] = minf(hloubka * 1.35, sn_h[k] + 0.004)
				sn_b[k] = int(sn_h[k] * 850.0)
				sn_zm = true

func _snih(d):
	var zap = H.sez.ted == 3 and not H.easy and H.hrac != null and W.jedu == null
	if not zap:
		sn_vuz = 0.0
		if sn_u != null and sn_u.visible:
			sn_u.visible = false
			sn_od = Vector2i(1 << 20, 0)
		return
	if sn_u == null:
		_snih_priprav()
	var ja = H.mesto._kde()
	hloubka = move_toward(hloubka, plna() + 0.05 * H.sez.pada, d * 0.004) if hloubka > 0.0 else plna()
	var od = Vector2i(floori(ja.x / SB), floori(ja.z / SB))
	if ja.y > 6.0:
		sn_u.visible = false
		sn_od = Vector2i(1 << 20, 0)
		return
	sn_u.visible = true
	if absi(od.x - sn_od.x) >= SN / 2 or absi(od.y - sn_od.y) >= SN / 2:
		sn_od = od
		sn_fr.clear()
		for k in range(SN / 2):       # od hrace ven
			sn_fr.append(od.y + k)
			sn_fr.append(od.y - k - 1)
		sn_h.fill(0.0)
		sn_b.fill(0)
		sn_c.fill(0.0)
	elif sn_fr.is_empty():
		while sn_od.x != od.x:
			var s = signi(od.x - sn_od.x)
			sn_od.x += s
			var i = sn_od.x + (SN / 2 - 1 if s > 0 else -SN / 2)
			for j in range(sn_od.y - SN / 2, sn_od.y + SN / 2):
				_bod(i, j)
			sn_zm = true
		while sn_od.y != od.y:
			var s = signi(od.y - sn_od.y)
			sn_od.y += s
			var j = sn_od.y + (SN / 2 - 1 if s > 0 else -SN / 2)
			for i in range(sn_od.x - SN / 2, sn_od.x + SN / 2):
				_bod(i, j)
			sn_zm = true
	for n in range(3):
		if not sn_fr.is_empty():
			var j = sn_fr.pop_front()
			for i in range(sn_od.x - SN / 2, sn_od.x + SN / 2):
				_bod(i, j)
			sn_zm = true
	sn_u.global_position = Vector3(roundf(ja.x / SB) * SB, 0.0, roundf(ja.z / SB) * SB)
	sn_m.set_shader_parameter("stred", Vector2(ja.x, ja.z))
	# stopy: moje vozy, provoz a boty
	var v0 = H.v_aute
	var hl = 0.0
	for v in H.vozy.values():
		if v.global_position.distance_to(ja) < 15.0:
			_kola(v.global_transform, v.druh != "auto", v == v0)
	if v0 != null:
		hl = sn_vuz
		if hl > 0.02 and v0.linear_velocity.length() > 0.3 and not v0.freeze:
			v0.apply_central_force(-v0.linear_velocity.normalized() * v0.mass * 9.8 * minf(0.16, hl * 0.95))
	for n in W.npc:
		if n["v"] > 0.2 and n["b"].global_position.distance_to(ja) < 15.0:
			_kola(n["b"].global_transform, n["bus"] if n.has("bus") else false, false)
	if v0 == null and ja.y < 0.35:
		var h = vyska_snehu(ja)
		if h > 0.03:
			sn_kr += Vector2(H.hrac.velocity.x, H.hrac.velocity.z).length() * d
			H.hrac.velocity.x *= 1.0 - minf(0.05, h * 0.3)
			H.hrac.velocity.z *= 1.0 - minf(0.05, h * 0.3)
		if sn_kr > 0.35:
			sn_kr = 0.0
			vytlac(ja, 0.2, 0.02)
	# snezi: stopy se pomalu zasypavaji
	if H.sez.pada > 0.05:
		for n in range(1):
			sn_r = (sn_r + 1) % SN
			for i in range(SN):
				var k = sn_r * SN + i
				if sn_c[k] > 0.0 and sn_h[k] < sn_c[k] * hloubka:
					sn_h[k] = minf(sn_c[k] * hloubka, sn_h[k] + 0.0032 * H.sez.pada)
					sn_b[k] = int(sn_h[k] * 850.0)
		sn_zm = true
	if sn_zm and Engine.get_physics_frames() % 2 == 0:
		sn_zm = false
		sn_im.set_data(SN, SN, false, Image.FORMAT_R8, sn_b)
		sn_t.update(sn_im)

func _kola(T, velky, muj):
	var x = 0.95 if velky else 0.66
	var z = 2.9 if velky else 1.2
	var h = 0.0
	for q in [Vector3(-x, 0, -z), Vector3(x, 0, -z), Vector3(-x, 0, z), Vector3(x, 0, z)]:
		var p = T * q
		if p.y > 0.9:
			continue
		if muj:
			var c = T * (q + Vector3(0, 0, -0.5 if q.z < 0.0 else 0.0))
			h += vyska_snehu(c)
		vytlac(p, 0.22 if velky else 0.16)
	if muj:
		sn_vuz = lerpf(sn_vuz, h * 0.25, 0.2)

# ------------------------------------------------------------ VANOCE
# od 1. prosince do 6. ledna (podle data v telefonu), nebo kdyz si v nastaveni das zimu
const STROMY_V = [[Vector3(31, 0, 180), 9.0], [Vector3(-325, 0, 300), 10.0], [Vector3(24, 0, -58), 7.0], [Vector3(62.6, 0, 73), 4.5]]
const STANKY = [[Vector3(-338, 0, 303), 0.0], [Vector3(-312, 0, 303), 0.0], [Vector3(36, 0, 166), 0.0]]
const VAN_ZB = [["Horký punč", 45, 120.0], ["Trdelník", 70, 150.0], ["Pražené mandle", 60, 90.0], ["Kapr s bramborovým salátem", 159, 280.0], ["Svařák (nealko)", 50, 120.0]]
var van_u : Variant = null
var van_kul = []             # materialy zarovek po barvach
var van_t = 0.0
var van_z = 0.0
var vanoce = false
var van_zk : Variant = null  # pro zkousky
var darek_rok = 0

func jsou_vanoce():
	if van_zk != null:
		return van_zk
	var t = Time.get_datetime_dict_from_system()
	return t["month"] == 12 or t["month"] == 1 and t["day"] <= 6 or H.sez.volba == 4

func _vanoce_postav():
	nacti(H.zav_s)

func _q(o, p, v, c, sv = 0.0):
	var m = MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	m.mesh.size = v
	m.material_override = H._barva(c) if c is Color else c
	m.position = p
	m.visibility_range_end = 120.0
	if sv > 0.0:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.add_child(m)
	return m

func _zar(c):
	var m = StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 2.0
	return m

func _mnoho(mesh, mat, T0, dal):
	# po ctvercich 120 m, aby fungovala dohlednost
	var G = {}
	for t in T0:
		var k = Vector2i(floori(t.origin.x / 120.0), floori(t.origin.z / 120.0))
		if not G.has(k):
			G[k] = []
		G[k].append(t)
	for k in G:
		_mnoho1(mesh, mat, G[k], dal)

func _mnoho1(mesh, mat, T, dal):
	var c = Vector3.ZERO
	for t in T:
		c += t.origin
	c /= T.size()
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = T.size()
	for i in range(T.size()):
		mm.set_instance_transform(i, Transform3D(T[i].basis, T[i].origin - c))
	var m = MultiMeshInstance3D.new()
	m.multimesh = mm
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.visibility_range_end = dal
	m.position = c
	van_u.add_child(m)

func _stromek(p, v):
	var o = Node3D.new()
	o.position = p
	van_u.add_child(o)
	var km = CylinderMesh.new()
	km.top_radius = 0.018 * v
	km.bottom_radius = 0.028 * v
	km.height = v * 0.2
	var k = MeshInstance3D.new()
	k.mesh = km
	k.material_override = H._barva(Color(0.33, 0.22, 0.13))
	k.position.y = v * 0.1
	o.add_child(k)
	for i in range(5):
		var c = CylinderMesh.new()
		var f = i / 5.0
		c.bottom_radius = v * (0.3 - 0.235 * f)
		c.top_radius = v * 0.02 * (1.0 - f)
		c.height = v * 0.28
		c.radial_segments = 14
		c.rings = 0
		var m = MeshInstance3D.new()
		m.mesh = c
		m.material_override = H._barva(Color(0.1, 0.3 + 0.03 * i, 0.15))
		if H.sez.m_snih != null:
			m.material_override = m.material_override.duplicate()
			m.material_override.next_pass = H.sez.m_snih
		m.position.y = v * (0.26 + 0.155 * i)
		m.visibility_range_end = 260.0
		o.add_child(m)
	# hvezda
	for r in [0.0, PI * 0.25, PI * 0.5, PI * 0.75]:
		var h = _q(o, Vector3(0, v * 1.04, 0), Vector3(v * 0.02, v * 0.12, v * 0.02), van_kul[0], 1.0)
		h.rotation.z = r
		h.visibility_range_end = 260.0
	# darky
	for i in range(6):
		var a = i * 1.05
		var s = v * (0.045 + 0.012 * (i % 3))
		var g = _q(o, Vector3(cos(a) * v * 0.22, s * 0.5, sin(a) * v * 0.22), Vector3(s, s, s), [Color(0.75, 0.1, 0.12), Color(0.12, 0.35, 0.65), Color(0.9, 0.75, 0.2)][i % 3])
		g.rotation.y = a * 2.0
		var t = _q(o, g.position, Vector3(s * 1.03, s * 1.03, s * 0.2), Color(0.95, 0.93, 0.88))
		t.rotation.y = g.rotation.y
	H._zed(p.x - v * 0.1, p.z - v * 0.1, p.x + v * 0.1, p.z + v * 0.1, 4.0) if false else null
	var L = [[], [], [], []]
	var n = int(26 + v * 6)
	for i in range(n):
		var f = float(i) / n
		var a = f * TAU * 5.0
		var r = v * (0.3 - 0.27 * f) * (0.93 + 0.1 * sin(f * 31.4))
		L[i % 4].append(Transform3D(Basis.IDENTITY, p + Vector3(cos(a) * r, v * (0.17 + 0.83 * f), sin(a) * r)))
	return L

func _vanoce_stavba():
	van_u = Node3D.new()
	add_child(van_u)
	for c in [Color(1, 0.82, 0.35), Color(1, 0.15, 0.12), Color(0.2, 0.85, 0.3), Color(0.25, 0.5, 1)]:
		van_kul.append(_zar(c))
	var L = [[], [], [], []]
	var sm = STROMY_V.duplicate()
	for q in sm:
		var x = _stromek(q[0], q[1])
		for i in range(4):
			L[i].append_array(x[i])
	var ku = SphereMesh.new()
	ku.radius = 0.075
	ku.height = 0.15
	ku.radial_segments = 6
	ku.rings = 3
	for i in range(4):
		_mnoho(ku, van_kul[i], L[i], 160.0)
	# hvezdy a vlocky na poulicnich lampach
	var hv = [[], []]
	var ii = 0
	for t in H.lampy_T:
		ii += 1
		if ii % 2 == 0:
			continue
		var o = t.origin + Vector3(0, 4.55, 0)
		for r in range(3 if ii % 4 == 1 else 4):
			var n = 3.0 if ii % 4 == 1 else 4.0
			hv[0 if ii % 4 == 1 else 1].append(Transform3D(t.basis.orthonormalized() * Basis(Vector3.BACK, PI * r / n), o))
	var ty = BoxMesh.new()
	ty.size = Vector3(0.05, 1.1, 0.05)
	_mnoho(ty, _zar(Color(0.75, 0.88, 1.0)), hv[0], 130.0)
	_mnoho(ty, van_kul[0], hv[1], 130.0)
	# stanky
	for q in STANKY:
		var o = Node3D.new()
		o.position = q[0]
		o.rotation.y = q[1]
		van_u.add_child(o)
		var dr = Color(0.45, 0.29, 0.17)
		_q(o, Vector3(0, 0.55, 0.9), Vector3(3.0, 1.1, 0.12), dr)
		_q(o, Vector3(0, 1.12, 0.85), Vector3(3.2, 0.07, 0.5), Color(0.62, 0.43, 0.26))
		_q(o, Vector3(0, 1.2, -0.95), Vector3(3.0, 2.4, 0.1), dr)
		for x in [-1.5, 1.5]:
			_q(o, Vector3(x, 1.2, 0), Vector3(0.1, 2.4, 1.9), dr)
		for s in [-1.0, 1.0]:
			var m = _q(o, Vector3(0, 2.7, s * 0.68), Vector3(3.5, 0.08, 1.65), H._barva(Color(0.55, 0.12, 0.12)).duplicate())
			m.rotation.x = s * 0.48
			if H.sez.m_snih != null:
				m.material_override.next_pass = H.sez.m_snih
		for i in range(4):
			_q(o, Vector3(-1.1 + i * 0.7, 1.24, 0.8), Vector3(0.18, 0.18, 0.18), [Color(0.8, 0.2, 0.15), Color(0.85, 0.65, 0.35), Color(0.5, 0.3, 0.15), Color(0.9, 0.85, 0.7)][i])
		for i in range(11):
			_q(o, Vector3(-1.6 + i * 0.32, 2.28 - 0.1 * sin(i * 1.57) ** 2, 1.42), Vector3(0.08, 0.1, 0.08), van_kul[i % 4], 1.0)
		var l = H.mesto._lab(o, "PUNČ · TRDELNÍK · KAPR", Vector3(0, 2.05, 0.97), 0.0, 0.26, Color(1, 0.9, 0.6))
		l.visibility_range_end = 60.0
		var c = load("res://models/clovek_%d.glb" % (van_u.get_child_count() % 3)).instantiate()
		c.position = Vector3(0.3, 0, -0.25)
		c.rotation.y = -PI * 0.5
		o.add_child(c)
	# snehulaci
	for p in [Vector3(-333, 0, 311), Vector3(63.5, 0, 69.5), Vector3(-10, 0, 186)]:
		var o = Node3D.new()
		o.position = p
		van_u.add_child(o)
		for q in [[0.42, 0.5], [0.95, 0.36], [1.38, 0.24]]:
			var s = SphereMesh.new()
			s.radius = q[1]
			s.height = q[1] * 2.0
			s.radial_segments = 14
			s.rings = 8
			var m = MeshInstance3D.new()
			m.mesh = s
			m.material_override = H._barva(Color(0.95, 0.97, 1.0))
			m.position.y = q[0]
			m.visibility_range_end = 120.0
			o.add_child(m)
		_q(o, Vector3(0, 1.38, 0.3), Vector3(0.06, 0.06, 0.28), Color(0.95, 0.45, 0.1))
		for x in [-0.09, 0.09]:
			_q(o, Vector3(x, 1.46, 0.21), Vector3(0.045, 0.045, 0.04), Color(0.05, 0.05, 0.05))
		_q(o, Vector3(0, 1.68, 0), Vector3(0.36, 0.26, 0.36), Color(0.1, 0.1, 0.12))
		_q(o, Vector3(0, 1.57, 0), Vector3(0.56, 0.04, 0.56), Color(0.1, 0.1, 0.12))
		_q(o, Vector3(0, 1.17, 0), Vector3(0.46, 0.09, 0.46), Color(0.75, 0.12, 0.12))

func _vanoce(d):
	van_z -= d
	if van_z < 0.0:
		van_z = 2.0
		var a = jsou_vanoce()
		if a != vanoce or a and van_u == null:
			vanoce = a
			if a and van_u == null and H.sez.ted >= 0:
				_vanoce_stavba()
			if van_u != null:
				van_u.visible = a
	if van_u == null or not van_u.visible:
		return
	van_t += d
	var n = [0.6, 1.4, 2.6, 0.6 + 2.0 * W.tma][H.noc]
	for i in range(1, 4):
		van_kul[i].emission_energy_multiplier = n * (0.25 + 1.0 * maxf(0.0, sin(van_t * 2.2 + i * TAU / 3.0)))
	van_kul[0].emission_energy_multiplier = n

func _vanoce_co():
	if not vanoce or van_u == null or H.v_aute != null:
		return ""
	var p = H.hrac.global_position
	for q in STANKY:
		if p.distance_to(q[0] + Vector3(0, 0, 1.8).rotated(Vector3.UP, q[1])) < 1.7:
			return "stanek"
	if darek_rok < Time.get_datetime_dict_from_system()["year"]:
		for q in STROMY_V:
			if p.distance_to(q[0]) < q[1] * 0.3 + 1.6:
				return "darek"
	return ""

func _stanek(_s = 0):
	var R = []
	for i in range(VAN_ZB.size()):
		R.append(["%s\n%d Kč" % [VAN_ZB[i][0], VAN_ZB[i][1]], _punc.bind(i), Color(0.45, 0.08, 0.1, 0.95) if VAN_ZB[i][1] <= H.mesto.penize else Color(0.25, 0.25, 0.25, 0.95)])
	H.hud.pust_vse()
	H.hud.seznam("VÁNOČNÍ STÁNEK   Máš %d Kč" % H.mesto.penize, R)

func _punc(i):
	var q = VAN_ZB[i]
	if q[1] > H.mesto.penize:
		H.zprava("Na to nemáš dost peněz.")
		return
	H.mesto.plat(-q[1])
	H.stare.sila = maxf(H.stare.sila, 0.0) + q[2]
	H.zvuk3("kasa", H.hrac.global_position)
	H.hud.sez_zavri()
	H.zprava("%s zahřeje. Veselé Vánoce!" % q[0], 4.0)

func _darek():
	darek_rok = Time.get_datetime_dict_from_system()["year"]
	H.mesto.plat(5000)
	H.zvuk3("kasa", H.hrac.global_position)
	H.zprava("Pod stromečkem byl dárek pro tebe: 5 000 Kč. Veselé Vánoce!", 6.0)
	H.uloz()

# ------------------------------------------------------------ MONTAZ TRAMVAJI V NOVE TOVARNE
const FAZE = [["Podvozek_", "Naprava_"], ["Karoserie"], ["Vnitrek", "Ridic"], ["Dvere_"], ["Sberac"]]
const FAZE_JM = ["Podvozky jsou na kolejích.", "Karoserie dosedla na podvozky.", "Sedačky a kabina jsou namontované.", "Dveře sedí a zavírají."]
const MONT_KC = 300
const MONT_Z = -8.2         # vzadu v hale, u vrat stoji auto hrace
const MONT_HOT = 2000
var mont = [0, 0]            # kolikata tramvaj, kolik fazi ma hotovo
var mont_u : Variant = null
var mont_i = -1
var mont_c = 0.0             # pauza mezi kroky
var mont_l : Variant = null
var mont_b : Variant = null

func _stani() -> Variant:
	if H.stavby.stav.get("nova_tovarna", 0) < 37 or not H.stavby.model.has("nova_tovarna"):
		return null
	return H.stavby.model["nova_tovarna"]["u"].find_child("Stani_tramvaj", true, false)

func _faze_uzlu(n):
	var x = n
	while x != null and x != mont_u:
		for i in range(FAZE.size()):
			for p in FAZE[i]:
				if str(x.name).begins_with(p):
					return i
		x = x.get_parent()
	return 1

func _tram_q():
	return H.osada.kolejov.tram.VOZY[mont[0] % 19]

func _dilna(d):
	mont_c = maxf(0.0, mont_c - d)
	var st = _stani()
	var bl = st != null and st.global_position.distance_to(H.mesto._kde()) < 85.0
	if not bl:
		if mont_u != null:
			mont_u.queue_free()
			mont_u = null
			mont_l.queue_free()
			mont_b.queue_free()
			if mont[1] >= 5:      # hotova tramvaj odjela do Kolejova, na pasu ceka dalsi
				mont = [mont[0] + 1, 0]
		return
	if mont_u == null:
		_mont_postav(st)

func _mont_postav(st):
	mont_u = load("res://models/%s.glb" % _tram_q()[0]).instantiate()
	st.add_child(mont_u)
	mont_u.position.z = MONT_Z
	mont_u.rotation.y = PI * 0.5
	# z kloubove tramvaje se tady sklada prvni clanek, zbytek se pripoji ve vozovne
	var a = mont_u.find_child("Clanek_A", true, false)
	if a == null:
		a = mont_u.find_child("Vuz_A", true, false)
	if a != null:
		for q in a.get_parent().get_children():
			if q != a:
				q.queue_free()
		a.position.x = 0.0
	for m in mont_u.find_children("*", "MeshInstance3D", true, false):
		if m.is_queued_for_deletion():
			continue
		m.set_meta("f", _faze_uzlu(m))
		m.set_meta("p", m.position)
		m.visible = m.get_meta("f") < mont[1]
		m.visibility_range_end = 75.0
	mont_b = StaticBody3D.new()
	var cs = CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	cs.shape.size = Vector3(2.7, 3.0, 14.0)
	cs.position = Vector3(0, 1.7, MONT_Z)
	mont_b.add_child(cs)
	st.add_child(mont_b)
	mont_b.collision_layer = 1 if mont[1] > 1 else 0
	mont_l = H.mesto._lab(st, "", Vector3(0, 4.3, 0.6), 0.0, 0.42, Color(1, 0.85, 0.3))
	mont_l.visibility_range_end = 60.0
	_mont_text()

func _mont_text():
	mont_l.text = "Tramvaj č. %s\n%s" % [_tram_q()[6], "HOTOVÁ" if mont[1] >= 5 else "montáž %d / 5" % mont[1]]

func _u_montaze():
	if mont_u == null or mont[1] >= 5 or mont_c > 0.0:
		return false
	var o = mont_u.get_parent().global_transform.affine_inverse() * H.hrac.global_position
	return absf(o.x) < 4.2 and absf(o.z - MONT_Z) < 8.0

func montuj():
	if not _u_montaze():
		return
	var f = mont[1]
	mont[1] += 1
	mont_c = 1.4
	for m in mont_u.find_children("*", "MeshInstance3D", true, false):
		if m.get_meta("f", -1) == f:
			m.visible = true
			var p = m.get_meta("p")
			m.position = p + Vector3(0, 1.8 if f != 0 else 0.8, 0)
			create_tween().tween_property(m, "position", p, 1.1).set_trans(Tween.TRANS_CUBIC)
	mont_b.collision_layer = 1 if mont[1] > 1 else 0
	if mont_b.collision_layer == 1:
		var st = mont_u.get_parent()
		var o = st.global_transform.affine_inverse() * H.hrac.global_position
		if absf(o.x) < 1.8 and absf(o.z - MONT_Z) < 7.4:      # stal uprostred, karoserie by ho zavrela
			o.x = 2.4 if o.x >= 0.0 else -2.4
			H.hrac.global_position = st.global_transform * o
	H.zvuk3("utah", mont_u.global_position + Vector3(0, 1.5, 0))
	H.mesto.plat(MONT_KC + (MONT_HOT if mont[1] >= 5 else 0))
	if mont[1] >= 5:
		H.zvuk3("tram_%s_zvon" % _tram_q()[1], mont_u.global_position + Vector3(0, 2, 0), 2.0)
		H.zprava("Tramvaj č. %s je hotová! Prémie %d Kč. Až odejdeš, odjede do Kolejova." % [_tram_q()[6], MONT_HOT], 5.0)
	else:
		H.zprava("%s  +%d Kč" % [FAZE_JM[f], MONT_KC], 3.0)
	_mont_text()
	H.uloz()

# ------------------------------------------------------------ STARE TROLEJBUSY Z VRAKOVISTE
# typ: evidencni cislo, cena, x, z, natoceni, chybejici dily, stav motoru, narazy
const VR = {"trolejbus": ["215", 4000, -262.0, 60.0, 0.06, ["kolo_pl", "sklo_p", "svetla_p"], 0.3, [[0, 0.7, -3.5, 11, 0.6]]],
	"dvacet": ["318", 7000, -281.0, 94.8, 1.6, ["kolo_pp", "naraz_p", "baterie"], 0.35, [[0.9, 0.9, 1.0, 12, 0.6]]],
	"zaks1": ["402", 9000, -268.0, 60.0, 3.1, ["kolo_zl", "svetla_p"], 0.45, [[-0.9, 0.8, 0.0, 13, 0.6]]]}
const ODMENA = 5000
var vr = {}                  # koupene vraky: {ted: stoji v garazi misto bezneho vozu, hot: opraveny, jiny: stav toho druheho}

func na_prodej():
	var L = []
	for t in VR:
		if not vr.has(t):
			var q = VR[t]
			L.append(["tr_" + t, t, q[2], q[3], q[4], 0.0, q[5], q[6], q[7]])
	return L

func evc(t):
	return VR[t][0] if VR.has(t) else H.kus.EVC if H.kus != null else "21"

func cislo(v):
	return evc(v.typ) if vr.has(v.typ) and vr[v.typ]["ted"] else v.CISLA[v.typ]

func u_vraku():
	if H.hrac.global_position.distance_to(Vector3(-280, 0, 66)) > 50.0:
		return ""
	for t in VR:
		var v = H.mesto.vraky.get("tr_" + t)
		if v != null and not vr.has(t):
			var o = v.global_transform.affine_inverse() * H.hrac.global_position
			if absf(o.x) < 3.4 and absf(o.z) < 6.5:
				return t
	return ""

func kup_vrak():
	var t = u_vraku()
	if t == "":
		return
	H.hud.pust_vse()
	H.hud.seznam("%s č. %s: vrak na prodej.  Máš %d Kč" % [H.KRATCE[t], VR[t][0], H.mesto.penize], [["KOUPIT\n%d Kč" % VR[t][1], _kup.bind(t), Color(0.1, 0.45, 0.2, 0.95)]])

func _kup(t):
	H.hud.sez_zavri()
	if vr.has(t):
		return
	if VR[t][1] > H.mesto.penize:
		H.zprava("Na tenhle vrak nemáš dost peněz.")
		return
	H.mesto.plat(-VR[t][1])
	var v = H.mesto.vraky["tr_" + t]
	var s = v.uloz()
	s["spina"] = 1.0
	s["evc"] = VR[t][0]
	s.erase("kde")
	for id in s["dily"]:
		s["dily"][id][1] = 0.0 if not s["dily"][id][0] else s["dily"][id][1]
	vr[t] = {"ted": false, "hot": false, "jiny": s}
	H.mesto.vraky.erase("tr_" + t)
	if H.cil_v == v:
		H.cil = null
		H.cil_v = null
	v.queue_free()
	H.zvuk3("kasa", H.hrac.global_position)
	H.zprava("Vrak č. %s je tvůj! Odtahovka ho veze do haly. Najdeš ho v seznamu VŠECHNY VOZY." % VR[t][0], 6.0)
	H.uloz()

func vyber(t):
	# vozu tohoto typu mam dva: ktery privezt?
	if not vr.has(t):
		return false
	var a = "č. %s\nběžný vůz" % H.vozy["trolejbus"].CISLA[t]
	var b = "č. %s\n%s" % [evc(t), "vlastní stavba" if t == "t89" else ("opravený veterán" if vr[t]["hot"] else "vrak na opravu")]
	H.hud.seznam(H.KRATCE[t] + ": který vůz?", [[a, vezmi.bind(t, false), Color(0.12, 0.35, 0.55, 0.95)], [b, vezmi.bind(t, true), Color(0.5, 0.28, 0.1, 0.95)]])
	return true

func prehod(t, vrak):
	# v garazi se vymeni bezny vuz a vrak tehoz typu
	if not vr.has(t):
		return
	if vr[t]["ted"] != vrak:
		if H.volba["trolejbus"] == t:
			H.zmen("trolejbus", "t30")       # ulozi stav vozu, ktery ted v hale stoji
		var s = H.ulozene.get(t, {})
		if vr[t]["jiny"].is_empty():
			H.ulozene.erase(t)
		else:
			H.ulozene[t] = vr[t]["jiny"]
		vr[t]["jiny"] = s
		vr[t]["ted"] = vrak

func vezmi(t, vrak):
	H.hud.pust_vse()
	H.hud.skup["seznam"].visible = false
	if H.stavi:
		return
	prehod(t, vrak)
	H.vyber_vuz(t, true)
	st_t = 0.0

func _oprava_vraku():
	var v = H.vozy.get("trolejbus")
	if v == null or not vr.has(v.typ):
		return
	var q = vr[v.typ]
	var rez = q["ted"] and not q["hot"]
	if rez and not H.stavi and v.hotovost() >= 1.0 and v.dily.keys().all(func(id): return v.stav_dilu(id) > 0.9):
		q["hot"] = true
		v.lakuj(v.T["lak"])
		v.set_overlay(null)
		v.set_meta("rez", false)
		if v.typ == "t89":
			H.mesto.plat(H.kus.ODMENA)
			H.zvuk3("kasa", v.global_position)
			H.zprava("T89 č. %s je hotová! Jediná funkční na světě, s motorem z Rys City 10. Muzeum posílá %d Kč." % [evc("t89"), H.kus.ODMENA], 9.0)
			H.uloz()
			return
		H.mesto.plat(ODMENA)
		H.zvuk3("kasa", v.global_position)
		H.zprava("Vůz č. %s je opravený a znovu se leskne! Muzeum ti posílá %d Kč." % [VR[v.typ][0], ODMENA], 6.0)
		H.uloz()
	elif rez and v.typ != "t89" and not v.get_meta("rez", false):
		v.set_meta("rez", true)
		v.set_overlay(H.mat_rez)
