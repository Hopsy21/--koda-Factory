extends Node3D
# PRESTAVBY: v dane dny se bouraji a stavi cela mista. Kazde misto ma faze [model, od dne]; nacteny je vzdy jen ten prave platny.
# Stara mista jsou skupiny: main, svet2 a osada je stavi pres skupina(), aby sly v den zbourani schovat i se srazkami.
var H = null
const NIC = 9999
# jmeno: {stred, polomer, faze [[model, od]], poloha, natoceni, bez = uzly, ktere uz ma hra}
const M = {
	"vozovna": {"r": Rect2(39, -14, 34, 41), "p": Vector3(55.5, 0.0, 7), "ry": 0.0, "faze": [["s_trolejbusove_depo_1_bourani", 3], ["s_trolejbusove_depo_2_trosky", 4], ["s_trolejbusove_depo_3_plocha", 5], ["s_trolejbusove_depo_4_zaklady", 11, DEPO, PI * 0.5], ["s_trolejbusove_depo_5_hruba_stavba", 11.5, DEPO, PI * 0.5], ["s_trolejbusove_depo_6_hotove", 12, DEPO, PI * 0.5]], "bez": []},
	"nadrazi": {"r": Rect2(-189, 56, 89, 71), "p": Vector3(-174, 0.0, 92), "ry": 0.0, "faze": [["s_autobusove_nadrazi_0_bourani", 4], ["s_autobusove_nadrazi_1_zaklady", 5], ["s_autobusove_nadrazi_2_hruba_stavba", 5.5], ["s_autobusove_nadrazi_3_hotove", 6]], "bez": []},
	"nova_vozovna": {"r": Rect2(-118, 247, 133, 55), "p": Vector3(-97, 0.0, 261), "ry": PI, "faze": [["s_nova_vozovna_1_stavba", 7], ["s_nova_vozovna_2_hotova", 8]], "bez": []},
	"benzinka": {"r": Rect2(-239, 6, 38, 90), "p": Vector3(-226.5, 0.0, 57), "ry": 0.0, "faze": [["s_benzinka_1_bourani", 6], ["", 8]], "bez": ["Zastavky_puvodni"]},
	"nova_benzinka": {"r": Rect2(-219, 146, 78, 56), "p": Vector3(-178, 0.0, 174), "ry": PI, "faze": [["s_benzinka_velka_1_zaklady", 8], ["s_benzinka_velka_2_hruba_stavba", 9], ["s_benzinka_3", 10]], "bez": []},
	"tocna": {"r": Rect2(126, 242, 52, 74), "p": Vector3(152, 0.0, 280), "ry": 0.0, "faze": [["s_kruhak_1_bourani", 6], ["s_kruhak_2_stavba", 8], ["s_kruhak_3_novy", 10]], "bez": ["Zastavka_puvodni", "Kiosek_puvodni"]},
	"tovarna": {"r": Rect2(9, -18, 22, 36), "p": Vector3.ZERO, "ry": 0.0, "faze": [["s_stara_tovarna_uzavreni", 12], ["s_tovarna_1_bourani", 13], ["s_tovarna_2_plocha", 13.5], ["", 14]], "bez": []},
	"namesti": {"r": Rect2(-67, -51.5, 97.3, 80), "p": Vector3.ZERO, "ry": 0.0, "dal": 30.0, "faze": [["s_namesti_1_bourani", 14], ["s_namesti_2_plocha", 16], ["s_namesti_3_stavba", 18], ["s_namesti_4_hotove", 21]], "bez": []},
	"vlecka": {"r": Rect2(56, 330, 138, 96), "p": Vector3(-61, 0, 355), "ry": 0.0, "dal": 25.0, "faze": [["s_vlecka_1_stavba", 32], ["s_vlecka_2_hotova", 37]], "bez": []},
	"nova_tovarna": {"r": Rect2(25, 365, 121, 55.5), "p": Vector3(86, 0, 397), "ry": 0.0, "dal": 30.0, "faze": [["s_nova_tovarna_1_zaklady", 30], ["s_nova_tovarna_2_stavba", 33], ["s_nova_tovarna_3_dokoncovani", 35], ["s_nova_tovarna_4_otevreni", 37], ["s_nova_tovarna_4_otevreni", 38]], "bez": []},
	"potraviny": {"r": Rect2(60.5, 60, 23, 35), "p": Vector3(76, 0, 81), "ry": 0.0, "faze": [["s_potraviny_1_bourani", 10], ["s_potraviny_2_stavba", 10.5], ["s_potraviny_3_nove", 10.75]], "bez": []},
	"hl_nadrazi": {"r": Rect2(-52, -123, 104, 57), "p": Vector3(0, 0, -92), "ry": 0.0, "faze": [["s_hlavni_nadrazi_1_bourani", 15], ["s_hlavni_nadrazi_2_zaklady", 16], ["s_hlavni_nadrazi_3_hruba_stavba", 17], ["s_hlavni_nadrazi_4_hotove", 19]], "bez": []},
	"silnice": {"r": Rect2(-81.5, -69, 13, 104), "r2": Rect2(-81.5, -69, 192, 17.5), "p": Vector3(19, 0, -28), "ry": 0.0, "dal": 25.0, "faze": [["s_nova_silnice_1_vykop", 12], ["s_nova_silnice_2_podklad", 13], ["s_nova_silnice_3_hotova", 14]], "bez": []}}
const DEPO = Vector3(48.5, 0, 22)
# skupiny kusu mapy: [misto, od dne, do dne (bez nej)]
const S = {"vozovna": ["vozovna", 0, 3], "drat_vozovna": ["vozovna", 0, 3], "drat_depo": ["vozovna", 12, NIC], "+merna": ["vozovna", 3, NIC], "+jamy": ["vozovna", 11, NIC],
	"nadrazi": ["nadrazi", 0, 4], "dum_a": ["nadrazi", 0, 4], "dum_b": ["nadrazi", 0, 4], "drat_nadrazi": ["nadrazi", 0, 4], "+vjezd_nad": ["nadrazi", 6, NIC], "+pruh_nad": ["nadrazi", 4, NIC],
	"hl_n": ["hl_nadrazi", 0, 15], "zem_hn": ["hl_nadrazi", 0, 15], "odst": ["hl_nadrazi", 0, 17], "+odst": ["hl_nadrazi", 19, NIC],
	"obchod": ["potraviny", 0, 10], "+zast_hn": ["silnice", 14, NIC],
	"benzinka": ["benzinka", 0, 6], "stani_kam": ["benzinka", 0, 8], "kruhak": ["tocna", 0, 6], "kiosek": ["tocna", 0, 8], "+cesta": ["nova_vozovna", 7, NIC], "+sjezdy": ["nova_benzinka", 8, NIC], "+cerpani": ["benzinka", 6, NIC],
	"hala_b": ["tovarna", 0, 13], "drat_hala": ["tovarna", 0, 12], "zast_tov": ["tovarna", 0, 14], "zast_tov2": ["tovarna", 0, 14], "zast_tov3": ["tovarna", 0, 14], "+zast_hl": ["tovarna", 14, NIC], "+zast_hl2": ["tovarna", 14, NIC], "hala_a": ["namesti", 0, 14], "tov_komin": ["namesti", 0, 14], "drat_tov": ["nova_tovarna", 37, NIC]}
const BEZ_SRAZKY = ["Zemina", "Podklad", "Vozovka", "Chodniky", "Obrubniky_a_chodniky", "Dlazba", "Vnitrek", "Hala_vnitrek", "Zem", "Plocha", "Prijezd_sever", "Trolej", "Hala_trolej", "Okoli", "Napojeni_na_silnici", "Kotelna_zem", "Silnice_puvodni", "Chodnik_puvodni", "Prijezd"]
const TRAVA = ["trava"]
var sk = {}                  # skupina -> [uzel, telo]
var stav = {}                # misto -> jak daleko je (cislo dne, pro ktery je postavene)
var model = {}               # misto -> {u, telo, jerab, bagr, dvere, houp, ruc}
var kontrola = 0.0
var cas = 0.0
var nove = []                # co se dnes zmenilo a hrac to jeste nevidel (pro test)

func den():
	# den a pulden: nektere faze se meni v poledne
	return int(H.vlaky.den) + (0.75 if H.vlaky.cas >= 1080.0 else (0.5 if H.vlaky.cas >= 720.0 else 0.0)) if H.vlaky != null else 1.0

func skupina(id, vl, f):
	# vse, co f postavi do H nebo do uzlu vl, patri do jedne skupiny a pevne kusy do jejiho tela
	var u = Node3D.new()
	u.name = "sk_" + id.replace("+", "od_").replace("-", "do_")
	add_child(u)
	var telo = StaticBody3D.new()
	telo.collision_layer = H.pevne.collision_layer
	telo.collision_mask = H.pevne.collision_mask
	add_child(telo)
	var W = [H] + vl
	var n = W.map(func(w): return w.get_child_count())
	var zal = H.pevne
	H.pevne = telo
	var nl = H.mesto.labky.size() if H.mesto != null else 0
	f.call()
	H.pevne = zal
	if H.mesto != null:          # napisy se pridavaji az u hrace, musi vedet, kam patri
		for l in H.mesto.labky.slice(nl):
			if l[1] in W:
				l[1] = u
	for i in range(W.size()):
		for x in W[i].get_children().slice(n[i]):
			x.reparent(u)
	sk[id] = [u, telo, []]

func drat(id, B, zavri = false):
	# trolej, ktera nekdy zmizi nebo se objevi
	var n = H.troleje.size()
	if not sk.has(id):
		skupina(id, [], func(): pass)
	var k = H.get_child_count()
	H._drat(B, zavri)
	H.get_child(k).reparent(sk[id][0])
	sk[id][2].append([n, H.troleje.slice(n), true])
	H.draty[-1].append(id)

