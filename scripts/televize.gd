extends Node3D
# TELEVIZE v domku a v byte: vysilani TV Testo. Porady se skladaji z kratkych videi (video/*.ogv),
# hlavni zprava, bezici radek, hodiny a tabulka pocasi se kresli pres obraz podle dne ve hre
const PORADY = [["noviny", "TV NOVINY"], ["sport", "SPORT"], ["pocasi", "POČASÍ"], ["podnik", "DOPRAVNÍ\nPODNIK"], ["auto", "AUTO MOTO"], ["dokument", "DOKUMENT"]]
var H = null
var pr : Variant = null       # prehravac videa
var hraje = -1                # ktery porad bezi
var vse = false               # vysilani: jeden porad za druhym
var kusy = []                 # videa, ze kterych se porad sklada
var kus = 0
var okno : Variant = null     # obraz televize: video a pres nej text
var lista : Variant = null
var hodiny : Variant = null
var zprava : Variant = null   # hlavni zprava dne ve studiu
var tab : Variant = null      # tabulka pocasi
var obr = []                  # obrazovky v domku a v byte
var mat = null
var plocha : Variant = null   # cela obrazovka

func postav():
	mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color.WHITE
	_obrazovka(self, H.kraj.DUM + Vector3(-5.283, 1.15, -0.2), PI * 0.5, Vector2(1.48, 0.833))
	var t = H.pan._n("Televize") if H.pan != null else null
	if t != null:
		_obrazovka(t, Vector3(10.35, 15.31, -1.018), 0.0, Vector2(1.31, 0.737))

func _obrazovka(kam, p, y, vel):
	var m = MeshInstance3D.new()
	m.mesh = QuadMesh.new()
	m.mesh.size = vel
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.visibility_range_end = 40.0
	m.visible = false
	kam.add_child(m)
	m.position = p
	m.rotation.y = y
	obr.append(m)

func podle_hodin():
	# v 7 a v 19 hodin zacinaji noviny, pak je kazde dve hodiny neco jineho
	return posmod(int(H.vlaky.cas / 60.0) - 7, 12) / 2

func reportaze():
	# o cem se dnes da natacet
	var d = int(H.vlaky.den)
	var R = ["trolejbusy", "naraz"]
	if d >= 6:
		R.append("tramvaje")
	if d >= 20:
		R.append("vlaky")
	if d >= 37:
		R.append("tovarna")
	if H.sez.ted == 3:
		R.append("zima")
	return R

func slozeni(k):
	var d = int(H.vlaky.den)
	if k == "noviny":
		var R = reportaze()
		return ["noviny_uvod", R[-1 - d % R.size()], R[-1 - (d + 1) % R.size()], "noviny_konec"]
	if k == "sport":
		return ["sport_uvod", "derby", "sport_konec"]
	if k == "pocasi":
		return ["pocasi"]
	if k == "podnik":
		return ["podnik_uvod", "trolejbusy"] + (["tramvaje"] if d >= 6 else []) + ["podnik_konec"]
	return ["naraz"] if k == "auto" else ["t89"]

func menu():
	var R = []
	R.append(["PUSTIT VYSÍLÁNÍ\nteď: " + PORADY[podle_hodin()][1].replace("\n", " "), vyber.bind(-1), Color(0.12, 0.35, 0.55, 0.95)])
	for i in range(PORADY.size()):
		R.append([PORADY[i][1], vyber.bind(i), Color(0.45, 0.28, 0.06, 0.95) if i == hraje else Color(0.12, 0.22, 0.3, 0.95)])
	R.append(["PŮL HODINY\nODPOČÍVAT", odpocivej, Color(0.1, 0.42, 0.2, 0.95)])
	if hraje >= 0:
		R.append(["CELÁ\nOBRAZOVKA", cela, Color(0.12, 0.35, 0.55, 0.95)])
		R.append(["VYPNOUT", func():
			vypni()
			H.hud.sez_zavri(), Color(0.55, 0.12, 0.1, 0.95)])
	H.hud.seznam("TV TĚSTO: na co se podíváme?", R)

func vyber(i):
	H.hud.sez_zavri()
	vse = i < 0
	pust(podle_hodin() if i < 0 else i)

func odpocivej():
	H.hud.sez_zavri()
	if hraje < 0:
		vse = true
		pust(podle_hodin())
	H.kraj.posun_cas(30.0)
	H.zprava("Půl hodiny u televize. Teď je %s." % H.vlaky.cas_text(), 4.0)

