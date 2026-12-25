extends Control
# DOMLUVA SE SEFEM: v telefonu nahlasim linku, zacatek a zpusob jizdy, sef rad upravi a posle PDF.
var H = null
var i_l = 7                  # ktera linka (index ve Vozidlo.LINKY)
var zac = -1.0
var kol = 2
var pauza = 10
var jak = 1
const JAK = ["V KLIDU", "NORMÁLNĚ", "SVIŽNĚ"]
const RYCH = [6.0, 7.5, 9.0]     # metru za sekundu vcetne zatacek
var rad : Variant = null     # {"l", "den", "T": [[[zastavka, cas], ...] po jizdach], "i": index dalsi, "pozn"}
var ceka = 0.0
var upoz = false
var font : Variant = null

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	font = ThemeDB.fallback_font

func radky():
	if zac < 0.0 or zac < H.vlaky.cas + 5.0:
		zac = ceil((H.vlaky.cas + 15.0) / 15.0) * 15.0
	var L = ["LINKA:  %s  →  %s" % [H.vlaky.Vozidlo.LINKY[i_l][0], H.stavby.nazev(_zast()[-1])], "KDY VYJEDU:  " + H.vlaky.cas_text(zac), "KOLIK JÍZD:  %d" % kol, "PŘESTÁVKA NA KONEČNÉ:  %d min" % pauza, "JAK POJEDU:  " + JAK[jak], "POSLAT ŠÉFOVI" if ceka <= 0.0 else "Šéf to právě čte…"]
	if rad != null:
		L += ["OTEVŘÍT PDF:  linka %s" % rad["l"], "ZRUŠIT DOMLUVENOU JÍZDU"]
	return L

func klik(i):
	match i:
		0:
			i_l = (i_l + 1) % (H.vlaky.Vozidlo.LINKY.size() - 1)
		1:
			zac += 15.0
			if zac > 1320.0:
				zac = -1.0
		2:
			kol = kol % 6 + 1
		3:
			pauza = {5: 10, 10: 15, 15: 20, 20: 5}[pauza]
		4:
			jak = (jak + 1) % 3
		5:
			if ceka <= 0.0:
				ceka = 3.0
				H.tel.zpravy.append(["JÁ", "Šéfe, beru linku %s. Vyjedu v %s, %d× tam nebo zpět, přestávky %d min, pojedu %s." % [H.vlaky.Vozidlo.LINKY[i_l][0], H.vlaky.cas_text(zac), kol, pauza, JAK[jak].to_lower()], H.vlaky.den, H.vlaky.cas])
		6:
			H.tel.zavri()
			ukaz()
		7:
			rad = null
			H.tel.napis("ŠÉF", "Dobře, jízdu ruším. Dej vědět, až budeš chtít jet.")

func _zast():
	var V = H.vlaky.Vozidlo
	return H.uzav.uprav(V.zast_l(i_l, H.vlaky.vikend()), H.vlaky.den)

func _metry(a, b):
	var p : Variant = H.mesto._zast(a)
	var q : Variant = H.mesto._zast(b)
	if p == null or q == null:
		return 300.0
	var S = H.mesto.sit
	var P = S.get_point_path(S.get_closest_point(Vector2(p["p"].x, p["p"].z)), S.get_closest_point(Vector2(q["p"].x, q["p"].z)))
	var m = 0.0
	for i in range(1, P.size()):
		m += P[i].distance_to(P[i - 1])
	return maxf(m, 40.0)

