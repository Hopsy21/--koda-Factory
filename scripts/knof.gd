extends Control
# KRESLENE OVLADANI: kulata tlacitka se symboly z palubni desky, pedaly a siroka tlacitka s textem
const TMA = Color(0.055, 0.065, 0.075, 0.6)
const BILA = Color(0.95, 0.94, 0.9)
const JANTAR = Color(1.0, 0.72, 0.2)
const ZELENA = Color(0.32, 0.92, 0.42)
const CERVENA = Color(1.0, 0.27, 0.2)
const MODRA = Color(0.42, 0.7, 1.0)
var ik = ""                  # symbol
var druh = "kolo"            # kolo, pedal, siroke, hlavni
var pis = ""                 # napis pod symbolem
var barva_sv = JANTAR        # barva kontrolky
var sviti = false
var drzim = false
var F: Font = null
var c = BILA                 # barva kresleni

func nastav(sv, dr, p):
	if sv != sviti or dr != drzim or p != pis:
		sviti = sv
		drzim = dr
		pis = p
		queue_redraw()

func _box(b, r):
	var s = StyleBoxFlat.new()
	s.bg_color = b
	s.set_corner_radius_all(r)
	s.corner_detail = 10
	return s

func _draw():
	if druh == "pedal":
		_pedal()
		return
	if druh != "kolo":
		var hl = druh == "hlavni"
		var b = JANTAR if hl else TMA
		if druh == "vystraha":
			b = Color(0.78, 0.13, 0.08, 0.92)
		if drzim:
			b = b.lightened(0.25)
		var s = _box(b, 14)
		draw_style_box(s, Rect2(Vector2.ZERO, size))
		if ik != "":
			c = Color(0.1, 0.08, 0.04) if hl else BILA
			_symbol(Vector2(40, size.y * 0.5), 0.4)
		return
	var r = size.x * 0.5
	var st = Vector2(r, r)
	draw_circle(st, r, Color(1, 1, 1, 0.3) if drzim else TMA, true, -1.0, true)
	if sviti:                  # kontrolka: svetly prstenec a barevny symbol
		draw_circle(st, r, Color(barva_sv, 0.16), true, -1.0, true)
		draw_arc(st, r - 2.0, 0, TAU, 48, Color(barva_sv, 0.85), 2.5, true)
	c = barva_sv if sviti else BILA
	_symbol(st, r / 72.0 * (0.94 if drzim else 1.0))
	if pis != "" and F != null:
		var v = 15
		var w = F.get_string_size(pis, HORIZONTAL_ALIGNMENT_LEFT, -1, v).x
		var p = Vector2(r - w * 0.5, size.x + 15)
		draw_string_outline(F, p, pis, HORIZONTAL_ALIGNMENT_LEFT, -1, v, 5, Color(0, 0, 0, 0.6))
		draw_string(F, p, pis, HORIZONTAL_ALIGNMENT_LEFT, -1, v, BILA)

