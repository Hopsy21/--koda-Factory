extends Node3D
# RYS AUTO FACTORY - neoficialni fanouskovska hra
const Vozidlo = preload("res://scripts/vozidlo.gd")
const Hrac = preload("res://scripts/hrac.gd")
const Svet2 = preload("res://scripts/svet2.gd")
const Stare = preload("res://scripts/stare_mesto.gd")
const Kraj = preload("res://scripts/hradejcin.gd")
const Stavby = preload("res://scripts/stavby.gd")
const Telefon = preload("res://scripts/telefon.gd")
const Doprava = preload("res://scripts/doprava.gd")
const Hud = preload("res://scripts/hud.gd")
const Pec = preload("res://scripts/pec.gd")
const ULOZ = "user://save.json"
var STANI = {"auto": Vector3(-18, 0, -1), "autobus": Vector3(0, 0, 0), "trolejbus": Vector3(18, 0, 0)}
const BARVY = [Color(0.62, 0.1, 0.08), Color(0.86, 0.84, 0.78), Color(0.1, 0.3, 0.52), Color(0.12, 0.34, 0.2), Color(0.85, 0.6, 0.1), Color(0.48, 0.2, 0.08), Color(0.09, 0.1, 0.11), Color(0.75, 0.32, 0.08)]
const VOZ = Vector3(55, 0, 6)
const SX = 95.0
const Z0 = 40.0
const Z1 = 150.0
const RR = 20.0

var hud = null
var hrac = null
var vozy = {}
var zvuky = {}
var mat_kour = null
var mat_plech = null
var tex_led = null
var mat_praskle = null
var mat_ohen = null
var mat_rez = null
var mat_bahno = null
var mesto = null
var vlaky = null
var stare = null
var zav = null               # nakladni vlak, bar, snih, Vanoce
var zav_s = {}
var kus = null               # kusy T89 a stavba vlastniho
var tvs = null               # televize
var vyp = null               # denni vyplata
var denik = null             # zapis pro pripad padu
var sml = null               # smlouvy, najem a uctovani
var cesta = -1               # den, ze ktereho jsem odesel do jineho dne (-1 = nikam)
var lampy_T = []             # kde vsude stoji poulicni lampy
var pan = null               # panelak s vytahem
var kraj = null              # Hradejcin, dalnice, muj domek
var tel = null
var novy_start = true        # nova hra a stare ulozene pozice: Lux 2000 k domku, vuz 25 do vozovny
var mat_spalene = null
var has_zv = null
var has_pe = null
var volba = {"auto": "auto", "autobus": "autobus", "trolejbus": "t30"}
var ulozene = {}             # stav vozu, ktere zrovna nestoji v hale
var v_aute = null
var pohled = 0
var kyaw = 0.0
var kpit = 0.0
var kam3 = null
var cil = null
var cil_v = null
var troleje = []             # body stredni cary troleji
var proud = true
var vypinac = Vector3.ZERO
var stavby = null
var zel = null                # prestavba nadrazi, nove koleje, vlecka
var zastavky = []
const Osada = preload("res://scripts/osada.gd")
const Kamaradi = preload("res://scripts/kamaradi.gd")
var osada = null
var kam = null
const Uzavirky = preload("res://scripts/uzavirky.gd")
const Sef = preload("res://scripts/sef.gd")
const Reklamy = preload("res://scripts/reklamy.gd")
var rek = null
var nater = null
const Sezony = preload("res://scripts/sezony.gd")
var uzav = null
var sef = null
var sez = null
var volba_obdobi = 0         # jen pro zkousky
var preveze = 0
var slunce = null
var prostredi = null
var noc = 3
var kval = 1
var easy = false             # JEDNODUCHA grafika pro slabe telefony (kval je pak 0)
var kval_sam = true          # hrac si grafiku jeste nevybral, hra ji smi sama snizit
var fps_t = -6.0
var fps_n = 0
var svetla_hala = []
var ukl_t = 0.0
var utah_t = 0.0
var otres = 0.0
var klax = null
var bezproudu_t = 0.0
var kostky = []

func _ready():
	sez = Sezony.new()
	sez.H = self
	add_child(sez)
	sez.volba = volba_obdobi
	rek = Reklamy.new()
	rek.H = self
	add_child(rek)
	rek.priprav()
	nater = preload("res://scripts/nater.gd").new()
	nater.H = self
	add_child(nater)
	nater.priprav()
	for n in ["motor", "trolej", "starter", "dvere", "cvak", "naraz", "sklo", "klakson", "utah", "ohen", "hasicak", "vybuch", "pumpa", "lis", "kasa", "vlak", "houkacka", "zvonek", "brzdy", "kocky", "zvonek_z", "pip", "t89", "vrz0", "vrz1", "vrz2", "zkrat"]:
		var w = load("res://sounds/" + n + ".wav")
		if n in ["motor", "trolej", "klakson", "ohen", "hasicak", "pumpa", "vlak", "zvonek", "kocky", "t89"]:
			w.loop_mode = AudioStreamWAV.LOOP_FORWARD
			w.loop_begin = 0
			w.loop_end = int(w.get_length() * w.mix_rate)
		zvuky[n] = w
	klax = AudioStreamPlayer.new()
	klax.stream = zvuky["klakson"]
	klax.volume_db = -12.0
	add_child(klax)
	mat_kour = StandardMaterial3D.new()
	mat_kour.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_kour.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_kour.vertex_color_use_as_albedo = true
	mat_kour.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	var gt = GradientTexture2D.new()
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	gt.gradient = Gradient.new()
	gt.gradient.set_color(0, Color(1, 1, 1, 1))
	gt.gradient.set_color(1, Color(1, 1, 1, 0))
	gt.width = 64
	gt.height = 64
	mat_kour.albedo_texture = gt
	mat_ohen = mat_kour.duplicate()
	mat_ohen.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat_ohen.albedo_color = Color(1.5, 1.3, 1.1)
	mat_spalene = StandardMaterial3D.new()
	mat_spalene.albedo_color = Color(0.03, 0.028, 0.026, 0.86)
	mat_spalene.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_spalene.roughness = 1.0
	mat_spalene.metallic_specular = 0.05
	# rez a bahno: skvrny z sumu pres cele vozidlo
	var skv = FastNoiseLite.new()
	skv.frequency = 0.03
	skv.fractal_octaves = 4
	var si = Image.create(128, 128, true, Image.FORMAT_RGBA8)
	for y in range(128):
		for x in range(128):
			var a = TAU * x / 128.0
			var b = TAU * y / 128.0
			var h = skv.get_noise_3d(cos(a) * 24.0 + sin(b) * 9.0, sin(a) * 24.0 + cos(b) * 24.0, sin(b) * 24.0)
			si.set_pixel(x, y, Color(1, 1, 1, clampf(0.62 + h * 2.4, 0.0, 1.0)))
	si.generate_mipmaps()
	mat_bahno = StandardMaterial3D.new()
	mat_bahno.albedo_texture = ImageTexture.create_from_image(si)
	mat_bahno.albedo_color = Color(0.24, 0.16, 0.1, 0.0)
	mat_bahno.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_bahno.uv1_triplanar = true
	mat_bahno.uv1_scale = Vector3.ONE * 0.8
	mat_bahno.roughness = 0.8
	mat_rez = mat_bahno.duplicate()
	mat_rez.albedo_color = Color(0.3, 0.15, 0.07, 0.72)
	mat_rez.roughness = 1.0
	await _krok(0.12, "Stavím silnice")
	await _svet()
	await _krok(0.9, "Vozy jedou z garáže")
	mat_plech = StandardMaterial3D.new()
	mat_plech.albedo_color = Color(0.42, 0.44, 0.46)
	mat_plech.metallic = 0.4
	mat_plech.roughness = 0.6
	var im = Image.create(16, 16, true, Image.FORMAT_RGBA8)
	for y in range(16):
		for x in range(16):
			im.set_pixel(x, y, Color(0.02, 0.02, 0.025, smoothstep(6.0, 7.8, Vector2(x - 7.5, y - 7.5).length()) * 0.8))
	im.generate_mipmaps()
	tex_led = ImageTexture.create_from_image(im)
	# praskle sklo: pavucina z hranic bunek
	var su = FastNoiseLite.new()
	su.noise_type = FastNoiseLite.TYPE_CELLULAR
	su.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	su.frequency = 0.035
	su.cellular_jitter = 1.0
	su.fractal_type = FastNoiseLite.FRACTAL_NONE
	var pi_ = Image.create(256, 256, true, Image.FORMAT_RGBA8)
	for y in range(256):
		for x in range(256):
			var k = 1.0 - smoothstep(-0.995, -0.93, su.get_noise_2d(x, y))
			pi_.set_pixel(x, y, Color(0.93, 0.97, 1.0, 0.2 + 0.75 * k))
	pi_.generate_mipmaps()
	mat_praskle = StandardMaterial3D.new()
	mat_praskle.resource_name = "sklo_praskle"
	mat_praskle.albedo_texture = ImageTexture.create_from_image(pi_)
	mat_praskle.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_praskle.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_praskle.uv1_triplanar = true
	mat_praskle.uv1_scale = Vector3(1.6, 1.6, 1.6)
	mat_praskle.roughness = 0.3
	_nacti_volbu()
	for t in STANI:
		_novy(t)
	hrac = Hrac.new()
	hrac.H = self
	add_child(hrac)
	hrac.global_position = Vector3(-15.0, 0.1, 4.2)
	hrac.yaw = 0.55
	kam3 = Camera3D.new()
	kam3.far = 700.0
	kam3.fov = 66.0
	add_child(kam3)
	hud = Hud.new()
	add_child(hud)
	tel = Telefon.new()
	tel.H = self
	add_child(tel)
	hud.priprav(self)
	tel.priprav(hud)
	_nacti()
	stavby._krok_dne(true)
	nater.dnes(true)
	_poznej_telefon()
	mesto.Sluc.hotovo([mesto.lis_d])
	_kvalita()
	_doba()
	hrac.kam.current = true
	menu()
	if nacita != null:
		nacita.hotovo()
	get_tree().create_timer(4.0).timeout.connect(priprav_hlas)      # vlastni texty se namluvi na pozadi

# ------------------------------------------------------------ SVET
func _mat(tex, uv, c = Color.WHITE):
	var m = StandardMaterial3D.new()
	m.albedo_texture = load("res://models/textury/" + tex + ".png")
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * uv
	m.albedo_color = c
	m.roughness = 1.0
	return m

func _barva(c):
	var m = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	return m

func _roviny(B, y, m):
	# rovna plocha libovolneho (vypukleho) tvaru
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1, B.size() - 1):
		var T = [B[0], B[i], B[i + 1]] if (B[i] - B[0]).cross(B[i + 1] - B[0]) > 0.0 else [B[0], B[i + 1], B[i]]
		for q in T:
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(q.x, y, q.y))
	var mi = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

func _plocha(x0, z0, x1, z1, y, m):
	var mi = MeshInstance3D.new()
	var p = PlaneMesh.new()
	p.size = Vector2(x1 - x0, z1 - z0)
	mi.mesh = p
	mi.position = Vector3((x0 + x1) * 0.5, y, (z0 + z1) * 0.5)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

const HL = [-SX, SX, Z0, Z1, RR]                 # hlavni okruh
const CT = [104.0, 166.0, -56.0, 32.0, 14.0]     # Trolejbusova ctvrt
const OFF = Rect2(-182, -72, 100, 84)            # offroad

const CT2 = [114.0, 170.0, 32.0, 112.0, 14.0]    # Nove sidliste (s troleji), severni ulici ma spolecnou se ctvrti
const CT3 = [114.0, 170.0, 112.0, 200.0, 14.0]   # Jih bez troleji: sem dojede jen parcialni trolejbus nebo vuz s baterii
const CT4 = [-75.0, 75.0, 150.0, 204.0, 12.0]    # Stare Mesto: dlazba, severni ulici ma spolecnou s hlavnim okruhem
const CT23 = [114.0, 170.0, 32.0, 200.0, 14.0]        # obe ctvrti dohromady: jejich ulice jsou rovne pruchozi
const HR12 = [-1560.0, -1300.0, 150.0, 330.0, 14.0]
const HR1 = [-1430.0, -1300.0, 150.0, 330.0, 14.0]     # Hradejcin: centrum s namestim
const HR2 = [-1560.0, -1430.0, 150.0, 330.0, 14.0]    # Hradejcin: sidliste
const NABIJ = Vector3(143.2, 0, 205.6)           # nabijeci stanice na Jizni tocne

func u_nabijecky(v):
	return absf(v.rychlost()) < 0.5 and (v.global_position.distance_to(NABIJ) < 11.0 or mesto.na_odpocivadle(v.global_position))

func _okruhy_c():
	return [CT, CT2, CT3, CT4, HR1, HR2]

# rozsirene krizovatky (asfalt i mimo oblouky), kudy projizdi rovne linka 90
const KRIZ = [[109.3, 97.0, 118.7, 127.0], [165.3, 97.0, 174.7, 127.0], [108.0, 29.0, 122.0, 47.0],
	[-1448.0, 145.3, -1412.0, 154.7], [-1448.0, 325.3, -1412.0, 334.7], [-79.7, 146.0, -70.3, 164.0], [70.3, 146.0, 79.7, 164.0]]
# rovne ulice pres spoje okruhu: [odkud, kam, na ktere strane je chodnik (nasobek normaly)]; bez nich by se ulice sevrela do dvou oblouku
const ROVNE = [[Vector2(114, 96), Vector2(114, 128), 1.0], [Vector2(170, 96), Vector2(170, 128), -1.0],
	[Vector2(-1446, 150), Vector2(-1414, 150), -1.0], [Vector2(-1446, 330), Vector2(-1414, 330), 1.0],
	[Vector2(166, 16), Vector2(170, 48), -1.0], [Vector2(104, 14), Vector2(114, 50), 1.0], [Vector2(-75, 153), Vector2(-75, 164), 1.0], [Vector2(75, 153), Vector2(75, 164), -1.0]]

func _rovne_ulice(asf, beton, bila):
	for r in ROVNE:
		var d = (r[1] - r[0]).normalized()
		var n = Vector2(-d.y, d.x)
		var P = func(o):
			var L = []
			var k = int(r[0].distance_to(r[1]) / 2.0)
			for i in range(k + 1):
				L.append(r[0].lerp(r[1], float(i) / k) + n * o)
			return L
		_pas(P, -4.7, 4.7, -0.0125, asf, false)
		var e = r[2]
		_pas(P, minf(4.25 * e, 4.4 * e), maxf(4.25 * e, 4.4 * e), 0.004, bila, false, 0, func(q): return od_silnice_hl(q) < 5.0 or _u_spojky(q, 5.4))
		_pas(P, minf(4.66 * e, 6.6 * e), maxf(4.66 * e, 6.6 * e), 0.001, beton, false, 0, func(q): return od_silnice_hl(q) < 5.3 or _u_spojky(q, 5.6))

func _u_spojky(q, d):
	return Geometry2D.get_closest_point_to_segment(q, Vector2(86, 49), Vector2(111.5, 24.8)).distance_to(q) < d

func _v_krizeni(q):
	# uprostred krizovatky se stredova cara nekresli
	return [Vector2(114, 112), Vector2(170, 112), Vector2(-1430, 150), Vector2(-1430, 330)].any(func(k): return k.distance_to(q) < 15.0)

func od_silnice_hl(q):
	# vzdalenost od osy hlavniho okruhu
	var m = 1e9
	if q.y > 130.0 and q.x > -100.0 and q.x < 100.0:
		for p in _okruh(0.0, 2.0):
			m = minf(m, p.distance_squared_to(q))
	return sqrt(m)

func sloup_v_silnici(p, krome = null):
	# okruhy se misty krizi a sbihaji: sloup jednoho nesmi stat ve vozovce druheho
	for k in [HL, CT, CT2, CT3, CT4, HR1, HR2]:
		if k == krome:
			continue
		for b in _okruh(0.0, 3.0, k):
			if b.distance_squared_to(p) < 25.0:
				return true
	if osada.od_cest(p.x, p.y) < 5.2:
		return true
	for q in KRIZ:
		if p.x > q[0] and p.x < q[2] and p.y > q[1] and p.y < q[3]:
			return true
	return mesto.od_silnice(p.x, p.y) < 5.2

var osy_c = []
var osy_r = []
var pec_n = 0
var nacita: Variant = null      # nacitaci obrazovka (start.gd); ve zkouskach neni a svet se postavi naraz

func _krok(p, t):
	if nacita != null:
		await nacita.krok(p, t)

func _hr_usti(q):
	# kde na ulice Hradejcina usti dalnice a ulice k memu domku
	return q.x > -1304.0 and absf(q.y - 240.0) < 7.5 and q.x < -1290.0 or q.x < -1556.0 and absf(q.y - 262.0) < 7.0

func od_ctvrti(x, z, krome = -1):
	# vzdalenost od osy ulic ctvrti (a spojky)
	if osy_c.is_empty():
		for k in _okruhy_c():
			osy_c.append(_okruh(0.0, 1.0, k))
		osy_c.append(osada.body_c() if osada != null else [])
		var s = []
		for i in range(36):
			s.append(Vector2(86, 49).lerp(Vector2(111.5, 24.8), i / 35.0))
		osy_c.append(s)
		var ro = []
		for r in ROVNE:
			for i in range(33):
				ro.append(r[0].lerp(r[1], i / 32.0))
		osy_c.append(ro)
		for L in osy_c:
			var r = Rect2(L[0], Vector2.ZERO) if not L.is_empty() else Rect2(1e6, 1e6, 0, 0)
			for p in L:
				r = r.expand(p)
			osy_r.append(r)
	var m = 1e9
	var a = Vector2(x, z)
	for i in range(osy_c.size()):
		# ulice, ktere uz nemuzou byt bliz, se neprochazeji
		if i != krome and a.distance_squared_to(a.clamp(osy_r[i].position, osy_r[i].end)) < m:
			for p in osy_c[i]:
				m = minf(m, p.distance_squared_to(a))
	return sqrt(m)

func _ctvrt(o):
	return _okruh(o, 2.0, CT)

func _okruh(o, krok = 2.0, K = HL):
	# body okruhu posunute o "o" metru ven, ve smeru jizdy (jizda vpravo = vnejsi pruh)
	var P = []
	var zz = K[4] + o
	var q = K[4]
	var lx = K[1] - K[0] - 2 * q
	var lz = K[3] - K[2] - 2 * q
	for r in [[Vector2(K[1] - q, K[2] + q), -PI * 0.5, Vector2(-1, 0), lx], [Vector2(K[0] + q, K[2] + q), PI, Vector2(0, 1), lz],
		[Vector2(K[0] + q, K[3] - q), PI * 0.5, Vector2(1, 0), lx], [Vector2(K[1] - q, K[3] - q), 0.0, Vector2(0, -1), lz]]:
		var n = int(r[3] / krok)
		var s = r[0] + Vector2(cos(r[1]), sin(r[1])) * zz
		for i in range(n):
			P.append(s + r[2] * (r[3] * i / n))
		var c2 = r[0] + r[2] * r[3]
		for i in range(12):
			var a = r[1] - PI * 0.5 * i / 12.0
			P.append(c2 + Vector2(cos(a), sin(a)) * zz)
	return P

func _pas(P, o1, o2, y, m, uzavri = true, cara = 0, vynech = null):
	# pas silnice mezi dvema odsazenimi
	pec_n += 1
	var mi = MeshInstance3D.new()
	mi.mesh = Pec.dej("s%d" % pec_n, func(): return _pas_mesh(P, o1, o2, y, uzavri, cara, vynech))
	var mm = m.duplicate()
	mm.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)

func _pas_mesh(P, o1, o2, y, uzavri, cara, vynech):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var A = P.call(o1)
	var B = P.call(o2)
	var n = A.size()
	for i in range(n if uzavri else n - 1):
		if cara > 0 and i % cara >= cara / 2:
			continue
		var j = (i + 1) % n
		if vynech != null and vynech.call((A[i] + B[i] + A[j] + B[j]) * 0.25):
			continue
		# lic musi koukat nahoru, jinak je silnice cerna (svetlo zespodu)
		var T = [A[i], B[i], A[j], B[i], B[j], A[j]] if (B[i] - A[i]).cross(A[j] - A[i]) > 0.0 else [A[i], A[j], B[i], B[i], A[j], B[j]]
		for q in T:
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(q.x, y, q.y))
	return st.commit()

var stromy_mm = []
func mnoho(nm, T, dal = 0.0, stin = true):
	# spousta stejnych veci = jeden MultiMesh (rychle i na telefonu)
	if nm == "lampa":            # po ctvercich, jinak by se dohlednost merila od stredu celeho mesta a lampy by chybely
		lampy_T.append_array(T)
		var G = {}
		for t in T:
			var k = Vector2i(floori(t.origin.x / 100.0), floori(t.origin.z / 100.0))
			if not G.has(k):
				G[k] = []
			G[k].append(t)
		if G.size() > 1:
			for k in G:
				lampy_T.resize(lampy_T.size() - G[k].size())
			for k in G:
				mnoho(nm, G[k], dal + 40.0, stin)
			return
	var s = load("res://models/" + nm + ".glb").instantiate()
	for mi in s.find_children("*", "MeshInstance3D", true, false):
		var x = Transform3D.IDENTITY
		var q = mi
		while q != s:
			x = q.transform * x
			q = q.get_parent()
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mi.mesh
		mm.instance_count = T.size()
		for i in range(T.size()):
			mm.set_instance_transform(i, T[i] * x)
		var m = MultiMeshInstance3D.new()
		m.multimesh = mm
		if nm == "strom":
			stromy_mm.append(mm)
		if not stin:
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if dal > 0.0:
			m.visibility_range_end = dal
		add_child(m)
	s.free()

func _tr(x, z, r = 0.0, s = 1.0):
	return Transform3D(Basis(Vector3.UP, r).scaled(Vector3.ONE * s), Vector3(x, 0, z))

var pevne = null
func _zed(x0, z0, x1, z1, h, y = 0.0):
	var cs = CollisionShape3D.new()
	var b = BoxShape3D.new()
	b.size = Vector3(x1 - x0, h, z1 - z0)
	cs.shape = b
	cs.position = Vector3((x0 + x1) * 0.5, y + h * 0.5, (z0 + z1) * 0.5)
	pevne.add_child(cs)