func sestav():
	var V = H.vlaky.Vozidlo
	var L = _zast()
	var pozn = []
	var z = zac
	if H.uzav.plan(H.vlaky.den) >= 0 and L != V.zast_l(i_l, H.vlaky.vikend()):
		pozn.append("Trasa vede po objížďce kvůli rozkopané silnici.")
		H.uzav.prijato = H.vlaky.den
		H.mesto.l_klic = ""
	if V.LINKY[i_l][0] == "24" and H.vlaky.vikend():
		pozn.append("O víkendu končí linka 24 u Vozovny.")
	# sef hlida, aby se vyjezd nepotkal s jinym spojem na prvni zastavce
	for ln in H.vlaky.spoje:
		for q in H.vlaky.odjezdy_linky(ln, L[0]):
			if absf(q[0] - z) < 4.0:
				z += 6.0
				pozn.append("Výjezd jsem posunul o 6 minut, v tu dobu stojí na zastávce linka %s." % H.vlaky.cis(ln))
	var p = pauza
	if kol >= 4 and p < 10:
		p = 10
		pozn.append("Na %d jízd potřebuješ delší přestávky, dal jsem ti 10 minut." % kol)
	if jak == 2 and H.sez != null and H.sez.ted == 3:
		pozn.append("V zimě to klouže, časy jsem ti trochu natáhl.")
	var ry = RYCH[jak] * (0.85 if H.sez != null and H.sez.ted == 3 else 1.0)
	var T = []
	for k in range(kol):
		var S = L if k % 2 == 0 else H.uzav.uprav(V.zast_l(i_l, H.vlaky.vikend(), true, H.vozy.has("trolejbus") and H.vozidlo_kloub(H.vozy["trolejbus"].typ)), H.vlaky.den)
		var J = []
		for i in range(S.size()):
			if i > 0:
				z += ceil(_metry(S[i - 1], S[i]) / ry + 8.0)
			J.append([S[i], z])
		if z > 1430.0 and k > 0:
			pozn.append("Poslední jízdy jsem škrtl, končily by po půlnoci.")
			break
		T.append(J)
		z += p
	if pozn.is_empty():
		pozn.append("Bez úprav, plán máš dobrý.")
	rad = {"l": V.LINKY[i_l][0], "den": H.vlaky.den, "T": T, "j": 0, "i": 0, "pozn": pozn, "jak": JAK[jak], "ok": 0}
	upoz = false

func krok(d):
	if ceka > 0.0:
		ceka -= d
		if ceka <= 0.0:
			sestav()
			H.tel.napis("ŠÉF", "Beru na vědomí. Linka %s, výjezd v %s ze zastávky %s. %s Posílám PDF s jízdním řádem." % [rad["l"], H.vlaky.cas_text(rad["T"][0][0][1]), rad["T"][0][0][0], " ".join(rad["pozn"])])
			if H.hud.skup["telefon"].visible:
				H.tel.zavri()
				ukaz()
	if rad == null:
		return
	if rad["den"] != H.vlaky.den:
		rad = null
		return
	var c = rad["T"][0][0][1] - H.vlaky.cas
	if not upoz and rad["j"] == 0 and rad["i"] == 0 and c < 12.0:
		upoz = true
		H.tel.upozorni("Za %d min vyjíždíš s linkou %s ze zastávky %s." % [maxi(0, int(c)), rad["l"], rad["T"][0][0][0]])

func u_zastavky(jm, v):
	# vuz prijel na zastavku: jak jsem na tom s casem?
	if v.T.has("parcial") and H.sez.namrzlo():
		H.mesto.plat(40)
		H.zprava("Troleje jsou namrzlé, ale tvůj vůz má baterii: zimní bonus 40 Kč.", 3.5)
	if rad == null or v.cislo() != rad["l"]:
		return
	for j in range(rad["j"], rad["T"].size()):
		var J = rad["T"][j]
		for i in range(rad["i"] if j == rad["j"] else 0, J.size()):
			if J[i][0] == jm:
				var r = H.vlaky.cas - J[i][1]
				rad["j"] = j
				rad["i"] = i + 1
				if i == J.size() - 1:
					rad["j"] = j + 1
					rad["i"] = 0
				var s = "Podle řádu %s: " % H.vlaky.cas_text(J[i][1])
				if absf(r) <= 5.0:
					rad["ok"] += 1
					H.mesto.plat(60)
					s += "jedeš načas! Prémie 60 Kč."
				elif r > 0.0:
					s += "zpoždění %d min." % int(r)
				else:
					s += "jsi tu o %d min dřív, chvíli počkej." % int(-r)
				H.zprava(s, 4.0)
				if rad["j"] >= rad["T"].size():
					var n = 0
					for x in rad["T"]:
						n += x.size()
					H.tel.napis("ŠÉF", "Díky za odježděnou linku %s! Načas %d z %d zastávek. %s" % [rad["l"], rad["ok"], n, "Paráda, jen tak dál!" if rad["ok"] * 2 >= n else "Příště to zkus nahlásit s větší rezervou."])
					rad = null
				return
			if i - (rad["i"] if j == rad["j"] else 0) > 2:
				return
		if j > rad["j"]:
			return

