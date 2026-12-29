extends Control
# VZHLED TELEFONU: telo, stavova lista, plocha s ikonami, svetle aplikace, konverzace a hovory.
# Tlacitka jsou neviditelna v hud.gd (mista v telefon.gd), tady se jen kresli.
var T = null
var dole = 600.0
var F: Variant = null
var B: Variant = null
var fotky = {}
var mista_tuk = []            # [obdelnik, funkce] veci v rolovacich strankach
var chat_max = 0.0
var tapeta: Variant = null
const TX = Color(0.09, 0.1, 0.12)
const SE = Color(0.45, 0.47, 0.51)
const MO = Color(0.05, 0.42, 0.95)
const CE = Color(0.92, 0.2, 0.18)
const ZE = Color(0.13, 0.68, 0.33)

func _ready():
	F = ThemeDB.fallback_font
	B = FontVariation.new()
	B.base_font = F
	B.variation_embolden = 0.75
	tapeta = load("res://telefon/tapeta.jpg")
	var J = T.H.kam.jmena() if T.H.kam != null else []
	for i in range(J.size()):
		fotky[J[i]] = load("res://telefon/k%d.png" % i)
	fotky["ŠÉF"] = load("res://telefon/sef.png")
	fotky["JÁ"] = load("res://telefon/ja.png")

func _box(r, c, rad, kraj = Color(0, 0, 0, 0), sir = 0):
	var s = StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(int(rad))
	s.corner_detail = 12
	if sir > 0:
		s.set_border_width_all(sir)
		s.border_color = kraj
	draw_style_box(s, r)

func _pis(p, s, w, v, c, zar = HORIZONTAL_ALIGNMENT_LEFT, f = null):
	f = F if f == null else f
	if w > 0:          # co se nevejde, se zkrati teckami
		if f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, v).x > w:
			while s.length() > 1 and f.get_string_size(s + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, v).x > w:
				s = s.substr(0, s.length() - 1)
			s = s.strip_edges() + "…"
	draw_string(f, p, s, zar, w, v, c)

func _je(nm):
	return T.H.hud.tl[nm]["je"]

func _oblast(r, rad):
	# mnohouhelnik zaobleneho obdelniku
	var P = PackedVector2Array()
	for q in [[r.end - Vector2(rad, rad), 0.0], [Vector2(r.position.x + rad, r.end.y - rad), 0.5], [r.position + Vector2(rad, rad), 1.0], [Vector2(r.end.x - rad, r.position.y + rad), 1.5]]:
		for i in range(9):
			var a = PI * (q[1] + i / 16.0)
			P.append(q[0] + Vector2(cos(a), sin(a)) * rad)
	return P

func _prechod(r, rad, c1, c2):
	# zaobleny obdelnik s barevnym prechodem shora dolu
	var P = _oblast(r, rad)
	var C = PackedColorArray()
	for p in P:
		C.append(c1.lerp(c2, (p.y - r.position.y) / r.size.y))
	draw_polygon(P, C)
	P.append(P[0])
	C.append(C[0])
	draw_polyline_colors(P, C, 1.5, true)

func _tapeta(r, rad, c = Color.WHITE):
	var P = _oblast(r, rad)
	var U = PackedVector2Array()
	for p in P:
		U.append(p / size)
	draw_colored_polygon(P, c, U, tapeta)

func _foto(kdo, c, r):
	if fotky.has(kdo):
		draw_texture_rect(fotky[kdo], Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), false)
		return
	var b = {"DISPEČINK": Color(0.1, 0.5, 0.62), "!": Color(0.95, 0.6, 0.05), "vlak": Color(0.12, 0.35, 0.7), "bus": Color(0.1, 0.55, 0.32), "auto": Color(0.45, 0.35, 0.75), "kc": Color(0.8, 0.5, 0.1)}.get(kdo, Color(0.5, 0.55, 0.62))
	draw_circle(c, r, b, true, -1.0, true)
	var w = Color(1, 1, 1)
	var m = r / 22.0
	match kdo:
		"DISPEČINK":       # sluchatka
			draw_arc(c + Vector2(0, 1) * m, 9 * m, PI, TAU, 16, w, 2.4 * m, true)
			for x in [-1, 1]:
				_box(Rect2(c + Vector2(x * 9 - 2.5, 0) * m, Vector2(5, 9) * m), w, 2)
			draw_arc(c + Vector2(2, 6) * m, 7 * m, 0.1, PI * 0.5, 8, w, 1.6 * m, true)
		"vlak", "bus":
			_vuz(c, m * 0.62, w, b, kdo == "vlak")
		"auto":
			_box(Rect2(c + Vector2(-13, -2) * m, Vector2(26, 9) * m), w, 3)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-8, -1) * m, c + Vector2(-5, -8) * m, c + Vector2(5, -8) * m, c + Vector2(9, -1) * m]), w)
			for x in [-7, 7]:
				draw_circle(c + Vector2(x, 7) * m, 3.4 * m, w, true, -1.0, true)
				draw_circle(c + Vector2(x, 7) * m, 1.6 * m, b, true, -1.0, true)
		_:
			_pis(c + Vector2(-r, 7 * m), "Kč" if kdo == "kc" else ("!" if kdo == "!" else kdo.substr(0, 1)), r * 2, int((15 if kdo == "kc" else 20) * m), w, HORIZONTAL_ALIGNMENT_CENTER, B)

func _vuz(c, m, w, b, vlak):
	# celo vlaku nebo autobusu
	_box(Rect2(c + Vector2(-14, -19) * m, Vector2(28, 32) * m), w, 7 * m)
	_box(Rect2(c + Vector2(-10, -13) * m, Vector2(20, 12) * m), b, 3 * m)
	for x in [-8, 8]:
		draw_circle(c + Vector2(x, 6.5) * m, 2.6 * m, b, true, -1.0, true)
		if vlak:
			draw_line(c + Vector2(x * 0.9, 14) * m, c + Vector2(x * 1.6, 21) * m, w, 2.6 * m, true)
		else:
			_box(Rect2(c + Vector2(x - 3, 12) * m, Vector2(6, 6) * m), w, 2)

func _draw():
	var S = size
	mista_tuk = []
	var noc = T.strana in ["domu", "hovor", "vola", "foto", "had"]
	# telo telefonu: stin, bocni tlacitka, kovovy ramecek, cerny okraj, displej
	for i in range(5):
		_box(Rect2(-i * 2, 4 - i, S.x + i * 4, S.y + i * 2), Color(0, 0, 0, 0.09), 46 + i * 2)
	_box(Rect2(-3, 130, 5, 46), Color(0.3, 0.31, 0.34), 2)
	_box(Rect2(-3, 188, 5, 46), Color(0.3, 0.31, 0.34), 2)
	_box(Rect2(S.x - 2, 158, 5, 66), Color(0.3, 0.31, 0.34), 2)
	_prechod(Rect2(0, 0, S.x, S.y), 46, Color(0.62, 0.64, 0.68), Color(0.3, 0.31, 0.35))
	_box(Rect2(3, 3, S.x - 6, S.y - 6), Color(0.015, 0.015, 0.02), 43)
	var D = Rect2(9, 9, S.x - 18, S.y - 18)
	if T.strana == "domu":
		_tapeta(D, 37)
	elif T.strana == "foto":
		pass
	elif T.strana == "had":
		_prechod(D, 37, Color(0.07, 0.2, 0.16), Color(0.03, 0.07, 0.1))
	elif noc:
		_tapeta(D, 37, Color(0.42, 0.44, 0.52))
		_box(D, Color(0.04, 0.06, 0.12, 0.72), 37)
	elif T.strana == "pocasi":
		var c = [[Color(0.35, 0.65, 0.92), Color(0.75, 0.88, 0.95)], [Color(0.1, 0.45, 0.9), Color(0.55, 0.8, 0.98)], [Color(0.45, 0.5, 0.58), Color(0.78, 0.72, 0.62)], [Color(0.45, 0.55, 0.68), Color(0.85, 0.9, 0.96)]][clampi(T.H.sez.ted, 0, 3)]
		if T.H.vlaky.cas < 330.0 or T.H.vlaky.cas > 1230.0:
			c = [Color(0.04, 0.06, 0.16), Color(0.14, 0.18, 0.34)]
		_prechod(D, 37, c[0], c[1])
		noc = true
	else:
		_box(D, Color(0.945, 0.95, 0.96), 37)
	match T.strana:
		"domu":
			_domu()
		"chat":
			_chat()
		"hovor", "vola":
			_hovor()
		"pocasi":
			_pocasi()
		"sit":
			_sit()
		"kom":
			_kom()
		"foto":
			_fotak()
		"galerie":
			_galerie()
		"fotka", "popis":
			_fotka()
		"noviny":
			_noviny()
		"clanek":
			_clanek()
		"had":
			_had()
		"smlouvy":
			_smlouvy()
		"smlouva":
			_smlouva()
		"kalendar":
			_kalendar()
		_:
			_apka()
	_lista(noc)
	if T.pr_t < 1.0:           # otevirani aplikace
		var f = 1.0 - pow(1.0 - T.pr_t, 3.0)
		var c = Color(0.945, 0.95, 0.96) if not noc else Color(0.08, 0.1, 0.16)
		_box(Rect2(T.pr_z.position.lerp(D.position, f), T.pr_z.size.lerp(D.size, f)), Color(c, 1.0 - f), 17 + 20 * f)

