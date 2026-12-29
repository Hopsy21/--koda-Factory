extends Control
# MAPA: maly vyrez v rohu, nebo cela mapa na posouvani a priblizovani
var H = null
var velka = false
var zv = 0.9                  # pixelu na metr
var stred = Vector2.ZERO
var L = []                    # [body, sirka, barva, uzavrena]
var t = 0.0

func priprav(hra, v):
	H = hra
	velka = v
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if velka:
		zv = 1.7
	var s = Color(0.62, 0.64, 0.66)
	for q in [[H._okruh(0.0, 4.0), true], [H._ctvrt(0.0), true], [_u(H.CT23), false], [[Vector2(114, 112), Vector2(170, 112)], false], [[H.ROVNE[4][0], H.ROVNE[4][1]], false], [[H.ROVNE[5][0], H.ROVNE[5][1]], false], [_u(H.CT4), false], [H._okruh(0.0, 2.0, H.HR12), true], [[Vector2(-1430, 150), Vector2(-1430, 330)], false], [H.vlaky._dalnice_body(-238.0, -1300.0), false], [[Vector2(H.kraj.BX, 134), Vector2(H.kraj.BX, 408)], false], [[Vector2(-1560, 262), Vector2(-1670, 262)], false], [[Vector2(104, -17), Vector2(36, -17)], false], [Array(H.mesto.P), false], [[Vector2(88.5, 46.5), Vector2(108.7, 27.3)], false]]:
		var p = PackedVector2Array(q[0])
		if q[1]:
			p.append(p[0])
		L.append([p, 9.0, s])
	for o in H.osada.osy:
		L.append([PackedVector2Array(o), 9.0, s])
	for c in [H.osada.Kolejov.SEVER, H.osada.Kolejov.STRED]:      # rozkopane ulice
		L.append([PackedVector2Array(H.osada._obl(c)), 9.0, Color(0.62, 0.42, 0.24)])
	for k in H.osada.okruhy():
		var p = PackedVector2Array(H._okruh(0.0, 2.0, k))
		p.append(p[0])
		L.append([p, 9.0, s])

func _u(k):
	# ulice, ktere usti kolmo do severni spolecne ulice
	return [Vector2(k[0], k[2])] + Array(H._okruh(0.0, 2.0, k)).filter(func(b): return b.y > k[2] + k[4] + 1.0) + [Vector2(k[1], k[2])]

func _process(delta):
	if not is_visible_in_tree():
		return
	t += delta
	if t > (0.25 if H.easy else 0.08) or velka:
		t = 0.0
		queue_redraw()

func bod(p):
	return size * 0.5 + (p - stred) * zv

func zpet(b):
	return (b - size * 0.5) / zv + stred

func _obd(a, b, c):
	draw_rect(Rect2(bod(a), (b - a) * zv), c)

