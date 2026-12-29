extends Control
# TACHOMETR dole uprostred: velka rychlost a vedle ni hodnoty z textu "42 km/h   prevod 3   nadrz 79 %"
const Knof = preload("res://scripts/knof.gd")
var F: Font = null
var zdroj = null
var stop = null
var _s = ""
var _st = false
var _bl = false

func _process(_d):
	if not is_visible_in_tree():
		return
	var b = stop.visible and Time.get_ticks_msec() % 900 < 560
	if zdroj.text != _s or stop.visible != _st or b != _bl:
		_s = zdroj.text
		_st = stop.visible
		_bl = b
		queue_redraw()

func _w(s, v):
	return F.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, v).x

func _draw():
	var q = Array(_s.split("   ", false))
	if q.is_empty():
		return
	var cislo = q.pop_front().get_slice(" ", 0)
	var H = []                                  # [popis, hodnota, barva]
	for x in q:
		x = x.strip_edges()
		var i = x.find(" ")
		if x == x.to_upper() and not x.begins_with("TROLEJ 6"):
			H.append(["", x.capitalize() if x.length() > 14 else x, Knof.JANTAR if x in ["NABÍJÍ SE", "NA BATERII"] else Knof.CERVENA])
		elif i > 0:
			var h = x.substr(i + 1)
			var malo = x.get_slice(" ", 0) in ["nádrž", "baterie"] and int(h) < 15
			var horke = x.begins_with("motor") and int(h) > 105
			H.append([x.substr(0, i).to_lower(), h, Knof.CERVENA if malo or horke else Knof.BILA])
		else:
			H.append(["", x, Knof.BILA])
	var sir = 150.0
	var S = []
	for h in H:
		var w = maxf(_w(h[0], 15), _w(h[1], 22)) + 30.0
		S.append(w)
		sir += w
	var x0 = (size.x - sir) * 0.5
	var s = StyleBoxFlat.new()
	s.bg_color = Knof.TMA
	s.set_corner_radius_all(18)
	draw_style_box(s, Rect2(x0, 0, sir, size.y))
	draw_string(F, Vector2(x0 + 84 - _w(cislo, 52), 53), cislo, HORIZONTAL_ALIGNMENT_LEFT, -1, 52, Knof.BILA)
	draw_string(F, Vector2(x0 + 91, 52), "km/h", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(Knof.BILA, 0.65))
	var x = x0 + 150.0
	for i in range(H.size()):
		draw_line(Vector2(x - 6, 17), Vector2(x - 6, size.y - 17), Color(1, 1, 1, 0.16), 1.5)
		if H[i][0] == "":
			draw_string(F, Vector2(x + 8, 45), H[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, H[i][2])
		else:
			draw_string(F, Vector2(x + 8, 28), H[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(Knof.BILA, 0.65))
			draw_string(F, Vector2(x + 8, 54), H[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, H[i][2])
		x += S[i]
	if _st:                                     # nekdo chce vystoupit
		var r = Rect2(x0 + sir + 10, 14, 86, size.y - 28)
		s = s.duplicate()
		s.bg_color = Color(0.9, 0.12, 0.07, 0.95) if _bl else Color(0.3, 0.05, 0.04, 0.8)
		s.set_corner_radius_all(10)
		draw_style_box(s, r)
		draw_string(F, r.position + Vector2(43 - _w("STOP", 26) * 0.5, 31), "STOP", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color.WHITE)