const REZ = 9.0              # cast haly na vychod odsud se v den 12 zboura
func _stavba_model(nm, p, h, cast = 0):
	# cast haly: 1 = zustane, 2 = zboura se
	var s = load("res://models/" + nm + ".glb").instantiate()
	if cast > 0:
		var x = s.find_child("hala_b" if cast == 1 else "hala", true, false)
		x.get_parent().remove_child(x)
		x.free()
	s.position = p
	add_child(s)
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://models/" + nm + ".json"))
	for b in d["blokace"]:
		if cast == 1 and b[0] >= REZ or cast == 2 and b[2] <= REZ + 0.3:
			continue
		_zed((maxf(b[0], REZ) if cast == 2 else b[0]) + p.x, b[1] + p.z, (minf(b[2], maxf(REZ, b[0] + 0.4)) if cast == 1 else b[2]) + p.x, b[3] + p.z, h)
	for l in d["svetla"]:
		if cast == 1 and l[0][0] > REZ or cast == 2 and l[0][0] < REZ:
			continue
		var o = OmniLight3D.new()
		o.position = p + Vector3(l[0][0], l[0][1], l[0][2])
		o.omni_range = l[2] + 4.0
		o.light_energy = 2.2
		o.light_color = Color(1, 0.95, 0.86)
		add_child(o)
		svetla_hala.append(o)

const RUZNE = {"d_rodinny": ["d_rodinny", "d_rodinny_b", "d_rodinny_c"], "d_cinzak": ["d_cinzak", "d_cinzak_b", "d_cinzak_c"], "d_panelak_a": ["d_panelak_a", "d_panelak_a", "d_panelak_c"]}

func _dum(nm, x, z, r):
	if RUZNE.has(nm):            # at nejsou vsechny domy stejne
		nm = RUZNE[nm][int(absf(x * 7.0 + z * 3.0)) % 3]
	var s = load("res://models/" + nm + ".glb").instantiate()
	s.transform = _tr(x, z, r)
	add_child(s)
	var b = AABB()
	var prvni = true
	for mi in s.find_children("*", "MeshInstance3D", true, false):
		var a = s.transform * mi.transform * mi.get_aabb()
		b = a if prvni else b.merge(a)
		prvni = false
		mi.visibility_range_end = 260.0
		for i in range(mi.mesh.get_surface_count()):
			var m = mi.mesh.surface_get_material(i)
			if m != null and m.resource_name.begins_with("okno_sviti") and not m in okna_sv:
				okna_sv.append(m)
	if nm in PRUCHOZI:
		return
	var by = mesto.zem(x, z) if mesto != null else 0.0
	s.position.y = by
	if nm.begins_with("d_rodinny") or nm.begins_with("d_baracek"):     # pred dum se da vejit na zahradku a verandu
		var e = Vector2(cos(r), -sin(r))
		var h = Vector2(4.6, 5.2) if nm.begins_with("d_rodinny") else Vector2(3.3, 4.4)
		if absf(e.x) < 0.5:
			h = Vector2(h.y, h.x)
		_zed(x - h.x, z - h.y, x + h.x, z + h.y, 12.0)
		return
	_zed(b.position.x + 0.5, b.position.z + 0.5, b.end.x - 0.5, b.end.z - 0.5, 12.0)

const PRUCHOZI = ["d_hriste"]
var okna_sv = []             # okna, ktera se vecer rozsviti
var draty = []               # vsechny troleje [body, uzavreny]
var drzaky = []              # ramena, ktera je nesou [od, do]

func _drat(B, zavri):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_LINES)
	var n = B.size()
	for s in [-0.3, 0.3]:
		for i in range(n if zavri else n - 1):
			for k in [i, (i + 1) % n]:
				var a = B[(k - 1 + n) % n] if zavri else B[max(0, k - 1)]
				var c = B[(k + 1) % n] if zavri else B[min(n - 1, k + 1)]
				var d = (c - a).normalized()
				st.add_vertex(Vector3(B[k].x - d.y * s, 5.6, B[k].y + d.x * s))
	var mi = MeshInstance3D.new()
	mi.mesh = st.commit()
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.12, 0.09, 0.07)
	mi.material_override = m
	add_child(mi)
	troleje.append_array(B)
	draty.append([B, zavri])

func _odbocka(a, k, b):
	# rovne z a do k, obloukem do b
	var P = []
	var n = int(a.distance_to(k) / 2.0)
	for i in range(n):
		P.append(a.lerp(k, float(i) / n))
	var roh = Vector2(k.x, b.y)
	for i in range(9):
		var t = i / 8.0
		P.append(k.lerp(roh, t).lerp(roh.lerp(b, t), t))
	return P

func _nova_ctvrt():
	# park a hriste mezi panelaky, namesti s kasnou a nabijeci stanice
	var u = Node3D.new()
	add_child(u)
	var kv = func(p, v, c, pev = false, ry = 0.0): mesto.kvadr(p, v, c if c is Material else _barva(c), pev, ry, u)
	var bet = _mat("zem_beton", 0.35)
	var kam = Color(0.62, 0.6, 0.56)
	var dr = Color(0.5, 0.33, 0.18)
	var kov = Color(0.25, 0.28, 0.32)
	# namesti
	kv.call(Vector3(142, 0.0, 156), Vector3(42, 0.06, 30), _mat("zem_beton", 0.35, Color(0.92, 0.86, 0.78)))
	for i in range(12):          # kasna
		var a = TAU * i / 12.0
		kv.call(Vector3(142 + cos(a) * 3.6, 0.35, 156 + sin(a) * 3.6), Vector3(0.35, 0.7, 1.95), kam, true, -a)
	for i in range(3):
		kv.call(Vector3(142, 0.3, 156), Vector3(5.4, 0.1, 5.4), Color(0.25, 0.5, 0.65), false, i * PI / 6.0)
	kv.call(Vector3(142, 0.9, 156), Vector3(0.8, 1.8, 0.8), kam, true)
	kv.call(Vector3(142, 1.85, 156), Vector3(1.9, 0.18, 1.9), kam, false, 0.78)
	kv.call(Vector3(142, 2.3, 156), Vector3(0.35, 0.9, 0.35), kam)
	var T = []
	for x in [126.0, 134.0, 150.0, 158.0]:
		for z in [145.0, 167.0]:
			kv.call(Vector3(x, 0.25, z), Vector3(2.0, 0.5, 2.0), kam, true)
			T.append(_tr(x, z, x, 0.75))
			var s = 1.0 if z < 156.0 else -1.0
			kv.call(Vector3(x, 0.45, z + s * 2.2), Vector3(1.9, 0.07, 0.45), dr, true)
			kv.call(Vector3(x, 0.22, z + s * 2.2), Vector3(1.5, 0.42, 0.1), kov)
			kv.call(Vector3(x, 0.8, z + s * 1.98), Vector3(1.9, 0.35, 0.06), dr)
	# stanky trhu
	for i in range(4):
		var x = 128.0 + i * 9.3
		var c = [Color(0.75, 0.15, 0.12), Color(0.15, 0.4, 0.65), Color(0.85, 0.65, 0.12), Color(0.2, 0.5, 0.25)][i]
		kv.call(Vector3(x, 0.5, 150.5 if i % 3 == 0 else 162.0), Vector3(2.6, 1.0, 1.1), dr, true)
		for q in [-1.25, 1.25]:
			kv.call(Vector3(x + q, 1.2, 150.5 if i % 3 == 0 else 162.0), Vector3(0.07, 2.4, 0.07), kov)
		for k in range(6):
			kv.call(Vector3(x - 1.25 + k * 0.5, 2.4, 150.5 if i % 3 == 0 else 162.0), Vector3(0.5, 0.08, 1.9), c if k % 2 == 0 else Color(0.95, 0.95, 0.92))
			kv.call(Vector3(x - 1.1 + k * 0.44, 1.08, 150.5 if i % 3 == 0 else 162.0), Vector3(0.36, 0.16, 0.8), [Color(0.8, 0.2, 0.1), Color(0.9, 0.6, 0.1), Color(0.4, 0.6, 0.2)][k % 3])
	# hriste mezi panelaky
	kv.call(Vector3(142, 0.0, 71.5), Vector3(40, 0.05, 2.4), bet)
	kv.call(Vector3(130, 0.02, 65.5), Vector3(9, 0.08, 8), Color(0.82, 0.72, 0.5))
	kv.call(Vector3(130, 1.2, 64), Vector3(0.9, 0.1, 3.0), Color(0.85, 0.2, 0.15))
	for q in [[-1.6, 1.0], [1.6, 1.0]]:     # houpacky
		for z in [66.2, 69.2]:
			kv.call(Vector3(133.2 + q[0] * 0.4, 1.1, z), Vector3(0.08, 2.2, 0.08), Color(0.15, 0.4, 0.7))
	kv.call(Vector3(133.2, 2.2, 67.7), Vector3(0.09, 0.09, 3.2), Color(0.15, 0.4, 0.7))
	for z in [67.0, 68.4]:
		for q in [-0.2, 0.2]:
			kv.call(Vector3(133.2, 1.35, z + q), Vector3(0.02, 1.7, 0.02), kov)
		kv.call(Vector3(133.2, 0.5, z), Vector3(0.3, 0.05, 0.5), dr)
	for a in [[127.0, 63.5], [127.0, 67.5], [128.8, 63.5], [128.8, 67.5]]:      # prolezacka
		kv.call(Vector3(a[0], 1.0, a[1]), Vector3(0.1, 2.0, 0.1), Color(0.9, 0.7, 0.1), true)
	for k in range(5):
		kv.call(Vector3(127.9, 1.95, 63.5 + k), Vector3(1.9, 0.07, 0.07), Color(0.9, 0.7, 0.1))
	for q in [[146, 66], [153, 63], [158, 68], [149, 77], [156, 79], [136, 78], [127, 77]]:
		T.append(_tr(q[0], q[1], q[0], 1.1))
		_zed(q[0] - 0.2, q[1] - 0.2, q[0] + 0.2, q[1] + 0.2, 4.0)
	mnoho("strom", T, 0.0)
	# parkoviste u zapadni ulice
	for i in range(5):
		kv.call(Vector3(121.6 + i * 2.8, 0.01, 78), Vector3(0.1, 0.05, 4.6), Color(0.92, 0.92, 0.9))
	# nabijeci stanice
	var n = NABIJ
	kv.call(n + Vector3(0, 0.1, 1.2), Vector3(3.0, 0.2, 1.6), bet, true)
	kv.call(n + Vector3(-0.8, 1.1, 1.3), Vector3(0.9, 2.0, 0.7), Color(0.93, 0.95, 0.94), true)
	kv.call(n + Vector3(-0.8, 1.45, 0.93), Vector3(0.6, 0.5, 0.04), Color(0.05, 0.3, 0.12))
	kv.call(n + Vector3(-0.8, 0.25, 0.93), Vector3(0.9, 0.12, 0.04), Color(0.15, 0.6, 0.25))
	kv.call(n + Vector3(0.9, 2.9, 1.2), Vector3(0.3, 5.8, 0.3), Color(0.15, 0.55, 0.25), true)
	kv.call(n + Vector3(0.9, 5.7, -1.6), Vector3(0.24, 0.24, 5.8), Color(0.15, 0.55, 0.25))
	kv.call(n + Vector3(0.9, 5.3, -3.8), Vector3(2.6, 0.14, 0.9), kov)
	var l = mesto._lab(u, "NABÍJECÍ STANICE", n + Vector3(-0.8, 2.5, 0.92), PI, 0.3, Color(0.1, 0.45, 0.2))
	l.visibility_range_end = 60.0
	vlaky._sluc(u)

# zastavky na druhe strane silnice, aby se vuz nemusel otacet
const PROTI = [["Květinová", 144.6, 224.0, PI], ["U Komína", -62.0, 32.6, PI * 0.5], ["Továrna", 25.0, 47.4, -PI * 0.5], ["Sídliště", 87.6, 90.0, PI], ["Náves", 5.0, 142.6, PI * 0.5], ["Nádraží", -87.6, 92.0, 0.0], ["Trolejbusová čtvrť", 158.6, -12.0, PI], ["Činžáky", 111.4, -30.0, 0.0], ["Nové sídliště", 162.6, 72.0, PI], ["Náměstí", 121.4, 156.0, 0.0], ["Jižní točna", 138.0, 192.6, PI * 0.5], ["Staré Město", -30.0, 196.6, PI * 0.5], ["Vozovna", 34.0, 32.6, PI * 0.5], ["Bohumín, náves", -566.6, 361.0, 0.0]]

func dvojce(z, p):
	# je tahle zastavka blizsi nez jeji dvojce na druhe strane silnice?
	for q in zastavky:
		if q["jm"] == z["jm"] and q != z and q["p"].distance_squared_to(p) < z["p"].distance_squared_to(p):
			return false
	return true

func _zast_mista():
	return [["Továrna", 74.0, Z0 - 7.4, PI * 0.5], ["Sídliště", SX + 7.4, 90.0, 0.0], ["Náves", 5.0, Z1 + 7.4, -PI * 0.5], ["Nádraží", -SX - 7.4, 92.0, PI], ["Trolejbusová čtvrť", 173.4, -12.0, 0.0], ["Činžáky", 96.6, -30.0, PI], ["Nové sídliště", 177.4, 72.0, 0.0], ["Náměstí", 106.6, 156.0, PI], ["Jižní točna", 138.0, 207.4, -PI * 0.5], ["Staré Město", -30.0, 211.4, -PI * 0.5], ["Vozovna", 54.0, 47.4, -PI * 0.5], ["Kamenice, nádraží", -581.4, 137.0, PI], ["Baráčky", 45.4, 324.0, 0.0], ["Velký kruhák", 152.0, 297.4, -PI * 0.5], ["Květinová", 159.4, 226.0, 0.0], ["U Komína", -62.0, 47.4, -PI * 0.5], ["Bohumín, náves", -581.4, 361.0, PI], ["Hradějčín, nádraží", -1455.0, 142.6, PI * 0.5], ["Hradějčín, sídliště", -1567.4, 236.0, PI], ["Hradějčín, náměstí", -1400.0, 337.4, -PI * 0.5]] + mesto.zastavky_zapad() + PROTI + mesto.proti_zapad()

func u_zastavky(p, d = 5.0):
	for z in _zast_mista() + [["", Stavby.HL_X, Z0 - 7.4, PI * 0.5]]:
		# pristresek + jizdni rad stoji podel silnice
		var o = Vector2(p.x - z[1], p.y - z[2])
		var k = Vector2(-cos(z[3]), sin(z[3]))
		if absf(o.dot(k)) < d and absf(o.dot(Vector2(k.y, -k.x))) < d + 3.5:
			return true
	return false