func _lista(noc):
	# stavova lista nahore a navigace dole
	var S = size
	var c = Color.WHITE if noc else TX
	_pis(Vector2(34, 34), T.H.vlaky.cas_text(), 70, 14, c, HORIZONTAL_ALIGNMENT_LEFT, B)
	draw_circle(Vector2(S.x * 0.5, 28), 8, Color(0.01, 0.01, 0.015), true, -1.0, true)
	draw_circle(Vector2(S.x * 0.5 - 1.5, 26.5), 2.6, Color(0.1, 0.14, 0.26), true, -1.0, true)
	var x = S.x - 104
	for i in range(4):
		_box(Rect2(x + i * 5, 34 - 3.5 - i * 2.6, 3.4, 3.5 + i * 2.6), c, 1)
	for i in range(3):
		draw_arc(Vector2(x + 32, 33), 3.0 + i * 4.0, -PI * 0.74, -PI * 0.26, 10, c, 2.0, true)
	var ba = 1.0 - 0.6 * T.H.vlaky.cas / 1440.0
	_box(Rect2(x + 46, 23, 24, 12), Color(c, 0.0), 4, Color(c, 0.6), 1)
	_box(Rect2(x + 48, 25, 20 * ba, 8), c, 2)
	_box(Rect2(x + 71, 27, 2, 4), Color(c, 0.6), 1)
	var y = S.y - 38
	var n = Color(c, 0.85)
	for q in [["tf_zpet", S.x * 0.5 - 112], ["tf_domu", S.x * 0.5], ["tf_zavri", S.x * 0.5 + 112]]:
		if _je(q[0]):
			_box(Rect2(q[1] - 34, y - 16, 68, 32), Color(c, 0.14), 16)
	draw_polyline(PackedVector2Array([Vector2(S.x * 0.5 - 107, y - 8), Vector2(S.x * 0.5 - 116, y), Vector2(S.x * 0.5 - 107, y + 8)]), n, 2.4, true)
	draw_arc(Vector2(S.x * 0.5, y), 8, 0, TAU, 24, n, 2.2, true)
	draw_polyline(PackedVector2Array([Vector2(S.x * 0.5 + 103, y - 4), Vector2(S.x * 0.5 + 112, y + 5), Vector2(S.x * 0.5 + 121, y - 4)]), n, 2.4, true)

