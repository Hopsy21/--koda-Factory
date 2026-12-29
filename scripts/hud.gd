extends CanvasLayer
# DOTYKOVE OVLADANI: vlastni tlacitka, funguje vic prstu najednou (mys na PC take)
var H = null
var tl = {}                  # jmeno -> {uzel, stav, prst, fn, drz}
var prsty = {}               # prst -> jmeno tlacitka | "joy" | "pohled"
var joy = Vector2.ZERO
var joy_s = Vector2.ZERO
var pohled = Vector2.ZERO
var skup = {}
var hlaska = null
var hl_t = 0.0
var napis = null
var napis2 = null
var rychl = null
var zam = null
var joy_kruh = null
var joy_knof = null
var menu_nadpis = null
var led_pole = []
var hl_pole = null
var tr_pole = null
var penize_l = null
var cas_l = null
var nav_l = null
var nav_s = null
var stop = null
var minimapa = null
var mapa_v = null
var mapa_z = Vector2.ZERO
var mapa_tah = 0.0
var sez = []
var sez_str = 0
var sez_aux = null
var sez_tit = ""
const Mapa = preload("res://scripts/mapa.gd")
const Knof = preload("res://scripts/knof.gd")
const Budik = preload("res://scripts/budik.gd")
const Podklad = preload("res://scripts/podklad.gd")
var pismo: Font = null       # Barlow, pripomina dopravni znacky
var vzhled: Theme = null
var kn = {}                  # jmeno tlacitka -> kresleny knoflik
var nav_k = null
var nav_p = null

func _pismo():
	pismo = load("res://fonts/barlow.woff2")
	pismo.fallbacks = [load("res://fonts/barlow_ext.woff2"), ThemeDB.fallback_font]
	vzhled = Theme.new()
	vzhled.default_font = pismo

func styl(c, r = 16):
	var s = StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	s.set_border_width_all(1)
	s.border_color = Color(1, 1, 1, 0.1)
	return s

func popis(rod, vel, kotva, pos, sirka, zar = 1):
	var l = Label.new()
	l.add_theme_font_size_override("font_size", vel)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6)
	l.horizontal_alignment = zar
	l.anchor_left = kotva.x
	l.anchor_right = kotva.x
	l.anchor_top = kotva.y
	l.anchor_bottom = kotva.y
	l.offset_left = pos.x
	l.offset_right = pos.x + sirka
	l.offset_top = pos.y
	l.offset_bottom = pos.y + vel * 1.5
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rod.add_child(l)
	return l

func skupina(nm):
	var c = Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not nm in ["telefon", "rek", "pdf"]:
		c.theme = vzhled
	add_child(c)
	skup[nm] = c
	return c

func tlac(sk, nm, text, kotva, pos, vel, fn = null, barva = Color(0.08, 0.12, 0.11, 0.66), pismo = 22):
	var p = Panel.new()
	if sk in ["menu", "seznam", "garaz", "mapa", "led", "hlaseni", "trasa", "dilna"]:
		barva = _klid(barva) if sk != "garaz" else Color(0.15, 0.18, 0.2, 0.95)
	p.add_theme_stylebox_override("panel", styl(barva))
	p.anchor_left = kotva.x
	p.anchor_right = kotva.x
	p.anchor_top = kotva.y
	p.anchor_bottom = kotva.y
	p.offset_left = pos.x
	p.offset_top = pos.y
	p.offset_right = pos.x + vel.x
	p.offset_bottom = pos.y + vel.y
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	skup[sk].add_child(p)
	var l = Label.new()
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", pismo)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.text = text
	p.add_child(l)
	tl[nm] = {"u": p, "l": l, "je": false, "fn": fn, "barva": barva}
	return p

func _klid(b):
	# v nabidkach jen tri barvy: zelena = potvrdit, cervena = smazat a zavrit, ostatni bridlicove
	if b.s < 0.3:
		return b
	if b.h > 0.22 and b.h < 0.46 and b.v > 0.4:
		return Color(0.13, 0.44, 0.25, b.a)
	if (b.h < 0.045 or b.h > 0.95) and b.g < 0.11:
		return Color(0.42, 0.13, 0.1, b.a)
	return Color(0.15, 0.18, 0.2, b.a)

func sipka(nm, uhel):
	var p = Polygon2D.new()
	p.polygon = PackedVector2Array([Vector2(-26, 24), Vector2(0, -30), Vector2(26, 24), Vector2(0, 12)])
	p.position = Vector2(tl[nm]["u"].offset_right - tl[nm]["u"].offset_left, tl[nm]["u"].offset_bottom - tl[nm]["u"].offset_top) * 0.5
	p.rotation = uhel
	tl[nm]["u"].add_child(p)

func text(nm, s):
	if tl[nm]["l"].text != s:
		tl[nm]["l"].text = s

func videt(nm, a):
	tl[nm]["u"].visible = a
	if not a:
		tl[nm]["je"] = false

func drzi(nm):
	return tl[nm]["je"]

