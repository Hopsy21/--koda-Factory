extends Node
# NATERY: vlaky Testskych drah (cervene) a vozy Dopravniho podniku mesta Testo (zelene).
# Nejdriv jezdi pujcene soupravy v puvodnich barvach. Do dne 10 je TD vsechny prelakuji a v den D (20) je nahradi nove vlaky.
var H = null
var od = -1                  # herni den, od ktereho se lakuji autobusy
var hotovo = {}              # vlak -> true
var nove = {}                # vlak -> true, uz jezdi nova souprava
var parkoviste = {}
var minule = -1
var den_d = -1
var ceka = []
var uvod = false
var uvod_t = 45.0
var t = 0.0
var maty = {}
const ZELENA = Color(0.08, 0.4, 0.22)
const ORANZOVA = Color(0.95, 0.45, 0.05)       # pluh
# vlak (poradi ve VLAKY) -> herni den, kdy ho TD prevezmou a prelakuji
const PO = {2: 3, 0: 4, 3: 5, 5: 6, 6: 7, 1: 8, 4: 9, 7: 10}
const DEN_D = 20
const LAKY = {"panter": ["tmave_modra", "bila_CD", "modra_CD"], "sysel": ["sedobila", "tm_modra", "sv_modra"], "v809": ["cervena_809", "kremova_809", "celnik"], "v814": ["zluta", "zelena", "tmave_okno"],
	"v854": ["m6323", "m6194", "m1605"], "vagon_mb": ["m6323", "m7316"]}
const STYL = {"panter": 0, "sysel": 1, "v854": 1, "vagon_mb": 1, "v814": 2, "v809": 3}
const DVERE = {"panter": [Vector2(-5.4, -3.8), Vector2(3.2, 4.8)], "sysel": [Vector2(-11.35, -9.85), Vector2(6.8, 8.3)], "v854": [Vector2(-9.8, -8.9), Vector2(8.9, 9.8)], "vagon_mb": [Vector2(-11.75, -10.55), Vector2(10.55, 11.75)],
	"v814": [Vector2(4.0, 5.3), Vector2(90, 91)], "v809": [Vector2(-5.05, -4.05), Vector2(4.05, 5.05)]}
const LOGA = {"logo": "znak", "logo_c": "znak", "cd9": "znak", "napis": "logo", "logo_bok": "logo", "logo9": "logo", "logo_r": "logo"}
const ZNAK_X = {"t30": -0.1, "c10": -0.1}      # znak DPMT na plech mezi dvere a kolo
const PRYC = ["cislo_bok", "c-1", "c1"]        # popisky se starym jmenem drah

const S_VLAK = "shader_type spatial;
uniform int styl = 0;
uniform vec2 dv1;
uniform vec2 dv2;
uniform float mez = 0.0;
uniform sampler2D logo : filter_linear_mipmap, repeat_disable;
varying vec3 p;
varying vec3 n;
void vertex() { p = VERTEX; n = NORMAL; }
void fragment() {
	vec3 R = vec3(0.366, 0.008, 0.024);
	vec3 T = vec3(0.159, 0.005, 0.013);
	vec3 K = vec3(0.905, 0.838, 0.686);
	vec3 Z = vec3(1.0, 0.584, 0.033);
	vec3 N = vec3(0.016, 0.019, 0.024);
	vec3 c = R;
	bool bok = abs(n.z) > 0.6;
	bool dvere = bok && p.y > 0.7 && p.y < 3.12 && (p.x > dv1.x && p.x < dv1.y || p.x > dv2.x && p.x < dv2.y);
	if (styl == 0) {
		if (p.y > 1.78 && p.y < 3.08) c = N;
		if (p.y > 1.1 && p.y < 1.24) c = K;
		if (p.y < 0.85) c = T;
		if (dvere) c = K;
	} else if (styl == 1) {
		if (p.y > 1.9 && p.y < 3.22) c = K;
		if (p.y < 1.08) c = T;
		if (dvere) c = K;
	} else if (styl == 2) {
		if (p.y > 1.86 && p.y < 3.05) c = N;
		if (bok) {
			float s = p.x - (p.y - 2.0) * 0.45 + 4.3;
			if (s > 0.0 && s < 4.2 && mod(s, 1.4) < 0.85) c = K;
		}
		if (dvere) c = Z;
		if (p.y < 1.02 && !dvere) c = T;
	} else {
		if (p.y > 1.76) c = K;
		if (p.y > 1.68 && p.y <= 1.76) c = Z;
		if (p.y < 0.75) c = T;
		if (dvere) c = Z;
	}
	if (mez > 0.0 && bok) {
		vec2 u = vec2(p.x * sign(p.z) / mez + 0.5, 1.0 - (p.y - 1.22) / (mez * 0.25));
		if (u.x > 0.0 && u.x < 1.0 && u.y > 0.0 && u.y < 1.0) c = mix(c, K, textureLod(logo, u, 1.0).a);
	}
	ALBEDO = c;
	ROUGHNESS = 0.38;
	METALLIC = 0.1;
}"