func _domu():
	var S = size
	var W = T.H.vlaky
	var bi = Color.WHITE
	_pis(Vector2(0, 112), W.cas_text(), S.x, 60, bi, HORIZONTAL_ALIGNMENT_CENTER)
	_pis(Vector2(0, 136), "%s, den %d   ·   %d °C" % [T.den_jm(W.den), W.den, T.teplota()], S.x, 15, bi, HORIZONTAL_ALIGNMENT_CENTER, B)
	# oznameni
	var a = "Dopravní podnik"
	var b = "Dnes máš volno. Užij si ho!" if T.volno(W.den) else "Směna dnes 6:00 – 20:00"
	var k = "bus"
	var n = T._nejblizsi()
	if T.neprectene > 0 and not T.zpravy.is_empty():
		k = T.zpravy[-1][0]
		a = T.jm_hezky(k)
		b = T.zpravy[-1][1].replace("\n", " ")
	elif n != "":
		a = "Hlídám spoj"
		b = n.replace("HLÍDÁM  ", "").replace("\n", " ")
		k = "vlak"
	_box(Rect2(24, 158, S.x - 48, 62), Color(0.97, 0.97, 0.98, 0.9), 18)
	_foto(k, Vector2(56, 189), 19)
	_pis(Vector2(84, 184), a, S.x - 130, 14, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
	_pis(Vector2(84, 204), b, S.x - 122, 13, SE)
	_box(Rect2(20, 552, S.x - 40, 88), Color(1, 1, 1, 0.24), 28)
	for i in range(T.APKY.size()):
		var p = T._misto_ikony(i)
		var m = 0.92 if _je("tf_%d" % i) else 1.0
		var c = T.APKY[i][2]
		_prechod(Rect2(p - Vector2(30, 30) * m, Vector2(60, 60) * m), 17 * m, c.lightened(0.22), c.darkened(0.12))
		draw_set_transform(p, 0.0, Vector2(0.84, 0.84) * m)
		_ikona(T.APKY[i][0], Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)
		if not T.APKY[i][0] in T.DOK:
			for q in [[Vector2(1, 1), Color(0, 0, 0, 0.55)], [Vector2.ZERO, bi]]:
				_pis(p + Vector2(-42, 47) + q[0], T.APKY[i][1], 84, 12, q[1], HORIZONTAL_ALIGNMENT_CENTER)
		var ne = {"zpravy": T.neprectene, "sit": T.sit.nove, "noviny": T.nov.nove(), "smlouvy": T.H.sml.ucty.size()}.get(T.APKY[i][0], 0)
		if ne > 0:
			draw_circle(p + Vector2(26, -26), 11, CE, true, -1.0, true)
			_pis(p + Vector2(14, -21), str(mini(ne, 99)), 24, 13, bi, HORIZONTAL_ALIGNMENT_CENTER, B)

func _apka():
	var S = size
	var st = T.strana
	_pis(Vector2(26, 82), {"rady": "Jízdní řády", "prace": "Do práce", "domov": "Domů", "zpravy": "Zprávy", "sef": "Moje jízda", "volat": "Kontakty", "budik": "Budík", "penize": "Peněženka", "vozy": "Moje vozy"}.get(st, ""), S.x - 60, 25, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
	if T.popisek != "":
		draw_multiline_string(F, Vector2(26, 106), T.popisek, HORIZONTAL_ALIGNMENT_LEFT, S.x - 52, 13, 2, SE)
	if st == "rady":
		_box(Rect2(16, 98, S.x - 32, 44), Color.WHITE, 22)
		_pis(Vector2(74, 126), T.MISTA[T.rad_i], S.x - 148, 16, TX, HORIZONTAL_ALIGNMENT_CENTER, B)
		for q in [["tz_min", 44, -1], ["tz_dal", S.x - 44, 1]]:
			draw_circle(Vector2(q[1], 120), 17, Color(MO, 0.25 if _je(q[0]) else 0.12), true, -1.0, true)
			draw_polyline(PackedVector2Array([Vector2(q[1] - 3 * q[2], 113), Vector2(q[1] + 4 * q[2], 120), Vector2(q[1] - 3 * q[2], 127)]), MO, 2.6, true)
	elif st == "penize":
		_karta()
	if T.R.is_empty():
		return
	var r0 = T.mista["tr_0"]
	var n = T.R.size() if st != "sef" else 5
	_box(Rect2(r0.position, Vector2(r0.size.x, r0.size.y * n)), Color.WHITE, 18)
	for i in range(T.R.size()):
		var r = T.mista["tr_%d" % i]
		var q = T.R[i]
		if _je("tr_%d" % i) and i < n:
			_box(r.grow(-3), Color(0, 0, 0, 0.06), 15)
		if i > 0 and i < n:
			draw_line(Vector2(r.position.x + (66 if q["av"] != "" else 16), r.position.y), Vector2(r.end.x - 12, r.position.y), Color(0, 0, 0, 0.09), 1.0)
		var m = r.position.y + r.size.y * 0.5
		var x = r.position.x + 16
		var xe = r.end.x - 14
		if st == "sef":
			_sef(i, q, r, m, x, xe)
			continue
		if q.has("linka"):
			_spoj(i, q, m, x, xe)
			continue
		if st == "budik":
			_pis(Vector2(x, m + 5), q["a"], 110, 25, TX if q["zap"] else SE)
			_pis(Vector2(x + 96, m + 4), q["b"], 130, 13, SE)
			_box(Rect2(xe - 50, m - 14, 50, 28), ZE if q["zap"] else Color(0.8, 0.82, 0.85), 14)
			draw_circle(Vector2(xe - (14 if q["zap"] else 36), m), 11.5, Color.WHITE, true, -1.0, true)
			continue
		if q["av"] != "":
			_foto(q["av"], Vector2(x + 20, m), 21)
			x += 52
		var cw = 0.0
		if st == "volat":
			_sluch(Vector2(xe - 12, m), 0.62, ZE)
			cw = 34
		elif q["c"] != "":
			cw = F.get_string_size(q["c"], HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 8
			_pis(Vector2(xe - cw, m - 5), q["c"], cw, 12, SE, HORIZONTAL_ALIGNMENT_RIGHT)
		_pis(Vector2(x, m - 4), q["a"], xe - x - cw, 15, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
		_pis(Vector2(x, m + 15), q["b"], xe - x - (cw if st == "volat" else 0.0), 12.5, SE)
		if q.has("stav"):
			var w = xe - x - 40
			_box(Rect2(x, m + 23, w, 5), Color(0, 0, 0, 0.1), 2)
			_box(Rect2(x, m + 23, maxf(5.0, w * q["stav"]), 5), ZE if q["stav"] > 0.5 else (Color(0.95, 0.6, 0.05) if q["stav"] > 0.2 else CE), 2)
			_pis(Vector2(xe - 36, m + 30), "%d %%" % int(q["stav"] * 100), 36, 11, SE, HORIZONTAL_ALIGNMENT_RIGHT)
			if q["evc"] != "":
				_box(Rect2(r.position.x + 40, m + 8, 24, 15), TX, 7)
				_pis(Vector2(r.position.x + 40, m + 19), q["evc"], 24, 10, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, B)

func _spoj(i, q, m, x, xe):
	_pis(Vector2(x - 4, m + (0 if q["zp"] >= 2 else 6)), q["c"], 52, 17, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
	if q["zp"] >= 2:
		_pis(Vector2(x - 4, m + 16), "+%d min" % q["zp"], 54, 11, CE, HORIZONTAL_ALIGNMENT_LEFT, B)
	var bus = q["linka"].begins_with("Bus")
	var l = q["linka"].replace("Bus ", "")
	var w = F.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 14
	x += 54
	_box(Rect2(x, m - 19, w, 17), Color(0.1, 0.55, 0.32) if bus else (Color(0.75, 0.12, 0.14) if l.begins_with("R ") or l.begins_with("Sp") else Color(0.12, 0.35, 0.7)), 5)
	_pis(Vector2(x, m - 6), l, w, 11, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, B)
	_pis(Vector2(x + w + 7, m - 5), q["a"], xe - x - w - 34, 14, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
	_pis(Vector2(x, m + 16), q["b"], xe - x - 28, 12, SE)
	var h = i < T.radky.size() and T.je_hlidan(T.radky[i])
	var c = Vector2(xe - 9, m)              # zvonek: hlidat spoj
	var b = Color(0.98, 0.65, 0.05) if h else Color(0.72, 0.74, 0.78)
	draw_circle(c + Vector2(0, -2), 6.0, b, true, -1.0, true)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -2), c + Vector2(6, -2), c + Vector2(9, 6), c + Vector2(-9, 6)]), b)
	draw_circle(c + Vector2(0, 8), 2.2, b, true, -1.0, true)

func _sef(i, q, r, m, x, xe):
	if i < 5:
		_pis(Vector2(x, m + 5), q["a"], 170, 14, TX)
		_pis(Vector2(x + 90, m + 5), q["c"].substr(0, 1) + q["c"].substr(1).to_lower() if i == 4 else q["c"], xe - x - 104, 14, MO, HORIZONTAL_ALIGNMENT_RIGHT, B)
		draw_polyline(PackedVector2Array([Vector2(xe - 5, m - 5), Vector2(xe, m), Vector2(xe - 5, m + 5)]), Color(0.7, 0.72, 0.76), 2.0, true)
	else:
		var b = Rect2(r.position + Vector2(0, 7), r.size - Vector2(0, 8))
		_box(b, [MO, Color.WHITE, Color.WHITE][i - 5].darkened(0.12 if _je("tr_%d" % i) else 0.0), 23)
		_pis(Vector2(b.position.x, m + 9), q["a"] + (": " + q["c"] if q["c"] != "" else ""), b.size.x, 15, [Color.WHITE, MO, CE][i - 5], HORIZONTAL_ALIGNMENT_CENTER, B)

func _karta():
	# platebni karta se zustatkem
	var r = Rect2(24, 100, size.x - 48, 180)
	_prechod(r, 20, Color(0.1, 0.42, 0.3), Color(0.03, 0.16, 0.2))
	draw_arc(r.end - Vector2(30, 10), 120, PI * 1.02, PI * 1.45, 30, Color(1, 1, 1, 0.06), 34, true)
	var b = Color.WHITE
	_pis(r.position + Vector2(20, 32), "Těstobanka", 200, 16, b, HORIZONTAL_ALIGNMENT_LEFT, B)
	_box(Rect2(r.position + Vector2(20, 52), Vector2(38, 28)), Color(0.88, 0.74, 0.4), 5)
	for y in [61, 71]:
		draw_line(r.position + Vector2(20, y), r.position + Vector2(58, y), Color(0.5, 0.38, 0.15), 1.0)
	for i in range(3):
		draw_arc(r.position + Vector2(68, 66), 6 + i * 5, -0.7, 0.7, 8, Color(1, 1, 1, 0.8), 2.0, true)
	_pis(r.position + Vector2(20, 118), "Zůstatek", 200, 12, Color(1, 1, 1, 0.7))
	_pis(r.position + Vector2(20, 148), "%d Kč" % T.H.mesto.penize, 270, 29, b, HORIZONTAL_ALIGNMENT_LEFT, B)
	_pis(r.position + Vector2(20, 168), "••••  ••••  ••••  0025", 270, 11, Color(1, 1, 1, 0.65))

func _pocasi():
	var S = size
	var W = T.H.vlaky
	var o = clampi(T.H.sez.ted, 0, 4)
	var b = Color.WHITE
	_pis(Vector2(0, 92), "Těsto", S.x, 24, b, HORIZONTAL_ALIGNMENT_CENTER, B)
	_pis(Vector2(0, 178), "%d°" % T.teplota(), S.x + 16, 78, b, HORIZONTAL_ALIGNMENT_CENTER)
	_pis(Vector2(0, 208), ["Jaro, sluníčko a obláčky", "Léto, horko", "Podzim, přeháňky", "Zima, sněžení", "Jasno"][o], S.x, 16, b, HORIZONTAL_ALIGNMENT_CENTER, B)
	_box(Rect2(22, 236, S.x - 44, 126), Color(1, 1, 1, 0.2), 20)
	for i in range(5):
		var x = 58 + i * 64
		var h = fposmod(floor(W.cas / 60.0) + i * 3, 24.0)
		_pis(Vector2(x - 32, 260), "Teď" if i == 0 else "%d:00" % int(h), 64, 12, b, HORIZONTAL_ALIGNMENT_CENTER)
		_znak(Vector2(x, 298), o, h < 5.5 or h > 20.5)
		_pis(Vector2(x - 30, 344), "%d°" % int(round(T.teplota() + 4.0 * cos((W.cas - 180.0) / 1440.0 * TAU) - 4.0 * cos((h * 60.0 - 180.0) / 1440.0 * TAU))), 64, 15, b, HORIZONTAL_ALIGNMENT_CENTER, B)
	for q in [[0, "Východ slunce", "5:30"], [1, "Západ slunce", "20:30"], [2, "Silnice", ["mokrá", "suchá", "kluzká od listí", "sníh a led", "suchá"][o]], [3, "Troleje", "námraza" if T.H.sez.namrzlo() else "v pořádku"]]:
		var r = Rect2(22 + (q[0] % 2) * 168, 378 + (q[0] / 2) * 92, 160, 82)
		_box(r, Color(1, 1, 1, 0.2), 20)
		_pis(r.position + Vector2(16, 28), q[1], 130, 12, Color(1, 1, 1, 0.8))
		_pis(r.position + Vector2(16, 58), q[2], 134, 19, b, HORIZONTAL_ALIGNMENT_LEFT, B)

func _znak(p, o, noc):
	if o in [0, 1, 4] or noc and o != 3:
		draw_circle(p, 10, Color(0.95, 0.95, 0.85) if noc else Color(1, 0.84, 0.2), true, -1.0, true)
		if not noc:
			for i in range(8):
				var a = Vector2.from_angle(i * PI / 4)
				draw_line(p + a * 13, p + a * 17, Color(1, 0.84, 0.2), 2.4, true)
	if o != 1 and o != 4:
		for q in [[-8, 4, 7], [1, 0, 10], [10, 5, 6]]:
			draw_circle(p + Vector2(q[0], q[1]), q[2], Color.WHITE, true, -1.0, true)
	if o >= 2 and o < 4:
		for i in range(3):
			if o == 3:
				draw_circle(p + Vector2(-9 + i * 9, 18 + (i % 2) * 4), 2.2, Color.WHITE, true, -1.0, true)
			else:
				draw_line(p + Vector2(-8 + i * 9, 15), p + Vector2(-11 + i * 9, 22), Color(0.6, 0.85, 1.0), 2.4, true)

func _bublina(y, ja, kdo, tx, cas, w0 = 236.0):
	# jedna bublina, y = spodni okraj; vraci novy spodek
	var S = size
	var ts = F.get_multiline_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, w0, 14)
	var h = ts.y + 18.0
	if y - h < SPOD and y > 40.0:
		_pis(Vector2(28, y), cas, S.x - 56, 10, SE, HORIZONTAL_ALIGNMENT_RIGHT if ja else HORIZONTAL_ALIGNMENT_LEFT)
	y -= 13.0
	var bw = minf(ts.x, w0) + 26.0
	var r = Rect2(S.x - 22 - bw if ja else 22.0, y - h, bw, h)
	if r.position.y < SPOD and r.end.y > 40.0:
		_box(_orez(r), MO if ja else Color.WHITE, 16)
		_box(_orez(Rect2(r.end.x - 14 if ja else r.position.x, r.end.y - 14, 14, 14)), MO if ja else Color.WHITE, 4)
		_odst(Vector2(r.position.x + 13, r.position.y + 9), tx, w0, 14, Color.WHITE if ja else TX)
	return y - h - 8.0

const SPOD = 652.0
func _orez(r):
	# nic nesmi precuhovat z displeje
	var a = maxf(r.position.y, 40.0)
	var b = minf(r.end.y, SPOD)
	return Rect2(r.position.x, a, r.size.x, maxf(0.0, b - a))

func _odst(p, tx, w, v, c, f = null):
	# odstavec po radcich, radky mimo displej se vynechaji; vraci vysku
	f = F if f == null else f
	var tp = TextParagraph.new()
	tp.add_string(tx, f, v)
	tp.width = w
	var y = p.y
	for i in range(tp.get_line_count()):
		var h = tp.get_line_size(i).y
		if y > 40.0 and y + h < SPOD:
			tp.draw_line(get_canvas_item(), Vector2(p.x, y), i, c)
		y += h
	return y - p.y

func _vyska(tx, w, v):
	return F.get_multiline_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, w, v).y

func _spodek(y, c):
	# plocha pod rolovanim, kde jsou navrhy a psani; dole kopiruje zaobleni displeje
	var P = PackedVector2Array([Vector2(9, y), Vector2(size.x - 9, y)])
	for q in [[Vector2(size.x - 46, size.y - 46), 0.0], [Vector2(46, size.y - 46), 0.5]]:
		for i in range(9):
			P.append(q[0] + Vector2.from_angle(PI * (q[1] + i / 16.0)) * 37.0)
	draw_colored_polygon(P, c)

func _hlava(c):
	var P = _oblast(Rect2(9, 9, size.x - 18, 87), 37)
	draw_colored_polygon(P, c)
	draw_rect(Rect2(9, 50, size.x - 18, 46), c)
	draw_line(Vector2(9, 96), Vector2(size.x - 9, 96), Color(0, 0, 0, 0.1), 1.0)

