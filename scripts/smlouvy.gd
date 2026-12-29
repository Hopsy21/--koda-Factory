extends Node
# SMLOUVY: podnajem bytu v panelaku, elektrina, voda, internet, reklama na balkone a pojisteni auta.
# Merici spotreby, tydenni vyuctovani, upominky a odpojeni. Kresli to telefon_obraz.gd (aplikace Smlouvy).
const TYDEN = 7
const KAUCE = 2000
const NAJEM = 1400
const ZNOVU = 200                 # poplatek za nove zapojeni
const PLNENI = 3000               # kolik vyplati pojistovna
const PORADI = ["byt", "el", "voda", "net", "rekl", "del", "dvoda", "poj"]
const BYTOVE = ["byt", "el", "voda", "net", "rekl"]
const DODAV = [["Energie Těsto", 90, 7], ["Zelený proud", 180, 4]]      # jmeno, pausal za tyden, Kc za kWh
const VODNE = [60, 0.2]           # pausal, Kc za litr
const TX = {
	"byt": ["Podnájem bytu 3+1", "Bytová správa Těsto", "1 400 Kč týdně", "Sídliště 1304, 5. patro, u Potravin.", ["Nájem 1 400 Kč se platí každých 7 dní.", "Při podpisu složíš kauci 2 000 Kč. Když odejdeš bez dluhů, vrátí se ti.", "Elektřinu a vodu si domluvíš sám, bez nich v bytě nic nejde.", "Kdo dluží 7 dní, o byt přijde."]],
	"el": ["Elektřina", "vyber si dodavatele", "podle spotřeby", "Světlo, lednice, televize a teplá voda.", ["Energie Těsto: 90 Kč týdně a 7 Kč za kWh.", "Zelený proud: 180 Kč týdně a 4 Kč za kWh.", "Lednice bere proud pořád, světlo jen když jsi doma.", "Kdo dluží 3 dny, toho odpojí."]],
	"voda": ["Voda", "Vodárna Těsto", "podle spotřeby", "Sprcha, kuchyň a ranní koupelna.", ["Stálý plat 60 Kč týdně a 20 Kč za 100 litrů.", "Jedna sprcha je asi 60 litrů.", "Kdo dluží 3 dny, tomu vodu zavřou."]],
	"net": ["Internet a televize", "Kabelovka Těsto", "150 Kč týdně", "Bez ní televize v bytě jen zrní.", ["150 Kč týdně za všechny programy.", "Výpověď kdykoliv."]],
	"rekl": ["Reklama na balkoně", "Reklamka Těsto", "+350 Kč týdně", "Vydělávej na tom, že bydlíš ve městě.", ["Na zábradlí balkonu bude viset plachta.", "Dostaneš 350 Kč týdně, odečtou se z vyúčtování.", "Platí, dokud v bytě bydlíš."]],
	"del": ["Elektřina v domku", "vyber si dodavatele", "podle spotřeby", "Domek je tvůj, nájem se neplatí.", ["Energie Těsto: 90 Kč týdně a 7 Kč za kWh.", "Zelený proud: 180 Kč týdně a 4 Kč za kWh.", "Bez proudu nesvítí světla, nejde lednice ani televize.", "Kdo dluží 3 dny, toho odpojí."]],
	"dvoda": ["Voda v domku", "Vodárna Těsto", "podle spotřeby", "Domek je tvůj, nájem se neplatí.", ["Stálý plat 60 Kč týdně a 20 Kč za 100 litrů.", "Jedna sprcha je asi 60 litrů.", "Kdo dluží 3 dny, tomu vodu zavřou."]],
	"poj": ["Pojištění auta", "Pojišťovna Volant", "120 Kč týdně", "Když auto rozbiješ, dostaneš peníze.", ["120 Kč týdně, byt k tomu mít nemusíš.", "Když auto po nehodě nejede nebo shoří, dostaneš 3 000 Kč.", "Vyplácí se nejvýš jednou za týden."]]}
var H = null
var mam = {}                      # klic -> {"od": den, "typ": dodavatel}
var dalsi = -1                    # den pristiho vyuctovani
var ucty = []                     # nezaplacene: [den, kc, popis]
var kwh = {"el": 0.0, "del": 0.0}
var litry = {"voda": 0.0, "dvoda": 0.0}
var inkaso = true
var odpojeno = false
var pojist_den = -99
var plachta : Variant = null
var min_ted = -1.0
var t = 0.0
var psal = -1                     # den posledni upominky
var ukazano = false
var rozbite = true
var vybrana = "byt"               # smlouva otevrena v telefonu
var jistota = ""                  # vypoved chce druhe tuknuti

func bydlim():
	return mam.has("byt")

