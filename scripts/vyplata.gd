extends Node
# DENNI VYPLATA od sefa: 25 000 Kc za den. Kdo ve smene nepracoval, tomu se strhne 4 000 Kc, za vyzadane volno a dovolenou 1 000 Kc.
# Kdo si na volnu dobrovolne zajezdi, ma plnou vyplatu. Vyuctuje se ve 20:00, nebo kdyz se den prespi.
const MZDA = 25000
const ABSENCE = 4000
const VOLNO = 1000
const ZASTAVEK = 4                # tolik zastavek nebo metru za volantem uz je odpracovany den
const METRU = 2000.0
const DUVODY = {"nemoc": "nemocenská", "deti": "kvůli dětem", "oprava": "oprava trolejbusu"}
var H = null
var den = -1                      # ktery den se pocita
var hot = -1                      # posledni vyplaceny den
var zast = 0
var metru = 0.0
var duvod = {}                    # den -> proc mam dovolenou
var min_ted = -1.0
var t = 0.0
var posl = ""                     # posledni vyplatni paska do Penezenky

func pracoval():
	return zast >= ZASTAVEK or metru >= METRU

func moje_volno(d):
	# volno, o ktere jsem si rekl; volno podle rozpisu je placene cele
	return int(d) in H.tel.volno_navic

func srazka():
	if pracoval():
		return 0
	if moje_volno(den):
		return VOLNO
	return 0 if H.tel.volno(den) else ABSENCE

func kc(n):
	var s = str(n)
	for i in range(s.length() - 3, 0, -3):
		s = s.insert(i, " ")
	return s + " Kč"

func stav():
	# do telefonu a do prehledu dne
	if hot >= H.vlaky.den:
		return "vyplaceno" if posl.get_slice(",", 0) == "den %d" % H.vlaky.den else "počítá se od zítřka"
	if pracoval():
		return "odpracováno, dostaneš %s" % kc(MZDA)
	if H.tel.volno(H.vlaky.den):
		return "volno, dostaneš %s" % kc(MZDA - (VOLNO if moje_volno(H.vlaky.den) else 0))
	return "zastávky %d z %d" % [zast, ZASTAVEK]

func zastavka():
	zast += 1
	if zast == ZASTAVEK and metru < METRU:
		H.tel.upozorni("Dnešek máš odpracovaný. Ve 20:00 přijde %s." % kc(MZDA), 6.0)

func _vyplat():
	var s = srazka()
	var d = den
	hot = den
	var co = "Dobrá práce, zastávek: %d." % zast
	if s == ABSENCE:
		co = "V práci jsem tě neviděl, strhávám %s." % kc(ABSENCE)
	elif s == VOLNO:
		co = "Volno (%s), strhávám %s." % [DUVODY.get(duvod.get(d, ""), "na tvoje přání"), kc(VOLNO)]
	elif not pracoval():
		co = "Volno podle rozpisu máš placené celé."
	elif H.tel.volno(d):
		co = "Přišlo se i na volnu, díky! Bez srážky."
	H.mesto.plat(MZDA - s)
	posl = "den %d" % d + (", srážka %s" % kc(s) if s > 0 else "")
	H.tel.napis("ŠÉF", "Výplata za den %d: %s. %s" % [d, kc(MZDA - s), co])

func _novy_den():
	den = int(H.vlaky.den)
	zast = 0
	metru = 0.0
	for d in duvod.keys():
		if d < den - 2:
			duvod.erase(d)

func krok(d):
	var v = H.v_aute
	if v != null and v.druh != "auto" and H.vlaky.cas >= 300.0 and H.vlaky.cas < 1200.0 and hot != int(H.vlaky.den):
		var a = metru
		metru += absf(v.rychlost()) * d
		if a < METRU and metru >= METRU and zast < ZASTAVEK:
			H.tel.upozorni("Dnešek máš odpracovaný. Ve 20:00 přijde %s." % kc(MZDA), 6.0)
	t -= d
	if t > 0.0 or H.hrac == null or H.tel == null:
		return
	t = 0.5
	var W = H.vlaky
	var ted = W.den * 1440.0 + W.cas
	var ub = ted - min_ted if min_ted >= 0.0 else -1.0
	min_ted = ted
	if ub < 0.0 or ub > 1440.0 or den < 0 or H.cesta >= 0:      # prvni spusteni nebo skok do jineho dne: nic se neuctuje
		if den != int(W.den) or ub < 0.0 and hot < den and W.cas >= 600.0 and zast == 0 and metru == 0.0:
			_novy_den()
			hot = den if W.cas >= 600.0 or H.cesta >= 0 else den - 1
		return
	if hot < den and (int(W.den) > den or W.cas >= 1200.0):
		_vyplat()
		H.uloz()
	if int(W.den) != den:
		_novy_den()

func uloz():
	return {"den": den, "hot": hot, "zast": zast, "metru": metru, "duvod": duvod, "posl": posl}

func nacti(s):
	den = -1
	min_ted = -1.0
	if not s is Dictionary or int(s.get("den", -1)) != int(H.vlaky.den):
		return
	den = int(s["den"])
	hot = int(s.get("hot", den))
	zast = maxi(0, int(s.get("zast", 0)))
	metru = maxf(0.0, float(s.get("metru", 0.0)))
	posl = str(s.get("posl", ""))
	min_ted = H.vlaky.den * 1440.0 + H.vlaky.cas
	duvod = {}
	if s.get("duvod") is Dictionary:
		for k in s["duvod"]:
			if s["duvod"][k] in DUVODY:
				duvod[int(k)] = s["duvod"][k]