func uvnitr(id, f):
	# pridat do hotove skupiny neco dalsiho pevneho
	var zal = H.pevne
	H.pevne = sk[id][1]
	f.call()
	H.pevne = zal

func tvary():
	# srazky, ktere jsou ve skupinach (hleda se podle nich volne misto pro stromy a sloupy)
	var R = []
	for q in sk.values():
		R.append_array(q[1].get_children())
	return R

func postav():
	# drobnosti, ktere k prestavbam patri
	var asf = H._mat("zem_asfalt", 0.25)
	var bila = H._barva(Color(0.92, 0.92, 0.9))
	skupina("+cesta", [], func():
		# prijezd k nove vozovne mezi chalupami na Barackach
		H._plocha(-37.5, 256.6, 15.6, 265.4, 0.006, asf)
		H._roviny([Vector2(9, 265.4), Vector2(15.6, 272), Vector2(15.6, 265.4)], 0.006, asf)
		H._roviny([Vector2(9, 256.6), Vector2(15.6, 256.6), Vector2(15.6, 250)], 0.006, asf)
		for i in range(12):
			H._plocha(-35 + i * 4.0, 260.93, -33 + i * 4.0, 261.07, 0.012, bila))
	skupina("+sjezdy", [], func():
		for x in [-151.5, -208.5]:
			H._plocha(x - 5.0, 142.0, x + 5.0, 148.6, 0.03, asf))
	skupina("+merna", [self], func():
		H.vlaky._kv(self, Vector3(38.7, 1.0, -2.0), Vector3(0.7, 2.0, 1.5), H._barva(Color(0.45, 0.5, 0.52)), true)
		H.vlaky._kv(self, Vector3(38.7, 2.05, -2.0), Vector3(0.9, 0.1, 1.7), H._barva(Color(0.3, 0.33, 0.35)), false)
		H.vlaky._kv(self, Vector3(38.33, 1.3, -2.0), Vector3(0.05, 0.5, 0.4), H._barva(Color(0.9, 0.75, 0.1)), false))
	skupina("+cerpani", [self], func():
		# mobilni cisterna u zkusebni drahy, nez bude nova benzinka
		var m = Vector3(CERPANI.x, 0, CERPANI.z)
		H.vlaky._kv(self, m + Vector3(0, 0.35, 0), Vector3(2.2, 0.3, 5.0), H._barva(Color(0.2, 0.22, 0.24)), false)
		H.vlaky._kv(self, m + Vector3(0, 1.4, 0), Vector3(2.0, 1.8, 4.8), H._barva(Color(0.88, 0.88, 0.86)), true)
		H.vlaky._kv(self, m + Vector3(0, 1.4, 0), Vector3(2.03, 0.35, 4.83), H._barva(Color(0.15, 0.35, 0.65)), false)
		H.vlaky._kv(self, m + Vector3(1.5, 0.75, 0), Vector3(0.6, 1.5, 0.7), H._barva(Color(0.15, 0.35, 0.65)), true)
		for r in [0.0, PI]:
			H.mesto._lab(self, "NÁHRADNÍ ČERPÁNÍ", m + Vector3(0, 2.75, 0.06 if r == 0.0 else -0.06), r, 0.4, Color(0.1, 0.2, 0.45)).visibility_range_end = 90.0)
	skupina("+vjezd_nad", [], func():
		H._plocha(-189, 82, -179.8, 138.5, -0.013, asf)
		H._roviny([Vector2(-196, 138.5), Vector2(-189, 131.5), Vector2(-189, 138.5)], -0.013, asf)
		H._roviny([Vector2(-179.8, 131.5), Vector2(-173, 138.5), Vector2(-179.8, 138.5)], -0.013, asf)
		for i in range(8):
			H._plocha(-184.47, 86 + i * 6.0, -184.33, 89 + i * 6.0, 0.0, bila))
	skupina("+pruh_nad", [], func():
		H._plocha(-108.2, 80, -99.7, 122, -0.0135, asf))
	skupina("+jamy", [], func():
		H._plocha(44.3, -8, 63.8, 21.5, -0.004, H._barva(Color(0.13, 0.13, 0.14))))
	for z in M:
		stav[z] = -1
	_krok_dne(true)

const CERPANI = Vector3(-30.0, 0, 64.0)      # volna plocha u zkusebni drahy

func krok(d):
	cas += d
	kontrola -= d
	if kontrola <= 0.0:
		kontrola = 1.0
		hodiny()
		H.novy_den()
		_krok_dne(false)
	_hybej(d)

func _od(r, p):
	return Vector2(maxf(maxf(r.position.x - p.x, p.x - r.end.x), 0.0), maxf(maxf(r.position.y - p.z, p.z - r.end.y), 0.0)).length()

func _krok_dne(hned):
	var D = den()
	var ja = H.mesto._kde() if H.hrac != null else Vector3.ZERO
	for z in M:
		if stav[z] == D:
			continue
		# stavba se nesmi zmenit hraci pred ocima: pocka, az odejde
		var r = M[z]["r"]
		var blizko = minf(_od(r, ja), _od(M[z].get("r2", r), ja))
		if not hned and stav[z] >= 0 and blizko < M[z].get("dal", 45.0) and _faze(z, D) != _faze(z, stav[z]):
			continue
		var a = _faze(z, stav[z]) if stav[z] >= 0 else -2
		stav[z] = D
		if z == "tovarna":
			_montaz(D >= 12)
		if _faze(z, D) != a:
			_postav(z, _faze(z, D))
			if a != -2:
				_odtahni(r)
				if M[z].has("r2"):
					_odtahni(M[z]["r2"])
		_skupiny(z, D)
		_kacej(z, _faze(z, D) >= 0)
		if z == "tovarna":
			_hlavni(D >= 14)
			_montaz_vse(D >= 12)
			if H.sez != null and not H.sez.haly.is_empty():
				H.sez.haly[0].size.x = (9.4 if D >= 13 else 30.2) - H.sez.haly[0].position.x
		if z == "namesti":
			if H.nater != null and H.nater.tab_hist != null:
				H.nater.tab_hist.visible = D < 14
			if H.ced_tov != null:
				H.ced_tov.visible = D < 14
			if H.sez != null and not H.sez.haly.is_empty() and D >= 14:
				H.sez.haly[0] = AABB()
		if z == "nova_tovarna":
			_montaz_nova(D >= 37)
		if z == "hl_nadrazi":
			_nadr_lide()
		if z == "silnice":
			_silnice(D >= 14)
		if z == "nadrazi" and H.kopie.size() > 0:
			H._kopie_vratit()
		if z == "vozovna" and H.sez != null and H.sez.haly.size() > 1:
			H.sez.haly[1] = AABB(H.VOZ + Vector3(-13, 0, -13), Vector3(26, 8, 26)) if D < 3 else (AABB(Vector3(44.2, 0, -8.6), Vector3(20, 8, 30)) if D >= 12 else AABB())
	H.vypinac = Vector3(38.3, 1.3, -2.0) if stav["vozovna"] >= 3 else H.VOZ + Vector3(-1.4, 1.4, -11.9)
	_zastavky(hned)
	if hned and H.zel != null:
		H.zel.krok_dne(true)

# ------------------------------------------------------------ ZASTAVKY
# u velkych staveb: [misto, docasna od, docasna do]
const Z = {"Hlavní nádraží": [], "Vozovna": [["vozovna", 3, 6], ["vozovna", 11, 12]], "Nádraží": [["nadrazi", 4, 6]], "Velký kruhák": [["tocna", 6, 10]], "Továrna": [["tovarna", 13, 14]]}
const NOVA = {"Hlavní nádraží": ["silnice", 14, "zadna"], "Vozovna": ["vozovna", 12, "nova"], "Nádraží": ["nadrazi", 6, "nova"], "Velký kruhák": ["tocna", 10, "zadna"], "Továrna": ["tovarna", 14, "velka"]}
# postupne opravy ostatnich: [model, rozkopana ode dne, kostra ode dne, nova ode dne]
const OPR = {"Benzinka": ["benzinka", 6, 8, 10],
	"Sídliště": ["sidliste", 17, 17.5, 18], "Činžáky": ["cinzaky", 17, 17.5, 18], "Náves": ["naves", 18, 18.5, 19], "Trolejbusová čtvrť": ["trolejbusova_ctvrt", 18, 18.5, 19],
	"U Komína": ["u_komina", 19, 19.5, 20], "Nové sídliště": ["nove_sidliste", 19, 19.5, 20], "Staré Město": ["stare_mesto", 20, 20.5, 21], "Náměstí": ["namesti", 20, 20.5, 21],
	"Jižní točna": ["jizni_tocna", 21, 21.5, 22], "Offroad": ["offroad", 21, 21.5, 22], "Květinová": ["kvetinova", 22, 22.5, 23], "U Lomu": ["u_lomu", 22, 22.5, 23],
	"Baráčky": ["baracky", 23, 23.5, 24], "Derby aréna": ["derby_arena", 23, 23.5, 24], "Bohumín, náves": ["bohumin_naves", 24, 24.5, 25], "Vrakoviště": ["vrakoviste", 24, 24.5, 25],
	"Kamenice, nádraží": ["kamenice_nadrazi", 25, 25.5, 26], "Hradějčín, nádraží": ["hradejcin_nadrazi", 25, 25.5, 26], "Hradějčín, sídliště": ["hradejcin_sidliste", 26, 26.5, 27], "Hradějčín, náměstí": ["hradejcin_namesti", 26, 26.5, 27]}
var zas = {}                 # poradi zastavky -> [druh, uzel nebo null]
var hlavni = false           # zastavka Tovarna uz je u parku a jmenuje se Park; Hlavni nadrazi je na nove silnici

func nazev(s):
	# klic zastavky zustava Tovarna, lide ale od dne 14 ctou a slysi novy nazev
	return s.replace("Továrna", "Park").replace("TOVÁRNA", "PARK").replace("TOVÁRNU", "PARK") if hlavni else s