func _policko(c = MO):
	var r = T.mista["t_text"].grow(-3)
	_box(r, Color.WHITE, 21, Color(c, 0.8) if T.psani.has_focus() else Color(0, 0, 0, 0.14), 1)
	var m = T.mista["t_posli"].get_center()
	draw_circle(m, 19.0 if _je("t_posli") else 21.0, c if T.psani.text != "" else Color(0.72, 0.75, 0.8), true, -1.0, true)
	draw_colored_polygon(PackedVector2Array([m + Vector2(-8, -9), m + Vector2(11, 0), m + Vector2(-8, 9), m + Vector2(-4, 0)]), Color.WHITE)

func _navrhy(n, c = MO):
	for i in range(n):
		var r = T.mista["tr_%d" % i].grow_individual(0, -2, 0, -2)
		_box(r, Color(c, 0.18 if _je("tr_%d" % i) else 0.07), 17, Color(c, 0.4), 1)
		_pis(Vector2(r.position.x, r.position.y + 23), T.R[i]["a"], r.size.x, 14, c, HORIZONTAL_ALIGNMENT_CENTER)

func _chat():
	var S = size
	var pise = T.ceka_odp.any(func(q): return q[1] == T.s_kym)
	var y = dole - 8.0 + T.chat_p
	if pise:
		if y < SPOD:
			_box(Rect2(22, y - 32, 66, 32), Color.WHITE, 16)
			for i in range(3):
				draw_circle(Vector2(40 + i * 15, y - 16 - 3.0 * maxf(0.0, sin(T.H.vlaky.cas_r * 7.0 - i))), 3.6, Color(0.6, 0.63, 0.68), true, -1.0, true)
		y -= 40.0
	var L = T.vlakno(T.s_kym)
	for i in range(L.size() - 1, -1, -1):
		y = _bublina(y, L[i][0] == "JÁ", "", L[i][1], T.H.vlaky.cas_text(L[i][3]))
	chat_max = maxf(0.0, 104.0 - (y - T.chat_p))
	_hlava(Color.WHITE)
	_foto(T.s_kym, Vector2(48, 68), 20)
	_pis(Vector2(78, 66), T.jm_hezky(T.s_kym), 200, 16, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
	_pis(Vector2(78, 84), "píše…" if pise else "online", 200, 12, ZE)
	_sluch(Vector2(S.x - 44, 68), 0.75, MO)
	_spodek(dole, Color(0.945, 0.95, 0.96))
	_navrhy(T.R.size() - 1)
	_policko()

# ------------------------------------------------------------ TROLEJKA
const RU = Color(0.88, 0.16, 0.42)
func _srdce(p, m, c, plne):
	var P = PackedVector2Array()
	for i in range(33):
		var t = TAU * i / 32.0
		P.append(p + Vector2(16.0 * pow(sin(t), 3.0), -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))) * m)
	if plne:
		draw_colored_polygon(P.slice(0, 32), c)
	draw_polyline(P, c, 2.0, true)

func _obr(tx, r):
	# fotka oriznuta na pomer ramecku a na displej
	if tx == null:
		return
	var o = _orez(r)
	if o.size.y <= 0.0:
		return
	var t = tx.get_size()
	var m = minf(t.x / r.size.x, t.y / r.size.y)
	var z = (t - r.size * m) * 0.5
	draw_texture_rect_region(tx, o, Rect2(z.x, z.y + (o.position.y - r.position.y) * m, o.size.x * m, o.size.y * m))

func _pred(p):
	var W = T.H.vlaky
	var m = int((W.den - p["den"]) * 1440.0 + W.cas - p["cas"])
	return "právě teď" if m < 3 else ("před %d min" % m if m < 60 else ("před %d h" % (m / 60) if m < 1440 else "před %d dny" % (m / 1440 + 1)))

