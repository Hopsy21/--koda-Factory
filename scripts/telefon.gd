extends Node
# TELEFON: hodiny, jizdni rady se zpozdenim, hlidani spoju, zpravy (sef, kamaradi), budik, svitilna
var H = null
var zpravy = []               # [od, text, den, cas]
var hlidam = []               # spoje, na ktere mam upozornit: {k: klic, zp: posledni zpozdeni, hot: uz upozornil}
var neprectene = 0
var budik = 180.0
var strana = "domu"
var rad_i = 0
var radky = []                # klice spoju v zobrazenych radcich
var svitilna: Variant = null
var t = 0.0
var sef = -1                  # den, pro ktery uz sef psal
var auto_d = ""
const MISTA = ["Hradějčín", "Hradějčín, sídliště", "Hradějčín, nádraží", "Hradějčín, náměstí", "Nádraží Kamenice", "Kamenice, nádraží", "Nádraží", "Těsto hl. n.", "Těsto město", "Bohumín nad Ještědem", "Nádraží Eko"]
const APKY = [["volat", "Telefon", Color(0.16, 0.62, 0.3)], ["zpravy", "Zprávy", Color(0.13, 0.5, 0.85)], ["sef", "Moje jízda", Color(0.78, 0.2, 0.16)], ["rady", "Jízdní řády", Color(0.12, 0.33, 0.68)],
	["prace", "Do práce", Color(0.1, 0.5, 0.45)], ["domov", "Domů", Color(0.85, 0.5, 0.1)], ["mapa", "Mapa", Color(0.35, 0.6, 0.2)], ["vozy", "Moje vozy", Color(0.42, 0.3, 0.7)],
	["sit", "Trolejka", Color(0.88, 0.16, 0.42)], ["foto", "Foťák", Color(0.3, 0.33, 0.38)], ["galerie", "Galerie", Color(0.95, 0.55, 0.12)], ["had", "Trolejhad", Color(0.15, 0.55, 0.3)],
	["budik", "Budík", Color(0.2, 0.2, 0.24)], ["penize", "Peněženka", Color(0.22, 0.36, 0.42)], ["pocasi", "Počasí", Color(0.25, 0.62, 0.85)], ["svit", "Svítilna", Color(0.55, 0.5, 0.12)], ["noviny", "Noviny", Color(0.62, 0.1, 0.16)],
	["smlouvy", "Smlouvy", Color(0.2, 0.42, 0.62)], ["kalendar", "Kalendář", Color(0.82, 0.22, 0.2)]]
const Hovory = preload("res://scripts/hovory.gd")
const Sit = preload("res://scripts/sit.gd")
const Obraz = preload("res://scripts/telefon_obraz.gd")
var obraz: Variant = null
var sit: Variant = null
var nov: Variant = null         # Testske noviny
var psani: Variant = null       # policko na psani zpravy, popisku a komentare
var tazeno = Vector2.ZERO
var pr_t = 1.0                 # animace otevreni aplikace
var pr_z = Rect2()
var chat_p = 0.0               # odrolovani konverzace
var mluvil = {}
var hovor: Variant = null     # {"kdo", "t", "rekl": co rika, "moje": co rikam, "ops": [[text, funkce]]}
var prichozi: Variant = null  # {"kdo", "t"} vyzvaneni
var s_kym = ""                # otevrena konverzace
var kontakty = []
var hlas_p: Variant = null
var volno_navic = []          # dny, kdy mi sef dal volno na pozadani
var zaloha_den = -1
var premie_od = 0             # kolik lidi jsem mel svezeno pri posledni premii
var volal_den = -1
var ceka_odp = []             # [za jak dlouho, kdo, text]

var dov = ""                  # domlouvam si dovolenou: "" nic, "proc" sef ceka na duvod, jinak uz zna duvod a chce pocet dni
var dobro = -1                # den volna, kdy jsem se dobrovolne prihlasil do prace

func volno(d):
	# jeden den z kazdych peti, pokazde jiny
	if int(d) == dobro:
		return false
	var w = int(d) / 5
	if int(d) in volno_navic:
		return true
	return d >= 2 and int(d) % 5 == (w * 3 + 2) % 5

const SX = 372.0               # telefon stoji vpravo, hra je za nim videt
const SY = 706.0
const DOK = ["volat", "zpravy", "mapa", "sef"]      # spodni lista plochy

func _misto_ikony(i):
	# stred ikony na plose
	var k = APKY[i][0]
	if k in DOK:
		return Vector2(60 + DOK.find(k) * 84, 596)
	var n = 0
	for j in range(i):
		n += int(not APKY[j][0] in DOK)
	return Vector2(60 + (n % 4) * 84, 256 + (n / 4) * 79)

func _tl(hud, nm, r, fn):
	# neviditelne tlacitko, vzhled kresli telefon_obraz.gd
	hud.tlac("telefon", nm, "", Vector2(1, 0.5), Vector2(-SX - 10, -SY * 0.5) + r.position, r.size, fn, Color(0, 0, 0, 0), 10)
	hud.tl[nm]["u"].add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	mista[nm] = r

