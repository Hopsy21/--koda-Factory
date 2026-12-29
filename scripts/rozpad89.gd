extends RefCounted
# T89 se jako jediny trolejbus rozebira do detailu: kazde okno, sedacka, tyc i budik zvlast.
# Kusy dela tools/t89_dily.gd z puvodniho modelu. Dokud je vuz cely, kresli se puvodni velke site (malo prace pro telefon),
# kusy se ukazou, az kdyz neco chybi nebo je pomackane.
const KDE = "res://models/t89_dily.res"
const JM = {"mad": "Madlo u stropu", "zar": "Zářivky", "lino": "Podlahová krytina", "lista": "Ozdobná lišta", "zaslepka": "Překližka místo okna", "strecha": "Střešní větrání", "zrc": "Zpětné zrcátko", "nav": "Naviják lana",
	"kab": "Kabely odporníků", "sterac": "Stěrač"}
const STR = {"l": "levé", "p": "pravé"}
const VLASTNI = {"kardan": "Kardanový hřídel", "napr_1": "Přední náprava", "bud_1": "Rychloměr", "bud_2": "Ampérmetr", "bud_3": "Voltmetr", "tlacitka": "Tlačítka na pultu", "znacka": "Registrační značka",
	"zav_2": "Modrý kufr cestujícího", "zav_3": "Zelený kufr cestujícího"}
const POTREBA = {"kardan": ["napravy"], "bud_1": ["palubka"], "bud_2": ["palubka"], "bud_3": ["palubka"], "tlacitka": ["palubka"], "znacka": ["naraz_p"], "kab_l": ["odpory"], "kab_p": ["odpory"],
	"sterac_l": ["sklo_p"], "sterac_p": ["sklo_p"]}
const RUCKY = {"bud_1": "Rucka_rych", "bud_2": "Rucka_ot", "bud_3": "Rucka_benz"}
static var L = []

static func _data():
	return load(KDE).get_meta("d")

static func uzel(q):
	return q["z"] + "__" + (q["k"] if q["k"] != "" else "z")