func _svet():
	prostredi = Environment.new()
	prostredi.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	var sm = ProceduralSkyMaterial.new()
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	prostredi.sky = sky
	prostredi.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	prostredi.fog_enabled = true
	prostredi.fog_density = 0.0012
	var we = WorldEnvironment.new()
	we.environment = prostredi
	add_child(we)
	slunce = DirectionalLight3D.new()
	slunce.rotation = Vector3(-0.85, 0.6, 0)
	slunce.directional_shadow_max_distance = 55.0
	slunce.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(slunce)
	pevne = StaticBody3D.new()
	pevne.collision_layer = 1
	add_child(pevne)
	for r in Stavby.bez_der(Rect2(-1965, -335, 2300, 900), [Stavby.HN_ZEM]):      # pod hlavnim nadrazim bude podchod
		var cs = CollisionShape3D.new()
		var bs = BoxShape3D.new()
		bs.size = Vector3(r.size.x, 4, r.size.y)
		cs.shape = bs
		cs.position = Vector3(r.get_center().x, -2, r.get_center().y)
		pevne.add_child(cs)
	for b in [[-1884, -300, -1880, 545], [212, -300, 216, 545], [-1884, -304, 216, -300], [-1884, 541, 216, 545]]:
		_zed(b[0], b[1], b[2], b[3], 8.0)
	var trava = _mat("zem_trava", 0.22)
	for r in Osada.Kolejov.rozdel(Rect2(-1960, -330, 2290, 890)):      # vykopy v Kolejove jsou opravdu diry
		for q in Stavby.bez_der(r, [Stavby.HN_ZEM]):
			_plocha(q.position.x, q.position.y, q.end.x, q.end.y, -0.09, trava)
	var beton = _mat("zem_beton", 0.2)
	var asf = _mat("zem_asfalt", 0.25)
	_plocha(-34, 17, 72, 36.5, -0.02, beton)
	_plocha(-60, -20, -30, 20, -0.04, beton)
	_plocha(-34, 35.0, 72, 37, -0.03, asf)
	_pas(_okruh, -4.7, 4.7, -0.01, asf)
	var bila = _barva(Color(0.92, 0.92, 0.9))
	_pas(_okruh, -6.6, -4.66, 0.0, beton)
	# Trolejbusova ctvrt: vlastni okruh a spojka
	for i in [0, 1, 2, 4, 5]:
		var P = func(o): return _okruh(o, 2.0, _okruhy_c()[i])
		var kr_ = func(q): return od_ctvrti(q.x, q.y, i) < 4.2 or i > 3 and _hr_usti(q)
		var chod = func(q): return od_ctvrti(q.x, q.y, i) < 5.3 or i > 3 and _hr_usti(q)
		var stred = func(q):
			var d = od_ctvrti(q.x, q.y, i)
			return d < 4.2 and (d > 0.4 or i > 0) or _v_krizeni(q)
		_pas(P, -4.7, 4.7, -0.015 - 0.002 * i, asf)
		_pas(P, -4.4, -4.25, 0.004, bila, true, 0, kr_)
		_pas(P, 4.25, 4.4, 0.004, bila, true, 0, kr_)
		_pas(P, -0.07, 0.07, 0.004, bila, true, 4, stred)
		_pas(P, -6.6, -4.66, 0.0, beton, true, 0, chod)
		_pas(P, 4.66, 6.6, 0.0, beton, true, 0, chod)
	_rovne_ulice(asf, beton, bila)
	_pas(func(o): return [Vector2(86, 49) + Vector2(0.69, 0.725) * o, Vector2(111.5, 24.8) + Vector2(0.69, 0.725) * o], -5.2, 5.2, -0.008, asf, false)
	# zkusebni plocha uvnitr okruhu
	_plocha(-72, 58, -8, 132, -0.03, asf)
	_plocha(-44, 44, -36, 60, -0.025, asf)
	for i in range(8):
		_plocha(-70, 62.0 + i * 8, -60, 62.2 + i * 8, -0.01, bila)
	stavby = Stavby.new()
	stavby.H = self
	add_child(stavby)
	stavby.skupina("zem_hn", [], func(): stavby.zem_nadrazi(self, pevne, Vector3.ZERO, []))
	stavby.skupina("hala_a", [], func(): _stavba_model("hala", Vector3.ZERO, 7.0, 1))
	stavby.skupina("hala_b", [], func(): _stavba_model("hala", Vector3.ZERO, 7.0, 2))
	stavby.skupina("vozovna", [], func(): _stavba_model("vozovna", VOZ, 7.0))
	stavby.skupina("tov_komin", [], func(): _stavba_model("tovarna", Vector3(-52, 0, -6), 8.0))
	vypinac = VOZ + Vector3(-1.4, 1.4, -11.9)
	# troleje: okruh, vjezd a vyjezd tovarny (stani 3) a vozovny
	_drat(_okruh(2.2), true)
	stavby.drat("drat_hala", _odbocka(Vector2(18.0, -8), Vector2(18.0, 28), Vector2(7.0, Z0 - 2.2)))
	stavby.drat("drat_vozovna", _odbocka(Vector2(VOZ.x - 6.5, -8), Vector2(VOZ.x - 6.5, 28), Vector2(VOZ.x - 17.5, Z0 - 2.2)))
	for x in [18.0, VOZ.x - 6.5]:
		var q = _odbocka(Vector2(x, 26), Vector2(x, 28), Vector2(x + 11, Z0 - 2.2))
		if x < 20.0:
			stavby.drat("drat_hala", q)
		else:
			stavby.drat("drat_vozovna", q)
	# nove depo ma trolej ve stejne ose jako stare
	stavby.drat("drat_depo", _odbocka(Vector2(VOZ.x - 6.5, 21), Vector2(VOZ.x - 6.5, 28), Vector2(VOZ.x - 17.5, Z0 - 2.2)))
	stavby.drat("drat_depo", _odbocka(Vector2(VOZ.x - 6.5, 21), Vector2(VOZ.x - 6.5, 28), Vector2(VOZ.x + 4.5, Z0 - 2.2)))
	for x in [-11.0, 11.0]:      # prostredni vrata: tam je od dne 12 montaz
		stavby.drat("drat_depo", _odbocka(Vector2(54.5, 21), Vector2(54.5, 28), Vector2(54.5 + x, Z0 - 2.2)))
	_drat(_okruh(2.2, 2.0, CT), true)
	_drat(_okruh(2.2, 2.0, CT2), true)
	stare = Stare.new()
	stare.H = self
	add_child(stare)
	stare.dratuj()
	osada = Osada.new()
	osada.H = self
	add_child(osada)
	osada.priprav()
	osada.dratuj()
	for k in [HL, CT, CT2]:      # druha stopa pro protismer
		_drat(_okruh(-2.2, 2.0, k), true)
	# prejezdy troleji mezi obema okruhy ctvrti (tam zapadni, zpet vychodni ulici)
	for q in [[Vector2(103.0, 25), Vector2(107, 35), Vector2(111.8, 38), Vector2(111.8, 52)], [Vector2(172.2, 52), Vector2(172.2, 38), Vector2(168.2, 34), Vector2(168.2, 12)]]:
		var b = []
		for i in range(17):
			b.append(q[0].bezier_interpolate(q[1], q[2], q[3], i / 16.0))
		_drat(b, false)
	# spojka mezi okruhem a ctvrti: jeden pruh tam, druhy zpet
	var sa = Vector2(88.5, 46.5)
	var sb = Vector2(108.7, 27.3)
	var ss = (sb - sa).normalized()
	var sn = Vector2(-ss.y, ss.x) * 2.2
	for q in [[sa + sn - ss * 3.0, sb + sn + ss * 3.0], [sb - sn + ss * 3.0, sa - sn - ss * 3.0]]:
		var b = []
		for i in range(17):
			b.append(q[0].lerp(q[1], i / 16.0))
		_drat(b, false)
	mesto = Svet2.new()
	mesto.H = self
	add_child(mesto)
	mesto.trasa()
	kraj = Kraj.new()
	kraj.H = self
	add_child(kraj)
	kraj.priprav()
	var usti = func(q):      # cary se v krizovatkach prerusi
		if q.y > 153.0 and absf(q.x) > 65.0 and absf(q.x) < 81.0:
			return true
		return Geometry2D.get_closest_point_to_segment(q, Vector2(86, 49), Vector2(111.5, 24.8)).distance_to(q) < 5.0 or mesto.od_silnice(q.x, q.y) < 4.2 and q.x < -97.0
	_pas(_okruh, -4.4, -4.25, 0.004, bila)
	_pas(_okruh, 4.25, 4.4, 0.004, bila, true, 0, usti)
	_pas(_okruh, -0.07, 0.07, 0.004, bila, true, 4)
	vlaky = Doprava.new()
	vlaky.cas = 1200.0 if novy_start else 450.0
	vlaky.H = self
	add_child(vlaky)
	vlaky.trat()
	await _krok(0.25, "Stavím dílny a offroad")
	_offroad(bila)
	_mista()
	var ok = _okruh(5.6)
	var n = ok.size()
	var S = []
	var L = []
	var posl = 0.0
	for i in range(n):
		posl += ok[i].distance_to(ok[(i + 1) % n])
		if posl > 23.0:
			var d = (ok[(i + 1) % n] - ok[i]).normalized()
			# pred halou a vozovnou jsou vjezdy
			if ok[i].y < 36.0 and ok[i].x > -26.0 and ok[i].x < 66.0 and (absf(ok[i].x + 18) < 5 or absf(ok[i].x) < 5 or absf(ok[i].x - 18) < 6 or absf(ok[i].x - 48.5) < 5 or absf(ok[i].x - 61.5) < 5):
				continue
			if ok[i].y > 150.0 and absf(absf(ok[i].x) - 70.0) < 12.0:      # usti do Stareho Mesta
				continue
			if Rect2(44, 364, 104, 58).has_point(ok[i]) or sloup_v_silnici(ok[i], HL) or u_zastavky(ok[i], 3.0) or ok[i].distance_to(sa) < 9.0 or ok[i].distance_to(Vector2(-89, 46)) < 8.0 or ok[i].distance_to(Vector2(85, 36.3)) < 7.0 or ok[i].distance_to(Vector2(-92, 149)) < 11.0:
				continue
			posl = 0.0
			S.append(_tr(ok[i].x, ok[i].y, atan2(d.x, d.y)))      # rameno nad silnici
			drzaky.append([ok[i], ok[i] + Vector2(d.y, -d.x) * 7.9])
			_zed(ok[i].x - 0.15, ok[i].y - 0.15, ok[i].x + 0.15, ok[i].y + 0.15, 7.0)
	var oc = _okruh(5.6, 2.0, CT)
	posl = 0.0
	for i in range(oc.size()):
		posl += oc[i].distance_to(oc[(i + 1) % oc.size()])
		if posl > 21.0 and not sloup_v_silnici(oc[i], CT) and not u_zastavky(oc[i], 3.0) and oc[i].distance_to(sb) > 9.0 and oc[i].distance_to(Vector2(98.4, -17)) > 8.5:
			posl = 0.0
			var d = (oc[(i + 1) % oc.size()] - oc[i]).normalized()
			S.append(_tr(oc[i].x, oc[i].y, atan2(d.x, d.y)))      # rameno nad silnici
			drzaky.append([oc[i], oc[i] + Vector2(d.y, -d.x) * 7.9])
			_zed(oc[i].x - 0.15, oc[i].y - 0.15, oc[i].x + 0.15, oc[i].y + 0.15, 7.0)
	var o2 = _okruh(5.6, 2.0, CT2)
	posl = 0.0
	for i in range(o2.size()):
		posl += o2[i].distance_to(o2[(i + 1) % o2.size()])
		if posl > 21.0 and not sloup_v_silnici(o2[i], CT2) and not u_zastavky(o2[i], 3.0) and od_ctvrti(o2[i].x, o2[i].y, 1) > 5.5 and o2[i].y > 40.0 and absf(o2[i].y - 72.0) > 5.0:
			posl = 0.0
			var d = (o2[(i + 1) % o2.size()] - o2[i]).normalized()
			S.append(_tr(o2[i].x, o2[i].y, atan2(d.x, d.y)))      # rameno nad silnici
			drzaky.append([o2[i], o2[i] + Vector2(d.y, -d.x) * 7.9])
			_zed(o2[i].x - 0.15, o2[i].y - 0.15, o2[i].x + 0.15, o2[i].y + 0.15, 7.0)
	var o4 = _okruh(5.6, 2.0, CT4)
	posl = 0.0
	for i in range(o4.size()):
		posl += o4[i].distance_to(o4[(i + 1) % o4.size()])
		if posl > 21.0 and o4[i].y > 162.0 and not u_zastavky(o4[i], 3.0) and absf(o4[i].x + 30.0) > 5.0 and absf(o4[i].x - 20.0) > 10.0:
			posl = 0.0
			var d = (o4[(i + 1) % o4.size()] - o4[i]).normalized()
			S.append(_tr(o4[i].x, o4[i].y, atan2(d.x, d.y)))      # rameno nad silnici
			drzaky.append([o4[i], o4[i] + Vector2(d.y, -d.x) * 7.9])
			_zed(o4[i].x - 0.15, o4[i].y - 0.15, o4[i].x + 0.15, o4[i].y + 0.15, 7.0)
	for x in [40.0, 58.0, 76.0]:
		L.append(_tr(x, -10.5, PI * 0.5))
	for j in [0, 1, 2, 4, 5]:
		var ic = _okruh(-5.6, 2.0, _okruhy_c()[j])
		for i in range(0, ic.size(), 13):
			if od_ctvrti(ic[i].x, ic[i].y, j) < 5.4 or j > 3 and _hr_usti(ic[i]):
				continue
			var d = (ic[(i + 1) % ic.size()] - ic[i]).normalized()
			L.append(_tr(ic[i].x, ic[i].y, atan2(-d.x, -d.y)))
	await _krok(0.32, "Stavím domy")
	_nova_ctvrt()
	mnoho("tr_sloup", S, 170.0)
	var vn = _okruh(-5.6)
	for i in range(0, vn.size(), 15):
		var k = (vn[i] - Vector2(0, (Z0 + Z1) * 0.5))
		if vn[i].x < -34 and vn[i].x > -46 and vn[i].y < 60:
			continue
		var d = (vn[(i + 1) % vn.size()] - vn[i]).normalized()
		L.append(_tr(vn[i].x, vn[i].y, atan2(-d.x, -d.y)))
		_zed(vn[i].x - 0.12, vn[i].y - 0.12, vn[i].x + 0.12, vn[i].y + 0.12, 6.0)
	mnoho("lampa", L, 150.0)
	# sidliste a domky
	for d in [["d_panelak_a", 20, 78, 0.0], ["d_panelak_b", 36, 118, 0.0], ["d_cinzak", 70, 112, 0.0], ["d_panelak_b", -118, 70, PI * 0.5], ["d_panelak_a", -150, 112, PI * 0.5],
		["d_panelak_a", 142, 52, PI * 0.5], ["d_panelak_b", 142, 91.5, -PI * 0.5], ["d_cinzak", 131.6, 131, PI], ["d_cinzak", 152.4, 131, 0.0],
		["d_cinzak", 131.6, 181, PI], ["d_cinzak", 152.4, 181, 0.0], ["d_rodinny", 122, 218, PI * 0.5], ["d_rodinny", 166, 217, PI * 0.5], ["d_vila", 96, 188, 0.0], ["d_rodinny", 95, 209, 0.0],
		["d_cinzak", 126, 8, PI * 0.5], ["d_cinzak", 146, 8, -PI * 0.5], ["d_cinzak", 126, -30, PI * 0.5], ["d_cinzak", 146, -30, -PI * 0.5], ["d_vila", 86, 6, PI * 0.5], ["d_rodinny", 86, -44, PI * 0.5]]:
		if d[1] in [-118, -150]:       # ustoupi novemu autobusovemu nadrazi
			stavby.skupina("dum_a" if d[1] == -118 else "dum_b", [], func(): _dum(d[0], d[1], d[2], d[3]))
		else:
			_dum(d[0], d[1], d[2], d[3])
	seed(1984)
	var T = []
	var pokus = 0
	while T.size() < 130 and pokus < 3000:
		pokus += 1
		var x = randf_range(-180, 180)
		var z = randf_range(-70, 240)
		if x > -70 and x < 78 and z > -24 and z < 60:
			continue
		if x > -78 and x < -2 and z > 52 and z < 138:
			continue
		var bl = (x > 58 and x < 92 and z > 66 and z < 100) or (x > -142 and x < -97 and z > 82 and z < 134) or OFF.grow(4.0).has_point(Vector2(x, z)) or (x < -84 and x > -122 and z > 8 and z < 54)
		if x > 28 and x < 102 and z > -54 and z < -6 or absf(x) < 84 and z > 146 and z < 214:
			bl = true
		if kraj.od_dalnice(x, z) < 13.5 or od_ctvrti(x, z) < 9.0 or (x > 120 and x < 164 and z > 60 and z < 174):
			bl = true
		if x < -84 and mesto.od_silnice(x, z) < 11.0 or vlaky.od_trati(x, z) < 9.0 or (z < -60 and absf(x) < 30) or (z > 160 and absf(x - 39) < 14):
			bl = true
		for p in ok:
			if p.distance_to(Vector2(x, z)) < 13.5:
				bl = true
				break
		for c in pevne.get_children() + stavby.tvary():
			if c.shape is BoxShape3D and c.shape.size.x < 100 and absf(c.position.x - x) < c.shape.size.x * 0.5 + 3.0 and absf(c.position.z - z) < c.shape.size.z * 0.5 + 3.0:
				bl = true
		if bl:
			continue
		var st = _tr(x, z, randf() * TAU, randf_range(0.8, 1.7))
		if osada.zabrano(x, z) or x > 19.0 and x < 28.1 and z > -58.0 and z < -14.0:       # stani a vyjezd T89 (losovani ostatnich stromu se nemeni)
			continue
		T.append(st)
		_zed(x - 0.2, z - 0.2, x + 0.2, z + 0.2, 4.0)
	mnoho("strom", T, 0.0)
	await _krok(0.4, "Lidé jdou na zastávky")
	# zastavky na vnejsi strane okruhu
	var maly = 0
	for z in _zast_mista():
		var proti = zastavky.any(func(q): return q["jm"] == z[0])
		var s = load("res://models/zastavka.glb").instantiate()
		s.transform = _tr(z[1], z[2], z[3] + PI)
		s.position.y = mesto.zem(z[1], z[2])
		add_child(s)
		for m in s.find_children("*", "MeshInstance3D", true, false):
			m.visibility_range_end = 210.0
		if proti and z[0] == "Vrakoviště":       # uzky pruh u odpocivadla: jen sloupek
			s.visible = false
			mesto.sloupek(s.transform, z[0])
		else:
			if z[0] == "Továrna":        # od dne 14 Hlavni nadrazi, a ta u tovarny se posune k parku
				var nt = _tr(z[1] if proti else Stavby.HL_X, z[2], z[3] + PI)
				stavby.skupina("+zast_hl" if not proti else "+zast_hl2", [mesto], func():
					if not proti:
						mesto.nastupiste(Vector2(Stavby.HL_X, z[2]), z[3])
					mesto.jizdni_rad(z[0], nt, "Park"))
				stavby.skupina("zast_tov" if not proti else "zast_tov2", [mesto], func(): mesto.jizdni_rad(z[0], s.transform))
				if proti:
					mesto.nastupiste(Vector2(z[1], z[2]), z[3])
				else:
					stavby.skupina("zast_tov3", [mesto], func(): mesto.nastupiste(Vector2(z[1], z[2]), z[3]))
			else:
				mesto.nastupiste(Vector2(z[1], z[2]), z[3])
				mesto.jizdni_rad(z[0], s.transform)
		var lide = []
		for i in range(3):
			var c = load("res://models/clovek_%d.glb" % i).instantiate()
			var o = Basis(Vector3.UP, z[3] + PI) * Vector3(1.6 if s.visible else 0.0, 0, -2.2 + i * 1.5)
			for m in c.find_children("*", "MeshInstance3D", true, false):
				m.visibility_range_end = 100.0
			c.transform = _tr(z[1] + o.x, z[2] + o.z, z[3] - PI * 0.5 + i * 0.4)
			c.position.y = mesto.zem(z[1] + o.x, z[2] + o.z)
			add_child(c)
			lide.append(c)
		zastavky.append({"jm": z[0], "p": Vector3(z[1], 0, z[2]), "lide": lide, "ceka": 3, "t": 0.0, "proti": proti, "ry": z[3], "s": s})
	stavby.skupina("+zast_hn", [mesto], func():
		for q in Stavby.HN:
			mesto.jizdni_rad("Hlavní nádraží", _tr(q[0].x, q[0].z, q[1] + PI)))
	mesto.postav()
	await _krok(0.48, "Pokládám koleje")
	await vlaky.postav()
	await _krok(0.66, "Stavím Staré Město")
	stare.postav()
	await _krok(0.7, "Stavím Hradějčín a dálnici")
	kraj.postav()
	await _krok(0.77, "Stavím Baráčky")
	osada.postav()
	await _krok(0.78, "Stavím Baráčky")
	stavby.postav()
	await _krok(0.785, "Stavím Baráčky")
	var zz = preload("res://scripts/zeleznice.gd").new()
	zz.H = self
	add_child(zz)
	zz.postav()
	zel = zz
	pan = preload("res://scripts/panelak.gd").new()
	pan.H = self
	add_child(pan)
	pan.postav()
	zav = preload("res://scripts/zaver.gd").new()
	zav.H = self
	add_child(zav)
	zav.postav()
	sml = preload("res://scripts/smlouvy.gd").new()
	sml.H = self
	add_child(sml)
	sml._zaklad()
	vyp = preload("res://scripts/vyplata.gd").new()
	vyp.H = self
	add_child(vyp)
	denik = preload("res://scripts/denik.gd").new()
	denik.H = self
	add_child(denik)
	await _krok(0.79, "Stavím Baráčky")
	kus = preload("res://scripts/t89.gd").new()
	kus.H = self
	tvs = preload("res://scripts/televize.gd").new()
	tvs.H = self
	add_child(tvs)
	tvs.postav()
	add_child(kus)
	kam = Kamaradi.new()
	kam.H = self
	add_child(kam)
	rek.billboardy()
	uzav = Uzavirky.new()
	uzav.H = self
	add_child(uzav)
	await _krok(0.8, "Natahuji troleje")
	stare.sloupy()
	await _krok(0.81, "Natahuji troleje")
	mesto.priprav_sit()
	await _krok(0.82, "Natahuji troleje")
	vlaky._spoje_priprav()
	await _krok(0.83, "Natahuji troleje")
	mesto.vyvesky()
	await _krok(0.84, "Plním vozovnu")
	_vozovna_vozy()
	# zkusebni plocha: rampy, kuzely, bedny, narazova zed
	for r in [[-52.0, 84.0, 0.0], [-52.0, 112.0, PI]]:
		var s = load("res://models/rampa.glb").instantiate()
		s.transform = _tr(r[0], r[1], r[2])
		add_child(s)
		var c = CollisionShape3D.new()
		var cv = ConvexPolygonShape3D.new()
		cv.points = PackedVector3Array([Vector3(-2, 0, 3), Vector3(2, 0, 3), Vector3(-2, 0, -3), Vector3(2, 0, -3), Vector3(-2, 1.1, -3), Vector3(2, 1.1, -3)])
		c.shape = cv
		c.transform = s.transform
		pevne.add_child(c)
	var zd = MeshInstance3D.new()
	zd.mesh = BoxMesh.new()
	zd.mesh.size = Vector3(12, 2.6, 1.2)
	zd.position = Vector3(-24, 1.3, 128)
	zd.material_override = beton
	add_child(zd)
	_zed(-30, 127.4, -18, 128.6, 2.6)
	var nz = Label3D.new()
	nz.text = "NÁRAZOVÁ ZKOUŠKA"
	nz.font_size = 120
	nz.pixel_size = 0.008
	nz.modulate = Color(0.75, 0.1, 0.06)
	nz.outline_size = 0
	nz.position = Vector3(-24, 1.4, 127.38)
	nz.rotation.y = PI
	add_child(nz)
	for i in range(9):
		_teleso("kuzel", Vector3(-24 + (2.2 if i % 2 else -2.2) * 0.6, 0, 66 + i * 5.5), Vector3(0.36, 0.68, 0.36), 1.5)
	for i in range(6):
		_teleso("bedna", Vector3(-15 + (i % 3) * 1.1 - (0.55 if i < 3 else 0.0), 0.0 if i < 3 else 1.02, 100), Vector3(1, 1, 1), 14.0)

func vyska(x, z):
	# teren offroadu: kopce, hrboly a brod; okraje plynule navazuji na rovinu
	var u = Vector2(x, z) - OFF.position
	var kraj = minf(minf(u.x, OFF.size.x - u.x), minf(u.y, OFF.size.y - u.y))
	var h = 1.6 + 1.5 * sin(x * 0.11 + 1.0) * cos(z * 0.13) + 0.8 * sin(x * 0.05 - z * 0.08) + 0.16 * sin(x * 0.9) * sin(z * 0.8)
	var c = _cesta_off(x, z)
	h = lerpf(h, 0.55 + 0.45 * sin(u.x * 0.16) + 0.12 * sin(u.x * 1.1 + u.y * 0.4), clampf(1.6 - c * 0.28, 0.0, 1.0))
	var br = Vector2(x + 128, z + 26).length()
	h *= smoothstep(5.0, 13.0, br)
	h = lerpf(mesto.vyska_silnice(x, z), h, smoothstep(9.0, 14.0, mesto.od_silnice(x, z)))
	return maxf(0.0, h) * smoothstep(0.0, 12.0, kraj)

func _cesta_off(x, z):
	# vzdalenost od blatove trati (oval)
	var p = Vector2((x + 132) / 36.0, (z + 30) / 27.0)
	return absf(p.length() - 1.0) * 30.0

func _offroad_mesh():
	var w = int(OFF.size.x) + 1
	var d = int(OFF.size.y) + 1
	var H = PackedFloat32Array()
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(d):
		for i in range(w):
			var x = OFF.position.x + i
			var z = OFF.position.y + j
			H.append(vyska(x, z) - 0.03)
	for j in range(d):
		for i in range(w):
			var x = OFF.position.x + i
			var z = OFF.position.y + j
			var k = j * w + i
			var h = H[k]
			if mesto.od_silnice(x, z) < 4.2:
				h -= 0.12
			var bl = clampf(1.5 - _cesta_off(x, z) * 0.32 + 0.3 * sin(x * 1.7) * sin(z * 1.3), 0.0, 1.0)
			if Vector2(x + 128, z + 26).length() < 9.0:
				bl = 1.0
			st.set_color(Color(0.44, 0.58, 0.32).lerp(Color(0.42, 0.31, 0.2), bl))
			st.set_normal(Vector3(H[maxi(k - 1, 0)] - H[mini(k + 1, H.size() - 1)], 2.0, H[maxi(k - w, 0)] - H[mini(k + w, H.size() - 1)]).normalized())
			st.add_vertex(Vector3(x, h, z))
	for j in range(d - 1):
		for i in range(w - 1):
			var a = j * w + i
			for k in [a, a + 1, a + w, a + 1, a + w + 1, a + w]:
				st.add_index(k)
	return [st.commit(), H]

func _offroad(bila):
	var w = int(OFF.size.x) + 1
	var d = int(OFF.size.y) + 1
	var pc = Pec.dej("offroad", _offroad_mesh)
	var H = pc[1]
	var mi = MeshInstance3D.new()
	mi.mesh = pc[0]
	var m = _mat("zem_beton", 0.35)
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_color = Color(1.5, 1.5, 1.5)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var cs = CollisionShape3D.new()
	var hs = HeightMapShape3D.new()
	hs.map_width = w
	hs.map_depth = d
	hs.map_data = H
	cs.shape = hs
	cs.position = Vector3(OFF.position.x + OFF.size.x * 0.5, 0, OFF.position.y + OFF.size.y * 0.5)
	pevne.add_child(cs)
	# brod
	var vo = StandardMaterial3D.new()
	vo.albedo_color = Color(0.26, 0.36, 0.4, 0.72)
	vo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vo.roughness = 0.08
	vo.metallic = 0.4
	var v = MeshInstance3D.new()
	var cy = CylinderMesh.new()
	cy.top_radius = 8.5
	cy.bottom_radius = 8.5
	cy.height = 0.02
	v.mesh = cy
	v.position = Vector3(-128, 0.16, -26)
	v.material_override = vo
	add_child(v)
	# klady pres trat a prijezdova cesta
	var kl = _barva(Color(0.4, 0.28, 0.18))
	for k in range(4):
		var x = -146.0 + k * 1.6
		var z = -30.0 - 27.0 * sqrt(1.0 - pow((x + 132) / 36.0, 2))
		var c = MeshInstance3D.new()
		var ce = CylinderMesh.new()
		ce.top_radius = 0.14
		ce.bottom_radius = 0.16
		ce.height = 6.0
		ce.radial_segments = 10
		c.mesh = ce
		c.material_override = kl
		c.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, vyska(x, z) + 0.0, z))
		add_child(c)
		var k2 = CollisionShape3D.new()
		k2.shape = CapsuleShape3D.new()
		k2.shape.radius = 0.14
		k2.shape.height = 6.0
		k2.transform = c.transform
		pevne.add_child(k2)
	var hl = _mat("zem_beton", 0.35, Color(0.62, 0.45, 0.3))
	_pas(func(o): return [Vector2(-88, 47) + Vector2(-0.8, 0.6) * o, Vector2(-108, 24) + Vector2(-0.9, 0.3) * o, Vector2(-114, 6) + Vector2(-1, 0) * o, Vector2(-116, -4) + Vector2(-1, 0) * o], -3.2, 3.2, -0.02, hl, false)