func priprav(hra):
	H = hra
	layer = 5
	_pismo()
	var A = Vector2(0, 0)
	var B = Vector2(1, 0)
	var C = Vector2(0, 1)
	var D = Vector2(1, 1)
	var S = Vector2(0.5, 0)
	var M = Vector2(0.5, 1)
	skupina("chuze")
	skupina("jizda")
	skupina("spol")
	skupina("dilna")
	skupina("menu")
	# --- chuze
	joy_kruh = Panel.new()
	joy_kruh.add_theme_stylebox_override("panel", styl(Color(1, 1, 1, 0.12), 100))
	joy_kruh.size = Vector2(200, 200)
	joy_kruh.anchor_top = 1.0
	joy_kruh.anchor_bottom = 1.0
	joy_kruh.offset_left = 50
	joy_kruh.offset_right = 250
	joy_kruh.offset_top = -250
	joy_kruh.offset_bottom = -50
	joy_kruh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	skup["chuze"].add_child(joy_kruh)
	joy_knof = Panel.new()
	joy_knof.add_theme_stylebox_override("panel", styl(Color(1, 1, 1, 0.4), 45))
	joy_knof.size = Vector2(90, 90)
	joy_knof.position = Vector2(55, 55)
	joy_knof.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joy_kruh.add_child(joy_knof)
	zam = popis(skup["chuze"], 30, Vector2(0.5, 0.5), Vector2(-20, -24), 40)
	zam.text = "+"
	tlac("chuze", "akce", "OTEVŘÍT", D, Vector2(-290, -150), Vector2(260, 116), H.akce, Color(0.1, 0.42, 0.2, 0.85), 26)
	tlac("chuze", "demont", "DEMONTOVAT", D, Vector2(-290, -250), Vector2(260, 84), H.demontuj, Color(0.45, 0.2, 0.08, 0.8), 22)
	tlac("chuze", "ridit", "SEDNOUT ZA VOLANT", D, Vector2(-290, -350), Vector2(260, 84), H.sednout, Color(0.08, 0.28, 0.5, 0.85), 22)
	tlac("chuze", "beh", "BĚH", C, Vector2(275, -130), Vector2(110, 80))
	tlac("chuze", "skok", "SKOK", D, Vector2(-410, -310), Vector2(110, 110), H.skoc, Color(0.08, 0.28, 0.5, 0.8), 22)
	tlac("chuze", "zamek", "", D, Vector2(-290, -540), Vector2(260, 78), H.zamkni, Color(0.35, 0.3, 0.05, 0.9), 22)
	tlac("chuze", "batoh", "BATOH", C, Vector2(395, -130), Vector2(120, 80), H.stare.batoh_ukaz, Color(0.42, 0.24, 0.02, 0.85), 18)
	tlac("chuze", "otoc_ch", "OTOČIT NA KOLA", D, Vector2(-290, -450), Vector2(260, 84), H.otoc_na_kola, Color(0.6, 0.12, 0.05, 0.9), 22)
	# --- jizda
	tlac("jizda", "otoc_j", "OTOČIT NA KOLA", Vector2(0.5, 1), Vector2(-150, -190), Vector2(300, 96), H.otoc_na_kola, Color(0.6, 0.12, 0.05, 0.92), 26)
	tlac("jizda", "vlevo", "", C, Vector2(30, -170), Vector2(140, 140))
	tlac("jizda", "vpravo", "", C, Vector2(190, -170), Vector2(140, 140))
	tlac("jizda", "dolu", "", D, Vector2(-330, -170), Vector2(140, 140), null, Color(0.4, 0.08, 0.06, 0.7))
	tlac("jizda", "nahoru", "", D, Vector2(-170, -200), Vector2(140, 170), null, Color(0.08, 0.36, 0.14, 0.7))
	sipka("vlevo", -PI * 0.5)
	sipka("vpravo", PI * 0.5)
	sipka("dolu", PI)
	sipka("nahoru", 0.0)
	tlac("jizda", "start", "START", D, Vector2(-170, -300), Vector2(140, 84), H.klicek, Color(0.5, 0.36, 0.05, 0.85))
	tlac("jizda", "rucka", "RUČNÍ BRZDA", D, Vector2(-330, -260), Vector2(140, 74), H.rucka, Color(0.08, 0.12, 0.11, 0.66), 18)
	tlac("jizda", "svetla", "SVĚTLA", C, Vector2(30, -260), Vector2(110, 74), H.svetla, Color(0.08, 0.12, 0.11, 0.66), 18)
	tlac("jizda", "blik_l", "BLINKR VLEVO", C, Vector2(150, -260), Vector2(110, 74), H.blinkr.bind(-1), Color(0.08, 0.12, 0.11, 0.66), 16)
	tlac("jizda", "blik_p", "BLINKR VPRAVO", C, Vector2(270, -260), Vector2(110, 74), H.blinkr.bind(1), Color(0.08, 0.12, 0.11, 0.66), 16)
	tlac("jizda", "klakson", "KLAKSON", C, Vector2(30, -340), Vector2(110, 70), null, Color(0.08, 0.12, 0.11, 0.66), 17)
	tlac("jizda", "dvere", "DVEŘE", C, Vector2(150, -340), Vector2(110, 70), H.dvere_bus, Color(0.08, 0.12, 0.11, 0.66), 18)
	tlac("jizda", "navic", "LINKA", C, Vector2(270, -340), Vector2(110, 70), H.navic, Color(0.08, 0.12, 0.11, 0.66), 16)
	tlac("jizda", "zadni", "ZADNÍ DVEŘE", C, Vector2(30, -420), Vector2(110, 70), H.dvere_zadni, Color(0.08, 0.12, 0.11, 0.66), 16)
	tlac("jizda", "vyzvi", "VYZVAT K PÍPNUTÍ", C, Vector2(400, -340), Vector2(130, 70), H.vyzvi, Color(0.5, 0.1, 0.05, 0.9), 16)
	stop = popis(skup["jizda"], 34, M, Vector2(-300, -112), 600)
	stop.text = "● STOP ●"
	stop.modulate = Color(1.0, 0.15, 0.1)
	stop.visible = false
	tlac("jizda", "led_ed", "UPRAVIT LED", C, Vector2(270, -420), Vector2(110, 70), H.led_otevri, Color(0.42, 0.24, 0.02, 0.8), 16)
	tlac("jizda", "hlasit", "HLÁŠENÍ", C, Vector2(150, -420), Vector2(110, 70), H.hlasit, Color(0.42, 0.24, 0.02, 0.8), 17)
	tlac("jizda", "vystup", "VYSTOUPIT", B, Vector2(-170, 100), Vector2(140, 70), H.vystoupit, Color(0.08, 0.28, 0.5, 0.85), 19)
	tlac("jizda", "kamera", "KAMERA", B, Vector2(-330, 100), Vector2(140, 70), H.kamera, Color(0.08, 0.12, 0.11, 0.66), 19)
	rychl = popis(skup["jizda"], 23, M, Vector2(-300, -62), 600)
	# --- spolecne
	tlac("spol", "menu", "MENU", B, Vector2(-170, 20), Vector2(140, 66), H.menu)
	napis = popis(skup["spol"], 24, S, Vector2(-330, 52), 760)
	napis2 = popis(skup["spol"], 19, A, Vector2(24, 14), 420, 0)
	hlaska = popis(skup["spol"], 25, S, Vector2(-232, 112), 660)
	hlaska.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hlaska.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
	tlac("spol", "navig", "NAVIGACE", B, Vector2(-330, 20), Vector2(140, 66), H.mesto.nav_panel, Color(0.05, 0.38, 0.24, 0.85), 20)
	penize_l = popis(skup["spol"], 23, B, Vector2(-330, 178), 300, 2)
	cas_l = popis(skup["spol"], 25, B, Vector2(-130, 214), 100, 2)
	penize_l.add_theme_color_override("font_color", Color(1, 0.88, 0.45))
	nav_l = popis(skup["spol"], 21, S, Vector2(-400, 234), 800)
	nav_l.add_theme_color_override("font_color", Color(0.5, 1, 0.7))
	nav_s = Polygon2D.new()
	nav_s.polygon = PackedVector2Array([Vector2(0, -34), Vector2(26, 26), Vector2(0, 12), Vector2(-26, 26)])
	nav_s.color = Color(0.15, 1.0, 0.5)
	var nk = Control.new()
	nk.anchor_left = 0.5
	nk.anchor_right = 0.5
	nk.offset_top = 200
	nk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	skup["spol"].add_child(nk)
	nk.add_child(nav_s)
	tlac("spol", "telefon", "TELEFON", A, Vector2(284, 176), Vector2(112, 86), H.tel.ukaz, Color(0.05, 0.16, 0.26, 0.92), 17)
	tlac("spol", "hovor", "POVÍDAT SI", Vector2(0.5, 1), Vector2(180, -190), Vector2(220, 100), H.vlaky.hovor, Color(0.08, 0.36, 0.5, 0.95), 22)
	tlac("spol", "misto", "", Vector2(0.5, 1), Vector2(-160, -190), Vector2(320, 100), H.mesto.tukni, Color(0.6, 0.36, 0.04, 0.95), 24)
	tlac("chuze", "vlozit", "", M, Vector2(-200, -300), Vector2(400, 96), H.mesto.vlozit, Color(0.1, 0.45, 0.2, 0.95), 22)
	tlac("chuze", "nalozit", "", M, Vector2(-200, -80), Vector2(400, 66), H.mesto.nalozit, Color(0.42, 0.24, 0.02, 0.92), 18)
	# mapka v rohu: tuknutim se zvetsi
	tlac("spol", "mapka", "", A, Vector2(24, 62), Vector2(214, 200), mapa_ukaz, Color(0, 0, 0, 0.3))
	minimapa = tl["mapka"]["u"]
	var mm = Mapa.new()
	mm.set_anchors_preset(Control.PRESET_FULL_RECT)
	mm.priprav(H, false)
	minimapa.add_child(mm)
	_hrac_ui()
	# --- dilna (panel u stani)
	var y = 66
	for x in [["postav", "POSTAVIT / OPRAVIT VŠE", H.oprav], ["rozeber", "ROZEBRAT NA DÍLY", H.rozeber], ["barva", "PŘELAKOVAT", H.barva], ["pohon", "POHON", H.pohon], ["sklad", "SKLAD DÍLŮ", H.mesto.sklad_panel]]:
		tlac("dilna", x[0], x[1], A, Vector2(24, y), Vector2(250, 56), x[2], Color(0.12, 0.2, 0.17, 0.8), 18)
		y += 61
	# --- editor LED: nahore, aby ho neprekryla klavesnice telefonu
	skupina("led")
	var lp = ColorRect.new()
	lp.color = Color(0.03, 0.05, 0.06, 0.9)
	lp.anchor_right = 1.0
	lp.offset_bottom = 422
	lp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	skup["led"].add_child(lp)
	var ky = 14
	for k in [["ČÍSLO LINKY", 6, 24, 150], ["TEXT NA PANELU", 40, 186, 500], ["PŘES: (nemusí být)", 40, 698, 420]]:
		popis(skup["led"], 18, A, Vector2(k[2], ky), k[3], 0).text = k[0]
		var le = LineEdit.new()
		le.position = Vector2(k[2], ky + 32)
		le.size = Vector2(k[3], 58)
		le.max_length = k[1]
		le.add_theme_font_size_override("font_size", 26)
		le.select_all_on_focus = true
		skup["led"].add_child(le)
		led_pole.append(le)
	tlac("led", "l_barva", "", A, Vector2(24, 122), Vector2(290, 84), H.led_barva, Color(0.14, 0.18, 0.2, 0.95), 20)
	tlac("led", "l_efekt", "", A, Vector2(326, 122), Vector2(290, 84), H.led_efekt, Color(0.14, 0.18, 0.2, 0.95), 20)
	tlac("led", "l_hlas", "", A, Vector2(628, 122), Vector2(240, 84), H.led_hlas, Color(0.14, 0.18, 0.2, 0.95), 20)
	tlac("led", "l_rekni", "PŘEČÍST TEXT", A, Vector2(880, 122), Vector2(240, 84), H.led_rekni, Color(0.08, 0.28, 0.5, 0.9), 18)
	tlac("led", "l_uloz", "ULOŽIT A ROZSVÍTIT", A, Vector2(24, 222), Vector2(440, 90), H.led_uloz, Color(0.1, 0.45, 0.2, 0.95), 26)
	tlac("led", "l_puv", "PŮVODNÍ LINKY", A, Vector2(476, 222), Vector2(290, 90), H.led_puvodni, Color(0.42, 0.24, 0.02, 0.9), 22)
	tlac("led", "l_zpet", "ZPĚT", A, Vector2(778, 222), Vector2(200, 90), led_zavri, Color(0.4, 0.1, 0.07, 0.9), 22)
	tlac("led", "l_manip", "", A, Vector2(24, 324), Vector2(560, 84), H.led_stav.bind(1), Color(0.42, 0.24, 0.02, 0.9), 20)
	tlac("led", "l_vyp", "", A, Vector2(596, 324), Vector2(382, 84), H.led_stav.bind(2), Color(0.4, 0.1, 0.07, 0.9), 20)
	skup["led"].visible = false
	# --- moje hlaseni
	skupina("hlaseni")
	var hp = lp.duplicate()
	hp.offset_bottom = 420
	skup["hlaseni"].add_child(hp)
	popis(skup["hlaseni"], 18, A, Vector2(24, 12), 800, 0).text = "TEXT HLÁŠENÍ (přečte ho stejný hlas jako zastávky)"
	hl_pole = LineEdit.new()
	hl_pole.position = Vector2(24, 44)
	hl_pole.size = Vector2(1096, 58)
	hl_pole.max_length = 160
	hl_pole.add_theme_font_size_override("font_size", 25)
	skup["hlaseni"].add_child(hl_pole)
	tlac("hlaseni", "h_hraj", "PŘEHRÁT", A, Vector2(24, 116), Vector2(230, 78), H.hl_prehraj, Color(0.08, 0.28, 0.5, 0.9), 23)
	tlac("hlaseni", "h_kdy", "", A, Vector2(266, 116), Vector2(370, 78), H.hl_kdy, Color(0.42, 0.24, 0.02, 0.9), 19)
	tlac("hlaseni", "h_smaz", "SMAZAT", A, Vector2(648, 116), Vector2(200, 78), H.hl_smaz, Color(0.4, 0.1, 0.07, 0.9), 21)
	tlac("hlaseni", "h_uloz", "ULOŽIT A ZAVŘÍT", A, Vector2(860, 116), Vector2(260, 78), H.hl_uloz, Color(0.1, 0.45, 0.2, 0.95), 21)
	for i in range(6):
		tlac("hlaseni", "h_%d" % i, "", A, Vector2(24 + (i % 3) * 368, 208 + (i / 3) * 66), Vector2(360, 58), H.hl_vyber.bind(i), Color(0.14, 0.18, 0.2, 0.95), 16)
	tlac("hlaseni", "h_pristi", "OHLÁSIT PŘÍŠTÍ ZASTÁVKU", A, Vector2(24, 344), Vector2(542, 62), H.hl_pristi, Color(0.42, 0.24, 0.02, 0.9), 21)
	tlac("hlaseni", "h_trasa", "MOJE ZASTÁVKY…", A, Vector2(578, 344), Vector2(542, 62), H.tr_otevri, Color(0.08, 0.28, 0.5, 0.9), 21)
	skup["hlaseni"].visible = false
	# --- moje zastavky
	skupina("trasa")
	var tp = lp.duplicate()
	tp.offset_bottom = 424
	skup["trasa"].add_child(tp)
	popis(skup["trasa"], 18, A, Vector2(24, 12), 1090, 0).text = "NÁZEV ZASTÁVKY (víc najednou odděl čárkou: Škola, Pošta, Nemocnice)"
	tr_pole = LineEdit.new()
	tr_pole.position = Vector2(24, 44)
	tr_pole.size = Vector2(724, 58)
	tr_pole.max_length = 300
	tr_pole.add_theme_font_size_override("font_size", 25)
	tr_pole.text_submitted.connect(func(_t): H.tr_vyber(mini(H.tr_vybr + 1, 9)))
	skup["trasa"].add_child(tr_pole)
	tlac("trasa", "t_druh", "", A, Vector2(760, 44), Vector2(230, 58), H.tr_druh, Color(0.42, 0.24, 0.02, 0.9), 19)
	tlac("trasa", "t_smaz", "SMAZAT", A, Vector2(1002, 44), Vector2(118, 58), H.tr_smaz, Color(0.4, 0.1, 0.07, 0.9), 17)
	for i in range(10):
		tlac("trasa", "t_%d" % i, "", A, Vector2(24 + (i % 5) * 220, 114 + (i / 5) * 68), Vector2(212, 60), H.tr_vyber.bind(i), Color(0.14, 0.18, 0.2, 0.95), 15)
	tlac("trasa", "t_dalsi", "OHLÁSIT DALŠÍ ZASTÁVKU", A, Vector2(24, 254), Vector2(542, 70), H.tr_hlas_dalsi, Color(0.08, 0.28, 0.5, 0.9), 21)
	tlac("trasa", "t_tady", "OHLÁSIT: JSME V ZASTÁVCE", A, Vector2(578, 254), Vector2(542, 70), H.tr_hlas_tady, Color(0.08, 0.28, 0.5, 0.9), 21)
	tlac("trasa", "t_uloz", "ULOŽIT A HLÁSIT PŘI JÍZDĚ", A, Vector2(24, 336), Vector2(542, 72), H.tr_uloz, Color(0.1, 0.45, 0.2, 0.95), 22)
	tlac("trasa", "t_vyp", "HLÁSIT PŮVODNÍ ZASTÁVKY", A, Vector2(578, 336), Vector2(542, 72), H.tr_vypni, Color(0.4, 0.1, 0.07, 0.9), 20)
	skup["trasa"].visible = false
	tlac("chuze", "hasit", "DRŽ: HASIT", Vector2(0.5, 1), Vector2(-150, -190), Vector2(300, 100), null, Color(0.75, 0.1, 0.05, 0.95), 28)
	tlac("dilna", "jiny", "JINÝ VŮZ…", A, Vector2(24, y), Vector2(250, 56), H.garaz, Color(0.6, 0.36, 0.04, 0.92), 20)
	_siroke("hasit", "", "vystraha")
	# --- menu
	var poz = _menu_priprav()
	H.rek.hud_priprav(self)
	# --- PDF od sefa
	skupina("pdf")
	H.sef = H.Sef.new()
	H.sef.H = H
	skup["pdf"].add_child(H.sef)
	tlac("pdf", "pdf_zavri", "ZAVŘÍT PDF", Vector2(1, 0), Vector2(-196, 3), Vector2(186, 42), H.sef.zavri, Color(0.4, 0.1, 0.07, 0.98), 18)
	skup["pdf"].visible = false
	# --- velka mapa
	skupina("mapa")
	mapa_v = Mapa.new()
	mapa_v.set_anchors_preset(Control.PRESET_FULL_RECT)
	mapa_v.priprav(H, true)
	skup["mapa"].add_child(mapa_v)
	popis(skup["mapa"], 21, S, Vector2(-500, 10), 1000).text = "Mapu posouvej prstem. Ťukni na zastávku a šipka tě k ní povede."
	tlac("mapa", "m_plus", "+", B, Vector2(-120, 20), Vector2(96, 86), mapa_lupa.bind(1.35), Color(0.1, 0.2, 0.24, 0.95), 40)
	tlac("mapa", "m_minus", "–", B, Vector2(-120, 116), Vector2(96, 86), mapa_lupa.bind(0.74), Color(0.1, 0.2, 0.24, 0.95), 40)
	tlac("mapa", "m_ja", "KDE JSEM", D, Vector2(-240, -200), Vector2(216, 80), mapa_v.ukaz_me, Color(0.08, 0.28, 0.5, 0.95), 21)
	tlac("mapa", "m_zpet", "ZAVŘÍT MAPU", D, Vector2(-240, -106), Vector2(216, 84), mapa_zavri, Color(0.4, 0.1, 0.07, 0.95), 21)
	skup["mapa"].visible = false
	# --- seznam (sklad, obchod, navigace)
	skupina("seznam")
	var sp = poz.duplicate()
	sp.color = Color(0.03, 0.06, 0.07, 0.96)
	skup["seznam"].add_child(sp)
	popis(skup["seznam"], 22, S, Vector2(-620, 16), 1240)
	for i in range(15):
		tlac("seznam", "s_%d" % i, "", S, Vector2(-610 + (i % 3) * 410, 66 + (i / 3) * 104), Vector2(400, 96), sez_klik.bind(i), Color(1, 1, 1, 0.9), 20)
	tlac("seznam", "s_min", "◀ PŘEDCHOZÍ", S, Vector2(-610, 604), Vector2(210, 90), sez_list.bind(-1), Color(0.15, 0.2, 0.24, 0.95), 20)
	tlac("seznam", "s_dal", "DALŠÍ ▶", S, Vector2(-390, 604), Vector2(210, 90), sez_list.bind(1), Color(0.15, 0.2, 0.24, 0.95), 20)
	tlac("seznam", "s_aux", "", S, Vector2(-170, 604), Vector2(370, 90), sez_pom, Color(0.08, 0.28, 0.5, 0.95), 21)
	tlac("seznam", "s_zpet", "ZAVŘÍT", S, Vector2(380, 604), Vector2(230, 90), sez_zavri, Color(0.4, 0.1, 0.07, 0.95), 24)
	skup["seznam"].visible = false
	# --- garaz (pres menu)
	skupina("garaz")
	var gp = poz.duplicate()
	gp.color = Color(0.03, 0.07, 0.06, 0.97)
	skup["garaz"].add_child(gp)
	popis(skup["garaz"], 34, S, Vector2(-600, 14), 1200).text = "VYBER SI VŮZ"
	var gy = 70
	for r in [["AUTA", "auto", Color(0.4, 0.1, 0.07, 0.95), 4], ["AUTOBUSY", "autobus", Color(0.4, 0.2, 0.07, 0.95), 4], ["TROLEJBUSY", "trolejbus", Color(0.08, 0.24, 0.42, 0.95), 4]]:
		popis(skup["garaz"], 20, S, Vector2(-610, gy), 400, 0).text = r[0]
		gy += 30
		var gi = 0
		for t in H.NABIDKA[r[1]]:
			tlac("garaz", "g_" + t, "", S, Vector2(-610 + (gi % 4) * 308, gy + (gi / 4) * 88), Vector2(298, 80), H.vyber_vuz.bind(t), r[2], 18)
			gi += 1
		gy += ((gi - 1) / 4 + 1) * 88 + 6
	tlac("garaz", "g_zpet", "ZPĚT", S, Vector2(314, 612), Vector2(298, 74), H.garaz_zpet, Color(0.2, 0.22, 0.24, 0.95), 24)
	skup["garaz"].visible = false

