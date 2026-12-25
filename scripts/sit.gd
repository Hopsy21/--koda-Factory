extends Node
# TROLEJKA (vymyslena socialni sit), FOTAK, GALERIE a hra TROLEJHAD. Kresli to telefon_obraz.gd, ovlada telefon.gd
var T = null
var posty = []                # {id, kdo, text, foto, den, cas, lajk, muj (dal jsem lajk), kom: [[kdo, text]], tik}
var posun = 0.0               # odrolovani site
var konec = 0.0               # jak daleko jde rolovat
var nove = 0
var post : Variant = null     # otevreny prispevek (komentare) nebo fotka k odeslani
var fotky = []                # cisla mych fotek v user://fotky
var foto_i = 0
var dalsi_id = 1
var dalsi_t = 25.0
var ceka = []                 # [za jak dlouho, prispevek, kdo, text]
var tex = {}
var sv : Variant = null
var ka : Variant = null
var fov = 60.0
var blesk = 0.0
# hra
const HX = 12
const HY = 14
var had = []
var smer = Vector2i(1, 0)
var smer_n = Vector2i(1, 0)
var jidlo = Vector2i(8, 6)
var had_t = 0.0
var body = 0
var rekord = 0
var hraje = false
const MAX = 24

const TEXTY = [
	["Ranní výjezd, celé město ještě spí. Tohle mě na té práci baví nejvíc.", "namesti", ""],
	["Kdo mi zase {vzal|vzala} klíč třináctku? Přiznejte se, najdu si vás!", "", ""],
	["Dneska v kabině pohoda. Klimatizace je okénko, ale jede to!", "kabina", ""],
	["Baráčky. Oheň, buřty a žádný jízdní řád. Kdo dorazí večer?", "baracky", ""],
	["Severní trať má novou výhybku! Z Těsta města jedu přes hlavní nádraží až do Hradějčína severu.", "trat", ""],
	["Byli jste už v Kolejově? Samá jáma, samý bagr. Ale za plotem vozovny stojí oranžová tramvaj!", "", ""],
	["T89 stojí v depu a tváří se, že za nic nemůže.", "t89", ""],
	["Jedna paní se mě zeptala, jestli trolejbus jezdí na benzín. {Řekl|Řekla} jsem, že na trpělivost.", "", ""],
	["Čekám na nádraží na přípoj. Regionova zase voní naftou.", "nadrazi", ""],
	["Kruhák, který je větší než moje kuchyň.", "kruhak", ""],
	["Dnešní skóre: 214 cestujících, 3 revizoři, 1 pes bez náhubku. Pes byl nejhodnější.", "", ""],
	["Celá parta pohromadě. Tedy ta plechová.", "depo", ""],
	["Kdo má v pátek volno? Hledá se čtvrtý na karty!", "", ""],
	["Přejezd dole deset minut. Aspoň {jsem stihl|jsem stihla} svačinu.", "nadrazi", ""],
	["Prosba: když jsou zadní dveře zavřené, kopání je neotevře. Děkuju.", "", ""],
	["Pauza na odpočívadle u benzinky. Kafe za třicet, výhled zadarmo.", "odpocivadlo", ""],
	["Našla se v 24 dětská čepice s bambulí. Čeká u mě v kabině.", "", ""],
	["Mlha, déšť a listí na silnici. Brzděte s předstihem!", "", "podzim"],
	["Sněží! Pluh vyjel ve tři ráno a já hned za ním.", "zima", "zima"],
	["Troleje jsou jak z cukru. Krásné na pohled, horší na sběrače.", "zima", "zima"],
	["Třicet ve stínu a v kabině padesát. Kdo má zmrzlinu?", "", "leto"],
	["Kvetou stromy u aleje, jeďte se podívat.", "baracky", "jaro"]]
const KOMENTY = ["To se povedlo!", "Haha, přesně!", "Paráda :)", "Tak to znám.", "Příště jedu s tebou.", "Krásná fotka!", "Pozdrav z linky 24!", "Tohle si zarámuj.", "Zrovna tam jedu!", "Já chci taky!", "Hlavně opatrně.", "No jo, naše město."]
const ODPOVEDI = ["Díky!", "Jsi zlato, díky :)", "Že jo?", "Přesně tak!", "Uvidíme se na trati!", "Haha!", "Tak se někdy stav."]
const ZDRAVICE = ["Jé, vítej na Trolejce!", "Konečně tě tu máme!"]

func _ready():
	DirAccess.make_dir_recursive_absolute("user://fotky")