func priprav(hud):
	hud.skupina("telefon")
	var g = hud.skup["telefon"]
	_tl(hud, "tf_plocha", Rect2(0, 0, SX, SY), null)      # doteky na telefonu nehybou pohledem
	obraz = Obraz.new()
	obraz.T = self
	obraz.anchor_left = 1.0
	obraz.anchor_right = 1.0
	obraz.anchor_top = 0.5
	obraz.anchor_bottom = 0.5
	obraz.offset_left = -SX - 10
	obraz.offset_right = -10
	obraz.offset_top = -SY * 0.5
	obraz.offset_bottom = SY * 0.5
	obraz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in range(APKY.size()):
		_tl(hud, "tf_%d" % i, Rect2(_misto_ikony(i) - Vector2(38, 32), Vector2(76, 79)), otevri.bind(APKY[i][0]))
	for i in range(10):
		_tl(hud, "tr_%d" % i, Rect2(16, 100 + i * 60, SX - 32, 60), radek.bind(i))
	_tl(hud, "tz_min", Rect2(16, 96, 58, 48), zast.bind(-1))
	_tl(hud, "tz_dal", Rect2(SX - 74, 96, 58, 48), zast.bind(1))
	_tl(hud, "tf_zpet", Rect2(20, SY - 62, 108, 48), zpet)
	_tl(hud, "tf_domu", Rect2(132, SY - 62, 108, 48), otevri.bind("domu"))
	_tl(hud, "tf_zavri", Rect2(244, SY - 62, 108, 48), zavri)
	_tl(hud, "th_konec", Rect2(SX * 0.5 - 60, SY - 116, 120, 56), zpet)
	_tl(hud, "th_ne", Rect2(40, SY - 196, 110, 110), odmitnout)
	_tl(hud, "th_ano", Rect2(SX - 150, SY - 196, 110, 110), prijmout)
	_tl(hud, "t_text", Rect2(18, SY - 114, SX - 88, 48), func(): psani.grab_focus())
	_tl(hud, "t_posli", Rect2(SX - 70, SY - 114, 52, 48), func(): _odesli(psani.text))
	g.add_child(obraz)
	sit = Sit.new()
	sit.T = self
	add_child(sit)
	nov = preload("res://scripts/noviny.gd").new()
	nov.T = self
	add_child(nov)
	psani = LineEdit.new()
	psani.anchor_left = 1.0
	psani.anchor_right = 1.0
	psani.anchor_top = 0.5
	psani.anchor_bottom = 0.5
	psani.offset_left = -SX - 10 + 32
	psani.offset_right = -10 - 78
	psani.offset_top = SY * 0.5 - 110
	psani.offset_bottom = SY * 0.5 - 70
	psani.max_length = 120
	psani.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for n in ["normal", "focus", "read_only"]:
		psani.add_theme_stylebox_override(n, StyleBoxEmpty.new())
	psani.add_theme_color_override("font_color", Color(0.09, 0.1, 0.12))
	psani.add_theme_color_override("font_placeholder_color", Color(0.55, 0.57, 0.62))
	psani.add_theme_color_override("caret_color", Color(0.05, 0.42, 0.95))
	psani.add_theme_font_size_override("font_size", 14)
	psani.text_submitted.connect(_odesli)
	g.add_child(psani)
	g.visible = false
	hl_r = hud.hlaska.offset_right

var mista = {}               # jmeno tlacitka -> obdelnik uvnitr telefonu
var R = []                   # co se kresli v radcich: {a, b, c, av, ...}
var popisek = ""
var hl_r = 0.0