func _draw():
	var p3 = H.mesto._kde()
	var ja = Vector2(p3.x, p3.z)
	if not velka:
		stred = ja
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.2, 0.32, 0.17, 0.97 if velka else 0.82))
	_obd(H.OFF.position, H.OFF.end, Color(0.36, 0.29, 0.17))
	_obd(H.mesto.VRAK.position, H.mesto.VRAK.end, Color(0.42, 0.3, 0.2))
	draw_circle(bod(H.mesto.DERBY), 42 * zv, Color(0.3, 0.19, 0.1))
	draw_circle(bod(Vector2(-128, -26)), 8.5 * zv, Color(0.3, 0.45, 0.6))
	for b in [[Vector2(-28, -19), Vector2(28, 17), Color(0.55, 0.2, 0.15)], [Vector2(41, -10), Vector2(69, 18), Color(0.7, 0.55, 0.15)], [Vector2(-70, -18), Vector2(-36, 6), Color(0.55, 0.2, 0.15)], [Vector2(-233, 70), Vector2(-218, 82), Color(0.75, 0.15, 0.1)]]:
		_obd(b[0], b[1], b[2])
	for q in L:
		var b = PackedVector2Array()
		for x in q[0]:
			b.append(bod(x))
		draw_polyline(b, q[2], maxf(3.0, q[1] * zv))
	var F = ThemeDB.fallback_font
	var W = H.vlaky
	var ko = PackedVector2Array()
	for i in range(0, W.B.size(), 12):
		ko.append(bod(W.B[i]))
	ko.append(ko[0])
	draw_polyline(ko, Color(0.08, 0.08, 0.1), 5.0 if velka else 3.5)
	draw_polyline(ko, Color(0.85, 0.85, 0.85), 1.5)
	for R in [W.K[3]["A"], W.K[3]["Z"]]:
		var sv = PackedVector2Array()
		for i in range(0, R.size(), 12):
			sv.append(bod(R[i]))
		draw_polyline(sv, Color(0.08, 0.08, 0.1), 5.0 if velka else 3.5)
		draw_polyline(sv, Color(0.85, 0.85, 0.85), 1.5)
	for v in W.vlaky:
		if v.get("skr", false):
			continue
		var bv = {"r": Color(0.2, 0.75, 1.0), "os": Color(1, 0.9, 0.15), "tur": Color(1, 0.35, 0.35), "sys": Color(1, 0.2, 0.75), "rs": Color(0.2, 0.75, 1.0), "oss": Color(1, 0.9, 0.15)}[v["typ"]]
		for q in [v["pul"] * 0.5, -v["pul"] * 0.5]:
			draw_circle(bod(W.poloha(v, q)), 7.0 if velka else 4.5, Color(1, 0, 0) if v["stav"] == "vrak" else bv)
		if velka:
			var o = bod(W.poloha(v, 0.0)) + Vector2(-20, -12)
			draw_string_outline(F, o, v["cislo"], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 5, Color(0, 0, 0, 0.8))
			draw_string(F, o, v["cislo"], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, bv)
	for n in W.npc:
		var x = n["b"].global_position
		draw_circle(bod(Vector2(x.x, x.z)), 4.0 if velka else 2.5, Color(0.75, 0.55, 0.95))
	if H.mesto.cil_ted() != "" and H.mesto.nav_cesta.size() > 0:
		var b = PackedVector2Array([bod(ja)])
		for x in H.mesto.nav_cesta:
			b.append(bod(x))
		draw_polyline(b, Color(0.1, 0.95, 0.45), 4.0)
	if H.uzav != null and H.uzav.ted >= 0:          # rozkopana silnice
		var k = bod(H.uzav.U[H.uzav.ted][1])
		var r = 11.0 if velka else 6.0
		draw_circle(k, r * 1.25, Color(1, 0.75, 0.1))
		for s in [-1.0, 1.0]:
			draw_line(k + Vector2(-r, -r * s) * 0.7, k + Vector2(r, r * s) * 0.7, Color(0.8, 0.05, 0.05), 4.0 if velka else 2.5)
	var tm = H.osada.kolejov.tram
	if tm.jezdi:                 # koleje, zastavky a tramvaje v Kolejove
		for c in H.osada.kolejov.ulice.slice(2):
			draw_polyline(PackedVector2Array(Array(c).map(bod)), Color(0.62, 0.64, 0.66), maxf(3.0, 9.0 * zv))
		for l in [0, 1]:
			var b = PackedVector2Array()
			for i in range(0, tm.P[l].size() + 8, 8):
				b.append(bod(tm.P[l][i % tm.P[l].size()]))
			draw_polyline(b, Color(0.95, 0.5, 0.1), 3.0 if velka else 2.0)
		for z in tm.zast:
			draw_circle(bod(Vector2(z["p"].x, z["p"].z)), 6.0 if velka else 3.0, Color(1, 1, 1))
			draw_circle(bod(Vector2(z["p"].x, z["p"].z)), 4.0 if velka else 2.0, Color(0.9, 0.4, 0.05))
		for q in tm.tr:
			draw_circle(bod(tm.bod(q["l"], q["s"])), 9.0 if velka else 5.0, Color(1, 0.55, 0.1))
	for z in H.zastavky + W.stanice:
		var b = bod(Vector2(z["p"].x, z["p"].z))
		var i = H.mesto.cile.find(z["jm"])
		if z.get("proti", false):       # druha strana silnice: jen tecka
			draw_circle(b, 5.0 if velka else 2.5, Color(0.12, 0.4, 0.9))
			continue
		draw_circle(b, 11.0 if velka else 5.0, Color(0.1, 0.8, 0.35) if i >= 0 or z["jm"] == H.mesto.cil_ted() else (Color(0.12, 0.4, 0.9) if z.has("ceka") else Color(0.9, 0.35, 0.1)))
		if velka:
			if i >= 0:
				draw_string(F, b + Vector2(-5, 6), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color.BLACK)
			draw_string_outline(F, b + Vector2(14, 6), H.stavby.nazev(z["jm"]) if z.has("ceka") else z["jm"], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, 5, Color(0, 0, 0, 0.8))
			draw_string(F, b + Vector2(14, 6), H.stavby.nazev(z["jm"]) if z.has("ceka") else z["jm"], HORIZONTAL_ALIGNMENT_LEFT, -1, 19)
	if velka:
		for q in H.stavby.popisky([["TOVÁRNA", Vector2(-20, 0)], ["VOZOVNA", Vector2(42, 5)], ["PARKOVIŠTĚ", Vector2(38, -36)], ["STARÉ MĚSTO", Vector2(-30, 180)], ["KOLEJOV" if H.osada.kolejov.hotovo else "KOLEJOV (staví se)", Vector2(-425, 362)], ["TRAMVAJOVÉ DEPO", Vector2(-462, 290)], ["AUTOBUSOVÉ NÁDRAŽÍ", Vector2(-170, 118)], ["BARÁČKY", Vector2(48, 282)], ["CIZÍ VOZOVNA", Vector2(-1290, 5)], ["HORNÍ KAMENICE", Vector2(-700, 30)], ["DOLNÍ BOHUMÍN", Vector2(-480, 480)], ["ZA TRATÍ", Vector2(50, 470)], ["DOMOV", Vector2(-1610, 290)], ["HRADĚJČÍN", Vector2(-1450, 240)], ["DÁLNICE", Vector2(-800, 216)], ["KAMENICE", Vector2(-560, 170)], ["BOHUMÍN", Vector2(-560, 340)], ["OBCHOD", Vector2(76, 82)], ["OFFROAD", Vector2(-160, -45)], ["VRAKOVIŠTĚ", Vector2(-302, 70)], ["DERBY", Vector2(-314, -25)], ["BENZINKA", Vector2(-214, 78)], ["ODPOČÍVADLO", Vector2(-204, 34)]]):
			draw_string_outline(F, bod(q[1]), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 21, 6, Color(0, 0, 0, 0.8))
			draw_string(F, bod(q[1]), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(1, 0.88, 0.5))
	for m in H.vozy:
		if H.vozy[m] != H.v_aute:
			var v = H.vozy[m].global_position
			draw_circle(bod(Vector2(v.x, v.z)), 6.0 if velka else 4.0, Color(1, 0.75, 0.2))
	for s in H.mesto.souperi:
		if is_instance_valid(s["v"]) and not s["ven"]:
			draw_circle(bod(Vector2(s["v"].global_position.x, s["v"].global_position.z)), 5.0, Color(1, 0.2, 0.15))
	var y = -(H.v_aute.global_rotation.y if H.v_aute != null else H.hrac.yaw)
	var c = bod(ja)
	var r = 14.0 if velka else 10.0
	var T3 = PackedVector2Array()
	for q in [Vector2(0, -r), Vector2(r * 0.7, r * 0.8), Vector2(0, r * 0.4), Vector2(-r * 0.7, r * 0.8)]:
		T3.append(c + q.rotated(y))
	draw_colored_polygon(T3, Color(1, 1, 1))
	draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.5), false, 3.0)

func posun(d):
	stred = (stred - d / zv).clamp(Vector2(-1780, -110), Vector2(210, 520))

func ukaz_me():
	var p = H.mesto._kde()
	stred = Vector2(p.x, p.z)

func lupa(k):
	zv = clampf(zv * k, 0.35, 5.0)

func tuk(p):
	# tuknuti na zastavku na velke mape = pridat do cesty
	for z in H.zastavky + H.vlaky.stanice:
		if not z.get("proti", false) and bod(Vector2(z["p"].x, z["p"].z)).distance_to(p) < 32.0:
			if z["jm"] in H.mesto.cile:
				H.mesto.cile.erase(z["jm"])
			else:
				H.mesto.cile.append(z["jm"])
			H.mesto.nav_t = 0.0
			return true
	return false