func proud(k = "el"):
	return mam.has(k) and not odpojeno

func voda(k = "voda"):
	return mam.has(k) and not odpojeno

func dluh():
	var k = 0
	for u in ucty:
		k += u[1]
	return k

func den():
	return int(H.vlaky.den)

# ------------------------------------------------------------ PODPIS A VYPOVED
func proc_ne(k):
	# proc smlouvu nejde podepsat, "" = jde
	if k in ["el", "voda", "net", "rekl"] and not bydlim():
		return "Nejdřív podepiš podnájem bytu."
	if not ucty.is_empty():
		return "Nejdřív zaplať, co dlužíš."
	if k == "byt" and H.mesto.penize < KAUCE:
		return "Na kauci potřebuješ %d Kč." % KAUCE
	return ""

func podepis(k, typ = 0):
	var ne = proc_ne(k)
	if mam.has(k) or ne != "":
		if ne != "":
			H.zprava(ne, 4.0)
		return false
	if mam.is_empty():
		dalsi = den() + TYDEN
	mam[k] = {"od": den(), "typ": typ}
	if k == "byt":
		H.mesto.plat(-KAUCE)
		H.zprava("Klíče jsou tvoje! Byt je v 5. patře. Ještě si domluv elektřinu a vodu.", 6.0)
	else:
		H.zprava("Podepsáno: %s, %s." % [TX[k][0], DODAV[typ][0] if k in kwh else TX[k][1]], 4.0)
	H.zvuk3("cvak", H.mesto._kde())
	jistota = ""
	_vzhled()
	H.uloz()
	return true

func _dil(k):
	# pomerna cast tydne, za kterou se jeste neplatilo
	return clampf(float(den() - maxi(int(mam[k]["od"]), dalsi - TYDEN)) / TYDEN, 0.0, 1.0)

func polozka(k, dil):
	match k:
		"byt":
			return roundi(NAJEM * dil)
		"el", "del":
			var q = DODAV[int(mam[k]["typ"])]
			return roundi(q[1] * dil + q[2] * kwh[k])
		"voda", "dvoda":
			return roundi(VODNE[0] * dil + VODNE[1] * litry[k])
		"net":
			return roundi(150 * dil)
		"rekl":
			return -roundi(350 * dil)
		"poj":
			return roundi(120 * dil)
	return 0

func odhad():
	# kolik prijde pri pristim vyuctovani, podle dnesni spotreby
	var s = 0
	for k in mam:
		s += polozka(k, clampf(float(dalsi - maxi(int(mam[k]["od"]), dalsi - TYDEN)) / TYDEN, 0.0, 1.0))
	return s

func vypovez(k):
	if not mam.has(k):
		return
	if jistota != k:
		jistota = k
		return
	jistota = ""
	if not ucty.is_empty():
		H.zprava("Nejdřív zaplať, co dlužíš.", 4.0)
		return
	var L = BYTOVE.filter(func(x): return mam.has(x)) if k == "byt" else [k]
	var kc = 0
	for x in L:
		kc += polozka(x, _dil(x))
	var vr = KAUCE if k == "byt" else 0
	if H.mesto.penize + vr < kc:
		H.zprava("Na poslední vyúčtování chybí peníze (%d Kč)." % kc, 4.0)
		return
	for x in L:
		_pryc(x)
	H.mesto.plat(vr - kc)
	H.zprava("Smlouva skončila. Poslední vyúčtování %d Kč%s." % [kc, ", kauce %d Kč se vrátila" % KAUCE if vr > 0 else ""], 6.0)
	_vzhled()
	H.uloz()

func _pryc(x):
	mam.erase(x)
	if kwh.has(x):
		kwh[x] = 0.0
	elif litry.has(x):
		litry[x] = 0.0

# ------------------------------------------------------------ PLACENI
func _vyuctuj():
	var kc = 0
	var P = []
	for k in PORADI:
		if mam.has(k):
			var c = polozka(k, _dil(k))
			kc += c
			P.append("%s %d" % [TX[k][0].split(" ")[0].to_lower() + (" v domku" if k in ["del", "dvoda"] else ""), c])
	for k in kwh:
		kwh[k] = 0.0
	for k in litry:
		litry[k] = 0.0
	if kc <= 0:
		H.mesto.plat(-kc)
		H.tel.upozorni("Vyúčtování: dostáváš %d Kč (%s)." % [-kc, ", ".join(P)], 8.0)
		return
	ucty.append([den(), kc, ", ".join(P)])
	if inkaso and H.mesto.penize >= dluh():
		var s = dluh()
		_zaplat()
		H.tel.upozorni("Vyúčtování %d Kč zaplaceno z účtu (%s)." % [s, ", ".join(P)], 8.0)
	else:
		H.tel.upozorni("Přišlo vyúčtování %d Kč (%s). Zaplať ho v aplikaci Smlouvy." % [kc, ", ".join(P)], 9.0)