func ukaz():
	H.hud.pust_vse()
	sit.zaloz()
	H.hud.skup["telefon"].visible = true
	var g = H.hud.skup["telefon"]        # vytahnu ho z kapsy
	g.position.y = 640.0
	create_tween().tween_property(g, "position:y", 0.0, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	H.hud.hlaska.offset_right = 170.0      # hlasky se vejdou vedle telefonu
	if H.v_aute != null and absf(H.v_aute.rychlost()) > 3.0:
		H.zprava("Telefon za jízdy? Radši nejdřív zastav.", 3.0)
	otevri("vola" if prichozi != null else "domu")

func zpet():
	if strana == "domu" or strana == "vola":
		zavri()
		return
	if strana == "hovor":
		zaves()
	otevri({"chat": "zpravy", "kom": "sit", "popis": "galerie", "fotka": "galerie", "clanek": "noviny", "smlouva": "smlouvy"}.get(strana, "domu"))

func zavri():
	if hovor != null:
		zaves()
	H.hud.pust_vse()
	psani.release_focus()
	sit.hledacek(false)
	H.hud.skup["telefon"].visible = false
	H.hud.hlaska.offset_right = hl_r
	H.uloz()

func otevri(k):
	if k == "mapa":
		zavri()
		H.hud.mapa_ukaz()
		return
	if k == "svit":
		sviti(svitilna == null or not svitilna.visible)
		_kresli()
		return
	if k == "lide":
		k = "volat"
	if k == "chat":
		neprectene = 0
	if k != "hovor" and hovor != null:
		zaves()
	if k == "noviny" and strana != "clanek":
		nov.otevri()
	elif k == "clanek":
		nov.posun2 = nov.posun
		nov.posun = 0.0
	elif k == "noviny":
		nov.posun = nov.posun2
	if strana == "domu" and k != "domu":     # aplikace se rozbali ze sve ikony
		for i in range(APKY.size()):
			if APKY[i][0] == k:
				pr_z = Rect2(_misto_ikony(i) - Vector2(30, 30), Vector2(60, 60))
				pr_t = 0.0
	if k == "kalendar" and strana != "kalendar":
		kal_den = int(H.vlaky.den)
		kal_str = (kal_den - 1) / 35
		kal_jist = false
	strana = k
	psani.text = ""
	psani.release_focus()
	psani.visible = k in ["chat", "kom", "popis"]
	psani.placeholder_text = {"chat": "Napiš zprávu", "kom": "Přidej komentář", "popis": "Napiš popisek"}.get(k, "")
	sit.hledacek(k == "foto")
	if k == "sit":
		sit.nove = 0
	elif k == "had":
		sit.hraje = false
	chat_p = 0.0
	_kresli()

func smlouva(k):
	H.sml.vybrana = k
	H.sml.jistota = ""
	otevri("smlouva")

var kal_den = 1                # vybrany den v kalendari
var kal_str = 0
var kal_jist = false

func kal_vyber(d):
	kal_den = d
	kal_jist = false

func kal_list(o):
	kal_str = clampi(kal_str + o, 0, 27)
	kal_jist = false

func kal_jdi():
	if H.v_aute != null and absf(H.v_aute.rychlost()) > 1.0:
		H.zprava("Nejdřív zastav.", 3.0)
	elif kal_den == H.cesta:
		H.cesta_zpet()
	elif kal_den != int(H.vlaky.den):
		H.cesta_na(kal_den)

func kal_zustan():
	if not kal_jist:
		kal_jist = true
		return
	kal_jist = false
	H.cesta_zustat()

func posun_dny(d):
	# po trvalem prechodu do jineho dne nesmi zustat zaznamy z budoucnosti
	sef = mini(sef, d)
	volal_den = mini(volal_den, d)
	zaloha_den = mini(zaloha_den, d)
	nov.cteno = mini(nov.cteno, d)
	nov.ohlas = mini(nov.ohlas, d)

func dotek(_p):
	tazeno = Vector2.ZERO

func tah(d, b):
	tazeno += d
	if tazeno.length() > 12.0:
		b["je"] = false
	if strana in ["sit", "galerie"]:
		sit.posun = clampf(sit.posun - d.y, 0.0, sit.konec)
	elif strana in ["noviny", "clanek"]:
		nov.posun = clampf(nov.posun - d.y, 0.0, nov.konec)
	elif strana in ["chat", "kom"]:
		chat_p = clampf(chat_p + d.y, 0.0, obraz.chat_max)
	elif strana == "foto":
		sit.fov = clampf(sit.fov + d.y * 0.18, 18.0, 78.0)
	elif strana == "had" and tazeno.length() > 22.0:
		sit.otoc(tazeno)
		tazeno = Vector2(13, 0) if absf(tazeno.x) > absf(tazeno.y) else Vector2(0, 13)

func pusten(nm, p):
	if tazeno.length() > 12.0:
		if tazeno.x > 90.0 and absf(tazeno.y) < 60.0 and strana != "had":      # prejeti doprava = zpet
			zpet()
		return
	if nm != "tf_plocha":
		if H.hud.tl[nm]["fn"] != null:
			H.hud.tl[nm]["fn"].call()
		return
	var q = obraz.get_global_transform().affine_inverse() * p
	for x in obraz.mista_tuk.duplicate():
		if x[0].has_point(q):
			x[1].call()
			_kresli()
			return

func _bez(s):
	# mala pismena bez hacku a carek
	s = s.to_lower()
	var a = "áčďéěíňóřšťúůýž"
	for i in range(a.length()):
		s = s.replace(a[i], "acdeeinorstuuyz"[i])
	return s

func _odesli(s):
	s = s.strip_edges()
	if s == "" :
		return
	psani.text = ""
	if strana == "chat":
		_posli(s_kym, s, "?" + s)
	elif strana == "kom":
		sit.komentuj(sit.post, s)
	elif strana == "popis":
		sit.vloz(sit.post, s)
		otevri("sit")
	_kresli()

const SLOVA_SEF = [["dobrovoln", "dobro"], ["volno", "volno"], ["dovolen", "dovolena"], ["nemoc", "nemoc"], ["spatne", "nemoc"], ["neprij", "nemoc"], ["rozbi", "servis"], ["porouch", "servis"], ["poruch", "servis"], ["oprav", "servis"], ["odtah", "servis"], ["zaloh", "zaloha"], ["pujc", "zaloha"], ["premi", "premie"], ["odmen", "premie"], ["penize", "premie"], ["prachy", "premie"], ["noveho", "novinky"], ["novink", "novinky"], ["objizd", "novinky"], ["zavren", "novinky"], ["linku", "jizda"], ["jizd", "jizda"], ["jak se", "jak"], ["jak je", "jak"], ["co delas", "jak"]]
const SLOVA_DIS = [["vlak", "vlaky"], ["zpozd", "vlaky"], ["silnic", "silnice"], ["objizd", "silnice"], ["zavren", "silnice"], ["domu", "domu"], ["hradejcin", "domu"], ["nahradni", "nb"], ["nb", "nb"]]
const SLOVA_KAM = [["kde", "kde"], ["prijed", "prijed"], ["prijd", "prijed"], ["sejdem", "prijed"], ["kafe", "prijed"], ["benzin", "prijed"], ["odpocivad", "prijed"], ["vtip", "7"], ["jak se", "0"], ["jak je", "0"], ["vozovn", "1"], ["vuz", "2"], ["a1", "3"], ["pocasi", "13"], ["rodin", "12"], ["po smene", "8"], ["barack", "9"]]

func _pochop(kdo, s):
	# z vlastnich slov hrace pozna, co chce
	var b = _bez(s)
	if kdo == "ŠÉF" and dov != "":
		# sef se na neco ptal, odpoved muze byt vlastnimi slovy
		for q in [["nic", "d_nic"], ["nemoc", "d_nemoc"], ["spatne", "d_nemoc"], ["det", "d_deti"], ["dit", "d_deti"], ["syn", "d_deti"], ["dcer", "d_deti"], ["oprav", "d_oprava"], ["trolejbus", "d_oprava"]] if dov == "proc" else [["nic", "d_nic"], ["jed", "dni1"], ["1", "dni1"], ["dva", "dni2"], ["2", "dni2"], ["tri", "dni3"], ["3", "dni3"]]:
			if b.contains(q[0]):
				return q[1]
	for q in {"ŠÉF": SLOVA_SEF, "DISPEČINK": SLOVA_DIS}.get(kdo, SLOVA_KAM):
		if b.contains(q[0]):
			return q[1]
	if b.contains("ahoj") or b.contains("cau") or b.contains("dobry") or b.contains("nazdar"):
		return "ahoj"
	if b.contains("dik") or b.contains("dekuj"):
		return "diky"
	return "nevim"

func zast(d):
	rad_i = posmod(rad_i + d, MISTA.size())
	_kresli()

func sviti(a):
	if svitilna == null:
		svitilna = SpotLight3D.new()
		svitilna.spot_range = 26.0
		svitilna.spot_angle = 32.0
		svitilna.light_energy = 5.0
		H.hrac.kam.add_child(svitilna)
	svitilna.visible = a

# ------------------------------------------------------------ SPOJE
func odjezdy(jm, n = 7):
	# [klic, za jak dlouho, cas podle radu, zpozdeni, popis]
	var W = H.vlaky
	var R = []
	for i in range(W.stanice.size()):
		if W.stanice[i]["jm"] == jm:
			for v in W.vlaky:
				for j in range(v["zast"].size() - 1):
					var z = v["zast"][j]
					if z["st"] != i:
						continue
					var zp = float(W.zpozdeni(v))
					var o = fposmod(v["off"] + z["dep"] - W.cas, v["cyk"])
					if v["cyk"] - o < zp:              # mel uz odjet, ale ma zpozdeni
						o -= v["cyk"]
					for k in range(3):
						var x = o + k * v["cyk"]
						if x < 1435.0:
							R.append(["v|%s|%s|%d|%d" % [jm, v["cislo"], j, int(round(fposmod(W.cas + x, 1440.0)))], x, W.cas_text(W.cas + x + 0.01), zp if k == 0 and x < v["cyk"] * 0.5 else 0.0, "%s  %s  kol. %d" % [v["cislo"], W.smer_jm(v, i, z), W.kolej(v, z)] if H.zel == null or not H.zel.zavreno_za(v, i) else "%s  VÝLUKA, jede bus NB" % v["cislo"]])
	for ln in W.spoje:
		for q in W.odjezdy_linky(ln, jm):
			var x = fposmod(q[0] + q[1] - W.cas, 1440.0) - q[1]
			R.append(["b|%s|%d|%d" % [jm, ln, int(round(q[2]))], x, W.cas_text(q[0] + 0.01), q[1], "Bus %s  %s" % [W.cis(ln), W.spoje[ln]["dest"].capitalize() if ln == 94 or not jm.begins_with("Hrad") else ("Nádraží, Vozovna" if ln == 91 else "Těsto, aut. nádraží")]])
	R.sort_custom(func(a, b): return a[1] + a[3] < b[1] + b[3])
	return R.slice(0, n)

func najdi(k) -> Variant:
	# aktualni udaje o hlidanem spoji
	var c = k.split("|")
	for q in odjezdy(c[1], 40):
		if q[0] == k:
			return q
	return null

func hlidej(k, a = true):
	hlidam = hlidam.filter(func(x): return x["k"] != k)
	if a:
		hlidam.append({"k": k, "zp": 0.0, "hot": false})

func je_hlidan(k):
	return hlidam.any(func(x): return x["k"] == k)

func radek(i):
	if strana == "sef":
		H.sef.klik(i)
	elif strana == "zpravy" or strana == "chat" or strana == "volat" or strana == "hovor":
		if i < kontakty.size() and kontakty[i] != null:
			kontakty[i].call()
	elif strana == "budik":
		budik = [150.0, 180.0, 210.0, 240.0, 300.0, 420.0, 540.0][i]
		H.zvuk3("cvak", H.mesto._kde())
	elif i < radky.size() and radky[i] != "" and strana in ["rady", "prace", "domov"]:
		var a = not je_hlidan(radky[i])
		hlidej(radky[i], a)
		H.zvuk3("cvak", H.mesto._kde())
	_kresli()

func _cesta(L):
	# dalsi spojeni z danych mist: [misto, filtr v popisu, kolik]
	var R = []
	for q in L:
		var n = 0
		for x in odjezdy(q[0], 30):
			if n < q[2] and q[1].any(func(s): return x[4].contains(s)):
				R.append([x, q[0]])
				n += 1
	return R

const DNY = ["neděle", "pondělí", "úterý", "středa", "čtvrtek", "pátek", "sobota"]
func den_jm(d):
	return DNY[int(d) % 7]

func _radek(a, b = "", c = "", av = "", fn: Variant = null, klic = ""):
	R.append({"a": a, "b": b, "c": c, "av": av})
	kontakty.append(fn)
	radky.append(klic)

func _spoj(x, odkud = ""):
	# radek jizdniho radu: cas, linka, smer, kolej, za jak dlouho
	var c = x[4].split("  ")
	_radek(c[1] if c.size() > 1 else x[4], ("%s · " % odkud if odkud != "" else "") + ("%s · " % c[2] if c.size() > 2 else "") + "za " + _doba(x[1] + x[3]), x[2], "", null, x[0])
	R[-1]["linka"] = c[0]
	var dp = H.nater.dopravce_c(c[0])
	if dp != "":
		R[-1]["b"] = R[-1]["b"].replace("kol. ", "k. ") + " · " + dp
	R[-1]["zp"] = int(x[3])

func _doba(m):
	m = int(maxf(0.0, m))
	return "%d min" % m if m < 60 else "%d h %d min" % [m / 60, m % 60]

func _kresli():
	var hud = H.hud
	var W = H.vlaky
	for i in range(APKY.size()):
		hud.videt("tf_%d" % i, strana == "domu")
	hud.videt("tz_min", strana == "rady")
	hud.videt("tz_dal", strana == "rady")
	hud.videt("th_konec", strana == "hovor")
	hud.videt("th_ano", strana == "vola")
	hud.videt("th_ne", strana == "vola")
	kontakty = []
	radky = []
	R = []
	popisek = ""
	var y = 100.0
	var v = 60.0
	if strana == "rady":
		y = 156.0
		for x in odjezdy(MISTA[rad_i]):
			_spoj(x)
	elif strana == "prace" or strana == "domov":
		popisek = "Vlakem do Kamenice a dál linkou 94, nebo rovnou linkou 90." if strana == "prace" else "Linkou 90 z autobusového nádraží, nebo vlakem z hlavního."
		if strana == "domov" and H.sml.bydlim():
			popisek = "Byt máš ve městě: Sídliště 1304 u Potravin. Do domku linkou 90 nebo vlakem."
		y = 142.0
		for x in _cesta([["Hradějčín", ["Kamenice", "Těsto"], 3], ["Kamenice, nádraží", ["Bus 94"], 2], ["Hradějčín, sídliště", ["Bus 90"], 2]] if strana == "prace" else [["Nádraží", ["Bus 90"], 2], ["Těsto hl. n.", ["Hradějčín", "Bohumín", "Eko", "město"], 4]]):
			_spoj(x[0], x[1].replace("Nádraží Kamenice", "Kamenice"))
	elif strana == "zpravy":
		if H.uzav.nabidka() >= 0:
			_radek("Nastavit zastávky", "podle objížďky od šéfa", "", "!", H.uzav.prijmi)
		var uz = []
		for i in range(zpravy.size() - 1, -1, -1):
			var kdo = zpravy[i][0] if zpravy[i][0] != "JÁ" else (zpravy[i][4] if zpravy[i].size() > 4 else "ŠÉF")
			if not kdo in uz and R.size() < 8:
				uz.append(kdo)
				_radek(jm_hezky(kdo), ("Ty: " if zpravy[i][0] == "JÁ" else "") + zpravy[i][1].replace("\n", " "), W.cas_text(zpravy[i][3]), kdo, _chat.bind(kdo))
		if R.is_empty():
			popisek = "Zatím žádné zprávy."
	elif strana == "chat":
		v = 38.0
		for q in _co_psat(s_kym):
			_radek(q[0], "", "", "", _posli.bind(s_kym, q[0], q[1]))
		_radek("", "", "", "", volej.bind(s_kym))
		y = SY - 120.0 - (R.size() - 1) * v
	elif strana == "volat":
		v = 54.0
		for n in ["ŠÉF", "DISPEČINK"] + _kam_lide():
			if R.size() < 10:
				_radek(jm_hezky(n), {"ŠÉF": "Dopravní podnik Těsto", "DISPEČINK": "vlaky, silnice, spoje"}.get(n, "") if n in ["ŠÉF", "DISPEČINK"] else _co_dela(n), "", n, volej.bind(n))
	elif strana == "hovor" and hovor != null:
		v = 39.0
		for q in hovor["ops"]:
			_radek(q[0], "", "", "", q[1])
		y = SY - 122.0 - R.size() * v
	elif strana == "sef":
		popisek = "Nastav si jízdu a pošli ji šéfovi. Zpátky ti přijde jízdní řád v PDF."
		y = 142.0
		v = 54.0
		for x in H.sef.radky():
			var c = x.split(":  ")
			_radek(c[0].capitalize() if false else c[0].substr(0, 1) + c[0].substr(1).to_lower(), "", c[1] if c.size() > 1 else "")
	elif strana == "budik":
		popisek = "Budík platí, když jdeš doma spát."
		y = 126.0
		v = 62.0
		for b in [150.0, 180.0, 210.0, 240.0, 300.0, 420.0, 540.0]:
			_radek(W.cas_text(b), "na směnu" if b <= 240.0 else ("později" if b < 500.0 else "v den volna"))
			R[-1]["zap"] = b == budik
	elif strana == "penize":
		y = 300.0
		_radek("Výplata 25 000 Kč denně", H.vyp.stav(), "", "kc")
		_radek("Poslední výplata", H.vyp.posl if H.vyp.posl != "" else "zatím žádná", "", "kc")
		_radek("Jízdenka na vlak", "platí se při nástupu", "40 Kč", "vlak")
		_radek("Lístek na linky 90, 94, A1 a NB", "zaměstnanecký", "zdarma", "bus")
		_radek("Záloha od šéfa", "strhne se za dva dny" if zaloha_den >= 0 else "žádná", "-500 Kč" if zaloha_den >= 0 else "", "kc")
	elif strana == "vozy":
		v = 74.0
		for m in H.vozy:
			var a = H.vozy[m]
			if R.size() < 7:
				_radek(a.T["jm"], _u_ceho(a.global_position), "%d m" % int(a.global_position.distance_to(H.mesto._kde())), "auto" if a.druh == "auto" else "bus")
				R[-1]["stav"] = 0.0 if a.porucha or a.vyhorely else a.stav_dilu("motor")
				R[-1]["evc"] = "" if a.druh == "auto" else str(a.evc)
	hud.videt("t_text", psani.visible)
	hud.videt("t_posli", psani.visible)
	for i in range(10):
		var r = Rect2(16, y + i * v, SX - 32, v)
		if strana == "chat" and i == R.size() - 1:
			r = Rect2(SX - 72, 42, 56, 50)         # sluchatko v hlavicce
		mista["tr_%d" % i] = r
		var u = hud.tl["tr_%d" % i]["u"]
		u.offset_left = -SX - 10 + r.position.x
		u.offset_right = u.offset_left + r.size.x
		u.offset_top = -SY * 0.5 + r.position.y
		u.offset_bottom = u.offset_top + r.size.y
		hud.videt("tr_%d" % i, i < R.size())
	obraz.dole = y - 4.0
	obraz.queue_redraw()

func jm_hezky(kdo):
	return {"ŠÉF": "Šéf", "DISPEČINK": "Dispečink", "JÁ": "Já"}.get(kdo, kdo)

func teplota():
	return int(round([12.0, 25.0, 9.0, -4.0, 18.0][clampi(H.sez.ted, 0, 4)] - 4.0 * cos((H.vlaky.cas - 180.0) / 1440.0 * TAU)))

func _popis(x):
	return "%s%s   %s\nza %d min" % [x[2], "  +%d" % int(x[3]) if x[3] >= 2.0 else "", x[4], int(maxf(0.0, x[1] + x[3]))]

func _nejblizsi():
	var m : Variant = null
	for w in hlidam:
		var q : Variant = najdi(w["k"])
		if q != null and (m == null or q[1] < m[1]):
			m = [w["k"].split("|")[1], q[1], q]
	return "" if m == null else "HLÍDÁM  " + _popis(m[2]).replace("\nza", "\n%s, za" % m[0])

# ------------------------------------------------------------ ZPRAVY
func _chat(kdo):
	s_kym = kdo
	otevri("chat")

func vlakno(kdo):
	return zpravy.filter(func(q): return q[0] == kdo or q[0] == "JÁ" and (q[4] if q.size() > 4 else "ŠÉF") == kdo)

func na_volnu():
	return volno(H.vlaky.den) and H.vlaky.cas < 1200.0

func _sef_volby():
	if dov != "":
		return Hovory.HRAC_DOV if dov == "proc" else Hovory.HRAC_DNI
	return Hovory.HRAC_SEF + ([Hovory.DOBRO] if na_volnu() else [])

func _dovolena(n):
	# n dni od dneska, vecer uz od zitrka; co mam volne podle rozpisu, to se preskoci
	var W = H.vlaky
	var d = int(W.den) + (0 if dov == "nemoc" and W.cas < 1200.0 and not volno(W.den) and not H.vyp.pracoval() else 1)
	var L = []
	while L.size() < n:
		if not volno(d):
			volno_navic.append(d)
			H.vyp.duvod[d] = dov
			L.append(d)
		d += 1
	sef = maxi(sef, int(W.den) + 1 if L[0] <= int(W.den) + 1 else sef)
	var k = "dov_" + dov
	dov = ""
	var kdy = ", ".join(L.map(func(x): return "dnes" if x == int(W.den) else ("zítra" if x == int(W.den) + 1 else "den %d" % x)))
	return [k, "%s Volno: %s. Za každý den strhnu %s." % [Hovory.SEF[k], kdy, H.vyp.kc(H.vyp.VOLNO)]]

func _co_psat(kdo):
	if kdo == "ŠÉF":
		return _sef_volby() if dov != "" else [["Co je dnes nového?", "novinky"], ["Chci dovolenou.", "dovolena"], ["Můžu mít zítra volno?", "volno"], ["Rozbil se mi vůz.", "servis"] if not na_volnu() else Hovory.DOBRO]
	if kdo == "DISPEČINK":
		return Hovory.HRAC_DIS.slice(0, 3)
	return [["Kde jsi?", "kde"], ["Přijeď na odpočívadlo!", "prijed"]] if kdo in _kam_lide() else []

func _posli(kdo, s, co):
	# odepise za par vterin
	if ceka_odp.any(func(q): return q[1] == kdo):
		return
	zpravy.append(["JÁ", s, H.vlaky.den, H.vlaky.cas, kdo])
	ceka_odp.append([randf_range(2.0, 4.0), kdo, co])
	H.zvuk3("cvak", H.mesto._kde())

func _odpoved(kdo, co):
	if co.begins_with("?"):
		co = _pochop(kdo, co)
	if co == "ahoj":
		return "Ahoj! Co potřebuješ?" if kdo != "DISPEČINK" else "Dobrý den, tady dispečink."
	if co == "diky":
		return "Není zač!"
	if co == "nevim":
		return {"ŠÉF": "Tomuhle nerozumím. Chceš dovolenou, volno, zálohu, prémii, opravu vozu, nebo domluvit jízdu?", "DISPEČINK": "Umím poradit s vlaky, silnicemi, cestou domů a náhradní dopravou."}.get(kdo, ["Hm, to mě nenapadlo.", "Haha, jasně!", "To mi pak povíš osobně.", "Fakt? Tak to jo!", "Teď nestíhám, ale zní to dobře."].pick_random())
	if co.is_valid_int():
		return H.kam.P.rod(H.kam.P.TEMATA[int(co)][1].pick_random(), kdo)
	if kdo == "ŠÉF":
		var r = _sef(co)
		return r[1]
	if kdo == "DISPEČINK":
		return _dis(co)
	return _kde_jsem(kdo) if co == "kde" else H.kam.zavolej(kdo)

# ------------------------------------------------------------ HOVORY
func volej(kdo):
	hovor = {"kdo": kdo, "t": 0.0, "rekl": "vytáčím…", "moje": "", "ops": [], "zvedne": 2.2}
	strana = "hovor"
	_kresli()

func zaves():
	hovor = null
	dov = ""
	if hlas_p != null:
		hlas_p.stop()

func prijmout():
	if prichozi == null:
		return
	var kdo = prichozi["kdo"]
	prichozi = null
	hovor = {"kdo": kdo, "t": 0.0, "rekl": "", "moje": "", "ops": [["Jasně, vezmu to.", _nabidka.bind(true)], ["Dneska nemůžu.", _nabidka.bind(false)]], "zvedne": 0.0}
	strana = "hovor"
	_rekni("nabidka")
	_kresli()

func odmitnout():
	if prichozi != null:
		prichozi = null
		zpravy.append(["ŠÉF", "Volal jsem ti kvůli jízdě navíc. Nevadí, už někoho mám.", H.vlaky.den, H.vlaky.cas])
		neprectene += 1
	otevri("domu")

func _nabidka(a):
	if a:
		hovor["moje"] = "Jasně, vezmu to."
		H.sef.i_l = randi() % 5
		H.sef.zac = ceil((H.vlaky.cas + 25.0) / 5.0) * 5.0
		H.sef.kol = 1
		H.sef.sestav()
		H.mesto.plat(200)
		_rekni("nab_ano")
		zpravy.append(["ŠÉF", "Linka %s, výjezd v %s ze zastávky %s. Řád najdeš v aplikaci Moje jízda." % [H.sef.rad["l"], H.vlaky.cas_text(H.sef.rad["T"][0][0][1]), H.sef.rad["T"][0][0][0]], H.vlaky.den, H.vlaky.cas])
		neprectene += 1
	else:
		hovor["moje"] = "Dneska nemůžu."
		_rekni("nab_ne")
	hovor["ops"] = []
	hovor["konec"] = 5.0
	_kresli()

func _rekni(k, s = ""):
	# text do obrazovky hovoru a k nemu hlas, pokud je namluveny
	hovor["rekl"] = s if s != "" else Hovory.SEF[k]
	var c = "res://sounds/hlaseni/sf_" + k + ".wav"
	if hlas_p == null:
		hlas_p = AudioStreamPlayer.new()
		add_child(hlas_p)
	hlas_p.stop()
	if k != "" and ResourceLoader.exists(c):
		hlas_p.stream = load(c)
		hlas_p.play()

func _zvedl():
	var kdo = hovor["kdo"]
	if kdo == "ŠÉF":
		if H.vlaky.cas < 300.0 or H.vlaky.cas > 1350.0:
			hovor["rekl"] = "Volaný účastník spí. Zkus to ráno."
			hovor["konec"] = 4.0
			return
		_rekni(["halo", "halo2"].pick_random())
	elif kdo == "DISPEČINK":
		_rekni("", "Dispečink, dobrý den. S čím pomůžu?")
	else:
		var n: Variant = _ridi(kdo)
		_rekni("", "Ahoj! Zrovna řídím, %s. Mluv rychle!" % _kde_je(n) if n != null and not H.kam.lide.has(kdo) else "Ahoj! Co je nového?")
	_nabidni()

func _nabidni():
	var kdo = hovor["kdo"]
	var L = []
	if kdo == "ŠÉF":
		for q in _sef_volby():
			L.append([q[0], _rekl_jsem.bind(q[0], q[1])])
	elif kdo == "DISPEČINK":
		for q in Hovory.HRAC_DIS:
			L.append([q[0], _rekl_jsem.bind(q[0], q[1])])
	else:
		L = [["Přijeď za mnou na odpočívadlo!", _rekl_jsem.bind("Přijeď za mnou na odpočívadlo!", "prijed")], ["Kde zrovna jsi?", _rekl_jsem.bind("Kde zrovna jsi?", "kde")]]
		var P = H.kam.P
		for i in range(4):
			var q = P.TEMATA[(int(H.vlaky.den) * 3 + int(H.vlaky.cas / 20.0) + i * 5 + kdo.length()) % P.TEMATA.size()]
			L.append([q[0], _tema.bind(kdo, q)])
	hovor["ops"] = L

func _tema(kdo, q):
	hovor["moje"] = q[0]
	_rekni("", H.kam.P.rod(q[1].pick_random(), kdo))
	_nabidni()

func _rekl_jsem(s, co):
	hovor["moje"] = s
	var kdo = hovor["kdo"]
	if kdo == "ŠÉF":
		var r = _sef(co)
		_rekni(r[0], r[1])
		if co == "jizda":
			hovor["ops"] = [["Vyplnit jízdu", otevri.bind("sef")]]
			return
	else:
		_rekni("", _odpoved(kdo, co))
	_nabidni()

func _sef(co):
	# vyridi prosbu a vrati [klic hlasu, text]
	var W = H.vlaky
	var k = ""
	if not co.begins_with("d_") and not co.begins_with("dni"):
		dov = ""
	match co:
		"dovolena":
			if volno_navic.any(func(d): return d > W.den):
				k = "dov_uz"
			else:
				dov = "proc"
				k = "dov_proc"
		"d_nemoc", "d_deti", "d_oprava":
			dov = co.substr(2)
			k = "dov_dni"
		"d_nic":
			dov = ""
			k = "dov_nic"
		"dni1", "dni2", "dni3":
			if dov == "" or dov == "proc":
				dov = "proc"
				k = "dov_proc"
			else:
				return _dovolena(int(co.right(1)))
		"dobro":
			if na_volnu():
				dobro = int(W.den)
				k = "dobro_ano"
			else:
				return ["", "Dneska máš normální směnu. Stačí přijít."]
		"novinky":
			return ["", _novinky()]
		"volno":
			if volno(W.den + 1):
				k = "volno_uz"
			elif volno_navic.any(func(d): return W.den + 1 - d < 5):
				k = "volno_ne"
			else:
				volno_navic.append(int(W.den) + 1)
				sef = int(W.den) + 1
				k = "volno_ano"
		"nemoc":
			if volno(W.den) or W.cas >= 1200.0:
				k = "dnes_uz"
			elif volno_navic.any(func(d): return W.den - d < 5):
				k = "volno_ne"
			else:
				volno_navic.append(int(W.den))
				k = "dnes_ano"
		"zaloha":
			if zaloha_den >= 0:
				k = "zaloha_ne"
			else:
				zaloha_den = int(W.den)
				H.mesto.plat(500)
				k = "zaloha_ano"
		"premie":
			if H.preveze - premie_od >= 40:
				premie_od = H.preveze
				H.mesto.plat(300)
				k = "premie_ano"
			else:
				k = "premie_ne"
		"servis":
			var v = _rozbity()
			if v == null:
				k = "servis_ok"
			elif H.mesto.penize < 300:
				k = "servis_ne"
			else:
				H.mesto.plat(-300)
				k = "servis_ano"
				H.domu(v, false)
				H.vozy[v].oprav_vse()
		"jak":
			k = "jak%d" % (1 + randi() % 3)
		_:
			k = co
	return [k, Hovory.SEF[k]]

func _rozbity():
	# nejhorsi muj vuz; null, kdyz jsou v poradku
	var nej: Variant = null
	var m = 0.8
	for t_ in H.vozy:
		var v = H.vozy[t_]
		var s = minf(v.hotovost(), 1.0)
		for id in v.dily:
			if v.dily[id]["je"]:
				s = minf(s, 0.4 + v.stav_dilu(id) * 0.6)
		if v.porucha or v.vyhorely or v.prevraceny:
			s = 0.0
		if s < m:
			m = s
			nej = t_
	return nej

func _novinky():
	var L = []
	var W = H.vlaky
	if H.uzav.ted >= 0:
		L.append("%s je rozkopaná, jezdi objížďkou." % H.uzav.U[H.uzav.ted][0])
	if H.sez.namrzlo():
		L.append("Namrzly troleje, tvojí 25 to ale nevadí.")
	elif H.sez.vyluka():
		L.append("Opravuje se trolej, místo trolejbusů jezdí autobusy.")
	if W.nb_jede():
		L.append("Na trati je nehoda, jede náhradní bus NB.")
	if volno(W.den + 1):
		L.append("A zítra máš volno.")
	return " ".join(L) if not L.is_empty() else "Všechno jede jako po másle. Silnice volné, troleje v pořádku."

func _dis(co):
	var W = H.vlaky
	if co == "vlaky":
		var L = W.vlaky.filter(func(v): return W.zpozdeni(v) >= 3 or v["stav"] != "")
		return "Všechny vlaky jedou včas." if L.is_empty() else "Zpoždění mají: " + ", ".join(L.map(func(v): return "%s %s" % [v["cislo"], "stojí po nehodě" if v["stav"] != "" else "+%d min" % W.zpozdeni(v)])) + "."
	if co == "silnice":
		return "%s je uzavřená, je tam značená objížďka." % H.uzav.U[H.uzav.ted][0] if H.uzav.ted >= 0 else "Všechny silnice jsou průjezdné."
	if co == "nater":
		return H.nater.prehled()
	if co == "nb":
		return "Ano, linka NB jezdí z autobusového nádraží do Hradějčína." if W.nb_jede() else "Ne, vlaky jezdí normálně."
	var L = _cesta([["Nádraží", ["Bus 90"], 1], ["Těsto hl. n.", ["Hradějčín"], 1]])
	return "Jede ti " + ", nebo ".join(L.map(func(x): return "%s ze stanice %s v %s" % [x[0][4].replace("  ", " "), x[1], x[0][2]])) + "." if not L.is_empty() else "Dneska už nic nejede."

func _u_ceho(p):
	var m = 1e9
	var jm = ""
	for z in H.zastavky:
		if z["p"].distance_to(p) < m:
			m = z["p"].distance_to(p)
			jm = z["jm"]
	jm = H.stavby.nazev(jm)
	return "u zastávky " + jm if m < 40.0 else "poblíž: " + jm

func _krok_hovoru(delta):
	for q in ceka_odp.duplicate():
		q[0] -= delta
		if q[0] <= 0.0:
			ceka_odp.erase(q)
			napis(q[1], _odpoved(q[1], q[2]))
			if strana == "chat" and H.hud.skup["telefon"].visible:
				neprectene = 0
				_kresli()
	if hovor != null:
		hovor["t"] += delta
		if hovor["zvedne"] > 0.0:
			var a = hovor["zvedne"]
			hovor["zvedne"] -= delta
			if int(a * 1.2) != int(hovor["zvedne"] * 1.2):
				H.zvuk3("pip", H.mesto._kde(), -10.0, 0.6)
			if hovor["zvedne"] <= 0.0:
				hovor["t"] = 0.0
				_zvedl()
				_kresli()
		if hovor.has("konec"):
			hovor["konec"] -= delta
			if hovor["konec"] <= 0.0:
				zaves()
				otevri("domu")
	if prichozi != null:
		var a = prichozi["t"]
		prichozi["t"] -= delta
		if int(a / 1.4) != int(prichozi["t"] / 1.4) and H.zvuky.has("pip"):
			for i in range(3):
				get_tree().create_timer(i * 0.14).timeout.connect(func(): H.zvuk3("pip", H.mesto._kde(), 2.0, [1.5, 1.9, 1.5][i]))
		if prichozi["t"] <= 0.0:
			odmitnout()
	var W = H.vlaky
	# jednou za par dni zavola sef sam a nabidne jizdu navic
	if prichozi == null and hovor == null and volal_den != W.den and W.den % 2 == 0 and W.cas > 540.0 and W.cas < 1080.0 and not volno(W.den) and H.sef.rad == null and W.jedu == null and H.v_aute == null and not H.hud.skup["menu"].visible:
		volal_den = int(W.den)
		prichozi = {"kdo": "ŠÉF", "t": 22.0}
		H.zprava("[TELEFON]  Volá ti ŠÉF! Ťukni na TELEFON.", 8.0)
		if H.hud.skup["telefon"].visible:
			strana = "vola"
			_kresli()
	if zaloha_den >= 0 and W.den >= zaloha_den + 2 and H.mesto.penize >= 500:
		zaloha_den = -1
		H.mesto.plat(-500)
		napis("ŠÉF", "Strhávám ti zálohu 500 Kč. Jsme vyrovnaní.")

func napis(od, s):
	zpravy.append([od, s, H.vlaky.den, H.vlaky.cas])
	if zpravy.size() > 60:
		zpravy.pop_front()
	neprectene += 1
	upozorni("%s: %s" % [od, s], 8.0)

func upozorni(s, d = 6.0):
	H.zprava("[TELEFON]  " + s, d)
	if H.zvuky.has("pip"):
		H.zvuk3("pip", H.mesto._kde(), 0.0, 1.4)

func _kam_lide():
	return H.kam.jmena()

func _ridi(jm) -> Variant:
	for n in H.vlaky.npc:
		if n["bus"] and n["stav"] == "" and n["jm"] == jm:
			return n
	return null

func _co_dela(jm):
	if H.kam.lide.has(jm):
		return "je venku: " + ("Baráčky, u ohně" if H.kam.lide[jm].get("u_ohne", false) else ("jde s tebou" if H.kam.lide[jm]["stav"] == "se mnou" else "odpočívadlo u benzinky"))
	if H.kam.auta.any(func(a): return a["jm"] == jm and a["stav"] != "ven" and a["stav"] != "couva"):
		return "je na cestě na odpočívadlo"
	var n : Variant = _ridi(jm)
	if n != null:
		return "řídí, " + _kde_je(n)
	return "má volno" if H.kam.ma_volno(jm) else "v práci, směna " + H.kam.popis_smeny(jm)

func _kde_jsem(jm):
	# totez, ale rika to kamarad sam
	if H.kam.lide.has(jm):
		return "U ohně na Baráčkách, je tu fajn!" if H.kam.lide[jm].get("u_ohne", false) else ("Vždyť jdu vedle tebe!" if H.kam.lide[jm]["stav"] == "se mnou" else "Na odpočívadle u benzinky.")
	if H.kam.auta.any(func(a): return a["jm"] == jm and a["stav"] != "ven" and a["stav"] != "couva"):
		return "Na cestě za tebou, jedu na odpočívadlo."
	var n : Variant = _ridi(jm)
	if n != null:
		return "Zrovna řídím, " + _kde_je(n) + "."
	return "Doma, mám volno." if H.kam.ma_volno(jm) else "V práci, směnu mám %s." % H.kam.popis_smeny(jm)

func _kde_je(n):
	var W = H.vlaky
	var m = 1e9
	var jm = ""
	for z in H.zastavky:
		var d = z["p"].distance_to(n["b"].global_position)
		if d < m:
			m = d
			jm = z["jm"]
	return ("linka %s, " % H.vlaky.cis(n["l90"]) if n.has("l90") else "") + ("stojí: " if m < 14.0 and absf(n["v"]) < 1.0 else "poblíž: ") + H.stavby.nazev(jm)

func krok(delta):
	_krok_hovoru(delta)
	sit.krok(delta)
	pr_t = minf(1.0, pr_t + delta * 5.0)
	if psani.visible and psani.has_focus() and DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		# klavesnice nesmi zakryt, co pisu
		var k = float(DisplayServer.virtual_keyboard_get_height()) * H.hud.get_viewport().get_visible_rect().size.y / maxf(1.0, DisplayServer.window_get_size().y)
		H.hud.skup["telefon"].position.y = -maxf(0.0, k - 60.0)
	elif H.hud.skup["telefon"].position.y < 0.0:
		H.hud.skup["telefon"].position.y = 0.0
	if H.hud.skup["telefon"].visible:
		obraz.queue_redraw()
	t -= delta
	if t > 0.0:
		return
	t = 0.5
	var W = H.vlaky
	if W.spoje.is_empty():
		return
	# sef pise vecer predem, ze mam zitra volno
	if W.cas >= 1140.0 and volno(W.den + 1) and sef != W.den + 1:
		sef = W.den + 1
		napis("ŠÉF", ["Zítra máš volno, 25 si nechá odpočinout. Užij si to!", "Zítra nemusíš chodit, máme dost řidičů. Máš VOLNO.", "Dávám ti zítra volno. Pořádně se vyspi!"][int(W.den) % 3])
	elif volno(W.den) and sef < W.den and W.cas < 1140.0:
		sef = W.den
		napis("ŠÉF", "Dneska máš volno, do práce nemusíš.")
	# rano a vecer si spoje pohlida sam
	var d = "%d%s" % [W.den, "r" if W.cas < 360.0 else ("v" if W.cas > 1190.0 else "")]
	if d != auto_d and not d.is_valid_int():
		auto_d = d
		if W.cas < 360.0 and not volno(W.den):
			for q in [["Hradějčín", "Kamenice"], ["Kamenice, nádraží", "Bus 94"]]:
				for x in odjezdy(q[0], 20):
					if x[4].contains(q[1]):
						hlidej(x[0])
						break
		elif W.cas > 1190.0:
			var x = odjezdy("Nádraží", 12).filter(func(q): return q[4].contains("Bus 90"))
			if not x.is_empty():
				hlidej(x[0][0])
	for w in hlidam.duplicate():
		var q : Variant = najdi(w["k"])
		if q == null or q[1] + q[3] > 1000.0 or q[1] + q[3] < 0.4:
			if w["hot"] or q == null:
				hlidam.erase(w)
			continue
		var od = w["k"].split("|")[1]
		if absf(q[3] - w["zp"]) >= 3.0 and q[1] < 90.0:
			w["zp"] = q[3]
			upozorni("%s ze zastávky %s má zpoždění %d min." % [q[4], od, int(q[3])] if q[3] >= 2.0 else "%s ze zastávky %s jede zase načas." % [q[4], od])
		elif not w["hot"] and q[1] + q[3] <= 15.0:
			w["hot"] = true
			upozorni("Za %d min ti jede %s ze zastávky %s." % [int(q[1] + q[3]), q[4], od])
	nov.krok()
	if H.hud.skup["telefon"].visible:
		_kresli()
	var L = neprectene
	H.hud.text("telefon", ("VOLÁ ŠÉF" if prichozi != null else "TELEFON\n" + W.cas_text()) + ("  ●%d" % L if L > 0 else ""))

func uloz():
	return {"noviny": nov.uloz(), "sit": sit.uloz(), "zpravy": zpravy, "hlidam": hlidam, "neprectene": neprectene, "budik": budik, "sef": sef, "auto": auto_d, "dobro": dobro, "volno_navic": volno_navic.slice(-12), "zaloha": zaloha_den, "premie": premie_od, "volal": volal_den}

func nacti(s):
	if not s is Dictionary:
		return
	var z = s.get("zpravy", [])
	if z is Array:
		zpravy = z.filter(func(q): return q is Array and q.size() in [4, 5])
	var h = s.get("hlidam", [])
	if h is Array:
		hlidam = h.filter(func(q): return q is Dictionary and q.has("k") and q.has("zp") and q.has("hot") and str(q["k"]).split("|").size() > 2)
	neprectene = int(s.get("neprectene", 0))
	budik = clampf(float(s.get("budik", 180.0)), 0.0, 1439.0)
	sef = int(s.get("sef", -1))
	auto_d = str(s.get("auto", ""))
	sit.nacti(s.get("sit"))
	nov.nacti(s.get("noviny"))
	var vn = s.get("volno_navic", [])
	if vn is Array:
		volno_navic = vn.map(func(q): return int(q))
	dobro = int(s.get("dobro", -1))
	zaloha_den = int(s.get("zaloha", -1))
	premie_od = int(s.get("premie", 0))
	volal_den = int(s.get("volal", -1))