# ------------------------------------------------------------ HLAVNI MENU: vlevo rozcestnik, vpravo stranka
var m_str = "uvod"
var m_veci = {}              # stranka -> co na ni patri
var m_dnes = null
const M_MISTA = [["MĚSTO A PRÁCE", Color(0.08, 0.28, 0.42, 0.97), ["Vozovka", "Továrna", "Trolejbusová čtvrť", "Trolejbusové parkoviště", "Nová vozovna", "Staré Město", "Autobusové nádraží"]],
	["DOMOV A VÝLETY", Color(0.1, 0.36, 0.22, 0.97), ["Domov", "Obchod", "Hradějčín", "Nádraží Hradějčín", "Nádraží Kamenice", "Dálnice", "Kolejov"]],
	["VOLNÝ ČAS", Color(0.42, 0.26, 0.06, 0.97), ["Offroad", "Derby v blátě", "Vrakoviště", "Benzinka", "Odpočívadlo", "Autobusová silnice"]]]

func _menu_priprav():
	var g = skup["menu"]
	var P = Vector2(0.5, 0.5)
	var poz = ColorRect.new()
	poz.color = Color(0.02, 0.05, 0.05, 0.5)
	poz.set_anchors_preset(Control.PRESET_FULL_RECT)
	poz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.add_child(poz)
	for q in [[Vector2(-620, -340), Vector2(360, 680), Color(0.03, 0.1, 0.08, 0.9)], [Vector2(-244, -340), Vector2(864, 680), Color(0.03, 0.06, 0.07, 0.84)]]:
		var k = Panel.new()
		k.add_theme_stylebox_override("panel", styl(q[2]))
		k.set_anchors_preset(Control.PRESET_CENTER)
		k.offset_left = q[0].x
		k.offset_top = q[0].y
		k.offset_right = q[0].x + q[1].x
		k.offset_bottom = q[0].y + q[1].y
		k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.add_child(k)
	popis(g, 40, P, Vector2(-600, -326), 320).text = "RYS"
	menu_nadpis = popis(g, 26, P, Vector2(-600, -274), 320)
	menu_nadpis.text = "AUTO FACTORY"
	tlac("menu", "hrat", "HRÁT", P, Vector2(-600, -222), Vector2(320, 88), H.hrat, Color(0.1, 0.5, 0.22, 0.98), 38)
	var y = -124
	for q in [["m_uvod", "DNES", "uvod"], ["m_vozy", "VOZY", "vozy"], ["m_mista", "KAM CHCI", "mista"], ["m_nast", "NASTAVENÍ", "nast"], ["m_hry", "ULOŽENÉ HRY", "hry"]]:
		tlac("menu", q[0], q[1], P, Vector2(-600, y), Vector2(320, 62), menu_strana.bind(q[2]), Color(0.13, 0.2, 0.19, 0.97), 24)
		y += 69
	tlac("menu", "reklamy", "MOJE REKLAMY", P, Vector2(-600, y), Vector2(320, 62), H.rek.otevri, Color(0.4, 0.16, 0.34, 0.97), 24)
	var od = popis(g, 13, P, Vector2(-606, 298), 332)
	od.text = "Fanouškovská hra, nesouvisí se Škodou Auto\nani s Českými drahami. Značky vozů jsou smyšlené."
	# DNES
	var nd = popis(g, 32, P, Vector2(-214, -326), 800, 0)
	m_dnes = popis(g, 22, P, Vector2(-214, -262), 804, 0)
	m_dnes.offset_bottom = 300
	m_dnes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nd.text = "DNES"
	m_veci["uvod"] = [nd, m_dnes]
	tlac("menu", "pad", "MINULE HRA SPADLA: UKÁZAT ZPRÁVU", P, Vector2(100, -330), Vector2(490, 52), func(): H.denik.ukaz(), Color(0.55, 0.2, 0.08, 0.97), 20)
	# VOZY
	nd = popis(g, 32, P, Vector2(-214, -326), 800, 0)
	nd.text = "VOZY V HALÁCH"
	m_veci["vozy"] = [nd]
	y = -262
	for m in [["auto", Color(0.44, 0.12, 0.09, 0.97)], ["autobus", Color(0.46, 0.25, 0.08, 0.97)], ["trolejbus", Color(0.08, 0.28, 0.48, 0.97)]]:
		tlac("menu", "do_" + m[0], "", P, Vector2(-214, y), Vector2(500, 116), H.domu.bind(m[0]), m[1], 26)
		tlac("menu", "zm_" + m[0], "JINÝ VŮZ", P, Vector2(300, y), Vector2(290, 116), H.garaz, Color(0.2, 0.24, 0.22, 0.97), 22)
		m_veci["vozy"] += ["do_" + m[0], "zm_" + m[0]]
		y += 130
	tlac("menu", "garaz", "VŠECHNY VOZY", P, Vector2(-214, y), Vector2(804, 88), H.garaz, Color(0.55, 0.34, 0.05, 0.97), 28)
	m_veci["vozy"].append("garaz")
	nd = popis(g, 18, P, Vector2(-214, y + 104), 804, 0)
	nd.text = "Ťuknutím na halu se do ní přeneseš a vůz tam na tebe bude čekat."
	m_veci["vozy"].append(nd)
	# KAM CHCI
	m_veci["mista"] = []
	var x = -224
	for s in M_MISTA:
		nd = popis(g, 22, P, Vector2(x, -322), 268)
		nd.text = s[0]
		m_veci["mista"].append(nd)
		y = -276
		for m in s[2]:
			tlac("menu", "j_" + m, m.to_upper(), P, Vector2(x, y), Vector2(268, 78), H.jet.bind(m), s[1], 18)
			m_veci["mista"].append("j_" + m)
			y += 86
		x += 278
	# NASTAVENI
	nd = popis(g, 32, P, Vector2(-214, -326), 800, 0)
	nd.text = "NASTAVENÍ"
	m_veci["nast"] = [nd]
	y = -262
	for q in [["kvalita", H.kvalita, "Když se hra trhá, dej JEDNODUCHÁ."], ["denni", H.denni, "ČAS BĚŽÍ: střídá se den a noc a jezdí se podle hodin."], ["doprava", H.vlaky.prepni_dopravu, "Ostatní auta a autobusy na silnicích."], ["sezona", H.sez.dalsi, "Podle data v telefonu, pevně jedno období, nebo úplně VYPNUTO."]]:
		tlac("menu", q[0], "", P, Vector2(-214, y), Vector2(804, 84), q[1], Color(0.1, 0.26, 0.34, 0.97), 24)
		nd = popis(g, 17, P, Vector2(-206, y + 87), 790, 0)
		nd.text = q[2]
		m_veci["nast"] += [q[0], nd]
		y += 138
	# ULOZENE HRY
	nd = popis(g, 32, P, Vector2(-214, -326), 800, 0)
	nd.text = "ULOŽENÉ HRY"
	m_veci["hry"] = [nd]
	y = -262
	for k in [1, 2, 3]:
		nd = popis(g, 22, P, Vector2(-206, y), 796, 0)
		m_hry.append(nd)
		m_veci["hry"].append(nd)
		tlac("menu", "hra_%d" % k, "", P, Vector2(-214, y + 72), Vector2(262, 78), hra_klik.bind("hra", k), Color(0.1, 0.45, 0.2, 0.97), 22)
		tlac("menu", "rano_%d" % k, "", P, Vector2(58, y + 72), Vector2(300, 78), hra_klik.bind("rano", k), Color(0.42, 0.26, 0.06, 0.97), 20)
		tlac("menu", "reset_%d" % k, "", P, Vector2(368, y + 72), Vector2(222, 78), hra_klik.bind("reset", k), Color(0.46, 0.1, 0.07, 0.97), 22)
		m_veci["hry"] += ["hra_%d" % k, "rano_%d" % k, "reset_%d" % k]
		y += 178
	nd = popis(g, 17, P, Vector2(-206, y - 8), 796, 0)
	nd.text = "Hra se ukládá i sama. Na začátku každého dne si ho schová, aby ses k němu mohl vrátit."
	m_veci["hry"].append(nd)
	menu_strana("uvod")
	return poz