const S_BUS = "shader_type spatial;
render_mode cull_back;
uniform sampler2D logo : source_color, filter_linear_mipmap, repeat_disable;
uniform float lx = 0.5;
varying vec3 p;
varying vec3 n;
void vertex() { p = VERTEX; n = NORMAL; VERTEX += NORMAL * 0.003; }
void fragment() {
	bool bok = n.z * sign(p.z) > 0.6 && abs(p.z) > 0.95;
	float a = 0.0;
	vec3 c = vec3(1.0, 0.584, 0.033);
	if (p.y > 1.2 && p.y < 1.27 && (bok || abs(n.x) > 0.6)) a = 1.0;
	if (bok) {
		vec2 u = vec2((p.x - lx) * sign(p.z) / 0.52 + 0.5, 1.0 - (p.y - 0.62) / 0.52);
		if (u.x > 0.0 && u.x < 1.0 && u.y > 0.0 && u.y < 1.0) {
			vec4 l = texture(logo, u);
			if (l.a > 0.5) { a = 1.0; c = l.rgb; }
		}
	}
	if (a < 0.5) discard;
	ALBEDO = c;
	ROUGHNESS = 0.4;
}"

func _shader(k, kod):
	if not maty.has(k):
		maty[k] = Shader.new()
		maty[k].code = kod
	return maty[k]

var tab_hist = null
func priprav():
	# tabule s historii automobilky na zadni stene haly
	var m = MeshInstance3D.new()
	m.name = "Historie"
	m.mesh = QuadMesh.new()
	m.mesh.size = Vector2(4.66, 3.1)
	var x = StandardMaterial3D.new()
	x.albedo_texture = load("res://models/loga/historie.png")
	x.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	x.roughness = 0.8
	m.material_override = x
	m.position = Vector3(0, 2.75, -16.62)
	m.visibility_range_end = 60.0
	add_child(m)
	tab_hist = m

# ------------------------------------------------------------ VLAKY
func _vlak_mat(typ):
	if not maty.has(typ):
		var m = ShaderMaterial.new()
		m.shader = _shader("s_vlak", S_VLAK)
		m.set_shader_parameter("styl", STYL[typ])
		m.set_shader_parameter("dv1", DVERE[typ][0])
		m.set_shader_parameter("dv2", DVERE[typ][1])
		m.set_shader_parameter("mez", 1.9 if typ in ["v854", "vagon_mb"] else 0.0)
		m.set_shader_parameter("logo", load("res://models/loga/td_logo.png"))
		maty[typ] = m
	return maty[typ]

func _logo_mat(jak, typ):
	var tm = typ == "v809"        # na kremove cervene, jinak kremove
	var k = "l_%s_%s" % [jak, tm]
	if not maty.has(k):
		var m = StandardMaterial3D.new()
		m.albedo_texture = load("res://models/loga/td_%s.png" % jak)
		m.albedo_color = Color("a3162b") if tm else Color("f4ecd8")
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.5
		maty[k] = m
	return maty[k]

func _nic():
	if not maty.has("nic"):
		var m = StandardMaterial3D.new()
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.albedo_color = Color(0, 0, 0, 0)
		maty["nic"] = m
	return maty["nic"]

func natri_vlak(i):
	hotovo[i] = true
	for a in H.vlaky.vlaky[i]["auta"]:
		for nm in ["Telo", "DvereL", "DvereP"]:
			var mi = a["m"].get_node_or_null(nm)
			if mi != null:
				oblec(mi, a["q"][0])