func zaloz():
	# prvni otevreni hry: at sit neni prazdna
	if not posty.is_empty():
		return
	for i in [0, 4, 1, 3]:
		_napis_post(i)
	var W = T.H.vlaky
	for i in range(posty.size()):
		var c = W.cas - 70.0 - i * 95.0
		posty[i]["cas"] = fposmod(c, 1440.0)
		posty[i]["den"] = int(W.den) - int(c < 0.0)
		posty[i]["lajk"] = 5 + (i * 7) % 6
		posty[i]["kom"] = [[_kdo(posty[i]["kdo"]), _koment(posty[i])]]
	nove = 2

func _kdo(krome = ""):
	return T.H.kam.jmena().filter(func(j): return j != krome).pick_random()

func _napis_post(i):
	var kdo = _kdo(posty[0]["kdo"] if not posty.is_empty() else "")
	posty.push_front({"id": dalsi_id, "kdo": kdo, "text": T.H.kam.P.rod(TEXTY[i][0], kdo), "foto": TEXTY[i][1], "den": int(T.H.vlaky.den), "cas": T.H.vlaky.cas, "lajk": randi_range(0, 2), "muj": false, "kom": [], "tik": i})
	dalsi_id += 1
	while posty.size() > 30:
		posty.pop_back()

func foto(f) -> Variant:
	# fotka podle jmena; m12 = moje fotka cislo 12
	if f == "":
		return null
	if not tex.has(f):
		if f.begins_with("m"):
			var im = Image.load_from_file("user://fotky/%s.jpg" % f)
			tex[f] = ImageTexture.create_from_image(im) if im != null and not im.is_empty() else null
		else:
			tex[f] = load("res://telefon/s_%s.jpg" % f) if ResourceLoader.exists("res://telefon/s_%s.jpg" % f) else null
	return tex[f]

func _koment(p):
	return KOMENTY.filter(func(k): return p["foto"] != "" or not (k.contains("fotka") or k.contains("zarámuj"))).pick_random()

func lajk(p):
	p["muj"] = not p["muj"]
	p["lajk"] += 1 if p["muj"] else -1
	T.H.zvuk3("cvak", T.H.mesto._kde())
	if p["muj"] and p["kdo"] != "JÁ" and randf() < 0.3 and not ceka.any(func(q): return q[2] == p["kdo"]):
		ceka.append([randf_range(5.0, 12.0), p, p["kdo"], "Díky za lajk!"])

func komentuj(p, s):
	p["kom"].append(["JÁ", s])
	if p["kdo"] != "JÁ":
		ceka.append([randf_range(3.0, 8.0), p, p["kdo"], "Ptáš se dobře! Povím ti to na směně." if s.contains("?") else ODPOVEDI.pick_random()])

func vloz(f, s):
	posty.push_front({"id": dalsi_id, "kdo": "JÁ", "text": s, "foto": f, "den": int(T.H.vlaky.den), "cas": T.H.vlaky.cas, "lajk": 0, "muj": false, "kom": [], "tik": -1})
	dalsi_id += 1
	posun = 0.0
	var L = T.H.kam.jmena().duplicate()
	L.shuffle()
	for i in range(randi_range(2, 4)):
		ceka.append([6.0 + i * randf_range(6.0, 14.0), posty[0], L[i], _koment(posty[0])])

# ------------------------------------------------------------ FOTAK
func hledacek(a):
	if a and sv == null:
		sv = SubViewport.new()
		sv.size = Vector2i(480, 600)
		sv.msaa_3d = Viewport.MSAA_2X
		add_child(sv)
		sv.world_3d = T.H.get_viewport().world_3d
		ka = Camera3D.new()
		ka.far = 700.0
		sv.add_child(ka)
		ka.current = true
	if sv != null:
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS if a else SubViewport.UPDATE_DISABLED

func cvak():
	if fotky.size() >= MAX:
		T.H.zprava("Paměť telefonu je plná. Smaž v galerii nějakou fotku.", 4.0)
		return
	var im = sv.get_texture().get_image()
	blesk = 0.25
	T.H.zvuk3("cvak", T.H.mesto._kde(), 4.0, 1.3)
	var n = 1
	for f in fotky:
		n = maxi(n, int(f.substr(1)) + 1)
	while FileAccess.file_exists("user://fotky/m%d.jpg" % n):      # muze patrit jine ulozene hre
		n += 1
	if im != null:
		im.save_jpg("user://fotky/m%d.jpg" % n, 0.86)
		tex["m%d" % n] = ImageTexture.create_from_image(im)
	fotky.push_front("m%d" % n)