func zastavka_druh(jm):
	# "" = puvodni pristresek, jinak docasna, nova, faze opravy, nebo zadna (tocna ma vlastni)
	if OPR.has(jm):
		var o = OPR[jm]
		var D = den()
		return "3_nova" if D >= o[3] else ("2_stavba" if D >= o[2] else ("1_oprava" if D >= o[1] else ""))
	if not Z.has(jm):
		return ""
	if stav[NOVA[jm][0]] >= NOVA[jm][1]:
		return NOVA[jm][2]
	for q in Z[jm]:
		if stav[q[0]] >= q[1] and stav[q[0]] < q[2]:
			return "docasna"
	return ""

func _zastavky(hned):
	var ja = H.mesto._kde() if H.hrac != null else Vector3.ZERO
	var zbyva = 100 if hned else 2      # za jednu vterinu jen dve, aby to netrhalo
	var R = range(H.zastavky.size())
	R.sort_custom(func(a, b): return H.zastavky[a]["p"].distance_squared_to(ja) < H.zastavky[b]["p"].distance_squared_to(ja))      # nejdriv ty u hrace
	for i in R:
		var q = H.zastavky[i]
		var m = Vector2(q["p"].x - ja.x, q["p"].z - ja.z).length()
		var d = zastavka_druh(q["jm"])
		if not zas.has(i):
			zas[i] = ["", null]
			q["s0"] = q["s"].visible
		if d != zas[i][0] and (hned or m > 45.0):
			_pryc(i)
			zas[i][0] = d
			q["s"].visible = q["s0"] and (d == "" or not _ma_model(i))
		if zas[i][1] == null and zas[i][0] != "" and m < 290.0 and zbyva > 0 and _ma_model(i):
			zbyva -= 1
			zas[i][1] = _pristresek(i)
		elif m > 400.0:
			_pryc(i)

func _pryc(i):
	if zas[i][1] != null:
		zas[i][1].queue_free()
		zas[i][1] = null

func _strana(i):
	# prvni, nebo druha strana silnice (jako Zastavka_1 a Zastavka_2 v modelu)
	return 1 + H.zastavky.slice(0, i).filter(func(x): return x["jm"] == H.zastavky[i]["jm"]).size()

func _ma_model(i):
	# protejsi Vrakoviste je jen sloupek u uzkeho pruhu, ten zustava
	return zastavka_druh(H.zastavky[i]["jm"]) != "zadna" and not (H.zastavky[i]["jm"] == "Vrakoviště" and _strana(i) == 2)

func _pristresek(i):
	var q = H.zastavky[i]
	var d = zas[i][0]
	var X = q["s"].transform * Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(0.0, 0.02, 0.0))
	var u = Node3D.new()
	if d[1] == "_":
		var c = load("res://models/s_z_%s_%s.glb" % [OPR[q["jm"]][0], d]).instantiate()
		var z = c.find_child("Zastavka_%d" % _strana(i), true, false)
		z.owner = null
		z.get_parent().remove_child(z)
		c.free()
		z.transform = Transform3D(Basis(), Vector3(0, 0, -0.945))      # tak je stredil autor modelu
		u.add_child(z)
	else:
		u.add_child(load("res://models/s_zastavka_%s.glb" % ("nova" if d == "velka" and q["proti"] else ("nova_velka" if d == "velka" else d))).instantiate())
		if not q["s0"]:              # uzky pruh u silnice: jen kousek dal od obrubniku
			X.origin -= q["s"].transform.basis.x * 0.6
	u.transform = X
	add_child(u)
	for mi in u.find_children("*", "MeshInstance3D", true, false):
		_spoj(mi)
		mi.visibility_range_end = 210.0
	var nova = not "docasna" in d and not d in ["1_oprava", "2_stavba"]
	var s = nazev(q["jm"]).to_upper()
	for n in u.find_children("Jmeno*", "Node3D", true, false):
		if nova and "sloupek" in str(n.name):
			continue
		for r in ([PI] if nova else [PI, 0.0]):
			var l = H.mesto._lab(n, s, Vector3(0, 0.0, 0.09 if r == 0.0 else -0.09), r, 0.24 if nova else 0.13, Color.WHITE)
			l.pixel_size = minf(l.pixel_size, (2.6 if nova else 0.56) / ThemeDB.fallback_font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
			l.visibility_range_end = 60.0
	return u

const HL_X = 13.0            # kde stoji zastavka Hlavni nadrazi (pred parkem)
func _hlavni(n):
	# zastavka Tovarna se od dne 14 posune k parku a prejmenuje
	if hlavni == n or H.zastavky.is_empty():
		return
	hlavni = n
	H.vlaky.Vozidlo.u_parku = n
	for i in range(H.zastavky.size()):
		var q = H.zastavky[i]
		if q["jm"] != "Továrna" or q["proti"]:
			continue
		var a = q["p"]
		var b = Vector3(HL_X if n else 74.0, a.y, a.z)
		q["p"] = b
		for x in [q["s"]] + q["lide"]:
			x.position += b - a
		for T in H.vlaky.trasy + [H.vlaky.trasa90, H.vlaky.trasa94, H.vlaky.trasaA1]:
			if T == null:
				continue
			var j = T["zast"].find(H.vlaky._nej3(T["P"], a) * 2.0)
			var k = H.vlaky._nej3(T["P"], b)
			if j >= 0 and H.vlaky._nej3(T["P"], a) >= 0 and T["P"][k].distance_to(b) < 6.0 and not T.has("odj"):
				T["zast"][j] = k * 2.0
				T["zast"].sort()
	for T in H.vlaky.trasy24:
		var a = Vector3(74.0 if n else HL_X, 0, 33.4)
		var j = T["zast"].find(H.vlaky._nej3(T["P"], a) * 2.0)
		var b = Vector3(HL_X if n else 74.0, 0, 33.4)
		var k = H.vlaky._nej3(T["P"], b)
		if j >= 0:
			T["zast"].remove_at(j)
		if Vector2(T["P"][k].x - b.x, T["P"][k].z - b.z).length() < 6.0:
			T["zast"].append(k * 2.0)
		T["zast"].sort()
	if not H.vlaky.spoje.is_empty():
		H.vlaky.spoje24()
	for l in H.mesto.smery:
		H.mesto._dej_text(l, "směr " + nazev("TOVÁRNA").capitalize())
	H.mesto.linka_znovu()

var silnice = false          # nova silnice pred hlavnim nadrazim uz je otevrena
const HN = [[Vector3(-15.0, 0, -66.6), PI * 0.5], [Vector3(-15.0, 0, -53.4), -PI * 0.5]]
func _silnice(n):
	if silnice == n or H.zastavky.is_empty():
		return
	silnice = n
	H.vlaky.Vozidlo.u_nadrazi = n
	if n:
		for q in HN:
			var s = Node3D.new()
			s.transform = H._tr(q[0].x, q[0].z, q[1] + PI)
			add_child(s)
			var lide = []
			for i in range(3):
				var c = load("res://models/clovek_%d.glb" % i).instantiate()
				var o = Basis(Vector3.UP, q[1] + PI) * Vector3(1.4, 0, -2.2 + i * 1.5)
				for m in c.find_children("*", "MeshInstance3D", true, false):
					m.visibility_range_end = 100.0
				c.transform = H._tr(q[0].x + o.x, q[0].z + o.z, q[1] - PI * 0.5 + i * 0.4)
				c.position.y = 0.15
				add_child(c)
				lide.append(c)
			s.visible = false
			H.zastavky.append({"jm": "Hlavní nádraží", "p": q[0], "lide": lide, "ceka": 3, "t": 0.0, "proti": q == HN[1], "ry": q[1], "s": s})
	else:
		for i in range(H.zastavky.size() - 1, -1, -1):
			if H.zastavky[i]["jm"] == "Hlavní nádraží":
				for l in H.zastavky[i]["lide"] + [H.zastavky[i]["s"]]:
					l.queue_free()
				H.zastavky.remove_at(i)
				zas.erase(i)
	H.vlaky.nova_silnice(n)
	H.mesto.silnice_sit(n)
	H.mesto.strana.erase("Hlavní nádraží")
	H.mesto.linka_znovu()

func _montaz(n):
	# stani trolejbusu je v tovarne jen do bourani, potom v novem depu
	if den() >= 37.0 and stav["nova_tovarna"] >= 37:
		return
	H.stani_ry = PI
	var c = Vector3(54.5, 0, 7.0) if n else Vector3(18, 0, 0)
	if H.STANI["trolejbus"] == c:
		return
	var v = H.vozy.get("trolejbus")
	var byl = v != null and v != H.v_aute and (H.stani_pro(v) or n and M["tovarna"]["r"].has_point(Vector2(v.global_position.x, v.global_position.z)))
	H.STANI["trolejbus"] = c
	if byl:
		H.domu("trolejbus", false)
		H.zprava("Montáž trolejbusů se přestěhovala do nového depa. Tvůj vůz už tam stojí." if n else "", 6.0)

const DILNA = {"auto": Vector3(48.5, 0, 6), "autobus": Vector3(60.5, 0, 7)}      # nez se postavi nova tovarna, montuje se vse v depu
const TOV = {"auto": Vector3(104, 0, 392), "autobus": Vector3(68, 0, 398), "trolejbus": Vector3(86, 0, 398)}
func _montaz_nova(n):
	# od dne 37 se montuje v nove tovarne na jihu mesta
	if not n:
		return
	if H.sez != null and not H.sez.haly.is_empty():
		H.sez.haly[0] = AABB(Vector3(56, 0, 380), Vector3(60, 8, 34))
	if H.STANI["auto"] == TOV["auto"]:
		return
	var kdo = []
	for d in TOV:
		var v = H.vozy.get(d)
		if v != null and v != H.v_aute and H.stani_pro(v):
			kdo.append(d)
	H.stani_ry = 0.0
	for d in TOV:
		H.STANI[d] = TOV[d]
	for d in kdo:
		H.domu(d, false)
	if H.hud != null:
		H._popisky()
		if H.hrac != null:
			H.zprava("Nová továrna je otevřená! Tvoje vozy už stojí na svých linkách.", 7.0)

func _montaz_vse(n):
	if den() >= 37.0 and stav["nova_tovarna"] >= 37:
		return
	for d in DILNA:
		var c = DILNA[d] if n else (Vector3(-18, 0, -1) if d == "auto" else Vector3.ZERO)
		if H.STANI[d] == c:
			continue
		var v = H.vozy.get(d)
		var byl = v != null and v != H.v_aute and (H.stani_pro(v) or n and M["namesti"]["r"].has_point(Vector2(v.global_position.x, v.global_position.z)))
		H.STANI[d] = c
		if byl:
			H.domu(d, false)

var pokacene = {}
func _kacej(z, a):
	# stromy na stavenisti zmizi i s kmenem, do ktereho se da narazit
	if pokacene.has(z) == a:
		return
	if not a:
		for q in pokacene[z]:
			if q[0] is MultiMesh:
				q[0].set_instance_transform(q[1], q[2])
			else:
				q[0].disabled = false
		pokacene.erase(z)
		return
	var r = M[z]["r"].grow(1.5)
	var r2 = M[z].get("r2", M[z]["r"]).grow(1.5)
	var R = []
	for m in H.stromy_mm:
		for i in range(m.instance_count):
			var T = m.get_instance_transform(i)
			var b = Vector2(T.origin.x, T.origin.z)
			if r.has_point(b) or r2.has_point(b):
				R.append([m, i, T])
				m.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.01), T.origin - Vector3(0, 30, 0)))
	for c in H.pevne.get_children():
		if c.shape is BoxShape3D and c.shape.size.x < 0.45 and c.shape.size.z < 0.45 and is_equal_approx(c.shape.size.y, 4.0) and (r.has_point(Vector2(c.position.x, c.position.z)) or r2.has_point(Vector2(c.position.x, c.position.z))):
			c.disabled = true
			R.append([c])
	pokacene[z] = R