var ced_tov = null           # ukazatel u stare tovarny, od dne 14 zmizi
func _mista():
	for q in [["VOZOVKA", 34.0, 48.5, 0.0], ["OFFROAD", -99.0, 24.0, 0.9], ["TROLEJBUSOVÁ ČTVRŤ", 99.0, 47.0, 0.75], ["TOVÁRNA", -28.0, 34.5, 0.0]]:
		var u = Node3D.new()
		u.transform = _tr(q[1], q[2], q[3])
		add_child(u)
		if q[0] == "TOVÁRNA":
			ced_tov = u
		for x in [-1.7, 1.7]:
			var s = MeshInstance3D.new()
			var c = CylinderMesh.new()
			c.top_radius = 0.05
			c.bottom_radius = 0.05
			c.height = 2.9
			s.mesh = c
			s.position = Vector3(x, 1.45, 0)
			s.material_override = _barva(Color(0.5, 0.52, 0.54))
			u.add_child(s)
		var t = MeshInstance3D.new()
		t.mesh = BoxMesh.new()
		t.mesh.size = Vector3(4.2, 0.9, 0.08)
		t.position.y = 2.5
		t.material_override = _barva(Color(0.08, 0.26, 0.5))
		u.add_child(t)
		for r in [0.0, PI]:
			var l = Label3D.new()
			l.text = q[0]
			l.font_size = 96
			l.pixel_size = 0.0036 if q[0].length() > 12 else 0.005
			l.outline_size = 0
			l.position = Vector3(0, 2.5, 0.05 if r == 0.0 else -0.05)
			l.rotation.y = r
			u.add_child(l)

# kam jet: [misto, natoceni, ktere vozidlo ma cekat]
const MISTA = {"Nová vozovna": [Vector3(-26, 0, 258.8), PI * 0.5, "auto"], "Vozovka": [Vector3(20, 0, 37.8), PI * 0.5, "auto"], "Továrna": [Vector3(-18, 0, 27), PI, ""], "Offroad": [Vector3(-101, 0, 33), 0.55, "auto"], "Trolejbusová čtvrť": [Vector3(126, 0, 34.2), -PI * 0.5, "trolejbus"], "Vrakoviště": [Vector3(-262, 0, 66), PI * 0.5, "auto"], "Benzinka": [Vector3(-233, 0, 66), PI, "auto"], "Derby v blátě": [Vector3(-268, 0, -25), PI * 0.5, "auto"], "Trolejbusové parkoviště": [Vector3(58, 0, -17), -PI * 0.5, ""], "Autobusové nádraží": [Vector3(-104, 0, 114), PI * 0.5, ""], "Domov": [Vector3(-1596.6, 0, 276.6), PI, ""], "Hradějčín": [Vector3(-1405, 0, 148.0), PI * 0.5, "auto"], "Dálnice": [Vector3(-420, 0, 208.0), PI * 0.5, "auto"], "Nádraží Hradějčín": [Vector3(-1466, 0, 124.0), 0.0, ""], "Nádraží Kamenice": [Vector3(-574, 0, 136.0), 0.0, ""], "Obchod": [Vector3(76, 0, 91), 0.0, ""], "Staré Město": [Vector3(-10, 0, 206.2), -PI * 0.5, "trolejbus"], "Odpočívadlo": [Vector3(-216.6, 0, 31), PI * 0.5, ""], "Autobusová silnice": [Vector3(-111.8, 0, 22), 0.0, "autobus"], "Kolejov": [Vector3(-250, 0, 341.0), PI * 0.5, "auto"]}

func jet(kam):
	var q = stavby.misto(kam, MISTA[kam])
	var v = v_aute
	q = [q[0] + Vector3(0, mesto.zem(q[0].x, q[0].z), 0), q[1], q[2]]
	vlaky.npc_uvolni(q[0])
	if v == null and q[2] != "" and vozy[q[2]].proc_nejede() == "" and vozy[q[2]].dily["sed_p"]["je"]:
		v = vozy[q[2]]
	if v != null:
		v.freeze = false
		v.global_transform = Transform3D(Basis(Vector3.UP, q[1]), q[0] + Vector3(0, 0.08, 0))
		v.linear_velocity = Vector3.ZERO
		v.angular_velocity = Vector3.ZERO
		v.minv = Vector3.ZERO
		v.naraz_cd = 1.0
	if v_aute == null:
		hrac.global_position = q[0] + Vector3(0, 0.1, 0) + (Vector3.ZERO if v == null else v.global_basis * Vector3(4.5 if v.druh != "auto" else 3.0, 0, -3.0))
		var c = q[0] - hrac.global_position
		hrac.yaw = q[1] if v == null else atan2(-c.x, -c.z)
		hrac.pit = 0.0
	hrat()
	if q[2] != "" and v == null:
		zprava(kam + ". Tvůj vůz teď jet nemůže (" + vozy[q[2]].proc_nejede() + ")")
		return
	zprava(kam + ("" if v == null or v == v_aute else ": čeká tu " + v.T["jm"]))

func _teleso(nm, p, vel, hm):
	var r = RigidBody3D.new()
	r.mass = hm
	r.collision_layer = 8
	r.collision_mask = 1 | 4 | 8
	var cs = CollisionShape3D.new()
	var b = BoxShape3D.new()
	b.size = vel
	cs.shape = b
	cs.position.y = vel.y * 0.5
	r.add_child(cs)
	r.add_child(load("res://models/" + nm + ".glb").instantiate())
	r.position = p
	add_child(r)
	r.sleeping = true
	kostky.append([r, r.transform])

var byl_drat = true

func trolej_blizko(p):
	# jak daleko je nejblizsi drat (i kdyz v nem zrovna neni proud)
	var q = Vector2(p.x, p.z)
	var m = 1e9
	for i in _troleje_u(q):
		m = minf(m, q.distance_squared_to(troleje[i]))
	return sqrt(m)

var tr_m = {}                # body troleji po ctvercich, at se nehleda pres cele mesto
var tr_n = -1
const TR_D = 16.0
func _troleje_u(q):
	# cisla bodu troleje do 16 m od mista q (kdyz tam zadna neni, je daleko a na presnosti nezalezi)
	if tr_n != troleje.size():
		tr_n = troleje.size()
		tr_m.clear()
		for i in range(tr_n):
			var c = Vector2i(floori(troleje[i].x / TR_D), floori(troleje[i].y / TR_D))
			for x in [-1, 0, 1]:
				for y in [-1, 0, 1]:
					var k = c + Vector2i(x, y)
					if not tr_m.has(k):
						tr_m[k] = PackedInt32Array()
					tr_m[k].append(i)
	return tr_m.get(Vector2i(floori(q.x / TR_D), floori(q.y / TR_D)), PackedInt32Array())

func trolej_cil(p, vzad, dal, s):
	var c = Vector2(p.x, p.z) + Vector2(vzad.x, vzad.z).normalized() * 5.2
	var m = 1e9
	var o = Vector2.ZERO
	var d = Vector2(vzad.x, vzad.z)
	var I = _troleje_u(c)
	for i in (I if not I.is_empty() else PackedInt32Array(range(troleje.size() - 1))):
		if i > troleje.size() - 2:
			continue
		var a = troleje[i]
		var b = troleje[i + 1]
		if a.distance_squared_to(b) > 40.0:
			continue
		var x = Geometry2D.get_closest_point_to_segment(c, a, b)
		var k = x.distance_squared_to(c)
		if k < m:
			m = k
			o = x
			d = b - a
	d = d.normalized()
	if d.dot(Vector2(vzad.x, vzad.z)) > 0.0:
		d = -d
	return Vector3(o.x - d.y * 0.3 * s, 5.55, o.y + d.x * 0.3 * s)

# ------------------------------------------------------------ EFEKTY
var narazy = []              # [misto, cas, kolikrat]

func _smi_naraz(p):
	# kdyz se do sebe vozy zaklesnou, zazni jen par ran; dokud to tam drhne, je pak ticho
	var ted = vlaky.cas_r
	narazy = narazy.filter(func(q): return ted - q[1] < 2.0)
	for q in narazy:
		if q[0].distance_to(p) < 9.0:
			q[1] = ted
			q[2] += 1
			return q[2] <= 3
	narazy.append([p, ted, 1])
	return true

var jednou = {}              # zvuky bez smycky

func _jednou(nm):
	# klakson, hasicak a dalsi jsou smycky (hraji, dokud se drzi tlacitko); jednorazove zahrani musi samo skoncit
	var z = zvuky[nm]
	if z is AudioStreamWAV and z.loop_mode != AudioStreamWAV.LOOP_DISABLED or (z is AudioStreamOggVorbis or z is AudioStreamMP3) and z.loop:
		if not jednou.has(nm):
			var k = z.duplicate()
			if k is AudioStreamWAV:
				k.loop_mode = AudioStreamWAV.LOOP_DISABLED
				if nm == "klakson":          # kratke zatroubeni
					k.data = k.data.slice(0, int(0.45 * k.mix_rate) * (2 if k.format == AudioStreamWAV.FORMAT_16_BITS else 1) * (2 if k.stereo else 1))
			else:
				k.loop = false
			jednou[nm] = k
		return jednou[nm]
	return z

func zvuk3(nm, p, db = -6.0, pi = 1.0):
	if nm == "naraz" and vlaky != null and not _smi_naraz(p):
		return
	var a = AudioStreamPlayer3D.new()
	a.stream = _jednou(nm)
	a.volume_db = db
	a.pitch_scale = pi
	a.unit_size = 6.0
	add_child(a)
	a.global_position = p
	a.play()
	a.finished.connect(a.queue_free)

func _castice(p, barva, pocet, v, vel, svit):
	var c = CPUParticles3D.new()
	var b = BoxMesh.new()
	b.size = vel
	c.mesh = b
	var m = StandardMaterial3D.new()
	m.albedo_color = barva
	if svit:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	c.material_override = m
	c.amount = pocet
	c.one_shot = true
	c.explosiveness = 1.0
	c.lifetime = 0.8
	c.direction = Vector3.UP
	c.spread = 80.0
	c.initial_velocity_min = v * 0.3
	c.initial_velocity_max = v
	add_child(c)
	c.global_position = p
	c.emitting = true
	get_tree().create_timer(1.5).timeout.connect(c.queue_free)

func jiskry(p, sila):
	_castice(p, Color(1, 0.7, 0.25), clampi(int(sila * 3), 6, 30), 3.0 + sila * 0.4, Vector3(0.015, 0.05, 0.015), true)

func strepy(p):
	_castice(p, Color(0.75, 0.88, 0.9), 40, 4.0, Vector3(0.04, 0.03, 0.01), false)

func zprava(s, cas = 3.5):
	if denik != null:
		denik.co = str(s).left(80)
	if hud != null:
		hud.zprava(s, cas)

func po_narazu(sila):
	otres = minf(1.0, sila * 0.09)

# ------------------------------------------------------------ DILNA
var stani_ry = PI            # kam na montazi miri predek vozu (nova tovarna ma vrata na sever)
func stani_pro(v):
	# je vozidlo na svem stani v hale?
	return v.global_position.distance_to(STANI[v.druh]) < 2.5

const NABIDKA = {"auto": ["auto", "zetax", "carosa", "lux", "lux2", "limo", "lux2000"], "autobus": ["autobus", "p20", "century", "c18", "c10"], "trolejbus": ["trolejbus", "dvacet", "zaks1", "zaks2", "t30", "t89"]}
const KRATCE = {"auto": "ZETA 120", "zetax": "ZETAX 220", "carosa": "CAROSA 12", "lux": "LUX", "autobus": "706 OBLOUK", "p20": "P20", "trolejbus": "T9 JISKRA", "dvacet": "20T KLOUBOVÝ", "zaks1": "ZAKS 1.0", "zaks2": "ZAKS 2.0", "t30": "RYS CITY", "t89": "T89 ZKUŠEBNÍ", "c18": "CITY 18 KLOUB", "c10": "CITY 10", "lux2": "LUX 2.0", "limo": "LUX LIMOUSINE", "lux2000": "LUX 2000", "century": "CENTURY2000"}

func _novy(misto):
	var v = Vozidlo.new()
	add_child(v)
	v.priprav(volba[misto], self)
	vozy[misto] = v

func zmen(misto, na = ""):
	# do haly prijede dalsi model
	if stavi:
		return
	var v = vozy[misto]
	if v_aute == v:
		vystoupit(true)
	ulozene[v.typ] = v.uloz()
	for x in v.volne:
		if is_instance_valid(x):
			x.queue_free()
	cil = null
	cil_v = null
	remove_child(v)
	v.queue_free()
	var L = NABIDKA[misto]
	volba[misto] = na if na != "" else L[(L.find(volba[misto]) + 1) % L.size()]
	_novy(misto)
	if ulozene.has(volba[misto]):
		vozy[misto].nacti(ulozene[volba[misto]])
	domu(misto, false)
	_popisky()
	uloz()

func _popisky():
	var i = 1
	for m in STANI:
		hud.text("do_" + m, ("TOVÁRNA" if STANI[m].z > 300.0 else ("HALA %d" % i if STANI[m].x < 30.0 else "DEPO")) + "\n" + KRATCE[volba[m]])
		i += 1

func domu(typ, zavri = true):
	if typ == "trolejbus":
		_kopie_vratit()
	if zavri:
		vlaky.vysad()
	var v = vozy[typ]
	if v_aute == v:
		vystoupit(true)
	v.bezi = false
	v.zamceno = false
	v.cestujici = 0
	v.znam = 0
	v.cerni = 0
	v.vyst_z = null
	v.posad()
	if v.druh != "auto":
		v.cislo_vozu(zav.cislo(v) if zav != null else v.CISLA[v.typ])
	v.rucka = true
	v.linear_velocity = Vector3.ZERO
	v.angular_velocity = Vector3.ZERO
	v.minv = Vector3.ZERO
	v.global_transform = Transform3D(Basis(Vector3.UP, stani_ry), STANI[typ])
	v.freeze = true
	v.force_update_transform()
	for x in v.volne:
		if is_instance_valid(x):
			x.queue_free()
	v.volne.clear()
	v.palivo = maxf(v.palivo, 30.0)
	for nm in v.panty:
		v.panty[nm]["cil"] = 0.0
	_rozloz(v)
	if zavri and hud.skup["menu"].visible:
		hrat()
		_k_vozu(typ)
		zprava(v.T["jm"] + " stojí na stání")

func _rozloz(v):
	# chybejici dily se rozlozi na podlahu po obou stranach stani
	if v.typ == "t89":
		_rozloz89(v)
		return
	var rady = [{"x": 0.0, "z": -11.5, "w": 0.0}, {"x": 0.0, "z": -11.5, "w": 0.0}]
	var pul = 0.85 if v.druh == "auto" else 1.25
	for r in rady:
		r["x"] = pul + 0.75
	var i = 0
	for id in v.poradi:
		var d = v.dily[id]
		if d["je"] or d["leti"]:
			continue
		var b = _obal_dilu(v, id)
		var s = -1.0 if rady[0]["x"] + rady[0]["z"] * 0.05 <= rady[1]["x"] + rady[1]["z"] * 0.05 else 1.0
		var r = rady[0 if s < 0 else 1]
		if r["z"] + b.size.z > 11.0:
			r["x"] += r["w"] + 0.35
			r["z"] = -11.5
			r["w"] = 0.0
		r["w"] = maxf(r["w"], b.size.x)
		var c = Vector3(s * (r["x"] + b.size.x * 0.5), 0.03 + b.size.y * 0.5, r["z"] + b.size.z * 0.5)
		r["z"] += b.size.z + 0.3
		v.poloz(id, Transform3D(Basis(Vector3.UP, stani_ry), Vector3(STANI[v.druh].x, 0, STANI[v.druh].z if STANI[v.druh].z > 300.0 else (7.0 if STANI[v.druh].x > 40.0 else 0.0)) + c - Basis(Vector3.UP, stani_ry) * b.get_center()))
		i += 1

func _rozloz89(v):
	# T89 ma pres sto dilu: kazdy ma na podlaze sve stale misto, drobne dily lezi za sebou v uzkych radach
	if not v.has_meta("mista"):
		var K = v.poradi.map(func(id):
			var b = _obal_dilu(v, id)
			var ot = Basis.IDENTITY
			if b.size.y > 1.2 and b.size.x < 0.2:            # tyce se poklada na zem
				ot = Basis(Vector3.RIGHT, PI * 0.5)
				b = Transform3D(ot, Vector3.ZERO) * b
			return [id, b, ot])
		K.sort_custom(func(a, b): return a[1].size.x > b[1].size.x if absf(a[1].size.x - b[1].size.x) > 0.01 else (a[1].size.z > b[1].size.z if a[1].size.z != b[1].size.z else a[0] < b[0]))
		var rady = [[], []]                      # rada: [x, sirka, kam uz je plna]
		var kraj = [2.05, 2.05]
		var M = {}
		for q in K:
			var s = q[1].size
			var kam : Variant = null
			for i in range(2):
				for r in rady[i]:
					if kam == null and s.x <= r[1] + 0.01 and r[2] + s.z <= 11.0:
						kam = [i, r]
			if kam == null:
				var i = 0 if kraj[0] <= kraj[1] else 1
				var r = [kraj[i], s.x, -11.5]
				kraj[i] += s.x + (0.3 if s.x > 0.2 else 0.18)
				rady[i].append(r)
				kam = [i, r]
			var r = kam[1]
			M[q[0]] = Transform3D(q[2], Vector3((r[0] + r[1] * 0.5) * (-1.0 if kam[0] == 0 else 1.0), 0.03 + s.y * 0.5, r[2] + s.z * 0.5) - q[1].get_center())
			r[2] += s.z + 0.14
		v.set_meta("mista", M)
		v.set_meta("sirka", maxf(kraj[0], kraj[1]))
	var st = STANI[v.druh]
	var P = Transform3D(Basis(Vector3.UP, stani_ry), Vector3(st.x, 0, st.z if st.z > 300.0 else (7.0 if st.x > 40.0 else 0.0)))
	for id in v.poradi:
		if not v.dily[id]["je"] and not v.dily[id]["leti"]:
			v.poloz(id, P * v.get_meta("mista")[id])
			if v.dily[id].get("pryc", false):
				for u in v.dily[id]["uzly"]:
					u.visible = false

func _obal_dilu(v, id):
	# rozmer dilu v souradnicich vozidla kolem prvniho uzlu
	var d = v.dily[id]
	var z = v._domov_v(d["uzly"][0]).origin
	var b = AABB()
	var prvni = true
	for u in d["uzly"]:
		var x = v._domov_v(u)
		x.origin -= z
		var a = x * v._obal(u)
		b = a if prvni else b.merge(a)
		prvni = false
	return b

func novy_po_lisu(misto):
	var typ = volba[misto]
	ulozene.erase(typ)
	var v = vozy[misto]
	for x in v.volne:
		if is_instance_valid(x):
			x.queue_free()
	cil = null
	cil_v = null
	remove_child(v)
	v.queue_free()
	_novy(misto)
	for id in vozy[misto].dily:
		vozy[misto].dily[id]["je"] = false
		if typ == "t89":             # z lisu se dily nevrati, koupi se na vrakovisti
			vozy[misto].dily[id]["pryc"] = true
	domu(misto, false)

func vuz_v_dilne():
	var naj = null
	var m = 8.9
	for t in vozy:
		var v = vozy[t]
		var d = absf(hrac.global_position.x - STANI[t].x)
		if v_aute == null and d < m and stani_pro(v) and absf(hrac.global_position.z - STANI[t].z) < 16.5:
			m = d
			naj = v
	return naj

var stavi = false
func oprav():
	var v = vuz_v_dilne()
	if v == null or stavi:
		return
	stavi = true
	zprava("Dílna pracuje…")
	v.doplneni(mesto.sklad)
	for kolo in range(4):
		for id in v.poradi:
			if not v.dily[id]["je"] and v.jde_na(id) == "":
				v.namontuj(id)
				await get_tree().create_timer(0.16 if v.typ != "t89" else 0.05).timeout
		await get_tree().create_timer(0.85).timeout
	v.oprav_vse()
	stavi = false
	zvuk3("utah", v.global_position)
	if v.chybi_dilu() > 0:
		zprava("Víc dílů tu není. Do vozu jich ještě chybí %d, koupíš je na vrakovišti." % v.chybi_dilu(), 7.0)
	else:
		zprava("Hotovo! " + v.T["jm"] + " je připraven.")
	uloz()

func rozeber():
	var v = vuz_v_dilne()
	if v == null or stavi:
		return
	domu(v.druh, false)
	var L = v.poradi.duplicate()
	L.reverse()
	for id in L:
		var d = v.dily[id]
		if d["je"]:
			for u in d["uzly"]:
				v._narovnej(u)
			d["je"] = false
			d["zdravi"] = d["max"]
	_rozloz(v)
	zprava("Vozidlo je rozebrané. Postav ho díl po dílu!")
	uloz()

func barva():
	var v = vuz_v_dilne()
	if v == null:
		return
	var i = 0
	for k in range(BARVY.size()):
		if BARVY[k].is_equal_approx(v.barva):
			i = k
	v.lakuj(BARVY[(i + 1) % BARVY.size()])
	zvuk3("cvak", v.global_position)
	uloz()

func pohon():
	var v = vuz_v_dilne()
	if v == null or v.druh != "trolejbus":
		return
	if v.T.has("parcial"):
		zprava("Parciál má baterii už z výroby. Pod trolejí se sama nabíjí.")
		return
	v.bat_pohon = not v.bat_pohon
	v.aku = 100.0
	zvuk3("utah", v.global_position)
	zprava("Vestavěn bateriový pohon jako u dnešních trolejbusů. Jede i bez troleje." if v.bat_pohon else "Původní pohon: bez troleje nejede.")
	uloz()