func _zaplat():
	H.mesto.plat(-dluh())
	ucty = []
	odpojeno = false

func zaplat():
	var s = dluh() + (ZNOVU if odpojeno else 0)
	if s == 0:
		return
	if H.mesto.penize < s:
		H.zprava("Na zaplacení chybí %d Kč." % (s - H.mesto.penize), 4.0)
		return
	if odpojeno:
		H.mesto.plat(-ZNOVU)
	_zaplat()
	H.zprava("Zaplaceno %d Kč, nic nedlužíš." % s, 4.0)
	_vzhled()
	H.uloz()

func prepni_inkaso():
	inkaso = not inkaso

func _dluhy():
	if ucty.is_empty() or psal == den():
		return
	psal = den()
	var st = den() - int(ucty[0][0])
	if inkaso and H.mesto.penize >= dluh() + (ZNOVU if odpojeno else 0):
		zaplat()
	elif st >= 7 and bydlim():
		for x in BYTOVE:
			if mam.has(x):
				_pryc(x)
		var zb = maxi(0, dluh() - KAUCE)          # kauce zaplati, na co staci
		var vr = maxi(0, KAUCE - dluh())
		ucty = [] if zb == 0 else [[den(), zb, "zbytek dluhu za byt"]]
		odpojeno = false
		H.mesto.plat(vr)
		H.tel.upozorni("Podnájem skončil, dluh byl moc starý. Zaplatila ho kauce%s." % (", zbývá doplatit %d Kč" % zb if zb > 0 else ""), 10.0)
		_vzhled()
	elif st >= 3 and not odpojeno and ["el", "voda", "del", "dvoda"].any(func(x): return mam.has(x)):
		odpojeno = true
		H.tel.upozorni("Kvůli dluhu %d Kč ti doma vypnuli elektřinu a vodu." % dluh(), 9.0)
	elif st >= 1:
		H.tel.upozorni("Upomínka: dlužíš %d Kč. Zaplať v aplikaci Smlouvy." % dluh(), 7.0)

# ------------------------------------------------------------ CO SE DEJE V BYTE
func v_byte():
	if H.pan == null or H.pan.u == null or H.v_aute != null or H.vlaky.jedu != null:
		return false
	var q = H.pan.moje()
	return H.pan.uvnitr(q) and H.pan.patro(q) == H.pan.BYT and q.x > 3.3

func v_domku():
	return H.v_aute == null and H.hrac.global_position.distance_to(H.kraj.DUM) < 14.0

func smim(k):
	# lednice, sprcha, televize a vlacky v byte; vraci true, kdyz to jde
	var ne = ""
	var E = "el" if v_byte() else "del"
	var V = "voda" if E == "el" else "dvoda"
	if k == "sprcha" and not voda(V):
		ne = "Neteče voda. " + ("Zaplať dluh v aplikaci Smlouvy." if odpojeno else "Podepiš smlouvu s vodárnou.")
	elif k != "sprcha" and not proud(E):
		ne = "Nejde proud. " + ("Zaplať dluh v aplikaci Smlouvy." if odpojeno else "Vyber si dodavatele elektřiny v aplikaci Smlouvy.")
	elif k == "gauc" and E == "el" and not mam.has("net"):
		ne = "Televize jen zrní. Chce to smlouvu s kabelovkou."
	if ne != "":
		H.zprava(ne, 5.0)
		return false
	if k == "sprcha":
		litry[V] += 60.0
		kwh[E] += 2.5 if proud(E) else 0.0
		if not proud(E):
			H.zprava("Brr, teče jen studená!", 3.0)
	elif k == "lednice":
		litry[V] += 5.0 if voda(V) else 0.0
		kwh[E] += 0.5
	elif k == "gauc":
		kwh[E] += 0.3
	return true

func rano():
	# probudil jsem se doma; kdo bydli ve meste, neutahal se dojizdenim
	var V = "voda" if v_byte() else "dvoda"
	if voda(V):
		litry[V] += 40.0
	if v_byte():
		H.stare.sila = maxf(H.stare.sila, 240.0)