static func seznam():
	# [klic, jmeno, uzly, co musi byt namontovane drive, vydrz] v poradi, jak se vuz stavi
	if not L.is_empty():
		return L
	L = [["napravy", "Hnací náprava", ["Napravy__z"], [], 500], ["napr_1", "Přední náprava", ["Napravy__napr_1"], [], 400], ["napr_3", "Náprava druhého článku", ["Napravy2"], [], 400],
		["motor", "Motor", ["Motor"], ["napravy"], 260], ["baterie", "Baterie", ["Baterie"], [], 160],
		["kolo_pl", "Kolo levé přední", ["Kolo_PL"], ["napr_1"], 240], ["kolo_pp", "Kolo pravé přední", ["Kolo_PP"], ["napr_1"], 240],
		["kolo_zl", "Dvojkolo levé", ["Kolo_ZL"], ["napravy"], 240], ["kolo_zp", "Dvojkolo pravé", ["Kolo_ZP"], ["napravy"], 240],
		["kola3", "Dvojkolo levé, druhý článek", ["Kolo_3L"], ["napr_3"], 240], ["kola3p", "Dvojkolo pravé, druhý článek", ["Kolo_3P"], ["napr_3"], 240],
		["odpory", "Střešní odporníky", ["Odporniky__z"], [], 200], ["sberace", "Základna sběračů", ["Sberace"], ["odpory"], 200],
		["tyc_l", "Tyč sběrače levá", ["Tyc_L"], ["sberace"], 120], ["tyc_p", "Tyč sběrače pravá", ["Tyc_P"], ["sberace"], 120], ["lano", "Lano sběračů", ["Lano"], ["sberace"], 60],
		["palubka", "Pult řidiče", ["Palubka__z"], [], 300], ["volant", "Volant", ["Volant"], ["palubka"], 150]]
	var okna = []
	var sed = []
	var zb = []
	for q in _data():
		var k = q["k"]
		var c = k.get_slice("_", 0)
		var u = [uzel(q)]
		var cl = "" if not c.right(1) in ["1", "2"] else (", první článek" if c.ends_with("1") else ", druhý článek")
		var lin = "lino" + c.right(1)
		if k == "":
			continue
		elif k.begins_with("okno"):
			okna.append([k, q["jm"], u, [], 45])
		elif k.begins_with("sed"):
			sed.append([k, "Sedačka č. %d" % (int(k.get_slice("_", 1)) + (22 if c == "sed2" else 0)), u, [lin], 90])
		elif k.begins_with("tyc"):
			zb.append([k, "Svislá tyč" + cl, u, [lin], 80])
		elif q["z"] == "Svetla_P":
			zb.append(["svetla_p" if k == "l" else "svetla_pp", "Přední světlo " + STR[k], u, [], 50])
		elif q["z"] == "Svetla_Z":
			zb.append(["svetla_z" if k == "l" else "svetla_zp", "Zadní světlo " + STR[k], u, [], 50])
		elif VLASTNI.has(k):
			if k != "napr_1":
				zb.append([k, VLASTNI[k], u + ([RUCKY[k]] if RUCKY.has(k) else []), POTREBA.get(k, []), 80])
		else:
			var z = c.rstrip("12")
			var s = k.get_slice("_", 1)
			var r = [k, JM[z] + (" " + (STR[s] if z in ["mad", "zrc"] else {"l": "vlevo", "p": "vpravo"}[s]) if s in STR and k.contains("_") else "") + cl, u, POTREBA.get(k, []), 80]
			if z == "lino":
				L.append(r)
			else:
				zb.append(r)
	L += [["prepazka", "Přepážka kabiny", ["Prepazka"], [], 300], ["dvirka", "Dvířka kabiny", ["Dvere_kab"], ["prepazka"], 120], ["sed_p", "Sedačka řidiče", ["Sedacka_ridice"], ["lino1"], 400]]
	L += [["sklo_p", "Čelní sklo", ["Sklo_P__z"], [], 45], ["naraz_p", "Přední nárazník", ["Naraznik_P__z"], [], 80], ["naraz_z", "Zadní nárazník", ["Naraznik_Z"], [], 80]]
	L += sed + zb + okna
	var P = ["Přední", "Druhé", "Třetí", "Čtvrté", "Páté"]
	for i in range(5):
		L.append(["dvere_%d" % (i + 1), P[i] + " dveře, první křídlo", ["Dvere_%dA" % (i + 1)], [], 130])
		L.append(["dvere_%db" % (i + 1), P[i] + " dveře, druhé křídlo", ["Dvere_%dB" % (i + 1)], [], 130])
	L += [["zavazadla", "Červený kufr cestujícího", ["Zavazadla__z"], [], 500], ["kufr", "Kryt zavazadel", ["Kufr"], [], 90], ["kryt2", "Boční kryt druhého článku", ["Kryt2"], [], 90],
		["poklop", "Střešní poklop", ["Poklop"], [], 300], ["kapota", "Kryt motoru", ["Kapota"], ["motor"], 90]]
	return L

static func pridej(mdl):
	# kusy vedle puvodnich siti; vraci [[puvodni sit, [kusy]], ...]
	var C = {}
	for q in _data():
		var z = mdl.find_child(q["z"], true, false)
		var m = {}
		for i in range(z.mesh.get_surface_count()):
			var x = z.mesh.surface_get_material(i)
			if x != null:
				m[x.resource_name] = x
		var me = q["mesh"]
		for i in range(me.get_surface_count()):
			if me.surface_get_material(i) == null:
				me.surface_set_material(i, m.get(me.surface_get_name(i)))
		var u = MeshInstance3D.new()
		u.name = uzel(q)
		u.mesh = me
		u.transform = z.transform
		u.layers = 0
		z.get_parent().add_child(u)
		u.owner = mdl
		if not C.has(q["z"]):
			C[q["z"]] = [z, []]
		C[q["z"]][1].append(u)
	return C.values()