var m_hry = []
var hra_jistota = ""         # tlacitko, ktere ceka na druhe tuknuti
var hra_jist_c = 0

func hry_popis():
	for k in [1, 2, 3]:
		var s = H.precti(k)
		var plna = s != null and s.has("vozy")
		var ja = k == H.pozice
		var den = int(s.get("vlaky", {}).get("den", 1)) if plna else 0
		m_hry[k - 1].text = "HRA %d%s\n%s" % [k, "   ► tuhle teď hraješ" if ja else "", "Den %d, %s, %d Kč" % [den, H.vlaky.cas_text(float(s["vlaky"].get("cas", 0.0))), int(s.get("mesto", {}).get("penize", 0))] if plna else "Prázdná, začneš od prvního dne."]
		m_hry[k - 1].modulate = Color(0.7, 1.0, 0.75) if ja else Color.WHITE
		text("hra_%d" % k, "ULOŽIT (SAVE)" if ja else ("NAČÍST" if plna else "NOVÁ HRA"))
		var r = H.precti(k, true)
		var je = r != null and r.has("vlaky")
		var nas = m_str == "hry"
		videt("rano_%d" % k, nas and je)
		videt("reset_%d" % k, nas and (plna or ja))
		text("rano_%d" % k, "OPRAVDU ZPĚT?\nťukni znovu" if hra_jistota == "rano_%d" % k else ("ZPĚT NA ZAČÁTEK\nDNE %d" % int(r["vlaky"].get("den", 1)) if je else ""))
		text("reset_%d" % k, "OPRAVDU SMAZAT?\nťukni znovu" if hra_jistota == "reset_%d" % k else "RESET")