func _faze(z, D):
	var o = -1
	var F = M[z]["faze"]
	for i in range(F.size()):
		if D >= F[i][1]:
			o = i
	return o

func _skupiny(z, D):
	for id in S:
		if not sk.has(id) or S[id][0] != z and not (id == "+cerpani" and z == "nova_benzinka"):
			continue
		_ukaz(sk[id], cerpani_je() if id == "+cerpani" else D >= S[id][1] and D < S[id][2])

func cerpani_je():
	return stav["benzinka"] >= 6 and stav["nova_benzinka"] < 10

func _ukaz(q, a):
	q[0].visible = a
	q[1].collision_layer = H.pevne.collision_layer if a else 0
	q[1].collision_mask = H.pevne.collision_mask if a else 0
	for d in q[2]:               # schovany drat nesmi davat proud
		if a != d[2]:
			d[2] = a
			for i in range(d[1].size()):
				H.troleje[d[0] + i] = d[1][i] if a else Vector2(90000, 90000)
			H.tr_n = -1

func _odtahni(r):
	# zaparkovany vuz na budoucim stavenisti odvezou delnici na dvur tovarny
	var i = 0
	for v in H.vozy.values():
		var p = v.global_position
		if v != H.v_aute and r.has_point(Vector2(p.x, p.z)):
			i += 1
			if stav["namesti"] >= 14 or r == M["namesti"]["r"]:
				H.domu(v.druh, false)
				continue
			v.global_transform = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(17.0 - i * 18.0, 0.3, 24.0))
			v.linear_velocity = Vector3.ZERO
			v.angular_velocity = Vector3.ZERO
	if i > 0:
		H.zprava("Dělníci odtáhli tvůj vůz ze staveniště " + ("do depa." if stav["namesti"] >= 14 else "na dvůr továrny."), 5.0)

# ------------------------------------------------------------ MODELY
func _postav(z, f):
	if model.has(z):
		model[z]["u"].queue_free()
		model[z]["telo"].queue_free()
		model.erase(z)
	if f < 0 or M[z]["faze"][f][0] == "":
		return
	var q = M[z]
	var F = q["faze"][f]
	var nm = F[0]
	if not ResourceLoader.exists("res://models/%s.glb" % nm):      # model jeste neni hotovy, plati nejblizsi dalsi
		nm = q["faze"][f + 1][0]
	var T = Transform3D(Basis(Vector3.UP, F[3] if F.size() > 3 else q["ry"]), (F[2] if F.size() > 2 else q["p"]) + Vector3(0, 0.012, 0))
	var u = load("res://models/%s.glb" % nm).instantiate()
	u.transform = T
	add_child(u)
	var telo = StaticBody3D.new()
	telo.collision_layer = H.pevne.collision_layer
	telo.collision_mask = H.pevne.collision_mask
	telo.transform = T
	add_child(telo)
	var o = {"u": u, "telo": telo, "nm": nm, "jerab": [], "bagr": [], "dvere": [], "posuv": [], "posn": [], "vytah": [], "houp": [], "ruc": []}
	for n in u.find_children("*", "Node3D", true, false):
		var s = str(n.name)
		if s in q["bez"]:
			n.visible = false
		elif s.begins_with("Jerab_vylozne"):
			o["jerab"].append([n, n.rotation.y])
		elif s.begins_with("Bagr") and s.ends_with("_vez"):
			o["bagr"].append([n, n.rotation.y])
		elif s.begins_with("Houpacka"):
			o["houp"].append(n)
		elif s.begins_with("Rucicka"):
			o["ruc"].append([n, n.basis])
		elif s == "Dvere_1_a" and nm.begins_with("s_potraviny"):
			o["pos"] = [n, u.find_child("Dvere_1_b", true, false), n.position.x, 0.0]
		elif z == "namesti" and s.begins_with("Dvere"):
			if s.ends_with("_a"):    # trznice se otevira do stran podel Z, kavarna podel X
				o["posn"].append([n, u.find_child(s.left(-1) + "b", true, false), 2 if s == "Dvere_1_a" else 0, 0.0, n.position, u.find_child(s.left(-1) + "b", true, false).position])
		elif z == "hl_nadrazi" and s.begins_with("Dvere"):
			if s.length() == 7:
				o["posuv"].append([u.find_child(s + "_a", true, false), u.find_child(s + "_b", true, false), 2 if int(s) > 4 else 0, 0.0, n, int(s)])
		elif s == "Zavora" or s.begins_with("Brana_"):
			o["brana"] = o.get("brana", []) + [[n, 0.0, n.transform]]
		elif s.begins_with("Dvere") and not s.ends_with("_a") and not s.ends_with("_b"):
			o["dvere"].append([n, 0.0, n.rotation.y])
		elif s.begins_with("Vrata") and s.ends_with("_a"):
			n.rotation.y = -PI * 0.5
		elif s.begins_with("Vrata") and s.ends_with("_b"):
			n.rotation.y = PI * 0.5
		elif s == "Zavora_vjezd":
			n.rotation.x = deg_to_rad(78.0)
		elif s == "Zavora_vyjezd":
			n.rotation.x = -deg_to_rad(78.0)
	for mi in u.find_children("*", "MeshInstance3D", true, false):
		if not mi.is_visible_in_tree() and mi.name in q["bez"]:
			continue
		var s = str(mi.name)
		var hybe = s.begins_with("Dvere") and s != "Dvere_do_haly" or s.begins_with("Brana") or s == "Paska" or s == "Vozik" or s.begins_with("Robot") and not s.ends_with("podstavec") or s.ends_with("_kabina") or s.begins_with("Bagr") or s.begins_with("Houp") or s.begins_with("Ruc") or s.begins_with("Zavora") or s.begins_with("Jerab_v") and s != "Jerab_vez" or s.begins_with("Jerab_h") or s.begins_with("Jerab_k") or s.begins_with("Vrata")
		if s == "Slavnost" and q["faze"][f][1] >= 38:
			continue
		if not hybe and (not s in BEZ_SRAZKY or z == "hl_nadrazi" and s == "Vnitrek"):
			_srazka(mi, T, telo, z == "hl_nadrazi")
		if s.begins_with("Bagr") and s.ends_with("_podvozek"):
			var cs = CollisionShape3D.new()
			cs.shape = BoxShape3D.new()
			cs.shape.size = Vector3(3.4, 2.4, 2.7)
			cs.transform = (T.affine_inverse() * mi.global_transform).orthonormalized() * Transform3D(Basis(), Vector3(0, 1.2, 0))
			telo.add_child(cs)
		_spoj(mi)
		var a = mi.get_aabb().size
		var v = maxf(a.x, maxf(a.y, a.z))
		mi.visibility_range_end = 70.0 if "nitrek" in s else (90.0 if v < 1.6 else (170.0 if v < 6.0 else 380.0))
		if a.y < 1.2 or "nitrek" in s:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	model[z] = o
	_dodelej(z, o)

func _srazka(mi, T, telo, hl = false):
	# presny tvar, jen bez podlah a obrubniku (do 35 cm), aby se dalo vejit a vjet
	var X = T.affine_inverse() * mi.global_transform
	var F = mi.mesh.get_faces()
	var R = PackedVector3Array()
	for i in range(0, F.size(), 3):
		var a = X * F[i]
		var b = X * F[i + 1]
		var c = X * F[i + 2]
		var m = maxf(a.y, maxf(b.y, c.y))
		if m > 0.35 or m < -0.15 and hl:            # i podlaha podchodu
			R.append(a)
			R.append(b)
			R.append(c)
	if R.is_empty():
		return
	var s = ConcavePolygonShape3D.new()
	s.backface_collision = true
	s.set_faces(R)
	var cs = CollisionShape3D.new()
	cs.shape = s
	telo.add_child(cs)