func _postav_obraz():
	okno = SubViewport.new()
	okno.size = Vector2i(640, 360)
	okno.disable_3d = true
	okno.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(okno)
	pr = VideoStreamPlayer.new()
	pr.expand = true
	pr.size = Vector2(640, 360)
	okno.add_child(pr)
	pr.finished.connect(_dohralo)
	zprava = _ramec(Rect2(276, 54, 348, 168), Color(0.05, 0.13, 0.32, 1.0))
	_text(zprava, "HLAVNÍ ZPRÁVA DNE", Rect2(18, 12, 312, 20), 14, Color(0.98, 0.78, 0.25))
	_text(zprava, "", Rect2(18, 36, 312, 64), 22, Color.WHITE)
	_text(zprava, "", Rect2(18, 108, 312, 52), 14, Color(0.82, 0.88, 0.96))
	tab = Pocasi.new()
	tab.H = H
	tab.position = Vector2(300, 46)
	tab.size = Vector2(322, 246)
	okno.add_child(tab)
	var p = _ramec(Rect2(0, 340, 640, 20), Color(0.04, 0.09, 0.2, 0.95))
	p.visible = true
	p.clip_contents = true
	lista = _text(p, "", Rect2(640, 0, 3000, 20), 13, Color.WHITE)
	lista.autowrap_mode = TextServer.AUTOWRAP_OFF
	var h = ColorRect.new()
	h.color = Color(0.95, 0.7, 0.12)
	h.position = Vector2(588, 0)
	h.size = Vector2(52, 20)
	p.add_child(h)
	hodiny = _text(h, "", Rect2(0, 0, 52, 20), 14, Color(0.05, 0.08, 0.15))
	hodiny.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mat.albedo_texture = okno.get_texture()

func _ramec(r, b):
	var p = ColorRect.new()
	p.color = b
	p.position = r.position
	p.size = r.size
	p.visible = false
	okno.add_child(p)
	return p

func _text(kam, tx, r, v, b):
	var l = Label.new()
	l.text = tx
	l.position = r.position
	l.size = r.size
	l.add_theme_font_size_override("font_size", v)
	l.add_theme_color_override("font_color", b)
	l.add_theme_constant_override("line_spacing", -2)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.clip_text = r.size.x < 1000.0
	kam.add_child(l)
	return l

func pust(i):
	if okno == null:
		_postav_obraz()
	hraje = i
	kusy = slozeni(PORADY[i][0])
	kus = 0
	var d = int(H.vlaky.den)
	var V = H.tel.nov.vydani(d)
	zprava.get_child(0).text = "HLAVNÍ ZPRÁVA DNE"
	zprava.get_child(1).text = V[0]["t"]
	zprava.get_child(2).text = V[0]["p"]
	lista.text = "   •   ".join(V.map(func(c): return c["t"])) + "   •   Těsto: %d °C" % H.tel.teplota()
	lista.position.x = 640.0
	okno.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_video()
	for m in obr:
		m.visible = true

func _video():
	pr.stop()
	pr.stream = load("res://video/%s.ogv" % kusy[kus])
	pr.play()
	zprava.visible = false
	tab.visible = false

func _dohralo():
	if hraje < 0:
		return
	kus += 1
	if kus < kusy.size():
		_video()
	else:
		pust((hraje + 1) % PORADY.size() if vse else hraje)

func _process(delta):
	if hraje < 0 or okno == null:
		return
	var s = pr.stream_position
	if kusy[kus] == "noviny_konec" and not zprava.visible:
		zprava.get_child(0).text = "ZŮSTAŇTE S NÁMI"
		zprava.get_child(1).text = "Sport a počasí"
		zprava.get_child(2).text = "Hned po novinách na TV Těsto"
	zprava.visible = kusy[kus] == "noviny_uvod" and s > 3.8 or kusy[kus] == "noviny_konec"
	if kusy[kus] == "pocasi" and s > 4.2 and not tab.visible:
		tab.visible = true
		tab.queue_redraw()
	hodiny.text = H.vlaky.cas_text()
	lista.position.x -= delta * 62.0
	if lista.position.x < -lista.get_minimum_size().x:
		lista.position.x = 590.0