func hra_klik(co, k):
	var id = "%s_%d" % [co, k]
	if co != "hra" and hra_jistota != id:
		hra_jistota = id
		hra_jist_c += 1
		var c = hra_jist_c
		hry_popis()
		get_tree().create_timer(4.0).timeout.connect(func():
			if c == hra_jist_c:
				hra_jistota = ""
				hry_popis())
		return
	hra_jistota = ""
	hra_jist_c += 1
	if co == "rano":
		H.hra_rano(k)
	elif co == "reset":
		H.hra_reset(k)
	elif k == H.pozice:
		H.uloz_rucne()
	else:
		H.hra_nacti(k)

func menu_strana(s):
	m_str = s
	for k in m_veci:
		for q in m_veci[k]:
			if q is String:
				videt(q, k == s)
			else:
				q.visible = k == s
	for q in [["m_uvod", "uvod"], ["m_vozy", "vozy"], ["m_mista", "mista"], ["m_nast", "nast"], ["m_hry", "hry"]]:
		tl[q[0]]["u"].modulate = Color(1.5, 1.7, 1.2) if q[1] == s else Color.WHITE
	if s == "hry":
		hra_jistota = ""
		hry_popis()
	videt("pad", s == "uvod" and H.denik != null and H.denik.spadla)
	menu_dnes()
	if H.sez.hotovo or s == "nast":
		H.sez.popis()