static var spoj = {}
func _spoj(mi):
	# plochy, ktere se lisi jen barvou, se kresli najednou (telefon ma min prace); trava a asfalt meni pocasi jako zbytek mapy
	var kl = mi.mesh.get_instance_id()
	if not spoj.has(kl):
		var me = ArrayMesh.new()
		var S_ = {}
		for i in range(mi.mesh.get_surface_count()):
			var m = mi.mesh.surface_get_material(i)
			var nm = str(m.resource_name) if m != null else ""
			var k = "b"
			if nm in TRAVA:
				k = "trava"
			elif nm == "asfalt":
				k = "asfalt"
			elif m == null or not m is BaseMaterial3D or m.albedo_texture != null or m.emission_enabled or m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				k = i
			if not S_.has(k):
				S_[k] = []
			S_[k].append(i)
		for k in S_:
			var V = PackedVector3Array()
			var N = PackedVector3Array()
			var C = PackedColorArray()
			var I = PackedInt32Array()
			var U = PackedVector2Array()
			for i in S_[k]:
				var A = mi.mesh.surface_get_arrays(i)
				var n0 = V.size()
				V.append_array(A[Mesh.ARRAY_VERTEX])
				N.append_array(A[Mesh.ARRAY_NORMAL])
				var c = PackedColorArray()
				c.resize(A[Mesh.ARRAY_VERTEX].size())
				var m = mi.mesh.surface_get_material(i)
				c.fill(m.albedo_color if m is BaseMaterial3D and k is String and k == "b" else Color.WHITE)
				C.append_array(c)
				if k is int and A[Mesh.ARRAY_TEX_UV] != null:
					U.append_array(A[Mesh.ARRAY_TEX_UV])
				var J = A[Mesh.ARRAY_INDEX]
				if J == null or J.is_empty():
					J = PackedInt32Array(range(A[Mesh.ARRAY_VERTEX].size()))
				for j in J:
					I.append(j + n0)
			var A = []
			A.resize(Mesh.ARRAY_MAX)
			A[Mesh.ARRAY_VERTEX] = V
			A[Mesh.ARRAY_NORMAL] = N
			if k is String and k == "b":
				A[Mesh.ARRAY_COLOR] = C
			if U.size() == V.size():
				A[Mesh.ARRAY_TEX_UV] = U
			A[Mesh.ARRAY_INDEX] = I
			me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
			var m = mi.mesh.surface_get_material(S_[k][0])
			if k is String and k == "b":
				m = _barevny()
			elif k is String:
				m = _zeme(k)
			me.surface_set_material(me.get_surface_count() - 1, m)
		spoj[kl] = [me, mi.mesh]
	mi.mesh = spoj[kl][0]

var bm : Variant = null
func _barevny():
	if bm == null:
		bm = StandardMaterial3D.new()
		bm.vertex_color_use_as_albedo = true
		bm.vertex_color_is_srgb = true
		bm.roughness = 0.85
	return bm

var zm = {}
func _zeme(k):
	# material, ktery uz ma ostatni zem v okoli (aby na nej padal i snih)
	if not zm.has(k):
		zm[k] = H._mat("zem_" + k, 0.22 if k == "trava" else 0.25)
		if H.sez != null:
			H.sez._material(zm[k])
	return zm[k]

# ------------------------------------------------------------ POHYB
func hodiny():
	for z in ["potraviny", "silnice", "hl_nadrazi"]:
		if model.has(z) and model[z].get("hod") != null:
			for l in (model[z]["hod"] if model[z]["hod"] is Array else [model[z]["hod"]]):
				var s = H.vlaky.cas_text()
				if is_instance_valid(l) and l.get_meta("text", "") != s:
					H.mesto._dej_text(l, s)

func _hybej(d):
	if H.hrac == null:
		return
	var ja = H.mesto._kde()
	var h = H.vlaky.cas / 60.0
	var pr = h > 6.0 and h < 18.5
	for z in model:
		var o = model[z]
		if ja.distance_to(M[z]["p"]) > 190.0:
			continue
		if pr:
			for i in range(o["jerab"].size()):
				o["jerab"][i][0].rotation.y = o["jerab"][i][1] + 0.7 * sin(cas * 0.09)
			for i in range(o["bagr"].size()):
				o["bagr"][i][0].rotation.y = o["bagr"][i][1] + 0.55 * sin(cas * 0.5 + i * 2.0)
		for i in range(o["houp"].size()):
			o["houp"][i].rotation.x = 0.35 * sin(cas * 1.9 + i)
		for q in o["ruc"]:
			var hod = "hodin" in str(q[0].name)
			var uh = (h / 12.0 if hod else h) * TAU
			q[0].rotation = Vector3(_osa(q[0]).x * uh, _osa(q[0]).y, _osa(q[0]).z * uh)
		if o.has("pos"):             # posuvne dvere novych potravin
			var c = 1.0 if H.v_aute == null and Vector3(o["pos"][0].global_position.x, 0, u_z(o)).distance_to(H.hrac.global_position * Vector3(1, 0, 1)) < 3.6 else 0.0
			if o["pos"][3] != c:
				o["pos"][3] = move_toward(o["pos"][3], c, d * 2.2)
				o["pos"][0].position.x = o["pos"][2] - 1.2 * o["pos"][3]
				o["pos"][1].position.x = o["pos"][2] + 1.28 + 1.2 * o["pos"][3]
		if z == "nova_tovarna":
			_tov_hybej(o, d, ja)
		for q in o["posn"]:
			var st = (q[4] + q[5]) * 0.5 + o["u"].position
			var c = 1.0 if H.v_aute == null and st.distance_to(H.hrac.global_position) < 4.5 else 0.0
			if q[3] != c:
				q[3] = move_toward(q[3], c, d * 1.6)
				var sm = (q[4] - q[5]).normalized() * (1.2 if q[2] == 2 else 1.3) * q[3]
				q[0].position = q[4] + sm
				q[1].position = q[5] - sm
		_nadr_hybej(o, d)
		for q in o["dvere"]:
			var c = 1.0 if H.v_aute == null and q[0].global_position.distance_to(H.hrac.global_position) < 3.4 else 0.0
			if q[1] != c:
				q[1] = move_toward(q[1], c, d * 1.8)
				_dvere(q)

func _osa(n):
	# ciselniky veze miri na ctyri strany; rucicky se toci kolem osy, kam se ciselnik diva
	var p = n.position - Vector3(0, 0, -12)
	if absf(p.z) > absf(p.x):
		return Vector3(0, 0, -1.0 if p.z > 0.0 else 1.0)
	return Vector3(-1.0 if p.x > 0.0 else 1.0, 0, 0)

func _dvere(q):
	var a = q[0].find_child("*_a", false, false)
	var b = q[0].find_child("*_b", false, false)
	if a != null and b != null:
		if not a.has_meta("x"):
			a.set_meta("x", a.position.x)
			b.set_meta("x", b.position.x)
		var s = 1.0 if a.get_meta("x") > b.get_meta("x") else -1.0
		a.position.x = a.get_meta("x") + s * q[1]
		b.position.x = b.get_meta("x") - s * q[1]
	else:
		q[0].rotation.y = q[2] + q[1] * 1.45

func popisky(L):
	# napisy na velke mape podle toho, jak daleko jsou stavby
	var R = []
	for q in L:
		if q[0] == "VOZOVNA":
			q = ["VOZOVNA" if stav["vozovna"] < 3 else ("TROLEJBUSOVÉ DEPO" if stav["vozovna"] >= 12 else "STAVENIŠTĚ"), q[1]]
		elif q[0] == "AUTOBUSOVÉ NÁDRAŽÍ" and stav["nadrazi"] >= 4 and stav["nadrazi"] < 6:
			q = ["AUT. NÁDRAŽÍ (staví se)", q[1]]
		elif q[0] in ["BENZINKA", "ODPOČÍVADLO"] and stav["benzinka"] >= 6:
			if q[0] == "BENZINKA":
				q = ["BENZINKA" if stav["nova_benzinka"] >= 10 else "BENZINKA (staví se)", Vector2(-205, 180)]
			else:
				continue
		R.append(q)
	if stav["silnice"] >= 12 and stav["silnice"] < 14:
		R.append(["NOVÁ SILNICE (staví se)", Vector2(-40, -58)])
	if stav["hl_nadrazi"] >= 15 and stav["hl_nadrazi"] < 19:
		R.append(["HLAVNÍ NÁDRAŽÍ (přestavba)", Vector2(0, -92)])
	if stav["tovarna"] >= 12:
		R.append(["TOVÁRNÍ NÁMĚSTÍ" if stav["namesti"] >= 21 else ("NÁMĚSTÍ (staví se)" if stav["namesti"] >= 14 else "STAVENIŠTĚ"), Vector2(-18, -10) if stav["namesti"] >= 14 else Vector2(13, 4)])
	if stav["nova_tovarna"] >= 30:
		R.append(["TOVÁRNA" if stav["nova_tovarna"] >= 37 else "NOVÁ TOVÁRNA (staví se)", Vector2(86, 397)])
	if stav["nova_vozovna"] >= 7:
		R.append(["NOVÁ VOZOVNA" if stav["nova_vozovna"] >= 8 else "NOVÁ VOZOVNA (staví se)", Vector2(-125, 272)])
	return R

func park(i):
	# kde stoji autobusy z nadrazi: behem stavby jsou jinde, na novem maji svoje stani
	var q = H.PARK[i]
	if q[0].x > -100.0 or stav.get("nadrazi", 1) < 4:
		return q[0]
	if stav["nadrazi"] < 6:
		return null
	return M["nadrazi"]["p"] + Vector3(30.0, 0, {"9": 6.95, "10": 17.45, "11": 27.95}[q[1]])