func ukaz():
	if rad == null:
		return
	H.hud.pust_vse()
	H.hud.skup["pdf"].visible = true
	queue_redraw()

func zavri():
	H.hud.skup["pdf"].visible = false

func _text(p, s, w, v, c, zar = HORIZONTAL_ALIGNMENT_LEFT):
	v = maxi(v, 8)
	while v > 8 and font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, v).x > w:
		v -= 1
	draw_string(font, p, s, zar, w, v, c)

func _draw():
	if rad == null:
		return
	var S = get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, S), Color(0.2, 0.21, 0.23))
	draw_rect(Rect2(0, 0, S.x, 46), Color(0.12, 0.12, 0.14))
	draw_rect(Rect2(14, 9, 50, 28), Color(0.8, 0.12, 0.1))
	_text(Vector2(14, 30), "PDF", 50, 17, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_text(Vector2(78, 30), "jizdni_rad_linka_%s_den_%d.pdf        1 / 1" % [rad["l"], rad["den"]], S.x - 400, 18, Color(0.9, 0.9, 0.9))
	var w = minf(S.x - 40.0, 900.0)
	var r = Rect2((S.x - w) * 0.5, 58, w, S.y - 70)
	draw_rect(Rect2(r.position + Vector2(5, 6), r.size), Color(0, 0, 0, 0.35))
	draw_rect(r, Color(0.99, 0.99, 0.97))
	var x0 = r.position.x + 28.0
	var iw = w - 56.0
	var cer = Color(0.1, 0.1, 0.12)
	var mo = Color(0.08, 0.3, 0.16)
	draw_rect(Rect2(x0, r.position.y + 18, iw, 50), mo)
	_text(Vector2(x0 + 14, r.position.y + 54), "LINKA " + rad["l"], 230, 32, Color.WHITE)
	_text(Vector2(x0 + 250, r.position.y + 41), "Dopravní podnik Těsto – osobní jízdní řád řidiče", iw - 260, 17, Color.WHITE)
	_text(Vector2(x0 + 250, r.position.y + 61), "%s, den %d   •   jízda: %s" % [H.tel.den_jm(rad["den"]), rad["den"], rad["jak"].to_lower()], iw - 260, 15, Color(0.85, 0.95, 0.87))
	var T = rad["T"]
	var A = T[0].map(func(q): return q[0])
	var ys = r.position.y + 100.0
	var nw = minf(270.0, iw * 0.36)
	var cw = (iw - nw) / T.size()
	var pocet = rad["pozn"].size()
	var rv = minf(32.0, (r.end.y - ys - 46.0 - pocet * 20.0) / (A.size() + 1.0))
	_text(Vector2(x0 + 6, ys - 8), "Zastávka", nw, 15, Color(0.4, 0.4, 0.4))
	for j in range(T.size()):
		_text(Vector2(x0 + nw + j * cw, ys - 8), "%d. jízda %s" % [j + 1, "↓" if j % 2 == 0 else "↑"], cw, 14, Color(0.4, 0.4, 0.4), HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(A.size()):
		var y = ys + i * rv
		if i % 2 == 0:
			draw_rect(Rect2(x0, y, iw, rv), Color(0.92, 0.95, 0.92))
		_text(Vector2(x0 + 6, y + rv * 0.72), A[i], nw - 10, int(minf(18.0, rv * 0.66)), cer)
		for j in range(T.size()):
			var k = i if j % 2 == 0 else T[j].size() - 1 - i
			var hot = j < rad["j"] or j == rad["j"] and k < rad["i"]
			_text(Vector2(x0 + nw + j * cw, y + rv * 0.72), H.vlaky.cas_text(T[j][k][1] + 0.01), cw, int(minf(18.0, rv * 0.66)), Color(0.6, 0.62, 0.6) if hot else cer, HORIZONTAL_ALIGNMENT_CENTER)
	var y = ys + A.size() * rv
	draw_line(Vector2(x0, y), Vector2(x0 + iw, y), mo, 2.0)
	y += 24.0
	for p in rad["pozn"]:
		_text(Vector2(x0 + 6, y), "• " + p, iw - 12, 15, Color(0.6, 0.12, 0.08))
		y += 20.0
	_text(Vector2(x0 + 6, y + 4), "Schválil: Šéf dopravy, Dopravní podnik Těsto", iw - 12, 14, Color(0.35, 0.35, 0.38))