func menu_dnes():
	if H.uzav == null or H.vlaky.spoje.is_empty():
		m_dnes.text = "Vítej v továrně."
		return
	var W = H.vlaky
	var T = ["%s, den %d, %s" % [H.tel.den_jm(W.den).capitalize(), W.den, W.cas_text()], "Peníze: %d Kč" % H.mesto.penize]
	T.append("Máš volno." if H.tel.volno(W.den) else "Směna od 6:00 do 20:00.")
	T.append("Výplata: " + H.vyp.stav() + ".")
	T.append("Linka 24 jede jen k Vozovně (víkend)." if W.vikend() else "Linka 24 jede z Velkého kruháku až k Benzince.")
	T.append("Roční období: " + H.sez.JM[H.sez.jaka()].to_lower() + (", podle data v telefonu" if H.sez.volba == 0 else ""))
	T.append("")
	var u = H.uzav.plan(W.den)
	T.append("Uzavírka: " + H.uzav.U[u][0] + ". Zastávky pro objížďku najdeš v telefonu." if u >= 0 else "Všechny silnice jsou otevřené.")
	if H.sez.namrzlo():
		T.append("Troleje jsou namrzlé. S baterií jezdíš dál a máš zimní bonus.")
	elif H.sez.vyluka():
		T.append("Místo některých trolejbusů jezdí náhradní autobusy.")
	if H.sef != null and H.sef.rad != null:
		T.append("Domluveno se šéfem: linka %s, výjezd %s." % [H.sef.rad["l"], W.cas_text(H.sef.rad["T"][0][0][1])])
	T += ["", "Chůze: joystick vlevo, rozhlížíš se tažením vpravo.", "Dveře, kapotu nebo díl otevřeš, když na ně namíříš křížkem.", "Vůz řídíš šipkami na displeji."]
	m_dnes.text = "\n".join(T)

func penize(k):
	var s = str(k)
	for i in range(s.length() - 3, 0, -3):
		s = s.insert(i, " ")
	if penize_l.text != s + " Kč":
		penize_l.text = s + " Kč"

func cas(s):
	cas_l.text = s

func sipka_ukaz(a, uhel = 0.0, s = ""):
	nav_s.visible = a
	nav_l.visible = a
	if a:
		nav_s.rotation = lerp_angle(nav_s.rotation, uhel, 0.2)
		nav_l.text = s

func seznam(titul, radky, aux = null, strana = 0):
	pust_vse()
	sez = radky
	sez_aux = aux
	sez_tit = titul
	sez_str = clampi(strana, 0, maxi(0, (sez.size() - 1) / 15))
	_sez_kresli()
	skup["seznam"].visible = true

func _sez_kresli():
	skup["seznam"].get_child(1).text = sez_tit
	for i in range(15):
		var k = sez_str * 15 + i
		videt("s_%d" % i, k < sez.size())
		if k < sez.size():
			text("s_%d" % i, sez[k][0])
			tl["s_%d" % i]["u"].self_modulate = sez[k][2]
	videt("s_min", sez_str > 0)
	videt("s_dal", (sez_str + 1) * 15 < sez.size())
	videt("s_aux", sez_aux != null)
	if sez_aux != null:
		text("s_aux", sez_aux[0])

func sez_klik(i):
	var k = sez_str * 15 + i
	if k < sez.size():
		sez[k][1].call()

func sez_list(d):
	sez_str = clampi(sez_str + d, 0, (sez.size() - 1) / 15)
	_sez_kresli()

func sez_pom():
	if sez_aux != null:
		sez_aux[1].call()

func sez_zavri():
	pust_vse()
	skup["seznam"].visible = false
	H.uloz()

func mapa_ukaz():
	pust_vse()
	mapa_v.ukaz_me()
	skup["mapa"].visible = true

func mapa_zavri():
	pust_vse()
	skup["mapa"].visible = false
	H.uloz()

func mapa_lupa(k):
	mapa_v.lupa(k)

func garaz_popis():
	for t in H.KRATCE:
		var je = H.volba[H.Vozidlo.DRUH[t]] == t
		text("g_" + t, H.Vozidlo.TYPY[t]["jm"].split(" ", true, 1)[1].replace(" (", "\n(") + ("  ●" if je else ""))
		tl["g_" + t]["u"].self_modulate = Color(1.3, 1.9, 1.3) if je else Color.WHITE

func hl_ukaz():
	pust_vse()
	hl_popis()
	skup["hlaseni"].visible = true

func hl_popis():
	hl_pole.text = H.hlasky[H.hl_vybr]["t"]
	text("h_kdy", "KDY: " + H.KDY[int(H.hlasky[H.hl_vybr]["kdy"])])
	for i in range(6):
		var t = H.hlasky[i]["t"]
		text("h_%d" % i, "%d. %s" % [i + 1, "(prázdné)" if t == "" else (t if t.length() < 34 else t.substr(0, 32) + "…")])
		tl["h_%d" % i]["u"].self_modulate = Color(1.2, 2.4, 1.4) if i == H.hl_vybr else Color.WHITE

func hl_cti():
	H.hlasky[H.hl_vybr]["t"] = hl_pole.text.strip_edges()

func hl_zavri():
	hl_pole.release_focus()
	DisplayServer.virtual_keyboard_hide()
	skup["hlaseni"].visible = false
	pust_vse()

func tr_ukaz():
	pust_vse()
	tr_popis()
	skup["trasa"].visible = true

func tr_popis():
	var x = H.trasa[H.tr_vybr]
	tr_pole.text = x["n"]
	tr_pole.caret_column = tr_pole.text.length()
	text("t_druh", H.DRUHY[int(x["d"])])
	for i in range(10):
		var n = H.trasa[i]["n"]
		text("t_%d" % i, "%d. %s" % [i + 1, "–" if n == "" else (n if n.length() < 18 else n.substr(0, 16) + "…")] + ("" if n == "" or int(H.trasa[i]["d"]) == 0 else "\n" + H.DRUHY[int(H.trasa[i]["d"])].to_lower()))
		tl["t_%d" % i]["u"].self_modulate = Color(1.2, 2.4, 1.4) if i == H.tr_vybr else Color.WHITE

func tr_cti():
	# carky rozdeli text do dalsich policek
	var i = H.tr_vybr
	var L = tr_pole.text.split(",", false)
	if L.is_empty():
		H.trasa[i]["n"] = ""
	for q in L:
		if i > 9:
			break
		if q.strip_edges() != "":
			H.trasa[i]["n"] = q.strip_edges().substr(0, 40)
			i += 1

func tr_zavri():
	tr_pole.release_focus()
	DisplayServer.virtual_keyboard_hide()
	skup["trasa"].visible = false
	pust_vse()

func led_ukaz(v):
	led_pole[0].text = v.cislo()
	led_pole[1].text = v.smer()
	led_pole[2].text = v.druhy_text()
	pust_vse()
	led_popis(v)
	skup["led"].visible = true

func led_popis(v):
	text("l_manip", "MANIPULAČNÍ JÍZDA, NENASTUPUJTE\n" + ("SVÍTÍ (ťukni a vrátí se linka)" if v.led_stav == 1 else "ROZSVÍTIT"))
	text("l_vyp", "ROZSVÍTIT TABULE" if v.led_stav == 2 else "VYPNOUT TABULE")
	var h = v.T.has("hlasi")
	for n in ["l_barva", "l_efekt", "l_hlas", "l_rekni"]:
		videt(n, h)
	text("l_barva", "BARVA LED\n" + v.LED_JMENA[v.led["barva"]])
	text("l_efekt", "EFEKT\n" + v.LED_EFEKTY[v.led["efekt"]])
	text("l_hlas", "HLÁŠENÍ\n" + ("ZAPNUTO" if v.led["hlas"] else "VYPNUTO"))
	tl["l_barva"]["l"].modulate = v.LED_BARVY[v.led["barva"]]

