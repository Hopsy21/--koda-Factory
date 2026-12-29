extends Node3D
# VLASTNI T89: vyrobilo se jich dvacet a vsechny skoncily ve srotu. Na vrakovisti stoji regal s jejich dily:
# koupi se tu holy skelet a vsechno do nej, nebo se sem daji dily z vlastniho vozu prodat.
const Rozpad89 = preload("res://scripts/rozpad89.gd")
const EVC = "21"
const LAK = Color(0.93, 0.9, 0.82)
const ODMENA = 30000
const SKELET = 15000
const REGAL = Vector3(-269.8, 0, 49.8)
# cena noveho dilu podle zacatku klice
const CENY = {"motor": 18000, "baterie": 3900, "napr": 5200, "kolo_": 2400, "kola3": 2400, "odpory": 5200, "sberace": 7500, "tyc_": 2800, "lano": 400, "palubka": 4800, "volant": 900, "lino": 2600, "prepazka": 1700,
	"dvirka": 800, "sed_p": 2400, "sed": 650, "sklo_p": 3400, "naraz": 2200, "mad": 450, "zar": 380, "lista": 300, "zaslepka": 150, "strecha": 3900, "zrc": 550, "nav": 1200, "kardan": 3800, "kab": 500, "bud": 750,
	"tlacitka": 350, "znacka": 200, "sterac": 280, "svetla": 1100, "zav": 300, "okno": 1250, "dvere": 1400, "kufr": 900, "kryt2": 900, "poklop": 1100, "kapota": 1900, "tyc": 350}
const DRUHY = [["PODVOZEK A POHON", ["napr", "motor", "baterie", "kolo_", "kola3", "kardan"]], ["STŘECHA A SBĚRAČE", ["odpory", "kab", "sberace", "tyc_", "lano", "nav", "strecha", "poklop"]],
	["KABINA ŘIDIČE", ["palubka", "volant", "bud", "tlacitka", "prepazka", "dvirka", "sed_p"]], ["SEDAČKY", ["sed1", "sed2"]], ["OKNA A SKLA", ["okno", "sklo_p", "sterac", "zaslepka"]], ["DVEŘE", ["dvere"]],
	["VNITŘEK", ["lino", "mad", "zar", "tyc1", "tyc2", "zav"]], ["KAROSERIE", ["naraz", "svetla", "znacka", "zrc", "lista", "kufr", "kryt2", "kapota"]]]
var H = null
var vratit = 0                # penize za kusy a dily ze starsi verze hry, kdy lezely po mape
var regal : Variant = null
var t = 0.0

func hotovo():
	return H.zav.vr.has("t89")

func krok(d):
	t -= d
	if t > 0.0 or H.hrac == null:
		return
	t = 0.5
	if vratit > 0:
		H.mesto.plat(vratit)
		H.tel.napis("ŠÉF", "Kusy T89 už po krajině neleží, všechno se kupuje na vrakovišti. Za kusy a díly z dřívějška ti posílám %d Kč." % vratit)
		vratit = 0
		H.uloz()
	var r = H.mesto._kde().distance_to(REGAL)
	if r < 130.0 and regal == null:
		_postav_regal()
	elif r > 180.0 and regal != null:
		regal.queue_free()
		regal = null