class Pocasi extends Control:
	var H = null
	func _draw():
		var F = get_theme_default_font()
		var T = H.tel
		var o = clampi(H.sez.ted, 0, 4)
		var cas = H.vlaky.cas
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.2, 0.42, 0.93))
		draw_rect(Rect2(0, 0, size.x, 4), Color(0.95, 0.7, 0.12))
		var pis = func(p, t, v, b = Color.WHITE, w = -1, z = HORIZONTAL_ALIGNMENT_LEFT): draw_string(F, p, t, z, w, v, b)
		pis.call(Vector2(16, 30), "%s, den %d" % [T.den_jm(H.vlaky.den), int(H.vlaky.den)], 15, Color(0.98, 0.8, 0.35))
		pis.call(Vector2(16, 84), "%d °C" % T.teplota(), 46)
		_znak(Vector2(268, 62), o, cas < 330.0 or cas > 1230.0, 2.0)
		pis.call(Vector2(16, 110), ["Jaro, sluníčko a obláčky", "Léto, horko", "Podzim, přeháňky", "Zima, sněžení", "Jasno"][o], 16)
		for i in range(4):
			var x = 42 + i * 79
			var h = fposmod(floor(cas / 60.0) + (i + 1) * 3, 24.0)
			pis.call(Vector2(x - 36, 140), "%d:00" % int(h), 13, Color(0.8, 0.88, 1), 72, HORIZONTAL_ALIGNMENT_CENTER)
			_znak(Vector2(x, 164), o, h < 5.5 or h > 20.5, 0.9)
			pis.call(Vector2(x - 36, 204), "%d°" % int(round(T.teplota() + 4.0 * cos((cas - 180.0) / 1440.0 * TAU) - 4.0 * cos((h * 60.0 - 180.0) / 1440.0 * TAU))), 17, Color.WHITE, 72, HORIZONTAL_ALIGNMENT_CENTER)
		pis.call(Vector2(16, 234), "Silnice: " + ["mokrá", "suchá", "kluzká od listí", "sníh a led", "suchá"][o], 15)

	func _znak(p, o, noc, k):
		if o in [0, 1, 4] or noc and o != 3:
			draw_circle(p, 10 * k, Color(0.95, 0.95, 0.85) if noc else Color(1, 0.84, 0.2))
			if not noc:
				for i in range(8):
					var a = Vector2.from_angle(i * PI / 4) * k
					draw_line(p + a * 13, p + a * 17, Color(1, 0.84, 0.2), 2.4 * k)
		if o != 1 and o != 4:
			for q in [[-8, 4, 7], [1, 0, 10], [10, 5, 6]]:
				draw_circle(p + Vector2(q[0], q[1]) * k, q[2] * k, Color.WHITE)
		if o == 2 or o == 3:
			for i in range(3):
				if o == 3:
					draw_circle(p + Vector2(-9 + i * 9, 18 + (i % 2) * 4) * k, 2.2 * k, Color.WHITE)
				else:
					draw_line(p + Vector2(-8 + i * 9, 15) * k, p + Vector2(-11 + i * 9, 22) * k, Color(0.6, 0.85, 1.0), 2.4 * k)

func vypni():
	hraje = -1
	if pr != null:
		pr.stop()
		okno.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for m in obr:
		m.visible = false
	zpet()

func dalka():
	# jak daleko je nejblizsi televize, kterou je videt
	var p = H.hrac.global_position
	var d = p.distance_to(obr[0].global_position)
	if obr.size() > 1 and H.sml.v_byte():
		d = minf(d, p.distance_to(obr[1].global_position))
	return d

func krok():
	if hraje < 0:
		return
	var d = dalka()
	if d > 13.0 or H.v_aute != null or not H.sml.proud("el" if H.sml.v_byte() else "del"):
		vypni()
		return
	pr.volume_db = 0.0 if plocha != null else lerpf(-4.0, -30.0, clampf((d - 2.0) / 9.0, 0.0, 1.0))

func cela():
	H.hud.sez_zavri()
	if hraje < 0 or plocha != null:
		return
	plocha = CanvasLayer.new()
	plocha.layer = 50
	var c = ColorRect.new()
	c.color = Color.BLACK
	plocha.add_child(c)
	var t = TextureRect.new()
	t.texture = mat.albedo_texture
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plocha.add_child(t)
	var b = Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(zpet)
	plocha.add_child(b)
	var l = Label.new()
	l.text = "ťukni pro návrat"
	l.modulate.a = 0.6
	l.position = Vector2(24, 14)
	plocha.add_child(l)
	add_child(plocha)
	for x in [c, t, b]:
		x.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func zpet():
	if plocha != null:
		plocha.queue_free()
		plocha = null