func _prispevek(p, y, cely = false):
	# nakresli prispevek a vrati vysku
	var S = size
	var x = 24.0
	var w = S.x - 48.0
	var fo = T.sit.foto(p["foto"])
	var fh = 0.0 if fo == null else (w * 0.92 if p["foto"].begins_with("m") else w * 0.66)
	var th = _vyska(p["text"], w, 14) if p["text"] != "" else 0.0
	var K = p["kom"].slice(-2) if not cely else []
	var kh = 0.0
	for k in K:
		kh += 19.0
	var h = 56.0 + th + 10.0 + fh + 44.0 + kh + (8.0 if not K.is_empty() else 0.0)
	if y > SPOD or y + h < 90.0:
		return h
	_box(_orez(Rect2(9, y, S.x - 18, h)), Color.WHITE, 0)
	if y + 8 > 40 and y + 48 < SPOD:
		_foto(p["kdo"], Vector2(x + 18, y + 28), 18)
		_pis(Vector2(x + 46, y + 25), "Já" if p["kdo"] == "JÁ" else p["kdo"], 200, 15, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
		_pis(Vector2(x + 46, y + 42), _pred(p), 200, 11.5, SE)
	if th > 0.0:
		_odst(Vector2(x, y + 54), p["text"], w, 14, TX)
	var f = y + 56 + th + 8
	_obr(fo, Rect2(9, f, S.x - 18, fh))
	var a = f + fh + 24
	if a > 60 and a < SPOD - 14:
		_srdce(Vector2(x + 12, a), 0.72, RU if p["muj"] else TX, p["muj"])
		_pis(Vector2(x + 30, a + 5), str(p["lajk"]), 50, 14, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
		_box(Rect2(x + 74, a - 10, 23, 17), Color(0, 0, 0, 0), 7, TX, 2)
		draw_colored_polygon(PackedVector2Array([Vector2(x + 79, a + 6), Vector2(x + 87, a + 6), Vector2(x + 79, a + 13)]), TX)
		_pis(Vector2(x + 104, a + 5), str(p["kom"].size()), 50, 14, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
		mista_tuk.append([Rect2(x - 8, a - 20, 72, 40), T.sit.lajk.bind(p)])
		if not cely:
			mista_tuk.append([Rect2(x + 66, a - 20, 90, 40), _komentare.bind(p)])
	var k0 = a + 24
	for k in K:
		if k0 + 14 < SPOD and k0 > 40:
			var j = "Já" if k[0] == "JÁ" else k[0]
			_pis(Vector2(x, k0 + 9), j, -1, 13, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
			var jw = B.get_string_size(j, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 7
			_pis(Vector2(x + jw, k0 + 9), k[1], w - jw, 13, TX)
		k0 += 19
	if fo != null:            # dvojite nekomplikuju: tuknuti na fotku otevre prispevek
		if not cely:
			mista_tuk.append([_orez(Rect2(9, f, S.x - 18, fh)), _komentare.bind(p)])
	return h

func _komentare(p):
	T.sit.post = p
	T.otevri("kom")

func _sit():
	var S = size
	var y = 104.0 - T.sit.posun
	for p in T.sit.posty:
		y += _prispevek(p, y) + 8.0
	T.sit.konec = maxf(0.0, y + T.sit.posun - SPOD + 6.0)
	_hlava(Color.WHITE)
	_spodek(SPOD - 4, Color.WHITE)
	_pis(Vector2(26, 80), "Trolejka", 220, 27, RU, HORIZONTAL_ALIGNMENT_LEFT, B)
	draw_line(Vector2(26, 88), Vector2(142, 88), Color(RU, 0.35), 2.0, true)       # trolejovy drat pod nazvem
	_box(Rect2(S.x - 66, 54, 40, 34), RU, 12)
	draw_line(Vector2(S.x - 54, 71), Vector2(S.x - 38, 71), Color.WHITE, 3.0, true)
	draw_line(Vector2(S.x - 46, 63), Vector2(S.x - 46, 79), Color.WHITE, 3.0, true)
	mista_tuk.push_front([Rect2(S.x - 80, 44, 66, 52), T.otevri.bind("galerie" if not T.sit.fotky.is_empty() else "foto")])
	mista_tuk = mista_tuk.filter(func(q): return q[0].position.y >= 44.0)

func _kom():
	var S = size
	var p = T.sit.post
	if not p is Dictionary:
		return
	var y = 100.0 - T.chat_p
	y += _prispevek(p, y, true) + 8.0
	for k in p["kom"]:
		var h = maxf(44.0, _vyska(k[1], S.x - 118, 14) + 30.0)
		if y > 60 and y + 40 < SPOD:
			_foto(k[0], Vector2(42, y + 18), 15)
			_box(_orez(Rect2(66, y, S.x - 92, h - 6)), Color.WHITE, 14)
			_pis(Vector2(78, y + 17), "Já" if k[0] == "JÁ" else k[0], 200, 13, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
			_odst(Vector2(78, y + 20), k[1], S.x - 118, 14, TX)
		y += h + 4.0
	if p["kom"].is_empty():
		_pis(Vector2(0, y + 24), "Zatím bez komentářů. Napiš první!", S.x, 13, SE, HORIZONTAL_ALIGNMENT_CENTER)
	chat_max = maxf(0.0, y + T.chat_p - (size.y - 122.0))
	if T.sit.ceka.any(func(q): return q[1] == p):
		_pis(Vector2(28, minf(y + 14, size.y - 130)), "někdo píše…", 200, 12, SE)
	_hlava(Color.WHITE)
	_pis(Vector2(26, 78), "Příspěvek", 220, 20, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
	_spodek(size.y - 120, Color(0.945, 0.95, 0.96))
	_policko(RU)

# ------------------------------------------------------------ NOVINY
const NC = Color("9e1b2c")
func _rubrika(p, r):
	var c = T.nov.BARVY.get(r, TX)
	var w = B.get_string_size(r, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 14
	if p.y > 98.0 and p.y + 17 < SPOD:
		_box(Rect2(p, Vector2(w, 17)), c, 4)
		_pis(p + Vector2(0, 12.5), r, w, 10, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, B)

func _noviny():
	var S = size
	var N = T.nov
	var L = N.vydani(N.den)
	var x = 24.0
	var w = S.x - 48.0
	var y = 140.0 - N.posun
	for i in range(L.size()):
		var q = L[i]
		var fo = T.sit.foto(q["f"])
		if i == 0:                    # titulni clanek pres celou sirku
			var h0 = 0.0 if fo == null else w * 0.6
			var ht = _vyska(q["t"], w - 24, 21)
			var hp = _vyska(q["p"], w - 24, 14)
			var h = h0 + 34 + ht + hp + 18
			_box(_orez(Rect2(x - 8, y, w + 16, h)), Color.WHITE, 14)
			_obr(fo, Rect2(x - 8, y, w + 16, h0))
			_rubrika(Vector2(x + 4, y + h0 + 10), q["r"])
			_odst(Vector2(x + 4, y + h0 + 32), q["t"], w - 24, 21, TX, B)
			_odst(Vector2(x + 4, y + h0 + 36 + ht), q["p"], w - 24, 14, SE)
			mista_tuk.append([_orez(Rect2(x - 8, y, w + 16, h)), N.cti.bind(q)])
			y += h + 10
			continue
		var wt = w - (96.0 if fo != null else 12.0)
		var ht = _vyska(q["t"], wt, 15.5)
		var h = maxf(92.0 if fo != null else 0.0, 32 + ht + _vyska(q["p"], wt, 12.5) + 14)
		_box(_orez(Rect2(x - 8, y, w + 16, h)), Color.WHITE, 14)
		_rubrika(Vector2(x + 4, y + 10), q["r"])
		_odst(Vector2(x + 4, y + 30), q["t"], wt, 15.5, TX, B)
		_odst(Vector2(x + 4, y + 33 + ht), q["p"], wt, 12.5, SE)
		if fo != null:
			_obr(fo, Rect2(x + w - 82, y + 12, 78, h - 24))
		mista_tuk.append([_orez(Rect2(x - 8, y, w + 16, h)), N.cti.bind(q)])
		y += h + 10
	N.konec = maxf(0.0, y + N.posun - SPOD + 6.0)
	_hlava(Color.WHITE)
	draw_rect(Rect2(9, 96, S.x - 18, 36), Color.WHITE)
	_spodek(SPOD - 4, Color.WHITE)
	_pis(Vector2(0, 78), "TĚSTSKÉ NOVINY", S.x, 26, NC, HORIZONTAL_ALIGNMENT_CENTER, B)
	draw_line(Vector2(26, 88), Vector2(S.x - 26, 88), NC, 2.0, true)
	draw_line(Vector2(26, 92), Vector2(S.x - 26, 92), Color(NC, 0.5), 1.0, true)
	var d = int(T.H.vlaky.den)
	_pis(Vector2(0, 116), "%s, den %d  ·  vydání č. %d" % [T.den_jm(N.den), N.den, N.den], S.x, 13, TX, HORIZONTAL_ALIGNMENT_CENTER)
	mista_tuk = mista_tuk.filter(func(q): return q[0].size.y > 0.0).map(func(q): return [q[0].intersection(Rect2(0, 132, S.x, SPOD - 132)), q[1]]).filter(func(q): return q[0].size.y > 4.0)
	for q in [[-1, 34.0, N.den > maxi(1, d - N.ZPET)], [1, S.x - 34.0, N.den < d]]:
		if q[2]:
			draw_circle(Vector2(q[1], 112), 14, Color(NC, 0.12), true, -1.0, true)
			draw_polyline(PackedVector2Array([Vector2(q[1] - 3 * q[0], 106), Vector2(q[1] + 4 * q[0], 112), Vector2(q[1] - 3 * q[0], 118)]), NC, 2.6, true)
			mista_tuk.push_front([Rect2(q[1] - 26, 92, 52, 40), N.list.bind(q[0])])

func _clanek():
	var S = size
	var N = T.nov
	var q = N.clanek
	if q == null:
		return
	var fo = T.sit.foto(q["f"])
	var x = 26.0
	var w = S.x - 52.0
	var y = 104.0 - N.posun
	_box(_orez(Rect2(9, 96, S.x - 18, SPOD - 96)), Color.WHITE, 0)
	if fo != null:
		_obr(fo, Rect2(9, y - 8, S.x - 18, w * 0.64))
		y += w * 0.64 + 4
	_rubrika(Vector2(x, y), q["r"])
	y += 24
	y += _odst(Vector2(x, y), q["t"], w, 23, TX, B) + 6
	y += _odst(Vector2(x, y), q["p"], w, 15, Color(0.25, 0.27, 0.3), B) + 10
	for o in q["x"].split("\n"):
		y += _odst(Vector2(x, y), o, w, 15, TX) if o != "" else 10.0
	y += 14
	if y < SPOD - 16:
		_pis(Vector2(x, y + 10), "Redakce Těstských novin, den %d" % N.den, w, 12, SE)
	N.konec = maxf(0.0, y + N.posun + 30.0 - SPOD)
	_hlava(Color.WHITE)
	_spodek(SPOD - 4, Color.WHITE)
	_pis(Vector2(0, 78), "TĚSTSKÉ NOVINY", S.x, 20, NC, HORIZONTAL_ALIGNMENT_CENTER, B)

# ------------------------------------------------------------ FOTAK A GALERIE
func _fotak():
	var S = size
	var r = Rect2(9, 60, S.x - 18, (S.x - 18) * 1.25)
	if T.sit.sv != null:
		draw_texture_rect(T.sit.sv.get_texture(), r, false)
	for i in [1, 2]:
		draw_line(r.position + Vector2(r.size.x * i / 3.0, 0), r.position + Vector2(r.size.x * i / 3.0, r.size.y), Color(1, 1, 1, 0.25), 1.0)
		draw_line(r.position + Vector2(0, r.size.y * i / 3.0), r.position + Vector2(r.size.x, r.size.y * i / 3.0), Color(1, 1, 1, 0.25), 1.0)
	_box(Rect2(S.x * 0.5 - 27, r.end.y - 40, 54, 27), Color(0, 0, 0, 0.5), 13)
	_pis(Vector2(S.x * 0.5 - 27, r.end.y - 21), "%.1f×" % (tan(deg_to_rad(30.0)) / tan(deg_to_rad(T.sit.fov * 0.5))), 54, 13, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, B)
	_pis(Vector2(0, r.end.y + 24), "Táhni nahoru a dolů pro přiblížení", S.x, 12, Color(1, 1, 1, 0.6), HORIZONTAL_ALIGNMENT_CENTER)
	var c = Vector2(S.x * 0.5, r.end.y + 72)
	draw_circle(c, 34, Color.WHITE, true, -1.0, true)
	draw_circle(c, 30, Color(0.02, 0.02, 0.03), true, -1.0, true)
	draw_circle(c, 23 if T.sit.blesk > 0.0 else 27, Color.WHITE, true, -1.0, true)
	mista_tuk.append([Rect2(c - Vector2(46, 46), Vector2(92, 92)), T.sit.cvak])
	var g = Rect2(40, c.y - 25, 50, 50)
	_box(g.grow(2), Color(1, 1, 1, 0.5), 8)
	_box(g, Color(0.15, 0.15, 0.18), 7)
	if not T.sit.fotky.is_empty():
		_obr(T.sit.foto(T.sit.fotky[0]), Rect2(g.position, g.size))
	mista_tuk.append([g.grow(10), T.otevri.bind("galerie")])
	if T.sit.blesk > 0.0:
		draw_rect(r, Color(1, 1, 1, T.sit.blesk * 4.0))

func _galerie():
	var S = size
	var n = T.sit.fotky.size()
	var d = (S.x - 18 - 8) / 3.0
	for i in range(n):
		var r = Rect2(9 + (i % 3) * (d + 4), 100 + (i / 3) * (d + 4) - T.sit.posun, d, d)
		_obr(T.sit.foto(T.sit.fotky[i]), r)
		var o = _orez(r)
		if o.size.y > 20 and o.end.y > 100:
			mista_tuk.append([o, func(): T.sit.foto_i = i; T.otevri("fotka")])
	T.sit.konec = maxf(0.0, 100 + ((n + 2) / 3) * (d + 4) - SPOD)
	_hlava(Color(0.945, 0.95, 0.96))
	_pis(Vector2(26, 82), "Galerie", 200, 25, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
	_pis(Vector2(S.x - 130, 80), "%d / %d" % [n, T.sit.MAX], 104, 13, SE, HORIZONTAL_ALIGNMENT_RIGHT)
	_spodek(SPOD - 4, Color(0.945, 0.95, 0.96))
	if n == 0:
		_pis(Vector2(0, 300), "Zatím tu nic není.", S.x, 16, TX, HORIZONTAL_ALIGNMENT_CENTER, B)
		_box(Rect2(S.x * 0.5 - 80, 324, 160, 46), MO, 23)
		_pis(Vector2(S.x * 0.5 - 80, 353), "Otevřít foťák", 160, 15, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, B)
		mista_tuk.append([Rect2(S.x * 0.5 - 80, 320, 160, 54), T.otevri.bind("foto")])

func _fotka():
	var S = size
	if T.sit.fotky.is_empty():
		return
	var f = T.sit.fotky[clampi(T.sit.foto_i, 0, T.sit.fotky.size() - 1)]
	_pis(Vector2(26, 82), "Nový příspěvek" if T.strana == "popis" else "Fotka", 300, 25, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
	_obr(T.sit.foto(f), Rect2(9, 104, S.x - 18, (S.x - 18) * 1.25))
	if T.strana == "popis":
		_policko(RU)
		return
	for q in [["Dát na Trolejku", RU, 24.0, 196.0, func(): T.sit.post = f; T.otevri("popis")], ["Smazat", CE, 232.0, 116.0, func(): T.sit.smaz(f); T.otevri("galerie")]]:
		var r = Rect2(q[2], 570, q[3], 48)
		_box(r, q[1] if q[2] < 100 else Color.WHITE, 24)
		_pis(Vector2(r.position.x, r.position.y + 30), q[0], r.size.x, 15, Color.WHITE if q[2] < 100 else q[1], HORIZONTAL_ALIGNMENT_CENTER, B)
		mista_tuk.append([r, q[4]])

# ------------------------------------------------------------ TROLEJHAD
func _had():
	var S = size
	var X = T.sit
	var b = Color.WHITE
	_pis(Vector2(28, 80), "Trolejhad", 200, 24, b, HORIZONTAL_ALIGNMENT_LEFT, B)
	_pis(Vector2(S.x - 158, 68), "Cestující: %d" % X.body, 130, 14, b, HORIZONTAL_ALIGNMENT_RIGHT, B)
	_pis(Vector2(S.x - 158, 86), "Rekord: %d" % X.rekord, 130, 12, Color(1, 1, 1, 0.65), HORIZONTAL_ALIGNMENT_RIGHT)
	var c = 27.0
	var o = Vector2((S.x - X.HX * c) * 0.5, 110)
	_box(Rect2(o - Vector2(4, 4), Vector2(X.HX, X.HY) * c + Vector2(8, 8)), Color(0.27, 0.3, 0.34), 12)
	for x in range(1, X.HX):
		draw_dashed_line(o + Vector2(x * c, 0), o + Vector2(x * c, X.HY * c), Color(1, 1, 1, 0.07), 1.0, 7.0)
	for y in range(1, X.HY):
		draw_dashed_line(o + Vector2(0, y * c), o + Vector2(X.HX * c, y * c), Color(1, 1, 1, 0.07), 1.0, 7.0)
	if not X.had.is_empty():
		# cekajici cestujici
		var j = o + (Vector2(X.jidlo) + Vector2(0.5, 0.5)) * c
		draw_circle(j + Vector2(0, -6), 4.5, Color(0.95, 0.78, 0.65), true, -1.0, true)
		_box(Rect2(j + Vector2(-6, -1), Vector2(12, 12)), Color(0.95, 0.65, 0.1), 4)
		for i in range(X.had.size() - 1, -1, -1):        # clanky trolejbusu
			var p = o + Vector2(X.had[i]) * c
			if i > 0:
				var q = o + Vector2(X.had[i - 1]) * c
				draw_line(p + Vector2(c, c) * 0.5, q + Vector2(c, c) * 0.5, Color(0.12, 0.12, 0.14), 13.0)
			_box(Rect2(p + Vector2(2.5, 2.5), Vector2(c - 5, c - 5)), Color(0.85, 0.16, 0.14) if i == 0 else Color(0.92, 0.9, 0.84), 6)
			_box(Rect2(p + Vector2(7, 7), Vector2(c - 14, c - 14)), Color(0.55, 0.8, 0.95) if i == 0 else Color(0.85, 0.16, 0.14), 3)
	if not X.hraje:
		_box(Rect2(o - Vector2(4, 4), Vector2(X.HX, X.HY) * c + Vector2(8, 8)), Color(0, 0, 0, 0.55), 12)
		var y = o.y + 150
		_pis(Vector2(0, y), "Konec jízdy!" if not X.had.is_empty() else "Svez co nejvíc lidí", S.x, 23, b, HORIZONTAL_ALIGNMENT_CENTER, B)
		_pis(Vector2(0, y + 28), "Cestujících: %d" % X.body if not X.had.is_empty() else "Zatáčej přejetím prstu", S.x, 14, Color(1, 1, 1, 0.8), HORIZONTAL_ALIGNMENT_CENTER)
		var r = Rect2(S.x * 0.5 - 70, y + 54, 140, 50)
		_box(r, ZE, 25)
		_pis(Vector2(r.position.x, r.position.y + 32), "Znovu" if not X.had.is_empty() else "Hrát", 140, 18, b, HORIZONTAL_ALIGNMENT_CENTER, B)
		mista_tuk.append([r.grow(8), X.had_start])
	else:
		_pis(Vector2(0, o.y + X.HY * c + 34), "Přejížděj prstem po displeji", S.x, 13, Color(1, 1, 1, 0.6), HORIZONTAL_ALIGNMENT_CENTER)

func _hovor():
	var vola = T.strana == "vola"
	if not vola and T.hovor == null or vola and T.prichozi == null:
		return
	var S = size
	var kdo = T.prichozi["kdo"] if vola else T.hovor["kdo"]
	var h = T.hovor
	var toci = vola or h["zvedne"] > 0.0
	var b = Color.WHITE
	var c = Vector2(S.x * 0.5, 230.0 if toci else 90.0)
	var r = 72.0 if toci else 34.0
	if toci:
		for i in range(3):
			var f = fmod(T.H.vlaky.cas_r * 0.6 + i / 3.0, 1.0)
			draw_arc(c, r + f * 50.0, 0, TAU, 48, Color(1, 1, 1, 0.35 * (1.0 - f)), 2.5, true)
	draw_circle(c, r + 2.5, Color(1, 1, 1, 0.9), true, -1.0, true)
	_foto(kdo, c, r)
	_pis(Vector2(0, c.y + r + (38 if toci else 26)), T.jm_hezky(kdo), S.x, 30 if toci else 19, b, HORIZONTAL_ALIGNMENT_CENTER, B)
	var s = "Příchozí hovor" if vola else ("Vytáčím…" if toci else "%d:%02d" % [int(h["t"]) / 60, int(h["t"]) % 60])
	_pis(Vector2(0, c.y + r + (62 if toci else 43)), s, S.x, 16 if toci else 12, Color(1, 1, 1, 0.75), HORIZONTAL_ALIGNMENT_CENTER)
	if vola:
		for q in [["th_ne", CE, "Odmítnout", 2.36], ["th_ano", ZE, "Přijmout", 0.0]]:
			var m = T.mista[q[0]].get_center() - Vector2(0, 10)
			draw_circle(m, 35.0 if _je(q[0]) else 38.0, q[1], true, -1.0, true)
			_sluch(m, 1.0, b, q[3])
			_pis(m + Vector2(-60, 60), q[2], 120, 13, b, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var m = T.mista["th_konec"].get_center()
	draw_circle(m, 25.0 if _je("th_konec") else 27.0, CE, true, -1.0, true)
	_sluch(m, 0.8, b, 2.36)
	if toci:
		return
	var y = c.y + r + 54.0
	if h["moje"] != "":
		var w = F.get_string_size(h["moje"], HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		_box(Rect2(S.x - 44 - w, y, w + 22, 25), MO, 12)
		_pis(Vector2(S.x - 33 - w, y + 17), h["moje"], -1, 12, b)
		y += 30.0
	var v = 15
	while v > 10 and F.get_multiline_string_size(h["rekl"], HORIZONTAL_ALIGNMENT_LEFT, S.x - 72, v).y + 18 > dole - y:
		v -= 1
	var ts = F.get_multiline_string_size(h["rekl"], HORIZONTAL_ALIGNMENT_LEFT, S.x - 72, v)
	_box(Rect2(22, y, minf(ts.x, S.x - 72) + 28, ts.y + 16), Color(0.97, 0.97, 0.98), 15)
	draw_multiline_string(F, Vector2(36, y + 8 + F.get_ascent(v)), h["rekl"], HORIZONTAL_ALIGNMENT_LEFT, S.x - 72, v, -1, TX)
	for i in range(T.R.size()):
		var q = T.mista["tr_%d" % i].grow_individual(0, -2, 0, -2)
		_box(q, Color(1, 1, 1, 0.34 if _je("tr_%d" % i) else 0.17), 17)
		_pis(Vector2(q.position.x, q.position.y + 23), T.R[i]["a"], q.size.x, 14, b, HORIZONTAL_ALIGNMENT_CENTER)

func _sluch(p, m, c, ot = 0.0):
	# telefonni sluchatko
	draw_set_transform(p, ot, Vector2(m, m))
	var P = PackedVector2Array()
	for i in range(13):
		P.append(Vector2(11, -11) + Vector2.from_angle(PI * (0.56 + 0.38 * i / 12.0)) * 21.5)
	draw_polyline(P, c, 6.5, true)
	for q in [[Vector2(-9.5, -9.5), 0.35], [Vector2(9.5, 9.5), 0.35 + PI * 0.5]]:
		var K = PackedVector2Array()
		for o in _oblast(Rect2(-4.6, -6.2, 9.2, 12.4), 3.2):
			K.append(q[0] + o.rotated(-q[1]))
		draw_colored_polygon(K, c)
	draw_set_transform(Vector2.ZERO)

func _ikona(k, p):
	var b = Color(1, 1, 1)
	var z = T.APKY.filter(func(q): return q[0] == k)[0][2]
	match k:
		"volat":
			for q in [0]:
				var P = PackedVector2Array()
				for i in range(13):
					P.append(Vector2(15, -15) + Vector2.from_angle(PI * (0.56 + 0.38 * i / 12.0)) * 29.0)
				draw_polyline(P, b, 9.0, true)
				for o in [[Vector2(-13, -13), 0.35], [Vector2(13, 13), 0.35 + PI * 0.5]]:
					var K = PackedVector2Array()
					for w in _oblast(Rect2(-6.4, -8.6, 12.8, 17.2), 4.4):
						K.append(o[0] + w.rotated(-o[1]))
					draw_colored_polygon(K, b)
		"zpravy":
			_box(Rect2(p + Vector2(-23, -20), Vector2(46, 33)), b, 14)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-14, 9), p + Vector2(0, 11), p + Vector2(-17, 21)]), b)
			for i in range(3):
				draw_circle(p + Vector2(-10 + i * 10, -4), 3, z, true, -1.0, true)
		"sef":
			_box(Rect2(p + Vector2(-17, -22), Vector2(34, 44)), b, 5)
			_box(Rect2(p + Vector2(-11, -16), Vector2(22, 8)), z, 2)
			for i in range(3):
				_box(Rect2(p + Vector2(-11, -3 + i * 7), Vector2(22 if i < 2 else 12, 3)), Color(z, 0.75), 1)
		"rady":
			_vuz(p, 1.0, b, z, true)
		"prace":
			_box(Rect2(p + Vector2(-9, -19), Vector2(18, 14)), Color(0, 0, 0, 0), 4, b, 4)
			_box(Rect2(p + Vector2(-22, -11), Vector2(44, 30)), b, 6)
			draw_rect(Rect2(p + Vector2(-22, 2), Vector2(44, 2.6)), z)
			_box(Rect2(p + Vector2(-4, -1), Vector2(8, 9)), z, 2)
		"domov":
			draw_colored_polygon(PackedVector2Array([p + Vector2(-26, 1), p + Vector2(0, -23), p + Vector2(26, 1)]), b)
			_box(Rect2(p + Vector2(-18, -3), Vector2(36, 24)), b, 4)
			_box(Rect2(p + Vector2(-6, 6), Vector2(12, 15)), z, 2)
		"mapa":
			draw_circle(p + Vector2(0, -7), 15, b, true, -1.0, true)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-13.4, 0), p + Vector2(13.4, 0), p + Vector2(0, 23)]), b)
			draw_circle(p + Vector2(0, -7), 6, CE, true, -1.0, true)
		"vozy":
			_vuz(p, 1.0, b, z, false)
		"budik":
			for x in [-1, 1]:
				draw_circle(p + Vector2(x * 15, -17), 6, b, true, -1.0, true)
				draw_line(p + Vector2(x * 11, 14), p + Vector2(x * 16, 21), b, 4.0, true)
			draw_circle(p, 20, z, true, -1.0, true)
			draw_circle(p, 18, b, true, -1.0, true)
			draw_line(p, p + Vector2(0, -11), TX, 3.0, true)
			draw_line(p, p + Vector2(8, 4), CE, 3.0, true)
		"penize":
			_box(Rect2(p + Vector2(-23, -15), Vector2(46, 32)), b, 7)
			_box(Rect2(p + Vector2(5, -5), Vector2(19, 12)), z, 6)
			draw_circle(p + Vector2(12, 1), 3, b, true, -1.0, true)
		"pocasi":
			draw_circle(p + Vector2(-7, -8), 12, Color(1, 0.85, 0.25), true, -1.0, true)
			for q in [[-8, 9, 9], [4, 4, 12], [15, 10, 8]]:
				draw_circle(p + Vector2(q[0], q[1]), q[2], b, true, -1.0, true)
			_box(Rect2(p + Vector2(-9, 9), Vector2(24, 9)), b, 2)
		"sit":
			_srdce(p + Vector2(0, 4), 1.05, b, true)
			draw_line(p + Vector2(-24, -19), p + Vector2(24, -19), b, 3.0, true)
		"foto":
			_box(Rect2(p + Vector2(-10, -19), Vector2(20, 12)), b, 4)
			_box(Rect2(p + Vector2(-23, -13), Vector2(46, 32)), b, 8)
			draw_circle(p + Vector2(0, 3), 11, z, true, -1.0, true)
			draw_circle(p + Vector2(0, 3), 7, Color(0.45, 0.7, 0.95), true, -1.0, true)
		"galerie":
			_box(Rect2(p + Vector2(-22, -18), Vector2(44, 36)), b, 7)
			draw_circle(p + Vector2(10, -8), 4.5, Color(1, 0.8, 0.2), true, -1.0, true)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-18, 13), p + Vector2(-6, -5), p + Vector2(5, 13)]), Color(0.2, 0.6, 0.35))
			draw_colored_polygon(PackedVector2Array([p + Vector2(-2, 13), p + Vector2(8, 1), p + Vector2(18, 13)]), Color(0.3, 0.72, 0.45))
		"had":
			for q in [[-17, 10], [-17, -4], [-3, -4], [11, -4]]:
				_box(Rect2(p + Vector2(q[0] - 7, q[1] - 7), Vector2(13, 13)), b if q[0] < 11 else CE, 4)
			draw_circle(p + Vector2(11, 13), 5, Color(1, 0.8, 0.2), true, -1.0, true)
		"noviny":
			_box(Rect2(p + Vector2(-20, -21), Vector2(40, 42)), b, 4)
			_box(Rect2(p + Vector2(-15, -16), Vector2(30, 6)), z, 1)
			_box(Rect2(p + Vector2(-15, -6), Vector2(14, 12)), z, 1)
			for i in range(3):
				_box(Rect2(p + Vector2(3, -6 + i * 5), Vector2(12, 2.4)), Color(z, 0.7), 1)
				if i < 2:
					_box(Rect2(p + Vector2(-15, 10 + i * 5), Vector2(30, 2.4)), Color(z, 0.7), 1)
		"smlouvy":
			_box(Rect2(p + Vector2(-17, -22), Vector2(34, 44)), b, 4)
			for i in range(4):
				_box(Rect2(p + Vector2(-11, -15 + i * 6), Vector2(22 if i < 3 else 13, 2.6)), Color(z, 0.75), 1)
			draw_polyline(PackedVector2Array([p + Vector2(-10, 15), p + Vector2(-5, 9), p + Vector2(-3, 16), p + Vector2(3, 11), p + Vector2(10, 14)]), CE, 2.2, true)
		"kalendar":
			_box(Rect2(p + Vector2(-20, -19), Vector2(40, 40)), b, 7)
			_box(Rect2(p + Vector2(-20, -19), Vector2(40, 12)), Color(0.55, 0.08, 0.08), 5)
			_pis(p + Vector2(-20, 15), str(int(T.H.vlaky.den)), 40, 21, TX, HORIZONTAL_ALIGNMENT_CENTER, B)
		"svit":
			var a = T.svitilna != null and T.svitilna.visible
			if a:
				for x in [-10, 0, 10]:
					draw_line(p + Vector2(x, -22), p + Vector2(x * 1.6, -31), Color(1, 0.95, 0.4), 3.5, true)
			var c = Color(1, 0.95, 0.4) if a else b
			draw_colored_polygon(PackedVector2Array([p + Vector2(-13, -18), p + Vector2(13, -18), p + Vector2(7, -4), p + Vector2(-7, -4)]), c)
			_box(Rect2(p + Vector2(-7, -5), Vector2(14, 28)), b, 4)
			_box(Rect2(p + Vector2(-2.5, 2), Vector2(5, 8)), z, 2)