func na_parkovisti(p):
	return stav["nadrazi"] >= 6 and Rect2(-180, 56, 80, 71).has_point(Vector2(p.x, p.z)) or stav["nova_vozovna"] >= 8 and Rect2(-117, 248, 80, 53).has_point(Vector2(p.x, p.z)) or stav["nova_benzinka"] >= 10 and Rect2(-216, 148, 74, 52).has_point(Vector2(p.x, p.z))

func u_z(o):
	return o["pos"][0].global_position.z

func _napis_na(u, jm, s, vys, sir, c, z = 0.02):
	var n = u.find_child(jm, true, false)
	if n == null:
		return null
	var l = H.mesto._lab(n, s, Vector3(0, 0, z), 0.0, vys, c)
	l.pixel_size = minf(l.pixel_size, sir / ThemeDB.fallback_font.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
	l.visibility_range_end = 120.0
	return l

func _dodelej(z, o):
	# napisy, svetla a lide, ktere si model nechava na hre
	var u = o["u"]
	if o["nm"] == "s_potraviny_3_nove":
		_napis_na(u, "Jmeno_1", "POTRAVINY", 0.95, 7.6, Color(0.72, 0.1, 0.08))
		_napis_na(u, "Tabule_1", "NOVĚ OTEVŘENO\nrohlík se sýrem 35 Kč\nkáva s sebou 45 Kč", 0.26, 2.3, Color.WHITE, 0.03)
		o["hod"] = _napis_na(u, "Hodiny_1", "00:00", 0.36, 0.86, Color(0.1, 0.1, 0.12))
		for x in [-8.6, 1.6]:
			var sv = OmniLight3D.new()
			sv.position = Vector3(x, 3.1, -8.5)
			sv.omni_range = 11.0
			sv.light_energy = 0.8
			sv.light_color = Color(1, 0.97, 0.9)
			sv.distance_fade_enabled = true
			sv.distance_fade_begin = 45.0
			sv.distance_fade_length = 10.0
			u.add_child(sv)
		var c = load("res://models/clovek_1.glb").instantiate()
		u.find_child("Prodavac", true, false).add_child(c)
		c.rotation.y = PI * 0.5
	elif o["nm"] == "s_namesti_4_hotove":
		_namesti_dodelej(o)
	elif o["nm"] == "s_nova_tovarna_4_otevreni":
		_tovarna_dodelej(o)
	elif z == "hl_nadrazi":
		_nadrazi_dodelej(o)
	elif o["nm"] == "s_nova_silnice_3_hotova":
		for k in ["Zastavka_severni_jmeno", "Zastavka_jizni_jmeno"]:
			_napis_na(u, k, "HLAVNÍ NÁDRAŽÍ", 0.24, 2.6, Color.WHITE, 0.09)
			for r in [0.0, PI]:
				var l = H.mesto._lab(u.find_child(k + "_sloupek", true, false), "HLAVNÍ NÁDRAŽÍ", Vector3(0.09 if r == 0.0 else -0.09, 0, 0), PI * 0.5 + r, 0.13, Color.WHITE)
				l.pixel_size = minf(l.pixel_size, 0.56 / ThemeDB.fallback_font.get_string_size("HLAVNÍ NÁDRAŽÍ", HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
				l.visibility_range_end = 60.0
		o["hod"] = _napis_na(u, "Hodiny_predprostor", "00:00", 0.3, 0.8, Color(0.1, 0.1, 0.12), 0.1)

# ------------------------------------------------------------ NAMESTI NA MISTE STARE TOVARNY
func _namesti_dodelej(o):
	var u = o["u"]
	var bi = Color(0.97, 0.95, 0.88)
	var tm = Color(0.1, 0.1, 0.12)
	var nap = func(jm, s, vys, sir, c, ry, p):
		var n = u.find_child(jm, true, false)
		var l = H.mesto._lab(n, s, p, ry, vys, c)
		l.pixel_size = minf(l.pixel_size, sir / ThemeDB.fallback_font.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
		l.visibility_range_end = 110.0
		return l
	for r in [0.0, PI]:
		nap.call("Jmeno_1", "TOVÁRNÍ NÁMĚSTÍ", 0.6, 4.2, bi, r, Vector3(0, 0, 0.1 if r == 0.0 else -0.02))
	nap.call("Jmeno_trznice", "TRŽNICE", 0.7, 6.4, Color(0.55, 0.08, 0.1), PI * 0.5, Vector3(0.03, 0, 0))
	nap.call("Jmeno_kavarna", "KAVÁRNA U KOMÍNA", 0.42, 4.6, bi, 0.0, Vector3(0, 0, 0.03))
	o["hod"] = [nap.call("Hodiny_1", "00:00", 0.36, 0.78, tm, 0.0, Vector3(0, 0, 0.03)), nap.call("Hodiny_2", "00:00", 0.36, 0.78, tm, PI, Vector3(0, 0, -0.03))]
	nap.call("Tabule_1", "Tržnice a kavárna 6–20 h\nHudba na pódiu v sobotu", 0.26, 2.4, bi, 0.0, Vector3(0, 0, 0.11))
	nap.call("Tabule_podium", "SOBOTA NA NÁMĚSTÍ\nhraje kapela Harmonika", 0.7, 6.4, bi, PI, Vector3(0, 0.3, -0.06))
	var i = 0
	for q in [["Prodavac_trznice", 0.0], ["Prodavac_kavarna", 0.0]]:
		var c = load("res://models/clovek_%d.glb" % (1 + i)).instantiate()
		u.find_child(q[0], true, false).add_child(c)
		c.rotation.y = q[1]
		i += 1
	for q in [Vector3(-50, 4.2, 15), Vector3(-53, 3.0, -40.5)]:
		var sv = OmniLight3D.new()
		sv.position = q
		sv.omni_range = 13.0
		sv.light_energy = 0.8
		sv.light_color = Color(1, 0.95, 0.85)
		sv.distance_fade_enabled = true
		sv.distance_fade_begin = 45.0
		sv.distance_fade_length = 10.0
		u.add_child(sv)

# ------------------------------------------------------------ NOVA TOVARNA
func _tovarna_dodelej(o):
	var u = o["u"]
	var bi = Color(0.97, 0.95, 0.88)
	var n = u.find_child("Slavnost", true, false)
	n.visible = stav["nova_tovarna"] < 38 and den() < 38.0
	o["paska"] = u.find_child("Paska", true, false) if n.visible else null
	for q in [["kocour", "KOCOUR"], ["rys", "RYS"], ["tramvaje", "TRAMVAJE"], ["trolejbusy", "TROLEJBUSY"], ["autobusy", "AUTOBUSY"]]:
		_napis_na(u, "Jmeno_linka_" + q[0], q[1], 0.46, 3.3, bi)
	_napis_na(u, "Jmeno_reditelstvi", "ŘEDITELSTVÍ", 0.44, 4.2, bi)
	_napis_na(u, "Jmeno_kotelna", "KOTELNA", 0.5, 3.4, bi)
	var l = H.mesto._lab(u.find_child("Jmeno_tovarna", true, false), "RYS AUTO FACTORY", Vector3(0.03, 0, 0), PI * 0.5, 0.5, bi)
	l.pixel_size = minf(l.pixel_size, 4.4 / ThemeDB.fallback_font.get_string_size("RYS AUTO FACTORY", HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
	l.visibility_range_end = 130.0
	o["tab"] = _napis_na(u, "Tabule_vyroba", "VÝROBA", 0.42, 7.2, Color(1.0, 0.75, 0.2))
	var i = 0
	for q in ["Bod_dispecer", "Bod_vratny"]:
		var c = load("res://models/clovek_%d.glb" % (1 + i)).instantiate()
		u.find_child(q, true, false).add_child(c)
		c.rotation.y = PI * 0.5
		i += 1
	# rozdelane vozy na pasech (lehke modely z provozu)
	for q in [["Auto_kocour_1", "auto", Color(0.75, 0.3, 0.12)], ["Auto_kocour_3", "zetax", Color(0.85, 0.8, 0.65)], ["Auto_rys_2", "lux2", Color(0.15, 0.3, 0.6)], ["Auto_rys_4", "lux", Color(0.7, 0.72, 0.75)]]:
		var a = H.vlaky._npc_novy(q[1], q[2], true)
		var m = a["m"]
		m.reparent(u.find_child(q[0], true, false), false)
		m.transform = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO) * m.transform
		for x in m.find_children("*", "GeometryInstance3D", true, false):
			x.visibility_range_end = minf(x.visibility_range_end, 75.0) if x.visibility_range_end > 0.0 else 75.0
		a["b"].queue_free()
	o["robot"] = []
	for k in range(1, 7):
		o["robot"].append([])
		for q in ["otoc", "rameno", "predlokti"]:
			var x = u.find_child("Robot_%d_%s" % [k, q], true, false)
			o["robot"][-1].append([x, x.rotation])
	o["vozik"] = u.find_child("Vozik", true, false)
	for q in [Vector3(-18, 6.4, 0), Vector3(0, 6.4, 0), Vector3(18, 6.4, 0)]:
		var sv = OmniLight3D.new()
		sv.position = q
		sv.omni_range = 17.0
		sv.light_energy = 0.9
		sv.light_color = Color(1, 0.97, 0.9)
		sv.distance_fade_enabled = true
		sv.distance_fade_begin = 55.0
		sv.distance_fade_length = 12.0
		u.add_child(sv)
	# kour z kominu
	for k in ["Kour_1", "Kour_2"]:
		var p = CPUParticles3D.new()
		p.amount = 12
		p.lifetime = 7.0
		p.mesh = QuadMesh.new()
		p.mesh.size = Vector2(2.6, 2.6)
		p.mesh.material = H.mat_kour
		p.direction = Vector3(0.35, 1, 0)
		p.spread = 8.0
		p.gravity = Vector3(0.12, 0.1, 0)
		p.initial_velocity_min = 1.4
		p.initial_velocity_max = 2.0
		p.scale_amount_min = 0.7
		p.scale_amount_max = 1.5
		p.color = Color(0.86, 0.86, 0.88, 0.35)
		p.visibility_range_end = 260.0
		u.find_child(k, true, false).add_child(p)

func _tov_hybej(o, d, ja):
	for q in o.get("brana", []):
		var c = 1.0 if ja.distance_to(q[0].get_parent().global_transform * q[2].origin) < (24.0 if q[0].name != "Brana_vlecka" else 14.0) else 0.0
		if q[1] == c:
			continue
		q[1] = move_toward(q[1], c, d * 0.6)
		if q[0].name == "Zavora":
			q[0].basis = q[2].basis * Basis(Vector3.RIGHT, deg_to_rad(82.0) * q[1])
		elif q[0].name == "Brana_posuvna":
			q[0].position.z = q[2].origin.z - 7.0 * q[1]
		else:
			q[0].position.x = q[2].origin.x - 4.5 * q[1]
	if not o.has("robot"):
		return
	if o["paska"] != null and o["paska"].visible and ja.distance_to(o["paska"].global_position) < 5.5:
		o["paska"].visible = false
		H.zprava("Páska je přestřižená, nová továrna je otevřená!", 5.0)
	if not H.hrac.global_position.distance_to(M["nova_tovarna"]["p"]) < 60.0:
		return
	for i in range(6):
		var r = o["robot"][i]
		var t = cas * 0.8 + i * 1.7
		r[0][0].rotation.y = r[0][1].y + 0.45 * sin(t)
		r[1][0].rotation.z = r[1][1].z + 0.2 * sin(t * 1.3)
		r[2][0].rotation.z = r[2][1].z + 0.25 * sin(t * 1.7 + 1.0)
	o["vozik"].position.z = 1.0 + 12.4 * sin(cas * 0.12)
	o["tk"] = o.get("tk", 0.0) - d
	if o["tk"] <= 0.0 and o["tab"] != null:
		o["tk"] = 2.0
		var s = "VYRÁBÍ SE\n"
		for t in ["auto", "autobus", "trolejbus"]:
			var v = H.vozy.get(t)
			if v != null and H.stani_pro(v):
				s += "%s %d %%   " % [H.KRATCE[H.volba[t]], int(v.hotovost() * 100.0)]
		H.mesto._dej_text(o["tab"], s.strip_edges())

# ------------------------------------------------------------ HLAVNI NADRAZI
const HN_ZEM = Rect2(-12, -120, 18, 50)        # kus zeme, ve kterem je podchod: ma vlastni dlazdice s dirami

static func bez_der(r, D):
	# obdelnik bez vyriznutych obdelniku
	for i in range(D.size()):
		var j = D[i]
		if not r.intersects(j):
			continue
		j = j.intersection(r)
		var R = []
		for q in [Rect2(r.position.x, r.position.y, j.position.x - r.position.x, r.size.y), Rect2(j.end.x, r.position.y, r.end.x - j.end.x, r.size.y),
			Rect2(j.position.x, r.position.y, j.size.x, j.position.y - r.position.y), Rect2(j.position.x, j.end.y, j.size.x, r.end.y - j.end.y)]:
			if q.size.x > 0.01 and q.size.y > 0.01:
				R.append_array(bez_der(q, D.slice(i + 1)))
		return R
	return [r]

func zem_nadrazi(kam, telo, posun, D):
	# trava a pevna zem kolem der; pevna vrstva je tenka, aby pod ni zbylo misto na podchod
	var tr = H._mat("zem_trava", 0.22)
	for r in bez_der(HN_ZEM, D):
		var c = Vector3(r.get_center().x, 0, r.get_center().y) - posun
		var mi = MeshInstance3D.new()
		mi.mesh = PlaneMesh.new()
		mi.mesh.size = r.size
		mi.position = c + Vector3(0, -0.09, 0)
		mi.material_override = tr
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		kam.add_child(mi)
		var cs = CollisionShape3D.new()
		cs.shape = BoxShape3D.new()
		cs.shape.size = Vector3(r.size.x, 0.6, r.size.y)
		cs.position = c + Vector3(0, -0.3, 0)
		telo.add_child(cs)

func vyluka_k():
	# ktera kolej hlavniho nadrazi je prave bez nastupiste (0 = zadna)
	var s = stav.get("hl_nadrazi", 1)
	return 2 if s >= 15 and s < 17 else (1 if s >= 17 and s < 19 else 0)

func _sikma(telo, a, b, sir):
	# neviditelna rampa pres schody, a a b jsou stredy horni hrany
	var x = (b - a).normalized()
	var z = x.cross(Vector3.UP).normalized()
	var cs = CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	cs.shape.size = Vector3(a.distance_to(b), 0.12, sir)
	var y = z.cross(x)
	cs.transform = Transform3D(Basis(x, y, z), (a + b) * 0.5 - y * 0.06)
	telo.add_child(cs)

func _nadrazi_dodelej(o):
	var u = o["u"]
	var t = o["telo"]
	var P = M["hl_nadrazi"]["p"]
	var f = int(o["nm"].get_slice("_", 3))
	var D = []
	for n in u.find_children("Dira_*_a", "Node3D", true, false):
		var a = n.position + P
		var b = u.find_child(str(n.name).trim_suffix("_a") + "_b", true, false).position + P
		D.append(Rect2(minf(a.x, b.x), minf(a.z, b.z), absf(a.x - b.x), absf(a.z - b.z)))
	zem_nadrazi(u, t, P + Vector3(0, 0.012, 0), D)
	var S0 = H.vlaky.stanice[0]
	if not S0.has("led0"):
		S0["led0"] = S0["led"]
		S0["hod0"] = S0["hod"]
	S0["led"] = []
	S0["hod"] = []
	if f >= 3:
		_sikma(t, Vector3(0, -3.5, 11.68), Vector3(0, 0.5, 19.68), 3.2)
		_sikma(t, Vector3(-1.93, -3.5, 7.5), Vector3(-9.93, 0.5, 7.5), 2.6)
	if f < 4:
		# nahradni doprava stoji u nove silnice
		var v = load("res://models/s_vylukova_stanice.glb").instantiate()
		v.position = Vector3(71, 0, 28)
		u.add_child(v)
		v.find_child("Zaliv", true, false).visible = false
		for mi in v.find_children("*", "MeshInstance3D", true, false):
			if mi.name != "Zaliv":
				_srazka(mi, u.transform, t)
				_spoj(mi)
				mi.visibility_range_end = 210.0
		for n in v.find_children("Jmeno_*", "Node3D", true, false):
			var sl = "sloupek" in str(n.name)
			_napis_na(v, str(n.name), "NÁHRADNÍ DOPRAVA", 0.13 if sl else 0.24, 0.56 if sl else 2.6, Color.WHITE, 0.09)
		_napis_na(v, "Tabule_vyluka", "VÝLUKA\nKolej %d je bez nástupu.\nNastupujte na kolej %d,\nnebo ve městě na 24 a 90." % [vyluka_f(f), 3 - vyluka_f(f)], 0.2, 1.7, Color.WHITE, 0.08)
		return
	_sikma(t, Vector3(-1.93, -3.5, -10.6), Vector3(-9.93, 0.5, -10.6), 2.6)
	_sikma(t, Vector3(0, -3.5, -19.18), Vector3(0, 0.02, -26.22), 3.0)
	_sikma(t, Vector3(0.75, 0.13, 24.35), Vector3(0.75, 0.5, 23.4), 13.2)
	for q in [["Tabule_odjezdy_jih", 0.0, 5.7, 4, false], ["Tabule_odjezdy_sever", PI, 5.7, 4, false], ["Tabule_prijezdy_jih", 0.0, 5.7, 4, true], ["Tabule_prijezdy_sever", PI, 5.7, 4, true],
		["Tabule_nast1_1", PI * 0.5, 2.5, 3, false], ["Tabule_nast1_1", -PI * 0.5, 2.5, 3, false], ["Tabule_nast1_2", PI * 0.5, 2.5, 3, false], ["Tabule_nast1_2", -PI * 0.5, 2.5, 3, false],
		["Tabule_nast2_1", PI * 0.5, 2.5, 3, false], ["Tabule_nast2_1", -PI * 0.5, 2.5, 3, false], ["Tabule_nast2_2", PI * 0.5, 2.5, 3, false], ["Tabule_nast2_2", -PI * 0.5, 2.5, 3, false]]:
		var n = u.find_child(q[0], true, false)
		var l = H.vlaky._displej(n, Basis(Vector3.UP, q[1]) * Vector3(0, -0.24 if q[2] > 5.0 else 0.0, 0.04), q[1], q[2], q[3])
		l["prij"] = q[4]
		S0["led"].append(l)
	for q in [["Jmeno_hala_jih", 0.0, 0.85, 11.0], ["Jmeno_hala_sever", PI, 0.85, 11.0], ["Jmeno_nast1_1", 0.0, 0.42, 4.6], ["Jmeno_nast1_2", 0.0, 0.42, 4.6], ["Jmeno_nast2_1", PI, 0.42, 4.6], ["Jmeno_nast2_2", PI, 0.42, 4.6]]:
		for r in ([0.0] if "hala" in q[0] else [0.0, PI]):
			var l = H.mesto._lab(u.find_child(q[0], true, false), "TĚSTO HLAVNÍ NÁDRAŽÍ", Basis(Vector3.UP, q[1] + r) * Vector3(0, 0, 0.1), q[1] + r, q[2], Color.WHITE)
			l.shaded = false             # svitici pismena, sviti i v noci
			l.outline_size = 0
			l.pixel_size = minf(l.pixel_size, q[3] / ThemeDB.fallback_font.get_string_size("TĚSTO HLAVNÍ NÁDRAŽÍ", HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
			l.visibility_range_end = 160.0
	for q in [["Tabule_smer_1", "NÁSTUPIŠTĚ 1 a 2"], ["Tabule_smer_2", "VÝCHOD DO MĚSTA"]]:
		for r in [0.0, PI]:
			var l = H.mesto._lab(u.find_child(q[0], true, false), q[1], Vector3(0, 0, 0.1 if r == 0.0 else -0.1), r, 0.3, Color.WHITE)
			l.font = load("res://models/led.ttf")
			l.shaded = false
			l.modulate = Color(1, 0.72, 0.15)
			l.pixel_size = minf(l.pixel_size, 2.4 / l.font.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x)
			l.visibility_range_end = 40.0
	o["hod"] = []
	for q in [["Hodiny_hala_jih", 0.0], ["Hodiny_hala_sever", PI], ["Hodiny_nast1", PI * 0.5], ["Hodiny_nast1", -PI * 0.5], ["Hodiny_nast2", PI * 0.5], ["Hodiny_nast2", -PI * 0.5]]:
		var l = H.mesto._lab(u.find_child(q[0], true, false), "00:00", Basis(Vector3.UP, q[1]) * Vector3(0, 0, 0.12), q[1], 0.42 if "hala" in q[0] else 0.26, Color(0.1, 0.1, 0.12))
		l.visibility_range_end = 60.0
		o["hod"].append(l)
	for q in [Vector3(-14, 4.0, 16.5), Vector3(0, 5.5, 16.5), Vector3(14, 4.0, 16.5), Vector3(0, -1.3, 4), Vector3(0, -1.3, -12)]:
		var sv = OmniLight3D.new()
		sv.position = q
		sv.omni_range = 12.0 if q.y > 0.0 else 9.0
		sv.light_energy = 0.7
		sv.light_color = Color(1, 0.95, 0.85)
		sv.distance_fade_enabled = true
		sv.distance_fade_begin = 40.0
		sv.distance_fade_length = 10.0
		u.add_child(sv)
	# vytahy: pevna podlaha jede s kabinou
	for i in [1, 2]:
		var k = u.find_child("Vytah_%d_kabina" % i, true, false)
		var b = AnimatableBody3D.new()
		b.collision_layer = H.pevne.collision_layer
		b.collision_mask = 0
		b.sync_to_physics = false
		var cs = CollisionShape3D.new()
		cs.shape = BoxShape3D.new()
		cs.shape.size = Vector3(1.7, 0.1, 1.7)
		cs.position.y = 0.0
		b.add_child(cs)
		k.add_child(b)
		o["vytah"].append([k, 0.0, 0.0, 0.0])       # kabina, poloha 0..1, cil, jak dlouho v ni hrac stoji

func vyluka_f(f):
	return 2 if f < 3 else 1

func _nadr_hybej(o, d):
	if o["posuv"].is_empty():
		return
	var p = H.hrac.global_position
	for i in range(o["vytah"].size()):
		var q = o["vytah"][i]
		var k = q[0]
		var g = k.global_position
		var bl = Vector2(p.x - g.x, p.z - g.z)
		var nahore = p.y > -1.4
		if H.v_aute != null or bl.length() > 4.0:
			q[3] = 0.0
		elif maxf(absf(bl.x), absf(bl.y)) < 0.8 and absf(p.y - g.y) < 0.8:
			if q[1] == q[2]:
				q[3] += d
				if q[3] > 1.6:
					q[2] = 1.0 - q[2]
					q[3] = -2.5
					H.zvuk3("cvak", g, -6.0)
		elif q[1] == q[2] and bl.length() < 2.6 and nahore != (q[1] > 0.5):
			q[2] = 1.0 if nahore else 0.0       # privolani
		q[1] = move_toward(q[1], q[2], d * 0.3)
		k.position.y = -3.5 + 4.0 * smoothstep(0.0, 1.0, q[1])
	for q in o["posuv"]:
		var c = 1.0 if H.v_aute == null and q[4].global_position.distance_to(p) < 3.2 else 0.0
		if q[5] > 4:                 # vytah otevre, jen kdyz v tom patre opravdu stoji
			var v = o["vytah"][(q[5] - 5) / 2]
			if absf(v[1] - (1.0 if q[5] % 2 == 0 else 0.0)) > 0.02:
				c = 0.0
		if q[3] != c:
			q[3] = move_toward(q[3], c, d * 1.8)
			for j in [0, 1]:
				if not q[j].has_meta("x"):
					q[j].set_meta("x", q[j].position[q[2]])
				q[j].position[q[2]] = q[j].get_meta("x") + (-1.0 if j == 0 else 1.0) * q[3] * (0.56 if q[5] > 4 else 1.2)

func _nadr_lide():
	# cekajici stoji jen na nastupisti, odkud se prave jezdi
	if H.vlaky.stanice.is_empty():
		return
	var x = H.vlaky.stanice[0]
	if stav["hl_nadrazi"] < 15 and x.has("led0"):
		x["led"] = x["led0"]
		x["hod"] = x["hod0"]
	for l in x["lide"]:
		if not l[0].has_meta("s0"):
			l[0].set_meta("s0", [l[1], l[0].position, l[0].rotation.y])
			var T = l[0].global_transform
			l[0].reparent(H.vlaky)
			l[0].global_transform = T
			l[0].set_meta("g0", T.origin)
		var s = l[0].get_meta("s0")
		var g = l[0].get_meta("g0")
		var zav = {2: 0, 1: 1}.get(vyluka_k(), -1)        # strana 0 = kolej 2, strana 1 = kolej 1
		l[1] = s[0] if s[0] != zav else 1 - s[0]
		l[0].global_position = Vector3(g.x, g.y, g.z if l[1] == s[0] else x["u"].global_position.z - 5.0 - (g.z - x["u"].global_position.z))
		l[0].rotation.y = s[2] + (0.0 if l[1] == s[0] else PI)

func pult():
	# kde se v potravinach plati; behem prestavby nikde
	if stav.get("potraviny", 1) < 10:
		return H.stare.PULT
	if stav["potraviny"] < 10.75 or not model.has("potraviny"):
		return Vector3(0, -500, 0)
	return model["potraviny"]["u"].find_child("Pokladna", true, false).global_position

# ------------------------------------------------------------ CO JE KDE (benzinka, odpocivadla, navigace)
func _mist(z, p):
	var T = Transform3D(Basis(Vector3.UP, M[z]["ry"]), M[z]["p"])
	return T.affine_inverse() * p

func v_pumpe(p):
	# stoji tu auto u stojanu?
	if stav["benzinka"] < 6:
		var o = p - Vector3(-226, 0, 76)
		return o.x > -13.5 and o.x < 0.0 and absf(o.z) < 10.0
	if cerpani_je():
		return Vector2(p.x - CERPANI.x - 4.0, p.z - CERPANI.z).length() < 6.5
	var q = _mist("nova_benzinka", p)
	return stav["nova_benzinka"] >= 10 and q.x > -18.0 and q.x < 8.0 and q.z > -4.0 and q.z < 20.0

func v_obchode(p):
	if stav["benzinka"] < 6:
		return p.distance_to(Vector3(-225.6, 0, 76)) < 3.4
	return stav["nova_benzinka"] >= 10 and Rect2(-14, -14, 10, 7).has_point(Vector2(_mist("nova_benzinka", p).x, _mist("nova_benzinka", p).z))

func na_odpocivadle(p):
	if p.y > 1.5:
		return false
	var q = Vector2(p.x, p.z)
	if H.osada.ODP2.has_point(q):
		return true
	if stav["benzinka"] < 6:
		return H.mesto.ODP.has_point(q)
	if stav["tocna"] >= 10 and q.distance_to(Vector2(152, 268)) < 18.0:
		return true
	var o = _mist("nova_benzinka", p)
	return stav["nova_benzinka"] >= 10 and Rect2(18, 8, 23, 11).has_point(Vector2(o.x, o.z))

func u_prestavky(p):
	if stav["benzinka"] < 6 and p.distance_to(Vector3(-212.2, 0, 31)) < 2.6:
		return true
	if stav["nova_benzinka"] >= 10 and p.distance_to(Vector3(-206, 0, 187.0)) < 4.0:
		return true
	return stav["tocna"] >= 10 and p.distance_to(Vector3(152, 0, 304.6)) < 2.8

func misto(kam, q):
	# kam me ma hra prenest nebo navigovat
	if kam == "Benzinka" and stav["benzinka"] >= 6:
		return [Vector3(CERPANI.x + 4.0, 0, CERPANI.z + 4.0), 0.0, "auto"] if cerpani_je() else [Vector3(-172, 0, 166), PI * 0.5, "auto"]
	if kam == "Odpočívadlo" and stav["benzinka"] >= 6:
		return [Vector3(152, 0, 297), PI, ""] if stav["nova_benzinka"] < 10 else [Vector3(-196, 0, 171), 0.0, ""]
	if kam == "Továrna" and stav["nova_tovarna"] >= 37:
		return [Vector3(66, 0, 374.5), PI, ""]
	if kam == "Továrna" and stav["namesti"] >= 14:      # montuje se v depu
		return [Vector3(54.5, 0, 28), 0.0, ""]
	if kam == "Nová vozovna":
		return [Vector3(-26, 0, 258.8), PI * 0.5, "auto"] if stav["nova_vozovna"] >= 7 else [Vector3(10.5, 0, 262), PI * 0.5, ""]
	if kam == "Autobusové nádraží" and stav["nadrazi"] >= 4:
		return [Vector3(-101.8, 0, 96.5), PI * 0.5, ""] if stav["nadrazi"] < 6 else [Vector3(-126, 0, 82.5), PI, ""]
	return q