# ------------------------------------------------------------ REGAL NA VRAKOVISTI
func _postav_regal():
	regal = Node3D.new()
	regal.position = REGAL
	add_child(regal)
	var kov = H._barva(Color(0.2, 0.3, 0.42))
	var drevo = H._barva(Color(0.5, 0.36, 0.2))
	var W = H.vlaky
	for x in [-2.6, 0.0, 2.6]:
		for z in [-0.55, 0.55]:
			W._kv(regal, Vector3(x, 1.25, z), Vector3(0.1, 2.5, 0.1), kov, false, 0.0)
	for y in [0.35, 1.45]:
		W._kv(regal, Vector3(0, y, 0), Vector3(5.3, 0.06, 1.2), drevo, false, 0.0)
	var b = StaticBody3D.new()
	var cs = CollisionShape3D.new()
	cs.shape = BoxShape3D.new()
	cs.shape.size = Vector3(5.3, 2.5, 1.2)
	cs.position.y = 1.25
	b.add_child(cs)
	regal.add_child(b)
	H.mesto._lab(regal, "DÍLY T89", Vector3(0, 2.75, 0.6), 0.0, 0.42, Color(1, 0.75, 0.3))
	var g = load("res://models/t89.glb").instantiate()
	Rozpad89.pridej(g)
	# [uzel, misto, otoceni]
	for q in [["Sedacky_Z__sed1_01", Vector3(-2.1, 0.38, 0), 0.3], ["Sedacky_Z__sed1_02", Vector3(-1.4, 0.38, 0), 0.2], ["Sedacky_Z__sed1_03", Vector3(-0.7, 0.38, 0.05), 0.4], ["Baterie", Vector3(0.6, 0.38, 0.1), 0.0],
			["Motor", Vector3(1.8, 0.38, 0), 0.4], ["Odporniky__z", Vector3(-1.5, 1.48, 0), 0.0], ["Palubka__z", Vector3(0.8, 1.48, 0), 1.57], ["Volant", Vector3(1.8, 1.48, 0.1), 0.6], ["Svetla_P__l", Vector3(2.25, 1.48, 0.2), -1.57],
			["Kolo_3L", Vector3(3.2, 0, 0.4), 0.2], ["Dvere_1A", Vector3(-3.1, 0, 0.45), 0.1], ["Dvere_2B", Vector3(-3.1, 0, 0.2), 0.05], ["Skla__okno_04", Vector3(-1.4, 0, 0.75), 0.0], ["Skla__okno_06", Vector3(0.6, 0, 0.8), 0.0],
			["Naraznik_P__z", Vector3(0, 2.5, 0), 1.57]]:
		var u = g.find_child(q[0], true, false)
		var k = MeshInstance3D.new()
		k.mesh = u.mesh
		k.transform = Transform3D(Basis(Vector3.UP, q[2]), Vector3.ZERO)
		var a = k.transform * u.mesh.get_aabb()
		k.position = q[1] - Vector3(a.get_center().x, a.position.y, a.get_center().z)
		k.visibility_range_end = 70.0
		regal.add_child(k)
		for c in u.get_children():
			if c is MeshInstance3D and not q[0] in ["Motor"]:
				var k2 = MeshInstance3D.new()
				k2.mesh = c.mesh
				k2.transform = c.transform
				k.add_child(k2)
	g.free()

# ------------------------------------------------------------ OBCHOD
static func cena(id):
	for k in CENY:
		if id.begins_with(k):
			return CENY[k]
	return 500

func _muj():
	# T89, kterou mam zrovna v garazi
	var v = H.vozy.get("trolejbus")
	return v if v != null and v.typ == "t89" else null

func chybi():
	# co mi do vozu chybi a nemam to ani ve skladu
	var v = _muj()
	if v == null:
		return []
	var S = H.mesto.sklad.filter(func(q): return q["typ"] == "t89").map(func(q): return q["id"])
	return v.poradi.filter(func(id): return v.dily[id].get("pryc", false) and not id in S and (id != "motor" or v.najdi_dil(H.mesto.sklad, id) < 0))

func dil(id):
	# do vlastni stavby patri motor z Rys City 10, ten z T89 uz nikdo nerozchodi
	var v = _muj()
	return {"id": id, "typ": "c10" if id == "motor" and v != null and v.nova89 else "t89", "z": 1.0}

func obchod(_s = 0):
	var R = []
	var m = H.mesto
	if not hotovo():
		R.append(["SKELET T89 č. %s\n%d Kč" % [EVC, SKELET], kup_skelet, _barva_c(SKELET, Color(0.55, 0.12, 0.1, 0.95))])
	var L = chybi()
	if not L.is_empty():
		var kc = 0
		for id in L:
			kc += m.cena(dil(id))
		R.append(["VŠE, CO MI CHYBÍ\n%d dílů, %d Kč" % [L.size(), kc], kup_vse, _barva_c(kc, Color(0.1, 0.36, 0.2, 0.95))])
	for i in range(DRUHY.size()):
		var n = L.filter(func(id): return id in _druh(i)).size()
		R.append([DRUHY[i][0] + ("\nchybí ti %d" % n if n > 0 else ""), druh.bind(i, 0), Color(0.12, 0.35, 0.55, 0.95)])
	H.hud.seznam("DÍLY T89 z vrakoviště   Máš %d Kč" % m.penize, R, ["PRODAT", m.prodej])

func _barva_c(kc, c):
	return c if kc <= H.mesto.penize else Color(0.25, 0.25, 0.25, 0.95)

func _druh(i):
	return Rozpad89.seznam().map(func(d): return d[0]).filter(func(id): return DRUHY[i][1].any(func(k): return id.begins_with(k)))

func druh(i, s = 0):
	var R = []
	var v = _muj()
	for id in _druh(i):
		var q = dil(id)
		var c = H.mesto.cena(q)
		var ch = v != null and v.dily[id].get("pryc", false)
		R.append(["%s%s\n%d Kč" % ["● " if ch else "", H.mesto.jm_dilu(q).get_slice(" (", 0), c], kup.bind(q, i), _barva_c(c, Color(0.5, 0.3, 0.05, 0.95) if ch else Color(0.1, 0.36, 0.2, 0.95))])
	H.hud.seznam("%s   Máš %d Kč   (● = v tvém voze chybí)" % [DRUHY[i][0], H.mesto.penize], R, ["ZPĚT", obchod], s)