func krok(d):
	t -= d
	if t > 0.0 or H.hrac == null:
		return
	t = 0.5
	var ted = den() * 1440.0 + H.vlaky.cas
	var ub = ted - min_ted if min_ted >= 0.0 else 0.0
	min_ted = ted
	if ub < 0.0 or ub > 3 * 1440.0:            # skok na jiny den, nic se neuctuje
		ub = 0.0
		dalsi = den() + TYDEN
	var doma = v_byte()
	if bydlim() and proud():
		kwh["el"] += ub / 60.0 * (0.04 + (0.25 if doma else 0.0))
	if proud("del"):
		kwh["del"] += ub / 60.0 * (0.04 + (0.25 if v_domku() else 0.0))
	if not ukazano and not bydlim() and H.mesto._kde().distance_to(H.pan.MISTO) < 26.0:
		ukazano = true
		H.tel.upozorni("V paneláku u Potravin je volný byt. Smlouvu najdeš u dveří v 5. patře nebo v aplikaci Smlouvy.", 8.0)
	# pojistka
	var a = H.vozy["auto"]
	var r = a.porucha or a.vyhorely or a.demolice
	if r and not rozbite and mam.has("poj") and H.v_aute == a and den() - pojist_den >= TYDEN:
		pojist_den = den()
		H.mesto.plat(PLNENI)
		H.tel.upozorni("Pojišťovna Volant ti za nehodu poslala %d Kč." % PLNENI, 8.0)
	rozbite = r
	if H.cesta >= 0:                           # na navsteve v jinem dni se neplati
		return
	if not mam.is_empty() and den() >= dalsi:
		_vyuctuj()
		dalsi = den() + TYDEN
		_vzhled()
	_dluhy()

func _vzhled():
	if H.pan == null or H.pan.u == null:
		return
	H.pan.cedulka.text = "MŮJ BYT" if bydlim() else "K PRONÁJMU"
	if plachta == null and mam.has("rekl"):
		plachta = Node3D.new()
		var m = MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = Vector3(3.0, 0.8, 0.03)
		m.material_override = StandardMaterial3D.new()
		m.material_override.albedo_color = Color(0.96, 0.76, 0.1)
		plachta.add_child(m)
		var l = Label3D.new()
		l.text = "RYS JEZDÍ S TĚSTEM"
		l.font_size = 64
		l.pixel_size = 0.0042
		l.outline_size = 0
		l.modulate = Color(0.1, 0.12, 0.16)
		l.position.z = 0.03
		plachta.add_child(l)
		H.pan.u.add_child(plachta)
		plachta.position = H.pan.PLACHTA
	if plachta != null:
		plachta.visible = mam.has("rekl")

func vchod():
	return H.pan.telo.global_transform * Vector3(0, 0.3, 9.5)

func domu():
	# od telefonu rovnou pred dum
	if H.v_aute != null or H.vlaky.jedu != null:
		H.zprava("Nejdřív vystup.", 3.0)
		return
	H.tel.zavri()
	H.hrac.global_position = vchod()
	H.zprava("Jsi před svým domem. Byt je v 5. patře.", 4.0)

# ------------------------------------------------------------ ULOZENI
func _zaklad():
	mam = {"del": {"od": den(), "typ": 0}, "dvoda": {"od": den(), "typ": 0}}
	dalsi = den() + TYDEN

func uloz():
	return {"mam": mam, "dalsi": dalsi, "ucty": ucty, "kwh": kwh, "litry": litry, "inkaso": inkaso, "odpojeno": odpojeno, "pojist": pojist_den, "ukazano": ukazano}

func nacti(s):
	mam = {}
	ucty = []
	if not s is Dictionary or not s.has("mam"):      # domek uz proud a vodu ma
		_zaklad()
	else:
		var m = s.get("mam", {})
		if m is Dictionary:
			for k in PORADI:
				if m.get(k) is Dictionary:
					mam[k] = {"od": int(m[k].get("od", 1)), "typ": clampi(int(m[k].get("typ", 0)), 0, 1)}
		dalsi = int(s.get("dalsi", -1))
		var u = s.get("ucty", [])
		if u is Array:
			for q in u:
				if q is Array and q.size() == 3:
					ucty.append([int(q[0]), int(q[1]), str(q[2])])
		for q in [["kwh", kwh], ["litry", litry]]:
			var z = s.get(q[0], {})
			for k in q[1]:
				q[1][k] = maxf(0.0, float(z.get(k, 0.0))) if z is Dictionary else 0.0
		inkaso = bool(s.get("inkaso", true))
		odpojeno = bool(s.get("odpojeno", false))
		pojist_den = int(s.get("pojist", -99))
		ukazano = bool(s.get("ukazano", false))
	min_ted = -1.0
	_vzhled()

func posun(o):
	# hrac zustal v jinem dni: vsechna data se posunou o stejny pocet dni
	for k in mam:
		mam[k]["od"] = int(mam[k]["od"]) + o
	for u in ucty:
		u[0] = int(u[0]) + o
	dalsi += o
	pojist_den += o
	min_ted = -1.0