func oblec(mi, typ):
	# cerveny nater na jednu sit pujceneho vozu
	if not LAKY.has(typ):
		return
	var dvere = str(mi.name) != "Telo"
	for k in range(mi.mesh.get_surface_count()):
		var x = mi.mesh.surface_get_material(k)
		var nm = x.resource_name
		if nm in LAKY[typ] and not (nm == "zluta" and not dvere and mi.mesh.surface_get_arrays(k)[Mesh.ARRAY_VERTEX].size() < 800):
			mi.set_surface_override_material(k, _vlak_mat(typ))
		elif LOGA.has(nm):
			mi.set_surface_override_material(k, _logo_mat(LOGA[nm], typ))
		elif nm in PRYC:
			mi.set_surface_override_material(k, _nic())

# ------------------------------------------------------------ AUTOBUSY A TROLEJBUSY
func je_dp(typ, c):
	# zeleny autobus nebo trolejbus patri dopravnimu podniku
	return H.Vozidlo.DRUH[typ] != "auto" and typ != "t89" and c.g > c.r * 1.8 and c.g > c.b * 1.4

func bus_mat(typ, dalsi, muj = false):
	var k = "b_%s_%s_%d" % [typ, muj, dalsi.get_instance_id() if dalsi != null else 0]
	if not maty.has(k):
		var m = ShaderMaterial.new()
		m.shader = _shader("s_bus", S_BUS)
		m.set_shader_parameter("logo", load("res://models/loga/dpmt_znak.png"))
		m.set_shader_parameter("lx", ZNAK_X.get(typ, 1.5) - (0.65 if muj and ZNAK_X.has(typ) else 0.0))
		m.next_pass = dalsi
		maty[k] = m
	return maty[k]

func podil():
	return clampf((H.vlaky.den - od) / 12.0, 0.0, 1.0) if od >= 0 else 0.0

func barva_npc(typ, barva, prazdny):
	# cim dyl, tim vic zelenych vozu potkas
	if prazdny or H.Vozidlo.DRUH[typ] == "auto" or typ == "t89" or barva != null and barva.is_equal_approx(ORANZOVA):
		return barva
	return ZELENA if randf() < podil() else barva

func barva_parku(q):
	# vozy 1 az 11 ve vozovne: kazdy den se prelakuje dalsi
	if q[1] not in ["25", "89"] and od >= 0 and H.vlaky.den - od >= int(q[1]):
		return ZELENA
	return q[2] if q[2] != null else H.Vozidlo.TYPY[q[3]]["lak"]

# ------------------------------------------------------------ KALENDAR
# 0 = vypujceny od Ceskych drah v puvodnich barvach, 1 = prelakovany v barvach TD, 2 = nova souprava TD
func faze(i):
	return 2 if nove.has(i) else (1 if hotovo.has(i) else 0)

func dopravce(i):
	return "Těstské dráhy" if faze(i) > 0 else "České dráhy"

func dopravce_c(cislo):
	for i in range(H.vlaky.vlaky.size()):
		if H.vlaky.vlaky[i]["cislo"] == cislo:
			return dopravce(i)
	return ""

func _rozlouceni(i):
	# zprava k vlaku, ktery Ceske drahy prave predaly
	var c = H.vlaky.vlaky[i]["cislo"]
	var zb = PO.size() - hotovo.size()
	if zb == 0:
		return "Vlak %s převzaly Těstské dráhy jako poslední. Všechny vlaky už jezdí v červené. Půjčené soupravy dojezdí do dne %d, pak je nahradí naše nové!" % [c, DEN_D]
	return "Vlak %s dnes České dráhy předaly Těstským drahám. Má nový nátěr. Pod Českými drahami %s." % [c, "zbývá poslední vlak" if zb == 1 else ("ještě jezdí %d vlaky" % zb if zb < 5 else "ještě jezdí %d vlaků" % zb)]

func dnes(hned = false):
	# co uz ma mit novy nater; vymeni se to, az kdyz se nikdo nediva
	var den = H.vlaky.den
	if od < 0 or od > den:
		od = den
	minule = den
	ceka = []
	for i in PO:
		if den >= DEN_D:
			if not nove.has(i):
				ceka.append(["nova", i])
		elif not hotovo.has(i) and den >= PO[i]:
			ceka.append(["vlak", i])
	if den == DEN_D and den_d != den and not hned:
		H.tel.napis("DISPEČINK", "Dnes je DEN D! Půjčené soupravy končí a na trať vyjíždí nové vlaky Těstských drah: Blesk, Bručoun, Křeček a Cvrček. Tak ať to jede!")
	den_d = den
	for i in range(H.kopie.size()):
		if not parkoviste.has(i) and barva_parku(H.PARK[i]) == ZELENA:
			ceka.append(["vuz", i])
	if hned:
		for x in ceka:
			_proved(x)
		ceka = []