func akce():
	if cil == null:
		return
	if cil["druh"] == "vypinac":
		proud = not proud
		zvuk3("dvere", vypinac)
		zprava("Proud v trolejích " + ("ZAPNUT" if proud else "VYPNUT"))
	elif cil["druh"] == "lano":
		cil_v.lano()
		uloz()
	elif cil["druh"] == "pant":
		if cil_v.zamceno:
			zprava("Je zamčeno. Nejdřív odemkni.")
			return
		cil_v.prepni(cil["nm"])
	elif cil["druh"] == "dil":
		var id = cil["id"]
		if cil_v.vrak:
			vezmi_z_vraku(id)
		elif not cil_v.dily[id]["je"]:
			var c = cil_v.jde_na(id)
			if c != "":
				zprava("Nejdřív namontuj: " + c)
			else:
				cil_v.namontuj(id)

func vezmi_z_vraku(id):
	if mesto.nese == null and not id in ["napravy", "palubka"]:
		mesto.vzato(cil_v, id)
		mesto.vezmi(cil_v, id)
	elif mesto.nese != null:
		zprava("Máš plné ruce. Nalož díl do svého auta.")
	else:
		zprava("Tohle je prorezlé, nejde to vymontovat.")

func _na_podlaze(v, id):
	return v != null and v.typ == "t89" and not v.vrak and v.dily.has(id) and not v.dily[id]["je"] and not v.dily[id]["leti"] and not v.dily[id].get("pryc", false)

func demontuj():
	if cil != null and cil_v != null and cil_v.vrak and cil["id"] != "":
		vezmi_z_vraku(cil["id"])
		return
	if cil != null and cil["id"] != "" and _na_podlaze(cil_v, cil["id"]):
		# dil T89 z podlahy do skladu; odtud jde v bazaru prodat
		var x = cil_v.dily[cil["id"]]
		if mesto.uloz_do_skladu({"id": cil["id"], "typ": x.get("typ", cil_v.typ), "z": cil_v.stav_dilu(cil["id"])}):
			x["pryc"] = true
			for u in x["uzly"]:
				u.visible = false
			zvuk3("dvere", hrac.global_position)
			zprava("%s je ve skladu. Prodat ho můžeš na vrakovišti." % x["jm"], 4.0)
			cil = null
			uloz()
		return
	if cil == null or cil["druh"] == "vypinac" or cil["id"] == "" or not cil_v.dily[cil["id"]]["je"] or not stani_pro(cil_v):
		return
	var b = cil_v.brani(cil["id"])
	if b != "":
		zprava("Nejdřív demontuj: " + b)
		return
	cil_v.freeze = true
	cil_v.dily[cil["id"]]["je"] = false
	_rozloz(cil_v)
	zvuk3("utah", cil_v.global_position)

# ------------------------------------------------------------ RIZENI
func _blizko_volantu():
	for t in vozy:
		var v = vozy[t]
		var o = v.global_transform * (v.MDL * v.T["oci"])
		var d = Vector2(o.x - hrac.global_position.x, o.z - hrac.global_position.z).length()
		if d < (2.0 if t == "auto" else 1.7) and (t == "auto" or hrac.global_position.y - v.global_position.y > 0.45):
			return v
	return null

# dalsi Parcialy ve vozovne: jezdi s nimi kolegove, ale kterykoli si muzes vzit
const PARK = [[Vector3(39.0, 0, -31), "1", Color(0.16, 0.52, 0.24), "t30"], [Vector3(44.5, 0, -31), "2", Color(0.1, 0.35, 0.65), "t30"], [Vector3(50.0, 0, -31), "3", Color(0.7, 0.12, 0.12), "t30"], [Vector3(55.5, 0, -31), "4", Color(0.16, 0.52, 0.24), "t30"],
	[Vector3(61.0, 0, -31), "5", null, "trolejbus"], [Vector3(66.5, 0, -31), "6", null, "dvacet"], [Vector3(72.0, 0, -31), "7", null, "zaks1"], [Vector3(77.5, 0, -31), "8", null, "zaks2"],
	[Vector3(-114, 0, 103.6), "9", null, "c18"], [Vector3(-114, 0, 112.6), "10", null, "c10"], [Vector3(-114, 0, 121.6), "11", null, "p20"], [Vector3(28.0, 0, -38), "89", null, "t89"], [Vector3(33.5, 0, -31), "25", Color(0.16, 0.52, 0.24), "t30"]]
var kopie = []
var led24 = []

func _park_ry(q):
	return PI if q[0].z < 0.0 else -PI * 0.5       # na autobusovem nadrazi stoji celem k ulici

func vozidlo_kloub(typ):
	return Vozidlo.TYPY[typ].has("kloub")

func _vozovna_vozy():
	for q in PARK:
		var kl = vozidlo_kloub(q[3])
		var b = vlaky._npc_novy(q[3], q[2] if q[2] != null else Vozidlo.TYPY[q[3]]["lak"], true)["b"]
		if kl:                   # zadni clanek
			var cs = CollisionShape3D.new()
			cs.shape = BoxShape3D.new()
			cs.shape.size = Vector3(2.4, 2.05, 7.0)
			cs.position = Vozidlo.MDL * Vector3(-8.3, 1.58, 0)
			b.add_child(cs)
			var me = MeshInstance3D.new()      # harmonika mezi clanky, vuz stoji rovne
			me.name = "Mech"
			me.mesh = Vozidlo.mech_rovny()
			var mm = StandardMaterial3D.new()
			mm.albedo_color = Color(0.21, 0.17, 0.13) if q[3] == "t89" else Color(0.13, 0.13, 0.14)
			mm.roughness = 0.95
			mm.cull_mode = BaseMaterial3D.CULL_DISABLED       # steny musi byt videt zvenku i zevnitr
			me.material_override = mm
			me.visibility_range_end = 140.0
			b.get_child(_mdl_i(b)).add_child(me)
		b.global_transform = Transform3D(Basis(Vector3.UP, _park_ry(q)), q[0])
		var l = mesto._lab(b, q[1], Vector3(0.22, 0.8, -4.73 if q[3] in ["t30", "c10"] else -5.42), PI, 0.17, Color.WHITE)
		l.visibility_range_end = 40.0
		l = mesto._lab(b, q[1], Vector3(-1.24, 1.02, (-4.73 if q[3] in ["t30", "c10"] else -5.42) + 1.9), -PI * 0.5, 0.17, Color.WHITE)
		l.visibility_range_end = 40.0
		if q[3] == "t30":
			var z = mesto._lab(b, "24  BENZINKA", Vector3(0, 2.29, -4.72), PI, 0.2, Color(1.0, 0.7, 0.16))
			z.visibility_range_end = 60.0
			led24.append(z)
		kopie.append(b)

func _mdl_i(b):
	# poradi uzlu s modelem mezi detmi vozu
	for i in range(b.get_child_count()):
		if b.get_child(i) is Node3D and not b.get_child(i) is CollisionShape3D and not b.get_child(i) is Label3D:
			return i
	return 0

func _moje25():
	# muj vuz 25 existuje jen jednou: bud ho mam venku, nebo stoji ve vozovne
	return vozy.has("trolejbus") and vozy["trolejbus"].typ == "t30" and str(vozy["trolejbus"].evc) == "25"

func _kopie_vratit():
	for i in range(kopie.size()):
		if PARK[i][1] == "25" and _moje25():
			_kopie_pryc(i)
			continue
		var kde = stavby.park(i)
		if kde == null:
			_kopie_pryc(i)
			continue
		if vozy.keys().any(func(m): return vozy[m] != v_aute and m != "auto" and not kopie[i].visible and vozy[m].global_position.distance_to(kde) < 9.0):
			continue
		kopie[i].visible = true
		kopie[i].collision_layer = 4 | 2
		kopie[i].global_position = kde

func _kopie_u_me():
	if v_aute != null or stavi:
		return -1
	for i in range(kopie.size()):
		var o = kopie[i].global_transform.affine_inverse() * hrac.global_position
		if kopie[i].visible and absf(o.x) < 2.7 and absf(o.z) < 6.3:
			return i
	return -1

func _vezmi_kopii(i):
	var typ = PARK[i][3]
	var kde = stavby.park(i)
	var misto = Vozidlo.DRUH[typ]
	if zav != null:
		zav.prehod(typ, false)      # opraveny vrak nebo vlastni T89 zustane schovany
	if volba[misto] != typ:
		zmen(misto, typ)
	else:
		domu(misto, false)
	_kopie_vratit()
	var v = vozy[misto]
	v.oprav_vse()
	if v.T.has("krehky"):
		v.zestarni()
	v.cislo_vozu(PARK[i][1])
	v.lakuj(nater.barva_parku(PARK[i]))
	_kopie_vratit()          # kdyz si beru jiny vuz, moje 25 zustane ve vozovne
	_kopie_pryc(i)
	v.freeze = false
	v.global_transform = Transform3D(Basis(Vector3.UP, _park_ry(PARK[i])), kde + Vector3(0, 0.08, 0))
	v.force_update_transform()
	_za_volant(v)
	zprava("Vůz č. %s je tvůj. Nastartuj tlačítkem START." % PARK[i][1] if not v.porucha else "T89 je mimo provoz! Vystup, vzadu otevři kryt, oprav motor a lanem zvedni sběrače.", 4.0 if not v.porucha else 7.0)

func _kopie_pryc(i):
	kopie[i].visible = false
	kopie[i].collision_layer = 0
	PhysicsServer3D.body_set_state(kopie[i].get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D(Basis.IDENTITY, Vector3(0, -80, 0)))
	kopie[i].global_position = PARK[i][0] + Vector3(0, -60, 0)

func sednout():
	var v = _blizko_volantu()
	if v == null:
		var k = _kopie_u_me()
		if k >= 0:
			_vezmi_kopii(k)
		return
	if v.zamceno:
		zprava("Je zamčeno. Nejdřív odemkni.")
		return
	if not v.dily["sed_p"]["je"]:
		zprava("Chybí: " + v.dily["sed_p"]["jm"])
		return
	if v.druh == "auto" and v.dily["dvere_pl"]["je"]:
		v.prepni("Dvere_PL", false)
	_za_volant(v)

var noc_je = false
var noc_t = 0.0

var kocky_z = null

func _kocky_zvuk(delta):
	if kocky_z == null:
		kocky_z = AudioStreamPlayer.new()
		kocky_z.stream = zvuky["kocky"]
		add_child(kocky_z)
	var a = v_aute != null and v_aute.na_kockach
	if a:
		if not kocky_z.playing:
			kocky_z.play()
		var r = absf(v_aute.rychlost())
		kocky_z.pitch_scale = clampf(r / 7.0, 0.35, 1.8)
		kocky_z.volume_db = lerpf(kocky_z.volume_db, linear_to_db(clampf(r / 14.0, 0.08, 0.6)), minf(1.0, delta * 8.0))
	elif kocky_z.playing:
		kocky_z.volume_db -= delta * 80.0
		if kocky_z.volume_db < -45.0:
			kocky_z.stop()

func _padla(delta):
	_kocky_zvuk(delta)
	# od 20:00 ma ridic padla: cisla linek zhasnou a muze si jezdit jen tak; domu ho sveze linka 90
	noc_t -= delta
	var n = vlaky.padla_ted()
	if n != noc_je and noc_t <= 0.0:
		noc_je = n
		mesto.linka_znovu()
		for l in led24:
			l.visible = not n
		if v_aute != null and v_aute.druh != "auto":
			zprava(("Dnes máš volno! Číslo" if tel.volno(vlaky.den) and vlaky.cas < 1200.0 else "Je 20:00, máš padla! Číslo") + " linky zhaslo, jezdíš jen tak pro sebe." if n else "Je 6:00, začíná ti směna. Linka zase svítí.", 6.0)
		elif n and vlaky.cas > 1100.0:
			zprava("Máš padla. Domů do Hradějčína tě sveze linka 90, z autobusového nádraží jede ve 20:30 a ve 22:00.", 6.0)
	if noc == 3 and vlaky.cas > 1300.0 and vlaky.cas < 1302.0 and noc_t <= 0.0:
		noc_t = 5.0
		zprava("Nejpozději ve 22:00 jdi domů: poslední linka 90 do Hradějčína jede za 20 minut z autobusového nádraží.", 6.0)
	for m in vozy:
		if vozy[m].druh != "auto" and vozy[m].padla != noc_je:
			vozy[m].padla = noc_je
			vozy[m]._popis_linky()

func _za_volant(v):
	v_aute = v
	v.ridic = true
	byl_drat = v.tyce_nahore
	mesto.linka_znovu()
	if v.proc_nejede() == "":
		v.freeze = false
	hrac.visible = false
	hrac.process_mode = Node.PROCESS_MODE_DISABLED
	pohled = 1
	kyaw = 0.0
	kpit = 0.0
	zprava("Nastartuj tlačítkem START" if not v.bezi else "")

func vystoupit(hned = false):
	var v = v_aute
	if v == null:
		return
	if not hned and absf(v.rychlost()) > 1.5:
		zprava("Nejdřív zastav!")
		return
	v.ridic = false
	v.rucka = true
	v.volant = 0.0
	v.plyn = 0.0
	v.brzdi = 0.0
	v_aute = null
	klax.stop()
	if v.druh == "auto" and v.dily["dvere_pl"]["je"]:
		v.prepni("Dvere_PL", true)
	hrac.process_mode = Node.PROCESS_MODE_INHERIT
	hrac.visible = true
	hrac.global_position = v.global_transform * (v.MDL * v.T["ven"])
	if v.global_basis.y.y < 0.6:      # z prevraceneho vozu se leze vedle
		var kam = v.global_position + Vector3(0, 1.0, 0) + v.global_basis.z.cross(Vector3.UP).normalized() * (2.6 if v.druh == "auto" else 3.6)
		var rq = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(kam + Vector3(0, 3, 0), kam - Vector3(0, 6, 0), 1))
		hrac.global_position = (rq["position"] if not rq.is_empty() else kam) + Vector3(0, 0.1, 0)
	_na_zem(v)
	hrac.velocity = Vector3.ZERO
	hrac.yaw = v.global_rotation.y + (PI * 0.5 if v.druh == "auto" else PI)
	hrac.pit = 0.0
	hrac.kam.current = true
	uloz()

func _volne_misto(p):
	# vejde se sem clovek a ma pod sebou zem? vrati misto na zemi, nebo null
	var sp = get_world_3d().direct_space_state
	var r = sp.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3(0, 1.4, 0), p - Vector3(0, 5.0, 0), 1))
	if r.is_empty() or r["normal"].y < 0.6:
		return null
	var q = PhysicsShapeQueryParameters3D.new()
	q.shape = CapsuleShape3D.new()
	q.shape.radius = 0.24
	q.shape.height = 1.5
	q.collision_mask = 1 | 2
	q.transform.origin = r["position"] + Vector3(0, 1.05, 0)
	return r["position"] + Vector3(0, 0.1, 0) if sp.intersect_shape(q, 1).is_empty() else null

func _na_zem(v):
	# po vystoupeni musim stat na zemi vedle vozu, ne pod ni ani ve zdi
	if v.global_position.y < -1.0 and v.global_position.y > -4.6:
		return
	var p = hrac.global_position
	if p.is_finite() and _volne_misto(p) != null and absf(_volne_misto(p).y - p.y) < 1.2:
		return
	var c = v.global_position
	for r in [2.6, 3.6, 5.0, 7.0]:
		for i in range(8):
			var u = Vector3.RIGHT.rotated(Vector3.UP, v.global_rotation.y + PI + i * PI * 0.25)
			var m = _volne_misto(c + Vector3(0, 0.6, 0) + u * r)
			if m != null:
				hrac.global_position = m
				return

func zachran_hrace():
	# propadl jsem se pod mapu: zpatky tam, kde jsem naposledy stal na zemi
	var p = hrac.pevna
	if p == null or not p.is_finite() or _volne_misto(p) == null:
		p = null
		for z in zastavky:           # nejblizsi zastavka
			var m = _volne_misto(Vector3(z["p"].x, mesto.zem(z["p"].x, z["p"].z) + 0.5, z["p"].z))
			if m != null and (p == null or m.distance_to(hrac.global_position) < p.distance_to(hrac.global_position)):
				p = m
	if p == null:
		p = Vector3(20, 0.3, 27)
	hrac.global_position = p + Vector3(0, 0.1, 0)
	hrac.velocity = Vector3.ZERO

func _zachran_vozy():
	# vuz pod mapou nebo mimo ni se vrati na sve stani
	for m in vozy:
		var v = vozy[m]
		if v.freeze:
			continue
		var p = v.global_position
		if not p.is_finite() or p.y < -6.0 or p.y < mesto.zem(p.x, p.z) - 3.0 and p.y < -1.0 and not stavby.HN_ZEM.grow(6.0).has_point(Vector2(p.x, p.z)):
			var ja = v == v_aute
			domu(m, false)
			if ja:
				_k_vozu(m)
			zprava("Vůz spadl mimo cestu. Stojí zpátky na svém stání.", 5.0)

func _k_vozu(typ):
	hrac.global_position = STANI[typ] * Vector3(1, 0, 1) + Basis(Vector3.UP, stani_ry - PI) * Vector3(2.7 if STANI[typ].x > 40.0 else (3.4 if typ == "auto" else 4.0), 0.1, 9.0)
	hrac.velocity = Vector3.ZERO
	hrac.yaw = 0.35 + stani_ry - PI
	hrac.pit = -0.1

func klicek():
	if v_aute != null:
		zprava(v_aute.klicek())
		if v_aute.proc_nejede() == "":
			v_aute.freeze = false
			if not v_aute.bezi:
				rekni_linku()

func rucka():
	v_aute.rucka = not v_aute.rucka
	zvuk3("cvak", v_aute.global_position)

func svetla():
	v_aute.svetla = not v_aute.svetla

func blinkr(s):
	v_aute.blik = 0 if v_aute.blik == s else s

func kamera():
	pohled = (pohled + 1) % 2
	kyaw = 0.0
	kpit = 0.0

func pristi_zastavka(v):
	# nejblizsi neobslouzena zastavka, prednost maji ty pred vozem
	if v == v_aute and HLZ.has(mesto.cil_ted()):      # vede me sipka: hlasi se zastavka, ke ktere jedu
		return mesto.cil_ted()
	var b = ""
	var m = 1e9
	for z in zastavky:
		if z.get("zavr", false) or z["ceka"] < 3 or zastavky.any(func(q): return q["jm"] == z["jm"] and q["ceka"] < 3):
			continue
		var s = z["p"] - v.global_position
		var d = s.length() * (1.0 if s.dot(-v.global_basis.z) > -6.0 else 4.0)
		if not v.led["vlastni"] and not v.TRASY_L[v.linka].is_empty() and not z["jm"] in v.zast_ted():
			d *= 4.0             # prednost maji zastavky vlastni linky
		if d < m:
			m = d
			b = z["jm"]
	return b

# ------------------------------------------------------------ HLASENI (Zaks 2.0)
const HLZ = {"Hlavní nádraží": "hlnadrazi", "Květinová": "kvetinova", "U Komína": "ukomina", "U Lomu": "ulomu", "Velký kruhák": "kruhak", "Baráčky": "baracky", "Bohumín, náves": "bohumin", "Továrna": "tovarna", "Sídliště": "sidliste", "Náves": "naves", "Nádraží": "nadrazi", "Trolejbusová čtvrť": "ctvrt", "Činžáky": "cinzaky", "Nové sídliště": "novesid", "Náměstí": "namesti", "Jižní točna": "tocna", "Staré Město": "stare", "Offroad": "offroad", "Derby aréna": "derby", "Vrakoviště": "vrak", "Benzinka": "benzin", "Vozovna": "vozovna", "Kamenice, nádraží": "kamenice", "Hradějčín, nádraží": "hr_nadrazi", "Hradějčín, sídliště": "hr_sidliste", "Hradějčín, náměstí": "hr_namesti"}
var hl_fronta = []
var hl_prehr = null
var hl_posl = ""
var hl_cas = 0.0
var hl_zast = ""
var hlaseno = []             # posledni hlaseni (kvuli testu)

const KDY = ["JEN RUČNĚ", "PO ODJEZDU ZE ZASTÁVKY", "PŘED ZASTÁVKOU", "PŘI ZAVÍRÁNÍ DVEŘÍ"]
var hlasky = [{"t": "Vážení cestující, vítejte v trolejbusu Zaks dva nula.", "kdy": 0}, {"t": "Označte si prosím jízdenku.", "kdy": 0}, {"t": "", "kdy": 0}, {"t": "", "kdy": 0}, {"t": "", "kdy": 0}, {"t": "", "kdy": 0}]
var hl_vybr = 0
var hl_mluvi = 0.0

func umi_hlasit(v):
	# novejsi vozy hlasi samy; do starsich se rozhlas doda, jakmile si v nich nejake hlaseni nastavim
	return v.T.has("hlasi") or v.druh != "auto" and v.led.get("rozhlas", false)

func _rozhlas():
	if v_aute != null:
		v_aute.led["rozhlas"] = true
		v_aute.led["hlas"] = true

func hlas(kl, kdy = 0):
	# zabudovane hlaseni; za nej se pridaji vlastni hlaseni nastavena na stejnou chvili
	if v_aute == null or not umi_hlasit(v_aute) or not v_aute.led["hlas"] or not v_aute.dily["baterie"]["je"]:
		return
	hl_fronta = ["gong"] + (kl if kl is Array else [kl])
	hlaseno.append(kl if kl is String else "+".join(kl))
	for h in hlasky:
		if kdy > 0 and h["kdy"] == kdy and h["t"] != "":
			hl_fronta.append("T:" + h["t"])
			hlaseno.append("vlastni")

# ------------------------------------------------------------ MOJE ZASTAVKY
const DRUHY = ["OBYČEJNÁ", "NA ZNAMENÍ", "KONEČNÁ"]
var trasa = []               # [{"n": jmeno, "d": 0 obycejna / 1 na znameni / 2 konecna}]
var trasa_zap = false
var tr_vybr = 0
var tr_i = 0
var tr_prijel = false

func trasa_l():
	return trasa.filter(func(x): return x["n"] != "")