func kup(q, i):
	var c = H.mesto.cena(q)
	if c > H.mesto.penize:
		H.zprava("Na tohle nemáš dost peněz.", 3.0)
		return
	if not H.mesto.uloz_do_skladu(q):
		return
	H.mesto.plat(-c)
	H.zvuk3("kasa", H.hrac.global_position)
	H.zprava("Koupeno: %s. Díl jede rovnou do tvého skladu." % H.mesto.jm_dilu(q))
	druh(i, H.hud.sez_str)
	H.uloz()

func kup_vse():
	var L = chybi().map(dil)
	var kc = 0
	for q in L:
		kc += H.mesto.cena(q)
	if L.is_empty():
		return
	if kc > H.mesto.penize:
		H.zprava("Na všechno chybí %d Kč. Můžeš kupovat i po jednom." % (kc - H.mesto.penize), 4.0)
		return
	if H.mesto.sklad.size() + L.size() > H.mesto.SKLAD_MAX:
		H.zprava("Do skladu se to nevejde. Něco prodej.")
		return
	for q in L:
		H.mesto.sklad.append(q)
	H.mesto.plat(-kc)
	H.zvuk3("kasa", H.hrac.global_position)
	H.zprava("Koupeno %d dílů. V továrně zmáčkni POSTAVIT / OPRAVIT VŠE." % L.size(), 6.0)
	obchod()
	H.uloz()

func kup_skelet():
	# holy skelet: vsechno ostatni se musi koupit
	if hotovo():
		return
	if SKELET > H.mesto.penize:
		H.zprava("Na skelet nemáš dost peněz.", 3.0)
		return
	H.mesto.plat(-SKELET)
	var D = {}
	for d in H.Vozidlo.seznam_dilu("t89"):
		D[d[0]] = [false, 0.0, 0.0, "c10" if d[0] == "motor" else "t89", true]
	H.zav.vr["t89"] = {"ted": false, "hot": false, "jiny": {"dily": D, "barva": LAK.to_html(), "evc": EVC, "palivo": 80.0, "lv": 2}}
	H.zvuk3("kasa", H.hrac.global_position)
	H.hud.sez_zavri()
	H.zprava("Skelet T89 č. %s je tvůj! Přivez si ho na stání: garáž, VŠECHNY VOZY, T89, č. %s. Díly koupíš tady." % [EVC, EVC], 10.0)
	H.uloz()

func vzhled(v):
	# novy vuz ma stejny tvar, jen bez rzi, zaplat a cedulek MIMO PROVOZ
	var nic = StandardMaterial3D.new()
	nic.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	nic.albedo_color = Color(0, 0, 0, 0)
	var plech = StandardMaterial3D.new()
	plech.albedo_color = Color(0.62, 0.64, 0.67)
	plech.metallic = 0.5
	plech.roughness = 0.4
	var guma = StandardMaterial3D.new()
	guma.albedo_color = Color(0.07, 0.07, 0.075)
	guma.roughness = 0.9
	for k in ["lak", "lak2"]:
		for m in v.maty[k]:
			m.albedo_texture = null
			m.roughness = 0.35
	for mi in v.mdl.find_children("*", "MeshInstance3D", true, false):
		for i in range(mi.mesh.get_surface_count()):
			var m = mi.mesh.surface_get_material(i)
			if m == null:
				continue
			var n = m.resource_name
			if n in ["dira", "zakladovka", "preklizka", "vystraha"]:
				mi.set_surface_override_material(i, nic if n == "vystraha" else v.maty["lak"][0])
			elif n.begins_with("cedule_MIMO") or n.begins_with("cedule_ZKU") or n.begins_with("cedule_T89"):
				mi.set_surface_override_material(i, nic)
			elif n == "rez_plech":
				mi.set_surface_override_material(i, plech)
			elif n == "sjeta_guma":
				mi.set_surface_override_material(i, guma)

func uloz():
	return {"vratit": vratit}

func nacti(s):
	vratit = 0
	if s is Dictionary:
		vratit = maxi(0, int(s.get("vratit", 0)))
		if s.get("mam") is Array or s.get("nove") is Array:            # ulozeno do verze 1.19
			var N = {"motor": 18000, "kola": 9600, "dvere": 7800, "blatniky": 6500, "baterie": 3900}
			if H.zav == null or not H.zav.vr.has("t89"):
				vratit += 2000 * mini(8, (s.get("mam") if s.get("mam") is Array else []).size())
				for k in s.get("nove") if s.get("nove") is Array else []:
					vratit += N.get(k, 0)