func led_cti(v):
	v.led["vlastni"] = true
	v.led["cislo"] = led_pole[0].text.strip_edges()
	v.led["text"] = led_pole[1].text.strip_edges().to_upper()
	v.led["text2"] = led_pole[2].text.strip_edges().to_upper()

func led_zavri():
	for l in led_pole:
		l.release_focus()
	DisplayServer.virtual_keyboard_hide()
	skup["led"].visible = false
	pust_vse()

func ukaz(sk, a):
	if skup[sk].visible != a:
		skup[sk].visible = a
		if not a:
			for nm in tl:
				if skup[sk].is_ancestor_of(tl[nm]["u"]):
					tl[nm]["je"] = false

func zprava(s, cas = 3.5):
	if H.stavby != null:
		s = H.stavby.nazev(s)
	hlaska.text = s
	hlaska.add_theme_font_size_override("font_size", 23 if s.length() < 110 else 19)
	hl_t = cas

# ------------------------------------------------------------ OVLADANI HRACE (chuze a jizda)
func _umisti(u, kotva, pos, vel):
	u.anchor_left = kotva.x
	u.anchor_right = kotva.x
	u.anchor_top = kotva.y
	u.anchor_bottom = kotva.y
	u.offset_left = pos.x
	u.offset_top = pos.y
	u.offset_right = pos.x + vel.x
	u.offset_bottom = pos.y + vel.y

func _kresli(nm, ik, druh, barva):
	var u = tl[nm]["u"]
	u.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var k = Knof.new()
	k.ik = ik
	k.druh = druh
	k.barva_sv = barva
	k.F = pismo
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.set_anchors_preset(Control.PRESET_FULL_RECT)
	u.add_child(k)
	u.move_child(k, 0)
	kn[nm] = k
	return k

func _kulate(nm, ik, kotva, pos, vel, barva = Knof.JANTAR, pis = ""):
	_umisti(tl[nm]["u"], kotva, pos, Vector2(vel, vel))
	tl[nm]["l"].visible = false
	for x in tl[nm]["u"].get_children():
		if x is Polygon2D:
			x.visible = false
	_kresli(nm, ik, "kolo", barva).pis = pis

func _siroke(nm, ik, druh = "siroke"):
	_kresli(nm, ik, druh, Knof.JANTAR)
	var l = tl[nm]["l"]
	l.offset_left = 62.0 if ik != "" else 10.0
	l.offset_right = -10.0
	l.add_theme_color_override("font_color", Color(0.1, 0.08, 0.04) if druh == "hlavni" else Knof.BILA)

func _podloz(l, prouzek = null):
	l.add_theme_constant_override("outline_size", 0)
	l.add_theme_color_override("font_color", Knof.BILA)
	var p = Podklad.new()
	p.prouzek = prouzek
	p.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.add_child(p)
	return p

func _hrac_ui():
	var A = Vector2(0, 0)
	var B = Vector2(1, 0)
	var C = Vector2(0, 1)
	var D = Vector2(1, 1)
	var S = Vector2(0.5, 0)
	var M = Vector2(0.5, 1)
	# --- vlevo nahore: cas a penize, pod nimi mapka a telefon
	var pr = Panel.new()
	var ps = styl(Knof.TMA, 12)
	ps.set_border_width_all(0)
	pr.add_theme_stylebox_override("panel", ps)
	pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_umisti(pr, A, Vector2(24, 14), Vector2(204, 40))
	skup["spol"].add_child(pr)
	for q in [[cas_l, Vector2(38, 17), 0, Knof.BILA, 24], [penize_l, Vector2(96, 19), 2, Knof.JANTAR, 22]]:
		_umisti(q[0], A, q[1], Vector2(80 if q[2] == 0 else 118, 34))
		q[0].horizontal_alignment = q[2]
		q[0].add_theme_constant_override("outline_size", 0)
		q[0].add_theme_color_override("font_color", q[3])
		q[0].add_theme_font_size_override("font_size", q[4])
		q[0].move_to_front()
	_umisti(minimapa, A, Vector2(24, 60), Vector2(204, 186))
	minimapa.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var mm = minimapa.get_child(1)
	mm.offset_left = 4
	mm.offset_top = 4
	mm.offset_right = -4
	mm.offset_bottom = -4
	var ram = Panel.new()
	var rs = styl(Color.WHITE, 11)
	rs.draw_center = false
	rs.set_border_width_all(5)
	rs.border_color = Color(0.055, 0.065, 0.075, 0.92)
	ram.add_theme_stylebox_override("panel", rs)
	ram.set_anchors_preset(Control.PRESET_FULL_RECT)
	ram.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimapa.add_child(ram)
	_kulate("telefon", "telefon", A, Vector2(286, 74), 78)
	# --- vpravo nahore
	_kulate("menu", "menu", B, Vector2(-102, 16), 78)
	_kulate("navig", "spendlik", B, Vector2(-192, 16), 78, Knof.ZELENA)
	_kulate("vystup", "ven", B, Vector2(-102, 108), 78, Knof.JANTAR, "VYSTOUPIT")
	_kulate("kamera", "kamera", B, Vector2(-192, 108), 78)
	# --- chuze
	for q in [[joy_kruh, 100.0, Color(0.055, 0.065, 0.075, 0.3), 0.34], [joy_knof, 45.0, Color(Knof.BILA, 0.75), 0.0]]:
		q[0].add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		q[0].draw.connect(func():
			q[0].draw_circle(Vector2(q[1], q[1]), q[1], q[2], true, -1.0, true)
			if q[3] > 0.0:
				q[0].draw_arc(Vector2(q[1], q[1]), q[1] - 2.0, 0, TAU, 64, Color(Knof.BILA, q[3]), 3.0, true))
	_kulate("beh", "beh", C, Vector2(268, -138), 92)
	_kulate("batoh", "batoh", C, Vector2(376, -134), 84)
	_kulate("skok", "skok", D, Vector2(-406, -306), 104)
	_kulate("zamek", "zamceno", B, Vector2(-102, 108), 78)
	_umisti(tl["akce"]["u"], D, Vector2(-290, -142), Vector2(264, 108))
	_umisti(tl["demont"]["u"], D, Vector2(-290, -232), Vector2(264, 78))
	_umisti(tl["ridit"]["u"], D, Vector2(-290, -322), Vector2(264, 78))
	_siroke("akce", "", "hlavni")
	_siroke("demont", "klic")
	_siroke("ridit", "volant")
	_siroke("otoc_ch", "", "vystraha")
	_siroke("otoc_j", "", "vystraha")
	_siroke("misto", "", "hlavni")
	_siroke("vlozit", "", "hlavni")
	_siroke("nalozit", "")
	_siroke("hovor", "")
	zam.text = ""
	var kr = Control.new()
	kr.draw.connect(func():
		var cil = zam.modulate.r < 0.8
		kr.draw_circle(Vector2(20, 24), 3.4, Color(0, 0, 0, 0.45), true, -1.0, true)
		kr.draw_circle(Vector2(20, 24), 2.4, Color.WHITE, true, -1.0, true)
		if cil:
			kr.draw_arc(Vector2(20, 24), 13.0, 0, TAU, 32, Color.WHITE, 2.5, true))
	kr.set_meta("cil", false)
	zam.add_child(kr)
	nav_k = kr
	# --- jizda
	_kulate("vlevo", "vlevo", C, Vector2(26, -166), 140)
	_kulate("vpravo", "vpravo", C, Vector2(186, -166), 140)
	var x = 28
	for q in [["blik_l", "blik_l", Knof.ZELENA], ["svetla", "svetla", Knof.MODRA], ["blik_p", "blik_p", Knof.ZELENA], ["klakson", "klakson", Knof.JANTAR]]:
		_kulate(q[0], q[1], C, Vector2(x, -258), 74, q[2])
		x += 86
	x = 28
	for q in [["dvere", "dvere", Knof.JANTAR], ["zadni", "dvere", Knof.JANTAR], ["hlasit", "hlaseni", Knof.JANTAR], ["navic", "linka", Knof.JANTAR], ["led_ed", "cedule", Knof.JANTAR], ["vyzvi", "listek", Knof.CERVENA]]:
		_kulate(q[0], q[1], C, Vector2(x, -364), 74, q[2])
		x += 86
	_kulate("start", "zapal", D, Vector2(-130, -348), 82)
	_kulate("rucka", "rucka", D, Vector2(-278, -292), 82, Knof.CERVENA)
	for q in [["nahoru", Vector2(-148, -238), Vector2(118, 212), "PLYN", Knof.ZELENA], ["dolu", Vector2(-306, -180), Vector2(140, 154), "BRZDA", Knof.CERVENA]]:
		_kulate(q[0], "", D, q[1], 100, q[4], q[3])
		_umisti(tl[q[0]]["u"], D, q[1], q[2])
		kn[q[0]].druh = "pedal"
	rychl.modulate.a = 0.0
	stop.modulate.a = 0.0
	var bu = Budik.new()
	bu.F = pismo
	bu.zdroj = rychl
	bu.stop = stop
	bu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_umisti(bu, M, Vector2(-300, -88), Vector2(600, 70))
	skup["jizda"].add_child(bu)
	# --- texty nahore uprostred
	_umisti(napis2, A, Vector2(252, 17), Vector2(420, 30))
	_podloz(napis2)
	_umisti(napis, S, Vector2(-380, 60), Vector2(760, 34))
	_podloz(napis)
	_umisti(nav_l, S, Vector2(-380, 112), Vector2(760, 32))
	nav_p = _podloz(nav_l)
	nav_p.vlevo = 44.0
	nav_s.color = Knof.ZELENA
	nav_s.scale = Vector2(0.52, 0.52)
	nav_s.get_parent().offset_top = 128
	nav_s.get_parent().move_to_front()
	_umisti(hlaska, S, Vector2(-280, 166), Vector2(560, 38))
	_podloz(hlaska, Knof.JANTAR)