func trasa_plati():
	return trasa_zap and not trasa_l().is_empty()

func pristi_jmeno(v):
	if trasa_plati():
		var L = trasa_l()
		var x = L[tr_i % L.size()]
		return x["n"] + (" (na znamení)" if x["d"] == 1 else (" (konečná)" if x["d"] == 2 else ""))
	return pristi_zastavka(v)

func hlk(jm):
	# klic hlasu; prejmenovana zastavka ma vlastni nahravku
	return "park" if jm == "Továrna" and stavby.hlavni else HLZ[jm]

func _klic(jm):
	for k in HLZ:
		if k.to_lower() == jm.to_lower():
			return hlk(k)
	return ""

func hlas_pristi(z, kdy = 0):
	if not trasa_plati():
		if z == "":
			return
		var K = ["p_" + hlk(z)]
		if z == "Náves":
			K.append("znameni")
		if stavby.nazev(z).to_upper() == v_aute.smer():
			K.append("konecna")
		hlas(K, kdy)
		return
	var L = trasa_l()
	if tr_prijel:
		tr_i += 1
		tr_prijel = false
	tr_i = tr_i % L.size()
	var x = L[tr_i]
	var k = _klic(x["n"])
	if k != "":
		hlas(["p_" + k] + (["znameni"] if x["d"] == 1 else (["konecna"] if x["d"] == 2 else [])), kdy)
	else:
		hlas(["T:" + _t_pristi(x)], kdy)

func hlas_tady(z, kdy = 0):
	if not trasa_plati():
		if z != "":
			hlas(["z_" + hlk(z)] + (["konec"] if stavby.nazev(z).to_upper() == v_aute.smer() else []), kdy)
		return
	var L = trasa_l()
	tr_i = tr_i % L.size()
	var x = L[tr_i]
	var k = _klic(x["n"])
	tr_prijel = true
	if k != "":
		hlas(["z_" + k] + (["konec"] if x["d"] == 2 else []), kdy)
	else:
		hlas(["T:" + _t_tady(x)], kdy)

func _t_pristi(x):
	return "Příští zastávka: " + x["n"] + "." + (" Zastávka na znamení." if x["d"] == 1 else (" Konečná zastávka." if x["d"] == 2 else ""))

func _t_tady(x):
	return "Zastávka " + x["n"] + "." + (" Konečná zastávka. Prosíme, vystupte." if x["d"] == 2 else "")

func _l_zvuk(i):
	if vlaky.Vozidlo.LINKY[i][0] == "24" and vlaky.vikend():
		return "l_24v"
	if i == 0 and stavby.hlavni:
		return "l_0h"
	return "l_9" if i == vlaky.Vozidlo.LINKY.size() - 1 else ("l_%d" % i if i < 9 else "l_L" + vlaky.Vozidlo.LINKY[i][0])

func _t_linka(v):
	return ("Linka " + v.cislo() + ", směr " if v.cislo() != "" else "") + v.smer().to_lower() + "."

func tr_otevri():
	hud.hl_cti()
	hud.hl_zavri()
	hud.tr_ukaz()

func tr_vyber(i):
	hud.tr_cti()
	tr_vybr = i
	hud.tr_popis()

func tr_druh():
	hud.tr_cti()
	trasa[tr_vybr]["d"] = (int(trasa[tr_vybr]["d"]) + 1) % 3
	hud.tr_popis()

func tr_smaz():
	trasa[tr_vybr] = {"n": "", "d": 0}
	hud.tr_popis()

func tr_zap():
	hud.tr_cti()
	trasa_zap = not trasa_zap
	hud.tr_popis()

func tr_hlas_dalsi():
	# ohlasi pristi zastavku z meho seznamu, dalsi stisk tu nasledujici
	hud.tr_cti()
	if trasa_l().is_empty():
		zprava("Nejdřív napiš aspoň jednu zastávku.")
		return
	_rozhlas()
	trasa_zap = true
	hlas_pristi("")
	tr_prijel = true
	hud.tr_popis()

func tr_hlas_tady():
	hud.tr_cti()
	if trasa_l().is_empty():
		zprava("Nejdřív napiš aspoň jednu zastávku.")
		return
	_rozhlas()
	trasa_zap = true
	hlas_tady("")
	hud.tr_popis()

func tr_uloz():
	hud.tr_cti()
	if not trasa_l().is_empty():
		trasa_zap = true
		_rozhlas()
	tr_i = 0
	tr_prijel = false
	hl_zast = ""
	hud.tr_zavri()
	uloz()
	zprava("Moje zastávky uloženy: %d" % trasa_l().size())

func tr_vypni():
	hud.tr_cti()
	trasa_zap = false
	hud.tr_zavri()
	uloz()
	zprava("Hlásí se původní zastávky")

# ------------------------------------------------------------ POZAR A HASENI
func vybuch(p, v):
	zvuk3("vybuch", p, 8.0)
	_castice(p, Color(1, 0.62, 0.16), 70, 13.0, Vector3(0.09, 0.09, 0.09), true)
	_castice(p, Color(0.08, 0.08, 0.08), 40, 9.0, Vector3(0.14, 0.05, 0.1), false)
	var b = CPUParticles3D.new()
	var q = QuadMesh.new()
	q.size = Vector2(2.6, 2.6)
	b.mesh = q
	b.material_override = mat_ohen
	b.amount = 26
	b.one_shot = true
	b.explosiveness = 0.95
	b.lifetime = 0.9
	b.spread = 180.0
	b.gravity = Vector3(0, 2.0, 0)
	b.initial_velocity_min = 1.5
	b.initial_velocity_max = 6.0
	var g = Gradient.new()
	g.set_color(0, Color(1, 0.8, 0.35, 1))
	g.set_color(1, Color(0.5, 0.08, 0, 0))
	b.color_ramp = g
	add_child(b)
	b.global_position = p
	b.emitting = true
	var l = OmniLight3D.new()
	l.light_color = Color(1, 0.6, 0.25)
	l.light_energy = 9.0
	l.omni_range = 26.0
	add_child(l)
	l.global_position = p + Vector3(0, 1.5, 0)
	var tw = create_tween()
	tw.tween_property(l, "light_energy", 0.0, 0.8)
	tw.tween_callback(l.queue_free)
	get_tree().create_timer(2.0).timeout.connect(b.queue_free)
	otres = 1.0
	if v_aute == v:
		vystoupit(true)
		hrac.global_position += (hrac.global_position - v.global_position).normalized() * 3.0
		zprava("Vůz vybuchl! Vyskočil jsi na poslední chvíli.", 5.0)
	else:
		zprava(v.T["jm"] + " vybuchl!", 4.0)
	# tlakova vlna odhodi ostatni vozy
	for m in vozy:
		var u = vozy[m]
		var d = u.global_position.distance_to(p)
		if u != v and d < 9.0 and not u.freeze:
			u.linear_velocity += (u.global_position - p).normalized() * (9.0 - d) * 0.6

func horici_vuz():
	for m in vozy:
		var v = vozy[m]
		if (v.ohen > 0.0 or v.dohoriva > 0.0) and v.kour.global_position.distance_to(hrac.global_position) < 7.5:
			return v
	return null

func _haseni(delta):
	var v = horici_vuz() if v_aute == null else null
	hud.videt("hasit", v != null)
	var a = v != null and (hud.drzi("hasit") or Input.is_physical_key_pressed(KEY_G))
	if has_pe == null:
		has_pe = CPUParticles3D.new()
		var q = QuadMesh.new()
		q.size = Vector2(0.35, 0.35)
		has_pe.mesh = q
		has_pe.material_override = mat_kour
		has_pe.amount = 60
		has_pe.lifetime = 0.8
		has_pe.local_coords = false
		has_pe.direction = Vector3.FORWARD
		has_pe.spread = 7.0
		has_pe.gravity = Vector3(0, -1.5, 0)
		has_pe.initial_velocity_min = 7.0
		has_pe.initial_velocity_max = 9.0
		has_pe.scale_amount_min = 0.5
		has_pe.scale_amount_max = 2.2
		var g = Gradient.new()
		g.set_color(0, Color(1, 1, 1, 0.8))
		g.set_color(1, Color(0.9, 0.95, 1, 0))
		has_pe.color_ramp = g
		add_child(has_pe)
		has_zv = AudioStreamPlayer.new()
		has_zv.stream = zvuky["hasicak"]
		has_zv.volume_db = -10.0
		add_child(has_zv)
	has_pe.emitting = a
	if a:
		var od = hrac.global_position + Vector3(0, 1.25, 0)
		has_pe.look_at_from_position(od, v.kour.global_position)
		v.has(delta * 0.24)
		if not has_zv.playing:
			has_zv.play()
	elif has_zv.playing:
		has_zv.stop()

# ------------------------------------------------------------ GARAZ: vyber ze vsech vozu
func garaz():
	hud.pust_vse()
	hud.garaz_popis()
	hud.skup["garaz"].visible = true

func garaz_zpet():
	hud.pust_vse()
	hud.skup["garaz"].visible = false

func vyber_vuz(typ, hned = false):
	if stavi or not hned and zav != null and zav.vyber(typ):
		return
	var m = Vozidlo.DRUH[typ]
	if v_aute != null:
		vystoupit(true)
	if volba[m] != typ:
		zmen(m, typ)
	hud.skup["garaz"].visible = false
	domu(m)
	hrat()
	if not stani_pro(vozy[m]) or hrac.global_position.distance_to(STANI[m]) > 14.0:      # vuz stoji v garazi, ja u nej
		_k_vozu(m)
	var v = vozy[m]
	zprava(v.T["jm"] + (" stojí před tebou. Sedni za volant!" if v.proc_nejede() == "" else " stojí před tebou. V dílně zmáčkni POSTAVIT / OPRAVIT VŠE."), 5.0)

# ------------------------------------------------------------ OTOCENI NA KOLA
var lezim = 0.0
func prevraceny_vuz():
	if v_aute != null:
		return v_aute if v_aute.prevraceny else null
	for m in vozy:
		if vozy[m].prevraceny and vozy[m].global_position.distance_to(hrac.global_position) < 9.0:
			return vozy[m]
	return null

func otoc_na_kola():
	var v = prevraceny_vuz()
	if v != null:
		v.postav_na_kola()
		zprava("Vůz stojí zpátky na kolech. Poškození opravíš v dílně.")

func hlas_text(s):
	# vlastni text: gong a pak cesky hlas telefonu
	if s.strip_edges() != "":
		hl_fronta = ["gong", "T:" + s]
		hlaseno.append("vlastni")

var piper : Variant = null
var hl_ceka = ""             # soubor, na ktery se ceka, az ho hlas namluvi
var hl_ceka_t = 0.0
var hl_ceka_s = ""

func _hlas_soubor(s):
	return ProjectSettings.globalize_path("user://hlas/" + s.md5_text() + ".pcm")

func _piper():
	if piper == null:
		piper = Engine.get_singleton("PiperHlas") if Engine.has_singleton("PiperHlas") else false
		DirAccess.make_dir_recursive_absolute("user://hlas")
	return piper

func priprav_hlas():
	# namluvi vlastni texty dopredu, aby se pak hrálo bez cekani
	if not _piper():
		return
	var L = hlasky.map(func(h): return h["t"])
	for x in trasa_l():
		if _klic(x["n"]) == "":
			L.append(_t_pristi(x))
			L.append(_t_tady(x))
	if v_aute != null and v_aute.led["vlastni"]:
		L.append(_t_linka(v_aute))
	for s in L:
		if s.strip_edges() != "" and not FileAccess.file_exists(_hlas_soubor(s)):
			piper.rekni(s, _hlas_soubor(s))

func _hraj_pcm(f):
	var w = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.data = FileAccess.get_file_as_bytes(f)
	hl_prehr.stream = w
	hl_prehr.play()

func _mluv(s):
	# vlastni text cte stejny hlas (Piper) jako zabudovana hlaseni; hlas telefonu je jen nouzova zaloha
	var f = _hlas_soubor(s)
	if FileAccess.file_exists(f):
		_hraj_pcm(f)
		return
	if not _piper():
		_mluv_telefon(s)
		return
	piper.rekni(s, f)
	hl_ceka = f
	hl_ceka_s = s
	hl_ceka_t = 0.0

func _cekej_hlas(delta):
	hl_ceka_t += delta
	if FileAccess.file_exists(hl_ceka):
		_hraj_pcm(hl_ceka)
		hl_ceka = ""
	elif hl_ceka_t > 25.0 or (hl_ceka_t > 1.0 and piper and piper.chyba() != ""):
		zprava("Hlas se nepodařilo připravit, čte to hlas telefonu. " + (str(piper.chyba()) if piper else ""), 7.0)
		hl_ceka = ""
		_mluv_telefon(hl_ceka_s)

func _mluv_telefon(s):
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		zprava("Vlastní text čte hlas telefonu, tady není k dispozici.")
		return
	var L = DisplayServer.tts_get_voices_for_language("cs")
	if L.is_empty():
		zprava("V telefonu chybí český hlas. Zapni ho v Nastavení: Převod textu na řeč.", 6.0)
		return
	DisplayServer.tts_speak(s, L[0], 100, 1.0, 0.95)
	hl_mluvi = 0.6

func hlasit():
	hud.hl_ukaz()

func hl_pristi():
	var z = pristi_zastavka(v_aute)
	_rozhlas()
	hud.hl_zavri()
	hlas_pristi(z)

func hl_vyber(i):
	hud.hl_cti()
	hl_vybr = i
	hud.hl_popis()

func hl_kdy():
	hud.hl_cti()
	hlasky[hl_vybr]["kdy"] = (int(hlasky[hl_vybr]["kdy"]) + 1) % KDY.size()
	hud.hl_popis()

func hl_prehraj():
	_rozhlas()
	hud.hl_cti()
	hlas_text(hlasky[hl_vybr]["t"])
	uloz()

func hl_uloz():
	_rozhlas()
	hud.hl_cti()
	hud.hl_zavri()
	uloz()
	zprava("Hlášení uložena")

func hl_smaz():
	hlasky[hl_vybr] = {"t": "", "kdy": 0}
	hud.hl_popis()

func rekni_linku():
	var v = v_aute
	if v.led["vlastni"]:
		if umi_hlasit(v) and v.led["hlas"]:
			hlas_text(_t_linka(v))
	else:
		hlas(("T:" + _t_linka(v)) if v.zpatky else (_l_zvuk(v.linka)))

func _hlaseni(delta):
	if hl_prehr == null:
		hl_prehr = AudioStreamPlayer.new()
		hl_prehr.volume_db = -1.0
		add_child(hl_prehr)
	if v_aute == null:
		hl_fronta.clear()
		hl_ceka = ""
		hl_zast = ""
		return
	if hl_ceka != "":
		_cekej_hlas(delta)
		return
	hl_mluvi -= delta
	if hl_mluvi <= 0.0 and not hl_prehr.playing and not hl_fronta.is_empty() and not (DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH) and DisplayServer.tts_is_speaking()):
		var x = hl_fronta.pop_front()
		if x.begins_with("T:"):
			_mluv(x.substr(2))
		else:
			hl_prehr.stream = load("res://sounds/hlaseni/" + x + ".wav")
			hl_prehr.play()
	if not umi_hlasit(v_aute) or not v_aute.bezi:
		return
	if v_aute.mimo():
		return
	hl_cas -= delta
	var z = pristi_zastavka(v_aute)
	if z == "" or hl_cas > 0.0 or v_aute.rychlost() < 2.0:
		return
	if z != hl_zast:
		hl_zast = z
		hl_posl = ""
		hl_cas = 9.0
		hlas_pristi(z, 1)
	elif hl_posl != z:
		for q in zastavky:
			if q["jm"] == z and q["p"].distance_to(v_aute.global_position) < 32.0:
				hl_posl = z
				hlas_tady(z, 2)

# ------------------------------------------------------------ EDITOR LED
func led_otevri():
	hud.led_ukaz(v_aute)

func led_uloz():
	var v = v_aute
	hud.led_cti(v)
	v.led_stav = 0
	v._popis_linky()
	hud.led_zavri()
	zprava("LED: " + (v.cislo() + "  " + v.smer()).strip_edges())
	rekni_linku()
	uloz()

func led_stav(s):
	# manipulacni jizda / tabule zhasnute; druhe tuknuti vrati linku
	var v = v_aute
	v.led_stav = 0 if v.led_stav == s else s
	v._popis_linky()
	hud.led_zavri()
	mesto.linka_znovu()
	zvuk3("cvak", v.global_position)
	if v.led_stav == 1 and umi_hlasit(v):
		hlas("l_9")
	zprava(["Tabule: " + (v.cislo() + "  " + v.smer()).strip_edges(), "MANIPULAČNÍ JÍZDA, NENASTUPUJTE. Nikdo ti nenastoupí.", "Tabule jsou vypnuté. Nikdo ti nenastoupí."][v.led_stav], 4.0)
	uloz()

func _u_vozu():
	# muj vuz, u ktereho stojim (na zamykani)
	var bd = 3.4
	var r = null
	for t in vozy:
		var v = vozy[t]
		if stani_pro(v) and not v.zamceno:
			continue
		var o = v.global_transform.affine_inverse() * hrac.global_position
		var h = Vector2(maxf(0.0, absf(o.x) - 1.2), maxf(0.0, absf(o.z) - (2.1 if t == "auto" else 5.3))).length()
		if h < bd and (o.y < 0.45 and h > 0.05 or v.zamceno):
			bd = h
			r = v
	return r if bd < 2.4 else null

func zamkni():
	var v = _u_vozu()
	if v == null:
		return
	v.zamceno = not v.zamceno
	if v.zamceno:
		for n in v.panty:
			if n.begins_with("Dvere") and v.panty[n]["cil"] > 0.5:
				v.prepni(n, false)
		v.cestujici = 0
		v.posad()
	zvuk3("cvak", v.global_position)
	var sv = v.svetla
	for i in range(4 if v.zamceno else 2):
		v.svetla = not v.svetla
		await get_tree().create_timer(0.14).timeout
		if not is_instance_valid(v):
			return
	v.svetla = sv
	zprava("%s: zamčeno" % v.T["jm"] if v.zamceno else "%s: odemčeno" % v.T["jm"])
	uloz()

func led_puvodni():
	v_aute.led_stav = 0
	v_aute.led["vlastni"] = false
	v_aute._popis_linky()
	hud.led_zavri()
	uloz()

func led_barva():
	v_aute.led["barva"] = (v_aute.led["barva"] + 1) % v_aute.LED_BARVY.size()
	hud.led_popis(v_aute)

func led_efekt():
	v_aute.led["efekt"] = (v_aute.led["efekt"] + 1) % v_aute.LED_EFEKTY.size()
	hud.led_popis(v_aute)

func led_hlas():
	v_aute.led["hlas"] = not v_aute.led["hlas"]
	hud.led_popis(v_aute)

func led_rekni():
	hlas_text(hud.led_pole[1].text + ". " + hud.led_pole[2].text)

func navic():
	# treti tlacitko: linka u trolejbusu, stresni okno u Lux 2.0
	if v_aute.panty.has("Stresni_okno"):
		v_aute.prepni("Stresni_okno")
	elif not v_aute.tabule.is_empty():
		zprava(v_aute.dalsi_linka())
		rekni_linku()
		zvuk3("cvak", v_aute.global_position)

func dvere_bus():
	if v_aute.druh == "auto":
		if v_aute.panty.has("Okno_PL"):
			v_aute.prepni("Okno_PL")
		return
	# predni dvere: nastup a pipani listku; zadni maji vlastni tlacitko (vystup)
	_dvere(["Dvere_1A"])

func dvere_zadni():
	_dvere(["Dvere_2A", "Dvere_3A", "Dvere_4A", "Dvere_5A"])

func dvere_jdou(L):
	# je neco z techto dveri otevrene (nebo zaseknute v pulce)?
	return v_aute != null and L.any(func(n): return v_aute.dvere_volno(n))

func _dvere(L):
	var o = not dvere_jdou(L)
	if not o:
		hlas("dvere", 3)
	for n in L:
		if v_aute.panty.has(n) and v_aute.dily[v_aute.dil_uzlu(v_aute.panty[n]["u"])]["je"]:
			v_aute.prepni(n, o)
			# stara T89: otevirani se obcas zasekne, zavrit jdou ale vzdycky a podruhe uz se povede i otevrit
			if o and v_aute.porucha_typ() and dv_zas != n and randf() < 0.2:
				dv_zas = n
				v_aute.zasekni(n)
				zprava("Dveře se zasekly! Zavři je a zkus to ještě jednou.")
			elif o and dv_zas == n:
				dv_zas = ""

var dv_zas = ""              # dvere, ktere se zasekly naposledy (dvakrat po sobe se to nestane)

# ------------------------------------------------------------ MENU
func menu():
	hud.pust_vse()
	hud.ukaz("menu", true)
	hud.menu_strana("uvod")
	get_tree().paused = false
	uloz()

func hrat():
	hud.pust_vse()
	hud.ukaz("menu", false)

func kvalita():
	# JEDNODUCHA -> USPORNA -> STREDNI -> PLNA
	if easy:
		easy = false
	elif kval == 2:
		easy = true
		kval = 0
	else:
		kval += 1
	kval_sam = false
	_kvalita()
	uloz()

const DROBNE = 45.0          # po kolika metrech na metr velikosti veci mizi
const LEHCE = 0.6            # o kolik bliz mizi drobnosti pri jednoduche grafice

func _ulehci(n):
	# drobne veci mizi driv a lampy sviti jen zblizka; puvodni hodnoty zustanou v meta
	if n is GeometryInstance3D:
		if easy and not n.has_meta("dal0"):
			var d = n.visibility_range_end * LEHCE
			if n is MeshInstance3D and n.mesh != null:       # cim mensi vec, tim driv zmizi (dily vozu, kliky, kose...)
				var u = n.mesh.get_aabb().size * n.global_basis.get_scale() if n.is_inside_tree() else n.mesh.get_aabb().size
				var v = maxf(12.0, maxf(u.x, maxf(u.y, u.z)) * DROBNE)
				if v < 230.0:
					d = minf(d, v) if d > 0.0 else v
			if d > 0.0:
				n.set_meta("dal0", n.visibility_range_end)
				n.visibility_range_end = d
		elif not easy and n.has_meta("dal0"):
			n.visibility_range_end = n.get_meta("dal0")
			n.remove_meta("dal0")
	elif n is OmniLight3D or n is SpotLight3D:
		n.distance_fade_enabled = easy
		n.distance_fade_begin = 22.0
		n.distance_fade_length = 10.0