func _proved(x):
	if x[0] == "vlak":
		natri_vlak(x[1])
	elif x[0] == "nova":
		nove[x[1]] = true
		hotovo[x[1]] = true
		H.vlaky.vymen(H.vlaky.vlaky[x[1]])
	else:
		parkoviste[x[1]] = true
		_prelakuj(H.kopie[x[1]], H.PARK[x[1]][3], ZELENA)

func _daleko(x):
	if x[0] == "vuz":
		return H.kopie[x[1]].global_position.distance_to(H.hrac.global_position) > 90.0
	var v = H.vlaky.vlaky[x[1]]
	if H.vlaky.jedu != null and H.vlaky.jedu["v"] == v:
		return false
	if x[0] == "nova" and (v["stav"] != "" or not H.vlaky.fronta.is_empty() or H.vlaky.pocita != null):
		return false
	return v["auta"].all(func(a): return a["b"].global_position.distance_to(H.hrac.global_position) > 340.0)

func _prelakuj(b, typ, c):
	for m in b.find_children("telo*", "MeshInstance3D", true, false):
		for k in range(m.mesh.get_surface_count()):
			var o = m.mesh.surface_get_material(k)
			if o != null and o.resource_name == "lak":
				var l = m.get_active_material(k)
				if l.albedo_color != c:
					l.albedo_color = c
					l.next_pass = bus_mat(typ, l.next_pass)

func prehled():
	var n = hotovo.size()
	var c = PO.size()
	if nove.size() == c:
		return "Jezdí už jen nové vlaky Těstských drah: Blesk, Bručoun, Křeček a Cvrček."
	if H.vlaky.den >= DEN_D:
		return "Dnes nasazujeme nové vlaky, vyjelo jich %d z %d." % [nove.size(), c]
	if n == c:
		return "Všechny vlaky už patří Těstským drahám. Nové soupravy vyjedou v den D, to je den %d, zbývá %d." % [DEN_D, DEN_D - H.vlaky.den]
	var s = "Všech %d vlaků zatím jezdí pod Českými drahami. Těstské dráhy je mají půjčené a postupně je převezmou." % c if n == 0 else ("Těstské dráhy už převzaly %d z %d vlaků, zbytek jezdí pod Českými drahami." % [n, c] if n < c else "Všechny vlaky už patří Těstským drahám. Smlouva s Českými drahami skončila.")
	for i in PO:
		if not hotovo.has(i):
			s += " Na řadě je %s." % H.vlaky.vlaky[i]["cislo"]
			break
	return s

func _process(d):
	if minule < 0:
		return
	if H.vlaky.den != minule:
		dnes()
	if not uvod and H.tel != null and not H.stavi:
		uvod_t -= d
		if uvod_t < 0.0:
			uvod = true
			H.tel.napis("DISPEČINK", "Těstské dráhy začínají jezdit! Prvních %d vlaků nám půjčily České dráhy. Do dne 10 je všechny převezmeme a přelakujeme na červenou, v den %d je nahradí úplně nové soupravy. Víc se dočteš v telefonu v aplikaci Noviny." % [PO.size(), DEN_D] if H.vlaky.den < DEN_D else "Na trať vyjely nové vlaky Těstských drah: Blesk, Bručoun, Křeček a Cvrček. Víc se dočteš v telefonu v aplikaci Noviny.")
	t -= d
	if t > 0.0 or ceka.is_empty():
		return
	t = 1.0
	for x in ceka:
		if _daleko(x):
			_proved(x)
			ceka.erase(x)
			if H.tel != null:
				if x[0] == "vlak":
					H.tel.napis("DISPEČINK", _rozlouceni(x[1]))
				elif x[0] == "vuz":
					H.tel.napis("DISPEČINK", "Vůz č. %s je přelakovaný na zelenou dopravního podniku a stojí zpátky na svém místě." % H.PARK[x[1]][1])
			break