func _hrac_stav():
	# kontrolky a popisky podle toho, co se prave deje
	var v = H.v_aute
	for nm in kn:
		var u = tl[nm]["u"]
		if not u.is_visible_in_tree():
			continue
		var k = kn[nm]
		var t = tl[nm]["l"].text
		var sv = u.self_modulate != Color.WHITE
		var p = k.pis
		match nm:
			"dvere":
				k.ik = "okno" if t == "OKNA" else "dvere"
				p = "OKNA" if t == "OKNA" else "PŘEDNÍ"
				sv = t.begins_with("ZAVŘÍT")
			"zadni":
				p = "ZADNÍ"
				k.barva_sv = Knof.CERVENA if sv else Knof.JANTAR
				sv = sv or t.begins_with("ZAVŘÍT")
			"navic":
				k.ik = "linka" if t == "LINKA" else "stresni"
				p = "LINKA" if t == "LINKA" else "STŘECHA"
			"led_ed":
				p = "LED" if t.ends_with("LED") else "CEDULE"
			"hlasit":
				p = "HLÁŠENÍ"
			"vyzvi":
				p = "VYZVAT"
				sv = true
			"start":
				p = t
				sv = t == "VYPNOUT"
				k.barva_sv = Knof.ZELENA
			"zamek":
				k.ik = "zamceno" if t == "ODEMKNOUT" else "odemceno"
				p = t
			"batoh":
				p = "BATOH"
			"telefon":
				var i = t.find("●")
				var vola = t.begins_with("VOLÁ")
				sv = i >= 0 or vola
				k.barva_sv = Knof.ZELENA if vola else Knof.JANTAR
				p = "VOLÁ ŠÉF" if vola else ("nové: " + t.substr(i + 1) if i >= 0 else "")
			"blik_l", "blik_p":
				sv = v != null and v.blik == (-1 if nm == "blik_l" else 1) and fmod(v.t, 0.8) < 0.4
			"navig":
				sv = nav_s.visible
		k.nastav(sv, tl[nm]["je"], p)
	var c = zam.modulate.r < 0.8
	if nav_k.get_meta("cil") != c:
		nav_k.set_meta("cil", c)
		nav_k.queue_redraw()
	if nav_s.visible:
		nav_s.position.x = -nav_p.sirka * 0.5 - 26.0

func _process(delta):
	hl_t -= delta
	hlaska.visible = hl_t > 0.0
	_hrac_stav()
	for nm in tl:
		if tl[nm]["je"] != tl[nm].get("jm", false):
			tl[nm]["jm"] = tl[nm]["je"]
			if not kn.has(nm):
				tl[nm]["u"].modulate = Color(1.6, 1.6, 1.6) if tl[nm]["je"] else Color.WHITE

func _co_je(p):
	var v = tl.keys()
	v.reverse()
	for nm in v:
		var u = tl[nm]["u"]
		if u.is_visible_in_tree() and u.get_global_rect().has_point(p):
			return nm
	return ""

func pust_vse():
	prsty.clear()
	joy = Vector2.ZERO
	joy_knof.position = Vector2(55, 55)
	for nm in tl:
		tl[nm]["je"] = false

func _input(e):
	if e is InputEventScreenTouch:
		if e.pressed:
			var nm = _co_je(e.position)
			if nm != "":
				prsty[e.index] = nm
				tl[nm]["je"] = true
				if skup["telefon"].is_ancestor_of(tl[nm]["u"]):      # na telefonu rozhoduje az zvednuti prstu: tuknuti, nebo tah
					H.tel.dotek(e.position)
				elif tl[nm]["fn"] != null:
					tl[nm]["fn"].call()
			elif skup["mapa"].visible:
				prsty[e.index] = "mapa"
				mapa_z = e.position
				mapa_tah = 0.0
			elif skup["rek"].visible or skup["pdf"].visible or skup["seznam"].visible or skup["menu"].visible or skup["led"].visible or skup["hlaseni"].visible or skup["trasa"].visible or skup["garaz"].visible:
				return
			elif skup["chuze"].visible and e.position.x < get_viewport().get_visible_rect().size.x * 0.4 and not "joy" in prsty.values():
				prsty[e.index] = "joy"
				joy_s = e.position
			else:
				prsty[e.index] = "pohled"
		elif prsty.has(e.index):
			var nm = prsty[e.index]
			prsty.erase(e.index)
			if tl.has(nm) and skup["telefon"].is_ancestor_of(tl[nm]["u"]):
				tl[nm]["je"] = false
				H.tel.pusten(nm, e.position)
				return
			if nm == "mapa" and mapa_tah < 14.0:
				mapa_v.tuk(e.position)
			if nm == "joy":
				joy = Vector2.ZERO
				joy_knof.position = Vector2(55, 55)
			elif tl.has(nm) and not nm in prsty.values():
				tl[nm]["je"] = false
	elif e is InputEventScreenDrag and prsty.has(e.index):
		if tl.has(prsty[e.index]) and skup["telefon"].is_ancestor_of(tl[prsty[e.index]]["u"]):
			H.tel.tah(e.relative, tl[prsty[e.index]])
		elif prsty[e.index] == "joy":
			joy = ((e.position - joy_s) / 85.0).limit_length(1.0)
			joy_knof.position = Vector2(55, 55) + joy * 70.0
		elif prsty[e.index] == "mapa":
			mapa_tah += e.relative.length()
			mapa_v.posun(e.relative)
		elif prsty[e.index] == "pohled":
			pohled += e.relative