func _ulehci_novy(n):
	if easy and (n is GeometryInstance3D or n is Light3D):
		(func(): if is_instance_valid(n): _ulehci(n)).call_deferred()

func _process(delta):
	_hlidej_vykon(delta)

func sila_telefonu(ram, jader, cip):
	# 0 slaby (JEDNODUCHA), 1 slabsi (USPORNA), 2 dost silny; ram v GB, 0 = nevim
	var c = cip.to_lower()
	var R = RegEx.new()
	R.compile("adreno.*?(\\d{3})")
	var a = R.search(c)
	var ad = int(a.get_string(1)) if a != null else 999
	R.compile("mali-g(\\d+)")
	a = R.search(c)
	var ma = int(a.get_string(1)) if a != null else 999
	if ram > 0.0 and ram < 3.3 or jader <= 4 or ad < 612 or c.contains("mali-t") or c.contains("mali-4") or ma in [31, 51, 52] or ma == 57 and ram < 5.0 or c.contains("powervr") and (c.contains("ge8") or c.contains("sgx") or c.contains("g6")):
		return 0
	if ram > 0.0 and ram < 5.0 or ad < 620 or ma in [57, 71, 72]:
		return 1
	return 2

func _poznej_telefon():
	# hned pri startu, dokud si hrac grafiku nevybere sam
	if not kval_sam or easy or not OS.has_feature("mobile"):
		return
	var ram = float(OS.get_memory_info().get("physical", -1)) / 1073741824.0
	if ram <= 0.0:
		var f = FileAccess.open("/proc/meminfo", FileAccess.READ)
		if f != null:
			ram = float(f.get_line().to_int()) / 1048576.0
	var n = sila_telefonu(maxf(0.0, ram), OS.get_processor_count(), RenderingServer.get_video_adapter_name())
	easy = n == 0
	kval = mini(kval, n)

func _hlidej_vykon(delta):
	# kdyz telefon nestiha a hrac si grafiku nevybral, hra ji sama o stupen snizi
	if stavi or not OS.has_feature("mobile") or not easy and not kval_sam or easy and lehci >= 2:
		return
	fps_t += delta
	if fps_t < 0.0:
		return
	fps_n += 1
	if fps_t > 6.0:
		var f = fps_n / fps_t
		fps_t = -5.0
		fps_n = 0
		if easy:                   # i nejlehci grafika nestiha: jeste ubrat ostrost a dohled
			if f < 26.0:
				lehci += 1
				_dohled()
		elif f < 24.0:
			if kval > 0 and f > 15.0:
				kval -= 1
			else:                  # hodne pomale: rovnou nejlehci
				kval = 0
				easy = true
			_kvalita()
			zprava("Hra běžela pomalu, zapnul jsem lehčí grafiku. Změníš ji v MENU, NASTAVENÍ.")

var lehci = 0                # o kolik stupnu hra sama jeste ubrala v JEDNODUCHE grafice
func _dohled():
	var d = [240.0, 190.0, 150.0][lehci] if easy else 420.0
	get_viewport().scaling_3d_scale = [0.5, 0.42, 0.36][lehci] if easy else [0.6, 0.8, 1.0][kval]
	hrac.kam.far = d
	kam3.far = d + 20.0 if easy else 700.0
	prostredi.fog_depth_begin = d * 0.4
	prostredi.fog_depth_end = d - 5.0

func _kvalita():
	hud.text("kvalita", "GRAFIKA: JEDNODUCHÁ" if easy else "GRAFIKA: " + ["ÚSPORNÁ", "STŘEDNÍ", "PLNÁ"][kval])
	get_viewport().mesh_lod_threshold = 5.0 if easy else 1.0
	# bliz konci svet a dal je mlha, takze neni videt, jak veci mizi
	prostredi.fog_mode = Environment.FOG_MODE_DEPTH if easy else Environment.FOG_MODE_EXPONENTIAL
	prostredi.fog_density = 1.0 if easy else 0.0012
	_dohled()
	prostredi.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED if easy else Environment.REFLECTION_SOURCE_BG
	Engine.max_fps = 30 if easy else 0
	Engine.max_physics_steps_per_frame = 4 if easy else 8
	for n in find_children("*", "GeometryInstance3D", true, false) + find_children("*", "Light3D", true, false):
		_ulehci(n)
	if not get_tree().node_added.is_connected(_ulehci_novy):
		get_tree().node_added.connect(_ulehci_novy)
	slunce.shadow_enabled = kval > 0
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 4096][kval], true)
	get_viewport().msaa_3d = Viewport.MSAA_2X if kval == 2 else Viewport.MSAA_DISABLED

func denni():
	noc = (noc + 1) % 4
	_doba()
	uloz()

func _doba():
	hud.text("denni", "DOBA: " + ["DEN", "VEČER", "NOC", "ČAS BĚŽÍ"][noc])
	vlaky.nebe_t = 0.0
	if noc == 3:
		vlaky.osvetleni(0.0)
		return
	vlaky._svetla_noc()
	nasvit(DOBY[noc])
	slunce.rotation = Vector3(-0.85 if noc != 1 else -0.35, 0.6, 0)

const DOBY = [[Color(0.24, 0.45, 0.78), Color(0.72, 0.82, 0.9), 1.15, Color(1, 0.96, 0.88), Color(0.72, 0.78, 0.88), 0.6], [Color(0.2, 0.26, 0.48), Color(0.95, 0.66, 0.42), 0.75, Color(1, 0.72, 0.45), Color(0.6, 0.56, 0.66), 0.5], [Color(0.02, 0.03, 0.08), Color(0.07, 0.09, 0.16), 0.1, Color(0.6, 0.7, 1.0), Color(0.4, 0.46, 0.64), 0.6]]

func nasvit(D0):
	var D = D0.duplicate()
	if sez != null and sez.mrak > 0.0:       # zatazena obloha
		var se = Color(0.62, 0.66, 0.71) * clampf(D[2] + 0.1, 0.12, 1.0)
		D[0] = D[0].lerp(se.darkened(0.12), sez.mrak)
		D[1] = D[1].lerp(se, sez.mrak)
		D[2] = D[2] * (1.0 - 0.6 * sez.mrak)
	var sm = prostredi.sky.sky_material
	sm.sky_top_color = D[0]
	sm.sky_horizon_color = D[1]
	sm.ground_horizon_color = D[1]
	sm.ground_bottom_color = D[1].darkened(0.3)
	slunce.light_energy = D[2]
	slunce.light_color = D[3]
	prostredi.ambient_light_color = D[4]
	prostredi.ambient_light_energy = D[5]
	prostredi.fog_light_color = D[1]
	prostredi.fog_sky_affect = 0.0

# ------------------------------------------------------------ SMYCKA
func _os(a, b, k1, k2):
	return 1.0 if hud.drzi(a) or Input.is_physical_key_pressed(k1) or Input.is_physical_key_pressed(k2) else (0.0 if b == "" else 0.0)

func _physics_process(delta):
	var led_ed = hud.skup["led"].visible or hud.skup["hlaseni"].visible or hud.skup["trasa"].visible or hud.skup["garaz"].visible or hud.skup["seznam"].visible or hud.skup["mapa"].visible or hud.skup["pdf"].visible or hud.skup["rek"].visible
	var m = hud.skup["menu"].visible or led_ed
	_hlaseni(delta)
	hud.ukaz("chuze", not m and v_aute == null)
	hud.ukaz("jizda", not m and v_aute != null)
	hud.ukaz("spol", not m)
	var dl = null if m else vuz_v_dilne()
	hud.ukaz("dilna", dl != null)
	if dl != null:
		hud.videt("pohon", dl.druh == "trolejbus")
		if dl.druh == "trolejbus":
			hud.text("pohon", "POHON: " + ("PARCIÁLNÍ (TROLEJ + BATERIE)" if dl.T.has("parcial") else "TROLEJ + BATERIE" if dl.bat_pohon else "JEN TROLEJ (PŮVODNÍ)"))
	_haseni(delta)
	vlaky.krok(delta, m)
	tel.krok(delta)
	sef.krok(delta)
	if not vlaky.spoje.is_empty() and not stavi:
		uzav.krok(delta)
		sez.krok(delta)
	mesto.krok(delta, m)
	hud.minimapa.visible = not m and dl == null
	_zachran_vozy()
	var pv = prevraceny_vuz() != null
	if v_aute != null and v_aute.prevraceny:      # kdyz se nikdo nerozhodne, vuz se po chvili postavi sam
		lezim += delta
		if lezim > 7.0:
			otoc_na_kola()
	else:
		lezim = 0.0
	hud.videt("otoc_ch", pv)
	hud.videt("otoc_j", pv)
	otres = maxf(0.0, otres - delta * 2.2)
	ukl_t += delta
	if ukl_t > 20.0:
		ukl_t = 0.0
		uloz()
	var poh = hud.pohled * 0.0045
	hud.pohled = Vector2.ZERO
	if v_aute == null:
		hrac.yaw -= poh.x
		hrac.pit = clampf(hrac.pit - poh.y, -1.4, 1.4)
		var p = hud.joy
		if not m:
			var k = func(a, b): return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0
			p += Vector2(k.call(KEY_D, KEY_D) - k.call(KEY_A, KEY_A), k.call(KEY_S, KEY_DOWN) - k.call(KEY_W, KEY_UP))
			hrac.yaw += (k.call(KEY_LEFT, KEY_LEFT) - k.call(KEY_RIGHT, KEY_RIGHT)) * delta * 2.0
		hud.videt("skok", vlaky.jedu == null)
		if vlaky.jedu != null:
			hud.napis2.text = ""
			if not m:
				vlaky.chuze_vlakem(p.limit_length(1.0), delta, hud.drzi("beh") or Input.is_physical_key_pressed(KEY_SHIFT))
			vlaky.sedim()
			for nm in ["akce", "demont", "ridit"]:
				hud.videt(nm, false)
			_zastavky(delta)
			_padla(delta)
			return
		if not m:
			vlaky.nastup_chuzi(p.limit_length(1.0))
		hrac.krok(delta, p.limit_length(1.0) if not m else Vector2.ZERO, hud.drzi("beh") or Input.is_physical_key_pressed(KEY_SHIFT))
		if not m:
			_mireni(delta)
	else:
		_jizda(delta, poh, m)
	_zastavky(delta)
	_padla(delta)

func skoc():
	if v_aute == null and vlaky.jedu == null:
		hrac.skoc()

func _mireni(delta):
	var od = hrac.kam.global_position
	var sm = -hrac.kam.global_basis.z
	cil = null
	cil_v = null
	var bd = 3.4
	for v in mesto.vsechny_cile():
		var stred = v.global_position
		if od.distance_to(stred) > 17.0:
			continue
		var c = v.zamer(od, sm, bd)
		if c != null:
			if v.porucha and not v.vrak and c["nm"] == "Kapota" and v.panty["Kapota"]["stav"] > 0.6 and v.dily["motor"]["je"]:
				c = {"druh": "dil", "id": "motor", "nm": "", "d": c["d"]}     # zvednuty kryt nesmi zaclanet motor
			cil = c
			cil_v = v
			bd = c["d"]
	var kv = vypinac - od
	if kv.length() < 3.0 and kv.normalized().dot(sm) > 0.85:
		cil = {"druh": "vypinac", "id": "", "nm": "", "d": 1.0}
	for m in vozy:                       # lano sberacu vzadu na T89
		var v = vozy[m]
		if v.T.has("krehky"):
			var l = v.lano_misto() - od
			if l.length() < 2.8 and l.normalized().dot(sm) > 0.94:
				cil = {"druh": "lano", "id": "", "nm": "", "d": l.length()}
				cil_v = v
	var n = ""
	var a = ""
	var dem = false
	if cil != null and cil["druh"] == "vypinac":
		n = "Měnírna 600 V: proud je " + ("zapnutý" if proud else "vypnutý")
		a = "VYPNOUT PROUD" if proud else "ZAPNOUT PROUD"
	elif cil != null and cil["druh"] == "lano":
		n = "Lano sběračů"
		a = "ZVEDNOUT\nSBĚRAČE" if cil_v.sber_dole else "STÁHNOUT\nSBĚRAČE"
	elif cil != null:
		var id = cil["id"]
		if id != "":
			var d = cil_v.dily[id]
			n = d["jm"]
			var dil = stani_pro(cil_v)
			if cil_v.vrak:
				n = d["jm"] + "   stav %d %%" % int(cil_v.stav_dilu(id) * 100)
				if cil["druh"] == "dil":
					a = "VZÍT DÍL"
				dem = cil["druh"] == "pant"
			elif not d["je"]:
				a = "NAMONTOVAT"
				dem = _na_podlaze(cil_v, id)
			else:
				var s = cil_v.stav_dilu(id)
				n += "   stav %d %%   utaženo %d %%" % [int(s * 100), int(d["dotah"] * 100)]
				dem = dil
				var mp = cil_v.porucha and id == "motor"      # motor T89 se da spravit i na silnici
				dil = dil or mp
				if d["dotah"] < 1.0 or s < 1.0:
					if dil and cil["druh"] == "dil":
						a = "PODRŽ: UTÁHNOUT" if s >= 1.0 else "PODRŽ: OPRAVIT"
						if hud.drzi("akce") or Input.is_physical_key_pressed(KEY_E):
							utah_t -= delta
							if utah_t <= 0.0:
								utah_t = 0.32
								zvuk3("utah", od, -12.0)
							if cil_v.dotahni(id, delta * (0.22 if mp else 0.9)):
								if mp:
									cil_v.opraven_t = cil_v.t
								zprava("Motor je opravený! " + ("Teď vzadu lanem zvedni sběrače." if cil_v.sber_dole else "Nastartuj ho.") if mp else d["jm"] + " je pevně utaženo", 5.0 if mp else 3.5)
								uloz()
		if cil["druh"] == "pant":
			var p = cil_v.panty[cil["nm"]]
			a = ("ZAVŘÍT " if p["cil"] > 0.05 else "OTEVŘÍT ") + p["jm"]
			if id == "":
				n = p["jm"].substr(0, 1).to_upper() + p["jm"].substr(1)
			elif cil_v.vrak:
				pass
			elif cil_v.dily[id]["dotah"] < 1.0 and stani_pro(cil_v):
				# otevirany dil se dotahuje rovnou otevrenim (panty)
				cil_v.dotahni(id, delta * 0.5)
	hud.napis.text = n
	hud.videt("akce", a != "")
	hud.text("akce", a)
	hud.videt("demont", dem)
	hud.text("demont", "VZÍT DÍL" if cil_v != null and cil_v.vrak else ("DO SKLADU" if cil != null and cil["id"] != "" and _na_podlaze(cil_v, cil["id"]) else "DEMONTOVAT"))
	var bv = _blizko_volantu()
	hud.videt("ridit", bv != null or _kopie_u_me() >= 0)
	var uv = _u_vozu()
	hud.videt("zamek", uv != null)
	if uv != null:
		hud.text("zamek", "ODEMKNOUT" if uv.zamceno else "ZAMKNOUT")
	hud.videt("batoh", not stare.batoh.is_empty())
	hud.zam.modulate = Color(0.5, 1, 0.5) if a != "" else Color(1, 1, 1, 0.7)
	var dl = vuz_v_dilne()
	hud.napis2.text = "" if dl == null else "%s   smontováno %d %%" % [dl.T["jm"], int(round(dl.hotovost() * 100))]

func _jizda(delta, poh, m):
	var v = v_aute
	v.plyn = move_toward(v.plyn, 0.0 if m else _os("nahoru", "", KEY_UP, KEY_W), delta * 3.5)
	v.brzdi = move_toward(v.brzdi, 0.0 if m else _os("dolu", "", KEY_DOWN, KEY_S), delta * 5.0)
	var s = 0.0 if m else _os("vpravo", "", KEY_RIGHT, KEY_D) - _os("vlevo", "", KEY_LEFT, KEY_A)
	v.volant = move_toward(v.volant, s, delta * (2.2 if s != 0.0 else 3.2))
	kyaw = clampf(kyaw - poh.x, -2.6, 2.6) if pohled == 1 else kyaw - poh.x
	kpit = clampf(kpit - poh.y, -0.9, 0.9)
	if hud.drzi("klakson") or Input.is_physical_key_pressed(KEY_H):
		if not klax.playing:
			klax.play()
	elif klax.playing:
		klax.stop()
	var o = Vector3(randf() - 0.5, randf() - 0.5, 0) * otres * 0.2
	kam3.current = true
	if pohled == 1:
		kam3.near = 0.05
		var g = v.global_transform
		kam3.global_transform = Transform3D(g.basis * Basis(Vector3.UP, kyaw) * Basis(Vector3.RIGHT, kpit - 0.12), g * (v.MDL * v.T["oci"]) + o)
	else:
		kam3.near = 0.1
		var y = v.global_rotation.y + kyaw
		if v.rychlost() < -1.0:
			pass
		var K = v.T["kam"]
		var c = v.global_position + Vector3(0, 1.2 if v.druh == "auto" else 1.9, 0)
		var p = c + Vector3(sin(y) * K[0], K[1] - 1.0 - kpit * 4.0, cos(y) * K[0])
		var q = PhysicsRayQueryParameters3D.create(c, p, 1)
		var h = get_world_3d().direct_space_state.intersect_ray(q)
		if not h.is_empty():
			p = h["position"].lerp(c, 0.06)
		p.y = maxf(p.y, 0.4)
		kam3.global_position = kam3.global_position.lerp(p, minf(1.0, delta * 9.0)) if kam3.global_position.distance_to(p) < 25.0 else p
		kam3.look_at(c + Vector3(0, 0.2, 0) + o)
	var r = "%d km/h" % int(absf(v.rychlost()) * 3.6)
	if v.druh == "trolejbus":
		r += "   " + ("TROLEJ 600 V" if v.na_troleji else ("NABÍJÍ SE" if v.bat_pohon and u_nabijecky(v) else ("NOUZOVÁ BATERIE" if v.nouze > 0.0 and not v.bat_pohon else "NA BATERII" if v.ma_proud() else ("SBĚRAČE DOLE" if v.sber_dole else "BEZ PROUDU"))))
		if v.porucha:
			r += "   PORUCHA MOTORU"
		if v.bat_pohon:
			r += "   baterie %d %%" % int(v.aku)
		if v.sber_dole:              # po poruse uz hrac vi, co se stalo
			byl_drat = v.tyce_nahore
		if v.tyce_nahore != byl_drat:
			byl_drat = v.tyce_nahore
			zvuk3("cvak", v.global_position + Vector3(0, 3, 0))
			zprava(("Sběrače se zvedly na trolej" + (", baterie se nabíjí" if v.bat_pohon else "")) if byl_drat else ("Sběrače se složily" + (", jedeš na baterii" if v.bat_pohon else ". Bez troleje nejedeš, vrať se pod dráty!")))
		if v.bat_pohon and v.bezi and not v.na_troleji and v.aku < 15.0 and v.aku > 0.0 and bezproudu_t <= 0.0:
			bezproudu_t = 20.0
			zprava("Baterie dochází! Vrať se pod trolej nebo k nabíječce: Jižní točna nebo odpočívadlo u benzinky.", 5.0)
		bezproudu_t -= delta
		if v.bezi and not v.ma_proud() and v.plyn > 0.5 and bezproudu_t <= 0.0:
			bezproudu_t = 6.0
			hlas("proud")
			if v.sber_dole:
				zprava("Sběrače jsou dole. Vystup a vzadu je lanem zvedni na trolej.", 5.0)
			else:
				zprava("Bez elektřiny trolejbus nejede. Vrať se pod trolej, nebo ho v hale 3 vybav baterií.")
	else:
		r += "   %s %d   nádrž %d %%   motor %d °C" % ["zpátečka" if v.zpet else "převod", v.stupen, int(v.palivo), int(v.teplota)]
	hud.rychl.text = r
	hud.text("start", "VYPNOUT" if v.bezi else "START")
	hud.videt("dvere", v.druh != "auto" or v.panty.has("Okno_PL"))
	hud.text("dvere", ("ZAVŘÍT" if dvere_jdou(["Dvere_1A"]) else "OTEVŘÍT") + "\nPŘEDNÍ" if v.druh != "auto" else "OKNA")
	hud.videt("zadni", v.druh != "auto")
	hud.text("zadni", ("ZAVŘÍT" if dvere_jdou(["Dvere_2A", "Dvere_3A", "Dvere_4A", "Dvere_5A"]) else "OTEVŘÍT") + "\nZADNÍ" + (" !" if v.znam > 0 and absf(v.rychlost()) < 0.5 else ""))
	hud.tl["zadni"]["u"].self_modulate = Color(3, 0.7, 0.5) if v.znam > 0 and fmod(vlaky.cas_r, 0.8) < 0.5 else Color.WHITE
	hud.videt("vyzvi", v.cerni > 0)
	hud.stop.visible = v.znam > 0
	hud.videt("navic", v.panty.has("Stresni_okno") or not v.tabule.is_empty())
	hud.videt("led_ed", not v.tabule.is_empty())
	hud.text("led_ed", "UPRAVIT LED" if v.T.has("hlasi") else "UPRAVIT CEDULE")
	hud.videt("hlasit", v.druh != "auto")
	hud.text("navic", "STŘEŠNÍ OKNO" if v.druh == "auto" else "LINKA")
	hud.tl["rucka"]["u"].self_modulate = Color(3, 1, 0.8) if v.rucka else Color.WHITE
	hud.tl["svetla"]["u"].self_modulate = Color(2.6, 2.4, 1) if v.svetla else Color.WHITE
	hud.napis.text = ""
	hud.napis2.text = v.T["jm"] + ("" if v.druh == "auto" else "\nCestující: %d   přepraveno: %d%s" % [v.cestujici, preveze, "   ● STOP NA ZNAMENÍ" if v.znam > 0 else ""])