func _pedal():
	# gumovy pedal: pri seslapnuti se zmensi, jako kdyz jde od nohy
	var k = 0.93 if drzim else 1.0
	draw_set_transform(size * 0.5 * (1.0 - k), 0.0, Vector2(k, k))
	draw_style_box(_box(Color(0.72, 0.73, 0.72, 0.5 if not drzim else 0.8), 20), Rect2(Vector2.ZERO, size))
	draw_style_box(_box(Color(0.07, 0.075, 0.08, 0.78), 16), Rect2(Vector2(5, 5), size - Vector2(10, 10)))
	var n = int((size.y - 74.0) / 17.0)
	for i in range(n):
		draw_style_box(_box(Color(1, 1, 1, 0.13 if not drzim else 0.32), 4), Rect2(20, 20 + i * 17, size.x - 40, 8))
	var w = F.get_string_size(pis, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
	draw_string(F, Vector2((size.x - w) * 0.5, size.y - 22), pis, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, barva_sv if drzim else BILA)
	draw_set_transform(Vector2.ZERO)

# ------------------------------------------------------------ SYMBOLY (v poli -50..50)
func _c(b, w = 7.0):
	draw_polyline(PackedVector2Array(b.map(func(q): return Vector2(q[0], q[1]))), c, w, true)
	for q in [b[0], b[-1]]:
		draw_circle(Vector2(q[0], q[1]), w * 0.5, c, true, -1.0, true)

func _p(b):
	var P = PackedVector2Array(b.map(func(q): return Vector2(q[0], q[1])))
	draw_colored_polygon(P, c)
	P.append(P[0])
	draw_polyline(P, c, 2.0, true)

func _ob(x, y, w, h, r = 6, t = 7):
	var s = StyleBoxFlat.new()
	s.draw_center = false
	s.border_color = c
	s.set_border_width_all(t)
	s.set_corner_radius_all(r)
	draw_style_box(s, Rect2(x, y, w, h))

func _o(x, y, r, od = 0.0, do_ = TAU, w = 7.0):
	draw_arc(Vector2(x, y), r, od, do_, 32, c, w, true)

func _t(x, y, r):
	draw_circle(Vector2(x, y), r, c, true, -1.0, true)

func _symbol(st, k):
	draw_set_transform(st, 0.0, Vector2(k, k))
	match ik:
		"menu":
			for y in [-20, 0, 20]:
				_c([[-28, y], [28, y]], 8)
		"spendlik":
			_o(0, -10, 21, PI * 0.86, PI * 2.14, 8)
			_c([[-19, -1], [0, 34], [19, -1]], 8)
			_t(0, -10, 7)
		"telefon":
			_ob(-19, -36, 38, 72, 10)
			_c([[-5, 24], [5, 24]], 5)
		"batoh":
			_ob(-26, -20, 52, 54, 14)
			_o(0, -21, 12, PI, TAU)
			_c([[-14, 10], [14, 10]], 6)
		"beh":
			_t(13, -31, 8)
			_c([[7, -17], [-3, 5], [12, 16], [7, 35]], 8)
			_c([[-3, 5], [-10, 20], [-28, 21]], 8)
			_c([[-22, -3], [-14, -17], [6, -17], [16, -4], [28, -6]], 7)
		"skok":
			_c([[-22, -4], [0, -28], [22, -4]], 9)
			_c([[0, -26], [0, 14]], 9)
			_c([[-26, 31], [26, 31]], 7)
		"klic":
			_o(17, -17, 14, -0.1, PI * 1.6, 9)
			_c([[7, -7], [-26, 26]], 12)
		"volant":
			_o(0, 0, 32, 0, TAU, 8)
			_t(0, 0, 9)
			_c([[-28, -3], [28, -3]], 7)
			_c([[0, 4], [0, 29]], 7)
		"zamceno", "odemceno":
			_ob(-23, -6, 46, 38, 7, 8)
			if ik == "zamceno":
				_o(0, -14, 14, PI, TAU)
				_c([[-14, -14], [-14, -6]])
				_c([[14, -14], [14, -6]])
			else:
				_o(14, -16, 14, PI, TAU)
				_c([[0, -16], [0, -6]])
			_t(0, 13, 5)
		"vlevo", "vpravo":
			var z = -1 if ik == "vlevo" else 1
			_c([[-9 * z, -27], [18 * z, 0], [-9 * z, 27]], 12)
		"blik_l", "blik_p":
			var z = -1 if ik == "blik_l" else 1
			_p([[34 * z, 0], [4 * z, -27], [4 * z, -12], [-30 * z, -12], [-30 * z, 12], [4 * z, 12], [4 * z, 27]])
		"svetla":
			_o(4, 0, 25, -PI * 0.5, PI * 0.5, 8)
			_c([[4, -25], [-4, -14], [-4, 14], [4, 25]], 8)
			for y in [-17, 0, 17]:
				_c([[-17, y], [-36, y + 7]], 6)
		"klakson":
			_p([[-8, -10], [20, -26], [20, 26], [-8, 10]])
			_c([[-10, 0], [-30, 0]], 9)
			_o(18, 0, 18, -0.7, 0.7, 6)
		"rucka":
			_o(0, 0, 21, 0, TAU, 6)
			_o(0, 0, 35, -0.85, 0.85, 6)
			_o(0, 0, 35, PI - 0.85, PI + 0.85, 6)
			_c([[0, -10], [0, 3]], 6)
			_t(0, 11, 3.6)
		"zapal":
			_o(0, 2, 27, -PI * 0.5 + 0.62, PI * 1.5 - 0.62, 9)
			_c([[0, -33], [0, -4]], 9)
		"dvere":
			_ob(-27, -32, 54, 64, 5, 6)
			_c([[0, -30], [0, 30]], 5)
			_c([[-9, -7], [-16, 0], [-9, 7]], 5)
			_c([[9, -7], [16, 0], [9, 7]], 5)
		"okno":
			_c([[-32, 26], [-32, 2], [-12, -24], [30, -24], [30, 26], [-32, 26]], 7)
			_c([[2, -10], [2, 14]], 6)
			_c([[-7, 6], [2, 15], [11, 6]], 6)
		"stresni":
			_c([[-36, 26], [-22, -14], [22, -14], [36, 26]], 7)
			_c([[-12, 8], [12, 8]], 7)
			_c([[0, -36], [0, -22]], 5)
		"linka":
			_o(-22, 22, 9, 0, TAU, 6)
			_o(22, -22, 9, 0, TAU, 6)
			_c([[-10, 22], [6, 22], [6, 0], [-6, 0], [-6, -22], [10, -22]], 6)
		"cedule":
			_ob(-36, -20, 72, 40, 7, 6)
			for x in [-20, -7, 6, 19]:
				_t(x, -5, 4)
				_t(x + (3 if x < 0 else -3), 7, 4)
		"hlaseni":
			_ob(-11, -36, 22, 42, 11, 7)
			_o(0, -6, 22, 0.1, PI - 0.1, 6)
			_c([[0, 17], [0, 32]], 6)
			_c([[-13, 33], [13, 33]], 6)
		"listek":
			_ob(-32, -21, 64, 42, 7, 6)
			_c([[-12, -7], [-12, 7]], 5)
			_c([[2, -6], [18, -6]], 5)
			_c([[2, 6], [18, 6]], 5)
		"ven":
			_c([[2, -30], [-26, -30], [-26, 30], [2, 30]], 7)
			_c([[-8, 0], [32, 0]], 8)
			_c([[18, -15], [33, 0], [18, 15]], 8)
		"kamera":
			_ob(-34, -20, 68, 48, 9, 7)
			_c([[-12, -23], [-7, -31], [7, -31], [12, -23]], 6)
			_o(0, 4, 12, 0, TAU, 7)
	draw_set_transform(Vector2.ZERO)