func smaz(f):
	fotky.erase(f)
	if not posty.any(func(p): return p["foto"] == f):       # na siti zustane
		DirAccess.remove_absolute("user://fotky/%s.jpg" % f)
		tex.erase(f)

# ------------------------------------------------------------ TROLEJHAD
func had_start():
	had = [Vector2i(4, 7), Vector2i(3, 7), Vector2i(2, 7)]
	smer = Vector2i(1, 0)
	smer_n = smer
	body = 0
	had_t = 0.6
	hraje = true
	_jidlo()

func _jidlo():
	while true:
		jidlo = Vector2i(randi() % HX, randi() % HY)
		if not jidlo in had:
			return

func otoc(v):
	# zmena smeru prejetim prstu
	var s = Vector2i(int(signf(v.x)), 0) if absf(v.x) > absf(v.y) else Vector2i(0, int(signf(v.y)))
	if s != -smer and s != Vector2i.ZERO:
		smer_n = s

func _had_krok():
	smer = smer_n
	var h = had[0] + smer
	if h.x < 0 or h.y < 0 or h.x >= HX or h.y >= HY or h in had.slice(0, had.size() - 1):
		hraje = false
		if body > rekord:
			rekord = body
		T.H.zvuk3("pip", T.H.mesto._kde(), 0.0, 0.5)
		return
	had.push_front(h)
	if h == jidlo:
		body += 1
		T.H.zvuk3("pip", T.H.mesto._kde(), -4.0, 1.6)
		_jidlo()
	else:
		had.pop_back()

func krok(d):
	blesk = maxf(0.0, blesk - d)
	var vid = T.H.hud.skup["telefon"].visible
	if vid and T.strana == "foto" and ka != null:
		var c = T.H.get_viewport().get_camera_3d()
		if c != null:
			ka.global_transform = c.global_transform
			ka.fov = fov
	if vid and T.strana == "had" and hraje:
		had_t -= d
		if had_t <= 0.0:
			had_t = maxf(0.13, 0.3 - body * 0.007)
			_had_krok()
	for q in ceka.duplicate():
		q[0] -= d
		if q[0] <= 0.0:
			ceka.erase(q)
			q[1]["kom"].append([q[2], q[3]])
			if q[1]["kdo"] == "JÁ":
				q[1]["lajk"] += randi_range(1, 4)
				if not (vid and T.strana in ["sit", "kom"]):
					nove += 1
					T.upozorni("Trolejka: %s píše k tvému příspěvku: %s" % [q[2], q[3]], 5.0)
	dalsi_t -= d
	if dalsi_t <= 0.0:
		dalsi_t = randf_range(80.0, 170.0)
		var o = ["jaro", "leto", "podzim", "zima"][clampi(T.H.sez.ted, 0, 3)] if T.H.sez.ted < 4 else ""
		var byl = posty.slice(0, 14).map(func(p): return p["tik"])
		var L = range(TEXTY.size()).filter(func(i): return (TEXTY[i][2] == "" or TEXTY[i][2] == o) and not i in byl)
		if not L.is_empty() and T.H.vlaky.cas > 300.0 and T.H.vlaky.cas < 1380.0:
			_napis_post(L.pick_random())
			nove += 1
			if posun > 0.0:
				posun += 200.0
		for p in posty.slice(0, 5):
			p["lajk"] += randi() % 3
			if randf() < 0.35 and p["kom"].size() < 6:
				p["kom"].append([_kdo(p["kdo"]), _koment(p)])

func uloz():
	return {"posty": posty.slice(0, 20), "fotky": fotky, "rekord": rekord, "id": dalsi_id, "nove": nove}

func nacti(s):
	if not s is Dictionary:
		return
	var P = s.get("posty", [])
	if P is Array:
		posty = P.filter(func(p): return p is Dictionary and p.has_all(["id", "kdo", "text", "foto", "den", "cas", "lajk", "muj", "kom", "tik"]) and p["kom"] is Array)
		for p in posty:
			for k in ["id", "den", "lajk", "tik"]:
				p[k] = int(p[k])
	var F = s.get("fotky", [])
	if F is Array:
		fotky = F.filter(func(f): return f is String and FileAccess.file_exists("user://fotky/%s.jpg" % f))
	rekord = int(s.get("rekord", 0))
	dalsi_id = int(s.get("id", 100))
	nove = int(s.get("nove", 0))