# ------------------------------------------------------------ SMLOUVY A KALENDAR
func _cast(k):
	# 12345 -> 12 345
	var s = str(absi(k))
	for i in range(s.length() - 3, 0, -3):
		s = s.insert(i, " ")
	return ("-" if k < 0 else "") + s + " Kč"

func _knof(r, s, c, fn, v = 15):
	_box(r, c, 14)
	_pis(Vector2(r.position.x + 6, r.get_center().y + 5), s, r.size.x - 12, v, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, B)
	mista_tuk.append([r, fn])

func _smlouvy():
	var S = size
	var M = T.H.sml
	_pis(Vector2(26, 82), "Smlouvy", S.x - 52, 26, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
	var r = Rect2(16, 96, S.x - 32, 112)
	var dl = M.dluh()
	_prechod(r, 18, Color(0.7, 0.16, 0.14) if dl > 0 else Color(0.16, 0.42, 0.62), Color(0.45, 0.08, 0.1) if dl > 0 else Color(0.08, 0.22, 0.4))
	var b = Color.WHITE
	if dl > 0:
		var s = dl + (M.ZNOVU if M.odpojeno else 0)
		_pis(r.position + Vector2(16, 26), "Dlužíš%s" % (" i za nové zapojení" if M.odpojeno else ""), 300, 14, b)
		_pis(r.position + Vector2(16, 56), _cast(s), 200, 27, b, HORIZONTAL_ALIGNMENT_LEFT, B)
		_knof(Rect2(r.end.x - 128, r.position.y + 30, 114, 38), "ZAPLATIT", ZE, M.zaplat)
	elif M.mam.is_empty():
		_pis(r.position + Vector2(16, 34), "Zatím nemáš žádnou smlouvu", 310, 18, b, HORIZONTAL_ALIGNMENT_LEFT, B)
		_pis(r.position + Vector2(16, 58), "Začni podnájmem bytu ve městě.", 310, 13, b)
	else:
		_pis(r.position + Vector2(16, 26), "Vyúčtování v den %d (za %d dní)" % [M.dalsi, maxi(0, M.dalsi - M.den())], 300, 14, b)
		_pis(r.position + Vector2(16, 56), "asi " + _cast(M.odhad()) if M.odhad() >= 0 else "dostaneš " + _cast(-M.odhad()), 300, 25, b, HORIZONTAL_ALIGNMENT_LEFT, B)
	_pis(r.position + Vector2(16, 94), "Platit samo z účtu", 200, 14, b)
	var z = Rect2(r.end.x - 66, r.position.y + 76, 50, 26)
	_box(z, ZE if M.inkaso else Color(1, 1, 1, 0.3), 13)
	draw_circle(Vector2(z.end.x - 13 if M.inkaso else z.position.x + 13, z.get_center().y), 10.5, b, true, -1.0, true)
	mista_tuk.append([z.grow(8), M.prepni_inkaso])
	var y = 218.0
	for k in M.PORADI:
		var q = Rect2(16, y, S.x - 32, 49)
		var a = M.mam.has(k)
		_box(q, Color.WHITE, 14)
		draw_circle(Vector2(42, y + 25), 14, ZE if a else Color(0.8, 0.82, 0.85), true, -1.0, true)
		if a:
			draw_polyline(PackedVector2Array([Vector2(35, y + 25), Vector2(40, y + 31), Vector2(49, y + 19)]), b, 3.0, true)
		_pis(Vector2(68, y + 21), M.TX[k][0], S.x - 190, 15, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
		var p = M.TX[k][3]
		if a and M.kwh.has(k):
			p = "%s · %.1f kWh" % [M.DODAV[int(M.mam[k]["typ"])][0], M.kwh[k]] if not M.odpojeno else "ODPOJENO kvůli dluhu"
		elif a and M.litry.has(k):
			p = "spotřeba %d litrů" % int(M.litry[k]) if not M.odpojeno else "ODPOJENO kvůli dluhu"
		elif a:
			p = "platí od dne %d" % int(M.mam[k]["od"])
		_pis(Vector2(68, y + 40), p, S.x - 106, 12.5, SE)
		_pis(Vector2(S.x - 142, y + 21), M.TX[k][2], 114, 12, ZE if k == "rekl" else MO, HORIZONTAL_ALIGNMENT_RIGHT)
		mista_tuk.append([q, T.smlouva.bind(k)])
		y += 53.0

func _smlouva():
	var S = size
	var M = T.H.sml
	var k = M.vybrana
	var q = M.TX[k]
	var a = M.mam.has(k)
	var r = Rect2(20, 54, S.x - 40, 500)
	_box(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.12), 6)
	_box(r, Color(0.995, 0.985, 0.95), 5)
	var x = r.position.x + 20
	var w = r.size.x - 40
	_pis(Vector2(x, 88), "SMLOUVA", w, 13, SE, HORIZONTAL_ALIGNMENT_CENTER, B)
	_pis(Vector2(x, 116), q[0], w, 22, TX, HORIZONTAL_ALIGNMENT_CENTER, B)
	_pis(Vector2(x, 138), q[1] if not k in M.kwh or not a else M.DODAV[int(M.mam[k]["typ"])][0], w, 14, MO, HORIZONTAL_ALIGNMENT_CENTER)
	draw_line(Vector2(x, 152), Vector2(x + w, 152), Color(0, 0, 0, 0.2), 1.0)
	var y = 164.0
	_odst(Vector2(x, y), q[3], w, 14, SE)
	y += _vyska(q[3], w, 14) + 12
	for i in range(q[4].size()):
		_pis(Vector2(x, y + 15), "%d." % (i + 1), 20, 14.5, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
		_odst(Vector2(x + 22, y), q[4][i], w - 22, 14.5, TX)
		y += _vyska(q[4][i], w - 22, 14.5) + 11
	draw_line(Vector2(x, 520), Vector2(x + 130, 520), Color(0, 0, 0, 0.35), 1.0)
	draw_line(Vector2(x + w - 130, 520), Vector2(x + w, 520), Color(0, 0, 0, 0.35), 1.0)
	_pis(Vector2(x, 538), "dodavatel" if k != "byt" else "pronajímatel", 130, 11, SE, HORIZONTAL_ALIGNMENT_CENTER)
	_pis(Vector2(x + w - 130, 538), "ty" + (", den %d" % int(M.mam[k]["od"]) if a else ""), 130, 11, SE, HORIZONTAL_ALIGNMENT_CENTER)
	_podpis(Vector2(x + 18, 512), 3)
	if a:
		_podpis(Vector2(x + w - 112, 512), 7)
		var c = Color(0.7, 0.16, 0.14)
		var v = "OPRAVDU VYPOVĚDĚT?" if M.jistota == k else "VYPOVĚDĚT"
		if k == "byt":
			_knof(Rect2(20, 568, S.x * 0.5 - 26, 46), "PŘED DŮM", MO, M.domu)
			_knof(Rect2(S.x * 0.5 + 6, 568, S.x * 0.5 - 26, 46), v, c, M.vypovez.bind(k), 13)
		else:
			_knof(Rect2(20, 568, S.x - 40, 46), v, c, M.vypovez.bind(k))
	elif M.proc_ne(k) != "":
		_box(Rect2(20, 568, S.x - 40, 46), Color(0.62, 0.64, 0.68), 14)
		_pis(Vector2(26, 596), M.proc_ne(k), S.x - 52, 14, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, B)
	elif k in M.kwh:
		for i in [0, 1]:
			_knof(Rect2(20 + i * (S.x * 0.5 - 14), 568, S.x * 0.5 - 26, 46), M.DODAV[i][0], [MO, ZE][i], M.podepis.bind(k, i), 14)
	else:
		_knof(Rect2(20, 568, S.x - 40, 46), "PODEPSAT", ZE, M.podepis.bind(k))

func _podpis(p, n):
	var L = PackedVector2Array()
	for i in range(40):
		var u = i / 39.0
		L.append(p + Vector2(u * 92.0 + 6.0 * sin(u * 21.0 + n), -9.0 + 9.0 * sin(u * 17.0 + n * 2.0) * (1.0 - 0.6 * u)))
	draw_polyline(L, Color(0.08, 0.16, 0.55), 1.8, true)

var kal_pam = [-1, -1, []]       # titulky vybraneho dne

func _kalendar():
	var S = size
	var N = T.nov
	var dn = int(T.H.vlaky.den)
	var od = T.kal_str * 35 + 1
	_pis(Vector2(26, 82), "Kalendář", 200, 26, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
	for q in [[-1, S.x - 88, T.kal_str > 0], [1, S.x - 42, T.kal_str < 27]]:
		if q[2]:
			draw_circle(Vector2(q[1], 74), 17, Color(CE, 0.12), true, -1.0, true)
			draw_polyline(PackedVector2Array([Vector2(q[1] - 3 * q[0], 67), Vector2(q[1] + 4 * q[0], 74), Vector2(q[1] - 3 * q[0], 81)]), CE, 2.6, true)
			mista_tuk.append([Rect2(q[1] - 23, 50, 46, 46), T.kal_list.bind(q[0])])
	_box(Rect2(16, 100, S.x - 32, 254), Color.WHITE, 18)
	var kr = (S.x - 44) / 7.0
	for i in range(7):
		_pis(Vector2(22 + i * kr, 120), ["Po", "Út", "St", "Čt", "Pá", "So", "Ne"][i], kr, 12, SE, HORIZONTAL_ALIGNMENT_CENTER, B)
	for i in range(35):
		var d = od + i
		var c = Vector2(22 + (i % 7 + 0.5) * kr, 148 + (i / 7) * 45)
		if d == T.kal_den:
			draw_circle(c, 19, CE, true, -1.0, true)
		if d == dn:
			draw_arc(c, 20, 0, TAU, 32, MO, 2.6, true)
		elif d == T.H.cesta:
			draw_arc(c, 20, 0, TAU, 32, ZE, 2.6, true)
		_pis(Vector2(c.x - 20, c.y + 5), str(d), 40, 16, Color.WHITE if d == T.kal_den else (TX if i % 7 < 5 else CE), HORIZONTAL_ALIGNMENT_CENTER, B if d == dn else F)
		if N.KOLEJE.has(d) or N.STAVBY.has(d) or N.STAVBY2.has(d) or N.STAVBY3.has(d) or N.STAVBY4.has(d):
			draw_circle(c + Vector2(0, 13), 2.4, Color.WHITE if d == T.kal_den else Color(0.95, 0.6, 0.05), true, -1.0, true)
		mista_tuk.append([Rect2(c - Vector2(kr * 0.5, 22), Vector2(kr, 45)), T.kal_vyber.bind(d)])
	var d = T.kal_den
	if kal_pam[0] != d or kal_pam[1] != dn:
		kal_pam = [d, dn, N.vydani(d).slice(0, 3).map(func(x): return x["t"])]
	_box(Rect2(16, 364, S.x - 32, 142), Color.WHITE, 18)
	_pis(Vector2(32, 390), "Den %d, %s%s" % [d, T.den_jm(d), ", dnes" if d == dn else (", odtud jsi přišel" if d == T.H.cesta else "")], S.x - 64, 17, TX, HORIZONTAL_ALIGNMENT_LEFT, B)
	for i in range(kal_pam[2].size()):
		draw_circle(Vector2(37, 413 + i * 24), 3, CE, true, -1.0, true)
		_pis(Vector2(48, 418 + i * 24), kal_pam[2][i], S.x - 82, 13.5, TX)
	_pis(Vector2(32, 494), "Podle novin z toho dne.", S.x - 64, 11, SE)
	var ces = T.H.cesta
	if d == dn and ces < 0:
		_odst(Vector2(24, 520), "Vyber den a podívej se, jak to tam vypadá. Tvoje hra tu počká a pak se do ní vrátíš.", S.x - 48, 14, SE)
	elif d != dn:
		_knof(Rect2(20, 516, S.x - 40, 46), "VRÁTIT SE DO DNE %d" % ces if d == ces else "PŘENÉST SE DO DNE %d" % d, ZE if d == ces else CE, T.kal_jdi)
	if ces >= 0:
		if d != ces:
			_knof(Rect2(20, 570, S.x * 0.5 - 26, 44), "ZPÁTKY DO DNE %d" % ces, ZE, T.H.cesta_zpet, 13)
		_knof(Rect2(S.x * 0.5 + 6, 570, S.x * 0.5 - 26, 44), "OPRAVDU ZŮSTAT?" if T.kal_jist else "ZŮSTAT TADY", Color(0.35, 0.38, 0.44), T.kal_zustan, 13)