func _na_znameni():
	if v_aute != null and v_aute.vyst_z != null and v_aute.global_position.distance_to(v_aute.vyst_z["p"]) > 60.0:
		v_aute.vyst_z = null
	# pred zastavkou nekdo zmackne tlacitko; kdyz nikdo a nikdo neceka, da se projet
	var v = v_aute
	if v == null or v.druh == "auto":
		return
	if v.znam > 0:
		var d = v.global_position.distance_to(v.znam_z["p"])
		if d > 60.0 and (v.znam_z["p"] - v.global_position).dot(v.global_basis.z) > 0.0 and v.znam_z.get("blizko", false):
			zprava("Přejel jsi zastávku %s, cestující chtěli vystoupit!" % v.znam_z["jm"], 4.0)
			v.znam = 0
		elif d < 40.0:
			v.znam_z["blizko"] = true
		return
	if v.cestujici == 0 or v.mimo() or absf(v.rychlost()) < 2.0:
		return
	var jm = mesto.l_cil if mesto.l_cil != "" else pristi_zastavka(v)
	for z in zastavky:
		if z["jm"] != jm or v.znam_z == z or not dvojce(z, v.global_position):
			continue
		var d = v.global_position.distance_to(z["p"])
		if d < 130.0 and d > 30.0:
			v.znam_z = z
			z["blizko"] = false
			for i in range(v.cestujici):
				if randf() < 0.35:
					v.znam += 1
			if v.znam > 0:
				zvuk3("zvonek_z", v.global_position + Vector3(0, 2, 0))
				zprava("CINK! Cestující zmáčkl tlačítko: %s, zastav." % jm, 4.0)
			return

func _pipni(v):
	# nastup prednimi dvermi: kazdy si pipne listek, obcas nekdo ne
	v.posad()
	if randf() < 0.13:
		v.cerni += 1
		zprava("Tenhle si lístek NEPÍPL! Ťukni na VYZVAT K PÍPNUTÍ.", 5.0)
		return
	v.pipli += 1
	zvuk3("pip", v.global_transform * (v.MDL * (v.T["oci"] + Vector3(0.2, -0.4, 1.0))), -4.0)

func vyzvi():
	var v = v_aute
	if v == null or v.cerni <= 0:
		return
	hlas("listek")
	var n = v.cerni
	v.cerni = 0
	for i in range(n):
		get_tree().create_timer(2.6 + i * 0.6).timeout.connect(func():
			if is_instance_valid(v):
				v.pipli += 1
				zvuk3("pip", v.global_position + Vector3(0, 1.5, 0), -4.0))
	zprava("Prosím, označte si jízdenku.")

func _vystup(z, delta):
	# kdo zmackl STOP, chce ven zadnimi dvermi; kdyz jsou zavrene, rekne si o ne
	var v = v_aute
	if v.vyst_z != z:
		v.vyst_z = z
		var L = v.zastavky_linky()
		if v.znam_z != z:
			v.znam = 0
			for i in range(v.cestujici):
				v.znam += 1 if randf() < 0.35 else 0
		if L.size() > 1 and (L[-1] == z["jm"] or L[0] == z["jm"]):      # konecna: ven jdou vsichni
			v.znam = v.cestujici
		v.znam_z = z
		z["blizko"] = true
		v.prosba_t = 0.8
	if v.znam <= 0:
		return
	if not ["d2", "d3", "d4", "d5"].any(func(d): return v.otevreno(d)):
		v.prosba_t -= delta
		if v.prosba_t <= 0.0:
			v.prosba_t = 7.0
			hlas("zadni")
			zprava("„Zadní dveře, prosím!“  Chce vystoupit: %d" % v.znam, 5.0)
		return
	var ven = mini(v.znam, v.cestujici)
	var c0 = mini(v.cerni, ven)           # kdo nepipl a vystoupil, nezaplatil
	v.cerni -= c0
	v.znam = 0
	v.cestujici -= ven
	v.posad()
	preveze += ven
	var nb = 2 if v.cislo() == "NB" and vlaky.nb_jede() else 1      # nahradni doprava je placena dvojnasobne
	mesto.plat((ven - c0) * 60 * nb)
	zprava("%s: vystoupilo %d. Tržba %d Kč%s" % [z["jm"], ven, (ven - c0) * 60 * nb, ", %d bez lístku!" % c0 if c0 > 0 else ""])
	var u = v.dvere_misto()
	for i in range(mini(ven, 5)):
		var c = load("res://models/clovek_%d.glb" % (i % 3)).instantiate()
		add_child(c)
		c.global_position = u + Vector3(0, 0.05, 0)
		var kam = z["p"] + Basis(Vector3.UP, i * 1.3) * Vector3(2.5, 0, 0)
		kam.y = mesto.zem(kam.x, kam.z)
		_projdi(c, kam, func(): get_tree().create_timer(4.0).timeout.connect(c.queue_free))

func _projdi(c, kam, konec):
	# clovek dojde pesky (nastup, vystup)
	var od = c.global_position
	var d = Vector2(kam.x - od.x, kam.z - od.z)
	c.rotation.y = atan2(-d.y, d.x)
	var tw = create_tween()
	tw.tween_method(func(t):
		if is_instance_valid(c):
			c.global_position = od.lerp(kam, t) + Vector3(0, absf(sin(t * d.length() * 4.0)) * 0.05, 0), 0.0, 1.0, maxf(0.4, d.length() / 2.6))
	tw.tween_callback(konec)

func _zastavky(delta):
	_na_znameni()
	for z in zastavky:
		if z.get("zavr", false):
			continue
		if z["ceka"] < 3:
			z["t"] += delta
			if z["t"] > 40.0:
				z["ceka"] = 3
				for l in z["lide"]:
					l.visible = true
		if v_aute == null or v_aute.druh == "auto" or absf(v_aute.rychlost()) > 0.4 or v_aute.mimo() or v_aute.global_position.distance_to(z["p"]) > 13.0 or not dvojce(z, v_aute.global_position):
			continue
		_vystup(z, delta)
		if v_aute.otevreno("d1") and z["ceka"] == 3:
			var v = v_aute
			var u = v.panty["Dvere_1A"]["u"].global_position if v.panty.has("Dvere_1A") else v.dvere_misto()
			u.y = mesto.zem(u.x, u.z)
			var kol = 5 if sez.ted == 1 else 3       # v lete jezdi vic lidi
			zprava("Zastávka %s: nastupují %d, koukej, jestli si pípnou lístek" % [z["jm"], kol])
			var cely = 34 if vozidlo_kloub(v.typ) else 16
			for i in range(clampi(cely - v.cestujici, 0, kol)):      # i ten posledni, co vuz zaplni
				get_tree().create_timer(1.6 + i * 0.9).timeout.connect(func(): if is_instance_valid(v): _pipni(v))
			v.cestujici = mini(v.cestujici + kol, cely)
			z["ceka"] = 0
			z["t"] = 0.0
			vyp.zastavka()
			for l in z["lide"]:
				var puv = l.transform
				_projdi(l, u, func():
					l.visible = false
					l.transform = puv)

# ------------------------------------------------------------ ULOZENI
# tri ulozene hry: kazda ma svuj soubor a k nemu kopii ze zacatku dne
const POZICE = "user://pozice.txt"
var pozice = 1
var den_ul = -1              # pro ktery den uz je schovany zacatek
var konec = false            # hra se prave vymenuje za jinou, uz se nesmi ukladat

func soubor(k = 0, rano = false):
	k = pozice if k == 0 else k
	return (ULOZ if k == 1 else "user://save_%d.json" % k).replace(".json", "_rano.json" if rano else ".json")

func _zapis(kam, s):
	# nejdriv vedle a pak prejmenovat: kdyz se telefon vypne uprostred, stara hra zustane cela
	var f = FileAccess.open(kam + ".tmp", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(s)
	var ok = f.get_error() == OK
	f.close()
	return ok and DirAccess.rename_absolute(kam + ".tmp", kam) == OK

func precti(k = 0, rano = false):
	if not FileAccess.file_exists(soubor(k, rano)):
		return null
	var J = JSON.new()
	return J.data if J.parse(FileAccess.get_file_as_string(soubor(k, rano))) == OK and J.data is Dictionary else null

func _ulozena():
	# rozbity soubor nahradi zacatek dne
	var s = precti()
	return s if s != null else precti(0, true)

func novy_den():
	# hlida stavby.krok: s novym dnem se hra ulozi a schova se jeji zacatek dne
	if den_ul == vlaky.den or konec:
		return
	var poprve = den_ul < 0
	den_ul = vlaky.den
	if poprve:
		var r = precti(0, true)
		if r != null and int(r.get("vlaky", {}).get("den", -1)) == int(vlaky.den):
			return
	uloz()
	if FileAccess.file_exists(soubor()):
		_zapis(soubor(0, true), FileAccess.get_file_as_string(soubor()))

func uloz_rucne():
	uloz()
	zprava("Hra %d uložena: den %d, %s" % [pozice, vlaky.den, vlaky.cas_text()] if precti() != null else "Uložení se nepovedlo. Není plná paměť telefonu?")
	hud.hry_popis()

func hra_nacti(k):
	# prepnout na jinou ulozenou hru, prazdna pozice = nova hra
	if k == pozice:
		return
	uloz()
	if not FileAccess.file_exists(soubor(k)):
		_prazdna(k)
	_zapis(POZICE, str(k))
	_znovu()

func hra_rano(k):
	# zpet na zacatek dne
	if precti(k, true) == null:
		return
	_zapis(soubor(k), FileAccess.get_file_as_string(soubor(k, true)))
	if k == pozice:
		_znovu()
	else:
		hud.hry_popis()

func hra_reset(k):
	_smaz_ted(k)
	for r in [false, true]:
		if FileAccess.file_exists(soubor(k, r)):
			DirAccess.remove_absolute(soubor(k, r))
	if k == pozice:
		_prazdna(k)
		_znovu()
	else:
		hud.hry_popis()

# ------------------------------------------------------------ CESTA V CASE
# podivam se do jineho dne; moje hra zatim ceka v souboru _ted a po navratu je presne jako predtim
func _ted(k = 0, rano = false):
	return soubor(k).replace(".json", "_ted_rano.json" if rano else "_ted.json")

func _smaz_ted(k = 0):
	for r in [false, true]:
		if FileAccess.file_exists(_ted(k, r)):
			DirAccess.remove_absolute(_ted(k, r))

func cesta_na(n):
	n = clampi(n, 1, 999)
	if n == cesta:
		cesta_zpet()
		return
	if n == int(vlaky.den):
		return
	if cesta < 0:
		uloz()
		for r in [false, true]:
			if FileAccess.file_exists(soubor(0, r)):
				if not _zapis(_ted(0, r), FileAccess.get_file_as_string(soubor(0, r))):
					zprava("Nepovedlo se uložit hru, zůstáváš tady. Není plná paměť telefonu?", 5.0)
					_smaz_ted()
					return
	var J = JSON.new()
	if not FileAccess.file_exists(_ted()) or J.parse(FileAccess.get_file_as_string(_ted())) != OK or not J.data is Dictionary or not J.data.has("vlaky"):
		zprava("Cesta se nepovedla, zůstáváš tady.", 4.0)
		return
	var s = J.data
	s["cesta"] = cesta if cesta >= 0 else int(vlaky.den)
	s["prave"] = true
	s["vlaky"]["den"] = n
	s["vlaky"]["cas"] = 480.0
	var p = sml.vchod() if s.get("smlouvy", {}).get("mam", {}).has("byt") else kraj.DUM + Vector3(8, 0.2, 4)
	s["hrac"] = [p.x, p.y, p.z, 0.0]
	for t in s["vozy"]:                  # vozy cekaji v halach, na jejich miste muze byt staveniste
		if s["vozy"][t] is Dictionary:
			s["vozy"][t].erase("kde")
	if s.get("telefon") is Dictionary:
		s["telefon"]["hlidam"] = []
	if _zapis(soubor(), JSON.stringify(s)):
		_znovu()

func cesta_zpet():
	if cesta < 0 or not FileAccess.file_exists(_ted()):
		return
	for r in [false, true]:
		if FileAccess.file_exists(_ted(0, r)):
			if not _zapis(soubor(0, r), FileAccess.get_file_as_string(_ted(0, r))):
				zprava("Návrat se nepovedl. Není plná paměť telefonu?", 5.0)
				return
	_smaz_ted()
	_znovu()

func cesta_zustat():
	# tenhle den se stane mym a ze stare hry se sem uz nevracim
	if cesta < 0:
		return
	sml.posun(int(vlaky.den) - cesta)
	tel.posun_dny(int(vlaky.den))
	cesta = -1
	uloz()
	_smaz_ted()
	zprava("Zůstáváš v den %d." % vlaky.den, 4.0)

func _prazdna(k):
	# nova hra zacina od zacatku, jen grafika zustane, jak je nastavena
	_zapis(soubor(k), JSON.stringify({"kval": kval, "easy": easy, "kval_sam": kval_sam}))

var zk_stuj = false          # pro zkousky: soubory se pripravi, ale scena zustane
func _znovu():
	konec = true
	if zk_stuj:
		return
	Vozidlo.u_parku = false
	mesto.Sluc.L.clear()
	mesto.Sluc.P.clear()
	var t = get_tree()
	t.current_scene = self
	Pec.D = null
	t.change_scene_to_file("res://start.tscn")

func uloz():
	if konec or stavi or vozy.size() < 3:
		return
	for t in vozy:
		ulozene[vozy[t].typ] = vozy[t].uloz()
	var s = {"smlouvy": sml.uloz() if sml != null else {}, "cesta": cesta, "vyplata": vyp.uloz() if vyp != null else {}, "t89": kus.uloz() if kus != null else {}, "zav": zav.uloz() if zav != null else zav_s, "kval": kval, "easy": easy, "kval_sam": kval_sam, "nater": nater.od, "nater_uvod": nater.uvod, "noc": noc, "preveze": preveze, "volba": volba, "hlasky": hlasky, "trasa": trasa, "trasa_zap": trasa_zap, "mesto": mesto.uloz(), "vlaky": vlaky.uloz(), "vozy": ulozene, "telefon": tel.uloz(), "uzav": uzav.uloz(), "obdobi": sez.volba, "reklamy": rek.uloz(), "domek": true}
	if v_aute == null and vlaky.jedu == null and hrac != null:
		s["hrac"] = [hrac.global_position.x, hrac.global_position.y, hrac.global_position.z, hrac.yaw]
	priprav_hlas()
	_zapis(soubor(), JSON.stringify(s))

func _nacti_volbu():
	if FileAccess.file_exists(POZICE):
		pozice = clampi(int(FileAccess.get_file_as_string(POZICE)), 1, 3)
	var s = _ulozena()
	if s is Dictionary and s.has("vozy"):
		zav_s = s.get("zav", {}) if s.get("zav", {}) is Dictionary else {}
		var w = s.get("volba", {})
		for m in volba:
			if w is Dictionary and w.get(m, "") in NABIDKA[m]:
				volba[m] = w[m]
		if novy_start and not s.has("domek"):
			volba["auto"] = "lux2000"
			volba["trolejbus"] = "t30"
		return
	if novy_start:
		volba["auto"] = "lux2000"

func _nacti():
	for i in range(10):
		trasa.append({"n": "", "d": 0})
	var s = _ulozena()
	if s is Dictionary and s.has("kval"):
		kval = clampi(int(s.get("kval", 1)), 0, 2)
		easy = bool(s.get("easy", false))
		kval_sam = bool(s.get("kval_sam", kval == 1))
	if s is Dictionary and s.has("vozy"):
		kval = clampi(int(s.get("kval", 1)), 0, 2)
		easy = bool(s.get("easy", false))
		kval_sam = bool(s.get("kval_sam", kval == 1))
		noc = clampi(int(s.get("noc", 3)), 0, 3)
		sez.volba = clampi(int(s.get("obdobi", 0)), 0, 5)
		uzav.nacti(s.get("uzav"))
		rek.nacti(s.get("reklamy"))
		preveze = int(s.get("preveze", 0))
		var tr = s.get("trasa", [])
		if tr is Array:
			for i in range(mini(tr.size(), trasa.size())):
				if tr[i] is Dictionary:
					trasa[i] = {"n": str(tr[i].get("n", "")).substr(0, 40), "d": clampi(int(tr[i].get("d", 0)), 0, 2)}
		trasa_zap = bool(s.get("trasa_zap", false))
		mesto.nacti(s.get("mesto"))
		vlaky.nacti(s.get("vlaky"))
		nater.od = int(s.get("nater", -1))
		nater.uvod = bool(s.get("nater_uvod", false))
		zav_s = s.get("zav", {}) if s.get("zav", {}) is Dictionary else {}
		if zav != null:
			zav.nacti(zav_s)
		tel.nacti(s.get("telefon"))
		sml.nacti(s.get("smlouvy"))
		vyp.nacti(s.get("vyplata"))
		kus.nacti(s.get("t89"))
		cesta = int(s.get("cesta", -1))
		if cesta >= 0 and s.get("prave", false):
			call_deferred("zprava", "Jsi v den %d. Zpátky do dne %d tě vrátí Kalendář v telefonu." % [vlaky.den, cesta], 8.0)
		if not s.has("vlaky"):
			noc = 3
		var hs = s.get("hlasky", [])
		if hs is Array:
			for i in range(mini(hs.size(), hlasky.size())):
				if hs[i] is Dictionary:
					hlasky[i] = {"t": str(hs[i].get("t", "")).substr(0, 160), "kdy": clampi(int(hs[i].get("kdy", 0)), 0, 3)}
		for t in vozy:
			if s["vozy"].has(vozy[t].typ):
				vozy[t].nacti(s["vozy"][vozy[t].typ])
		ulozene = s["vozy"]
	elif vozy["auto"].typ == "auto":
		# prvni spusteni: Zeta 120 ceka na dokonceni, autobus a trolejbus jsou hotove
		for id in ["kapota", "kolo_pl", "kolo_zl", "motor", "chladic", "vyfuk", "dvere_pl", "naraz_p", "svetla_p", "kufr"]:
			vozy["auto"].dily[id]["je"] = false
	for t in vozy:
		var q = ulozene.get(vozy[t].typ, {})
		var evc = vozy[t].evc
		var zam = vozy[t].zamceno
		domu(t, false)
		if q is Dictionary and q.get("kde") is Array and q["kde"].size() == 3:      # nechal jsem ho na parkovisti
			var v = vozy[t]
			v.global_transform = Transform3D(Basis(Vector3.UP, float(q["kde"][2])), Vector3(float(q["kde"][0]), mesto.zem(float(q["kde"][0]), float(q["kde"][1])) + 0.08, float(q["kde"][1])))
			v.force_update_transform()
			v.freeze = false
			v.zamceno = zam
			if v.druh != "auto":
				v.cislo_vozu(evc)
	if novy_start and not (s is Dictionary and s.has("domek")):
		_k_domku()
	_kopie_vratit()
	var hp = s.get("hrac") if s is Dictionary else null
	if hp is Array and hp.size() == 4:
		var q = Vector3(float(hp[0]), float(hp[1]), float(hp[2]))
		if q.x > -1870.0 and q.x < 205.0 and q.z > -290.0 and q.z < 535.0 and not vozy.values().any(func(v): return v.global_position.distance_to(q) < 2.6):
			hrac.global_position = Vector3(q.x, maxf(q.y, mesto.zem(q.x, q.z)) + 0.1, q.z)
			hrac.yaw = float(hp[3])
	_popisky()
	vlaky.popis_dopravy()

func _k_domku():
	# Lux 2000 stoji pod pristreskem u domku, muj trolejbus 25 ve vozovne
	# nova hra: prave skoncila smena, stojim na autobusovem nadrazi a za chvili jede linka 90 domu
	hrac.global_position = Vector3(-103.5, 0.15, 112.0)
	hrac.yaw = -PI * 0.5
	for q in [["auto", kraj.DUM + Vector3(10.2, 0.1, -0.4), PI], ["trolejbus", Vector3(33.5, 0.08, -31), PI]]:
		var v = vozy[q[0]]
		if q[0] == "trolejbus":
			v.cislo_vozu("25")
		elif v.typ == "lux2000":
			v.oprav_vse()
		v.freeze = false
		v.global_transform = Transform3D(Basis(Vector3.UP, q[2]), q[1])
		v.force_update_transform()

func _notification(w):
	if w == NOTIFICATION_APPLICATION_PAUSED or w == NOTIFICATION_WM_CLOSE_REQUEST:
		uloz()
	elif w == NOTIFICATION_WM_GO_BACK_REQUEST and hud != null:
		if hud.skup["rek"].visible:
			rek.zavri()
		elif hud.skup["pdf"].visible:
			sef.zavri()
		elif hud.skup["telefon"].visible:
			tel.zavri()
		elif hud.skup["seznam"].visible:
			hud.sez_zavri()
		elif hud.skup["mapa"].visible:
			hud.mapa_zavri()
		elif hud.skup["garaz"].visible:
			garaz_zpet()
		elif hud.skup["led"].visible:
			hud.led_zavri()
		elif hud.skup["hlaseni"].visible:
			hud.hl_zavri()
		elif hud.skup["trasa"].visible:
			hud.tr_zavri()
		elif hud.skup["menu"].visible and hud.m_str != "uvod":
			hud.menu_strana("uvod")
		elif hud.skup["menu"].visible:
			uloz()
			get_tree().quit()
		else:
			menu()

func _unhandled_key_input(e):
	if not e.pressed or e.echo or hud.skup["menu"].visible:
		if e.pressed and e.keycode in [KEY_ENTER, KEY_ESCAPE]:
			hrat()
		return
	match e.physical_keycode:
		KEY_ESCAPE: menu()
		KEY_E: if v_aute == null: akce()
		KEY_R: if v_aute == null: demontuj()
		KEY_F:
			if v_aute == null: sednout()
			else: vystoupit()
		KEY_C: if v_aute != null: kamera()
		KEY_X: if v_aute != null: klicek()
		KEY_SPACE:
			if v_aute != null: rucka()
			else: skoc()
		KEY_L: if v_aute != null: svetla()
