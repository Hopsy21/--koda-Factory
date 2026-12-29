extends Node3D
# ROCNI OBDOBI podle skutecneho data v telefonu a pocasi: snih, dest, listi, zamlzena skla
var H = null
var volba = 0                # 0 podle data, 1 jaro, 2 leto, 3 podzim, 4 zima, 5 vypnuto
var ted = -1                 # 0 jaro, 1 leto, 2 podzim, 3 zima
const JM = ["JARO", "LÉTO", "PODZIM", "ZIMA", "VYPNUTO"]
var mrak = 0.0               # 0 jasno, 1 zatazeno
var pada = 0.0               # sila snehu / deste prave ted
var poc : Variant = null     # pro zkousky: pevna sila srazek
var zeme = {}                # material -> [druh, puvodni textura, puvodni barva]
var cepice = {}              # materialy strech a stromu, na kterych v zime lezi snih
var m_snih : Variant = null  # snehova cepice (druhy pruchod materialu)
var m_snih_d : Variant = null       # domky v Hradejcine: jen strechy, uvnitr nesnezi
var m_sklo : Variant = null
var tex_s : Variant = null
var stopy : Variant = null
var pad : Variant = null
var pm : Variant = null
var haly = []
var t = 0.0
var kryto = 0.0
var namraza = 0.0            # o kolik minut jezdi vlaky pozdeji
var hotovo = false
var psal = 1
var osy_m = {}
var spiny = {}
var kolo_m = {}
var m_snih_n : Variant = null       # provoz: motor hreje, snih uz je napul roztaly
var npc_l = []
var vlak_m = {}              # materialy vlaku -> je to sklo?
var m_vlak : Variant = null
var m_kolo : Variant = null

const S_CEPICE = "shader_type spatial;
render_mode cull_back;
uniform float mnoz = 1.0;
uniform bool lok = false;
uniform float od_y = -99.0;
varying vec3 n;
varying vec3 p;
void vertex() {
	n = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	p = lok ? VERTEX : (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX += NORMAL * 0.014;
}
void fragment() {
	float r = sin(p.x * 5.1 + p.z * 2.3) * sin(p.z * 4.7 - p.x * 1.9) * 0.09;
	float s = 0.5 + 0.3 * sin(p.x * 1.7 + sin(p.z * 2.9) * 1.4) + 0.2 * sin(p.z * 6.1 - p.x * 4.3);
	if (normalize(n).y < 0.62 + r || p.y < od_y || s > mnoz * 1.02) discard;
	ALBEDO = vec3(0.9, 0.93, 0.98) * (0.96 + 0.04 * sin(p.x * 31.0) * sin(p.z * 29.0));
	ROUGHNESS = 1.0;
}"
const S_SKLO = "shader_type spatial;
render_mode cull_disabled, depth_draw_never, shadows_disabled;
uniform float mlha = 0.0;
uniform float voda = 0.0;
varying vec3 p;
varying float bok;
float h1(vec2 q) { return fract(sin(dot(mod(q, 251.0), vec2(12.9, 78.2))) * 4375.5); }
void vertex() {
	p = VERTEX;
	bok = smoothstep(0.55, 0.85, abs(normalize(NORMAL).z));
	VERTEX += NORMAL * 0.004;
}
void fragment() {
	vec2 q = vec2(mix(p.z, p.x, bok), p.y);
	float vl = 0.5 + 0.25 * sin(q.x * 3.1 + sin(q.y * 4.0)) + 0.25 * sin(q.x * 7.7 - q.y * 5.0);
	float a = mlha * bok * (0.3 + 0.34 * vl);
	float kap = 0.0;
	if (voda > 0.01) {
		for (int k = 0; k < 2; k++) {
			float m = k == 0 ? 24.0 : 13.0;
			vec2 c = q * m + float(k) * 7.3;
			float sl = floor(c.x);
			c.y += TIME * (k == 0 ? 0.05 : 0.9) * (0.4 + h1(vec2(sl, 3.0)));
			vec2 b = floor(c);
			vec2 o = fract(c) - 0.5 - (vec2(h1(b), h1(b + 9.0)) - 0.5) * 0.34;
			float r = 0.05 + 0.1 * h1(b + 4.0);
			float je = step(h1(b + 2.0), 0.2 + 0.4 * voda);
			float d = length(o * vec2(1.0, k == 0 ? 0.9 : 0.5));
			kap = max(kap, (1.0 - smoothstep(r * 0.55, r, d)) * (0.55 + 0.45 * smoothstep(0.0, r, o.y + r * 0.3)) * je);
		}
		kap *= mix(0.55, 1.0, bok);
	}
	ALBEDO = mix(vec3(0.8, 0.84, 0.88), vec3(0.93, 0.97, 1.0), kap);
	ALPHA = clamp(max(a, kap * 0.55 * voda), 0.0, 0.8);
	ROUGHNESS = 0.2 + 0.7 * (1.0 - kap);
}"
const S_SPINA = "shader_type spatial;
render_mode cull_back, depth_draw_never;
uniform vec4 osy = vec4(3.0, -3.0, 0.5, 0.5);
varying vec3 p;
void vertex() { p = VERTEX; VERTEX += NORMAL * 0.007; }
void fragment() {
	float s = 0.5 + 0.25 * sin(p.x * 9.0 + sin(p.y * 13.0) * 2.0) + 0.25 * sin(p.y * 21.0 - p.x * 17.0 + p.z * 3.0);
	float r = osy.w;
	float a = 0.0;
	for (int i = 0; i < 2; i++) {
		vec2 d = p.xy - vec2(i == 0 ? osy.x : osy.y, osy.z);
		d.x += max(0.0, -d.x) * -0.35;
		a = max(a, (1.0 - smoothstep(r * 1.1, r * 2.5, length(d))));
	}
	a = max(a, 0.55 * (1.0 - smoothstep(osy.z - r * 0.3, osy.z + r * 1.0, p.y)));
	ALBEDO = mix(vec3(0.33, 0.29, 0.25), vec3(0.72, 0.73, 0.75), smoothstep(0.55, 0.95, s));
	ALPHA = clamp(a * (0.35 + 0.75 * s), 0.0, 0.9);
	ROUGHNESS = 1.0;
}"
const S_KOLO = "shader_type spatial;
render_mode cull_back, depth_draw_never;
varying vec3 p;
void vertex() { p = VERTEX; VERTEX += NORMAL * 0.006; }
void fragment() {
	float s = sin(p.x * 17.0 + sin(p.y * 11.0) * 1.7) * sin(p.y * 19.0 - p.x * 7.0) + 0.5 * sin(p.x * 41.0 + p.z * 23.0) * sin(p.y * 37.0);
	ALBEDO = vec3(0.86, 0.89, 0.94);
	ALPHA = smoothstep(0.1, 0.5, s) * 0.8;
	ROUGHNESS = 1.0;
}"
const S_VLAK = "shader_type spatial;
render_mode cull_back, depth_draw_never;
varying vec3 p;
varying vec3 n;
void vertex() { p = VERTEX; n = NORMAL; VERTEX += NORMAL * 0.012; }
void fragment() {
	float s = 0.5 + 0.25 * sin(p.x * 5.0 + sin(p.y * 9.0) * 2.0) + 0.25 * sin(p.y * 17.0 - p.x * 11.0 + p.z * 5.0);
	float st = smoothstep(0.45, 0.6, normalize(n).y + s * 0.12) * step(3.05, p.y);
	float bok = (1.0 - smoothstep(0.5, 2.1, p.y)) * (0.15 + 0.7 * s);
	ALBEDO = mix(vec3(0.72, 0.76, 0.82), vec3(0.9, 0.93, 0.98), st);
	ALPHA = clamp(max(st, bok * 0.75), 0.0, 1.0);
	ROUGHNESS = 1.0;
}"
const S_PADA = "shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, fog_disabled;
uniform vec3 kam;
uniform int typ = 0;
uniform float sila = 1.0;
uniform float svetlo = 1.0;
uniform float kryt = 0.0;
uniform int n = 0;
uniform vec4 r[48];
varying vec4 h;
void vertex() {
	h = INSTANCE_CUSTOM;
	vec3 B = typ == 1 ? vec3(24.0, 14.0, 24.0) : vec3(30.0, 15.0, 30.0);
	vec3 v = typ == 1 ? vec3(0.9, -15.0, 0.4) : (typ == 0 ? vec3(0.5, -1.5, 0.3) : vec3(0.7, -0.9, 0.4));
	v *= 0.8 + 0.4 * h.w;
	vec3 p = h.xyz * B + v * TIME;
	if (typ != 1) p.xz += vec2(sin(TIME * 0.9 + h.x * 40.0), cos(TIME * 0.7 + h.z * 40.0)) * 0.6;
	p = mod(p - kam, B) - B * 0.5 + kam;
	bool pryc = fract(h.w * 7.31) > sila || p.y < -0.1;
	if (distance(p.xz, kam.xz) < kryt) pryc = true;
	for (int i = 0; i < n; i++) {
		vec4 q = vec4(p, 1.0);
		vec3 o = vec3(dot(r[i * 3], q), dot(r[i * 3 + 1], q), dot(r[i * 3 + 2], q));
		if (max(max(abs(o.x), abs(o.y)), abs(o.z)) < 1.0) pryc = true;
	}
	vec3 c = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
	if (typ == 1) {
		vec3 ax = normalize((VIEW_MATRIX * vec4(v, 0.0)).xyz);
		vec3 sd = normalize(cross(ax, c) + vec3(0.0001));
		VERTEX = c + sd * VERTEX.x * 0.022 + ax * VERTEX.y * 0.55;
	} else {
		float a = TIME * (h.w - 0.5) * 6.0 + h.x * 20.0;
		vec2 k = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * (VERTEX.xy * (typ == 2 ? vec2(0.17, 0.09 * (0.3 + abs(sin(TIME * 2.0 + h.z * 9.0)))) : vec2(0.05 + 0.045 * h.y)));
		VERTEX = c + vec3(k, 0.0);
	}
	if (pryc || c.z > -0.35) VERTEX = vec3(0.0, 0.0, 5.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float d = length(UV - 0.5) * 2.0;
	if (typ == 1) { ALBEDO = vec3(0.72, 0.8, 0.9) * svetlo; ALPHA = 0.34 * (1.0 - abs(UV.x - 0.5) * 2.0); }
	else if (typ == 0) { ALBEDO = vec3(1.0) * svetlo; ALPHA = 0.95 * (1.0 - smoothstep(0.45, 1.0, d)); }
	else { ALBEDO = mix(vec3(0.85, 0.45, 0.1), vec3(0.75, 0.62, 0.15), h.y) * svetlo; ALPHA = step(d, 0.95); }
}"
const S_STOPY = "shader_type spatial;
render_mode depth_draw_never, shadows_disabled, cull_disabled;
varying vec3 p;
float h1(vec2 q) { return fract(sin(dot(q, vec2(12.9, 78.2))) * 4375.5); }
float sum(vec2 q) { vec2 i = floor(q); vec2 f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y); }
void vertex() { p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 q = mod(p.xz + 2400.0, 256.0);
	float a = sum(q * 0.7) * 0.6 + sum(q * 3.3) * 0.4;
	ALBEDO = vec3(0.87, 0.9, 0.95);
	ALPHA = smoothstep(0.16, 0.5, a) * 0.93;
	ROUGHNESS = 1.0;
}"

func podle_data():
	var m = Time.get_datetime_dict_from_system()["month"]
	return 3 if m in [12, 1, 2] else (0 if m < 6 else (1 if m < 9 else 2))

func jaka():
	return volba - 1 if volba > 0 else podle_data()

func dalsi():
	volba = (volba + 1) % 6
	nastav()
	H.uloz()

func popis():
	H.hud.text("sezona", "ROČNÍ OBDOBÍ: %s" % JM[jaka()] + ("  (podle data)" if volba == 0 else ""))

func _sh(k):
	var s = Shader.new()
	s.code = k
	var m = ShaderMaterial.new()
	m.shader = s
	return m

func _priprav():
	hotovo = true
	m_snih = _sh(S_CEPICE)
	m_sklo = _sh(S_SKLO)
	m_snih_n = _sh(S_CEPICE)
	m_snih_n.set_shader_parameter("lok", true)
	m_snih_n.set_shader_parameter("mnoz", 0.5)
	m_kolo = _sh(S_KOLO)
	m_vlak = _sh(S_VLAK)
	var im = Image.create(64, 64, true, Image.FORMAT_RGB8)
	var G = RandomNumberGenerator.new()
	G.seed = 4
	for y in range(64):
		for x in range(64):
			var v = 0.9 + 0.035 * sin(x * TAU / 32.0 + sin(y * TAU / 64.0) * 2.0) + G.randf() * 0.05
			im.set_pixel(x, y, Color(v * 0.965, v * 0.985, v * 1.02))
	im.generate_mipmaps()
	tex_s = ImageTexture.create_from_image(im)
	# srazky: jeden MultiMesh, pohyb pocita graficky cip
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = 1500
	for i in range(1500):
		mm.set_instance_transform(i, Transform3D.IDENTITY)
		mm.set_instance_custom_data(i, Color(G.randf(), G.randf(), G.randf(), G.randf()))
	pad = MultiMeshInstance3D.new()
	pad.multimesh = mm
	pad.custom_aabb = AABB(Vector3(-4000, -200, -4000), Vector3(8000, 600, 8000))
	pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pm = _sh(S_PADA)
	pad.material_override = pm
	pad.visible = false
	add_child(pad)
	for q in [["hala", Vector3.ZERO], ["vozovna", H.VOZ]]:
		var s = load("res://models/" + q[0] + ".glb").instantiate()
		var b = AABB()
		for m in s.find_children("*", "MeshInstance3D", true, false):
			var x = Transform3D.IDENTITY
			var k = m
			while k != s:
				x = k.transform * x
				k = k.get_parent()
			var a = x * m.mesh.get_aabb()
			b = a if b.size == Vector3.ZERO else b.merge(a)
		s.free()
		b.position += q[1]
		haly.append(b)
	_projdi_uzel(H)

func _projdi_uzel(k):
	# najde vsechny materialy zeme, strech, stromu a skel
	for c in k.get_children():
		if c is MeshInstance3D and c.mesh != null:
			_material(c.material_override)
			for i in range(c.mesh.get_surface_count()):
				_material(c.mesh.surface_get_material(i))
				_material(c.get_surface_override_material(i) if i < c.get_surface_override_material_count() else null)
		elif c is MultiMeshInstance3D and c.multimesh != null and c.multimesh.mesh != null:
			_material(c.material_override)
			for i in range(c.multimesh.mesh.get_surface_count()):
				_material(c.multimesh.mesh.surface_get_material(i))
		_projdi_uzel(c)

func _material(m):
	if not m is StandardMaterial3D or zeme.has(m) or cepice.has(m):
		return
	var nm = m.resource_name
	var tx = m.albedo_texture.resource_path.get_file() if m.albedo_texture != null else ""
	for d in ["zem_trava", "zem_hlina", "zem_asfalt", "zem_beton", "zem_kocky"]:
		if tx.begins_with(d):
			zeme[m] = [d, m.albedo_texture, m.albedo_color, m.vertex_color_use_as_albedo]
			return
	if nm.begins_with("listi"):
		zeme[m] = ["listi", m.albedo_texture, m.albedo_color, false]
		return
	for d in ["tasky", "sindel", "plech_strecha", "vlak_strecha", "asfalt", "krytina", "strecha"]:
		if nm.begins_with(d) or tx.begins_with(d):
			cepice[m] = true
			return

func nastav():
	if not hotovo:
		_priprav()
	var s = jaka()
	popis()
	if s == ted:
		return
	var zmena = ted >= 0
	ted = s
	var zi = s == 3
	for m in zeme:
		var z = zeme[m]
		var c = z[2]
		m.albedo_texture = tex_s if zi and z[0] in ["zem_trava", "zem_hlina"] else z[1]
		if z[3]:         # teren obarveny po vrcholech
			m.vertex_color_use_as_albedo = not zi
		if z[0] == "zem_trava":
			m.albedo_color = [c * Color(1.0, 1.07, 0.92), c * Color(1.06, 1.0, 0.76), c * Color(1.3, 0.98, 0.62), Color(0.97, 0.98, 1.0), c][s]
		elif z[0] == "zem_hlina":
			m.albedo_color = Color(0.86, 0.85, 0.86) if zi else c
		elif z[0] == "listi":
			m.albedo_color = [c * Color(1.05, 1.12, 0.95), c, c * Color(2.3, 1.02, 0.4), c * Color(0.85, 0.72, 0.68), c][s]
			m.next_pass = m_snih if zi else null
		else:
			m.albedo_color = c * Color(1.14, 1.16, 1.22) if zi else c
	for m in cepice:
		m.next_pass = m_snih if zi else null
	_osada(zi)
	_vlaky_snih()
	if H.kraj.hory_m != null:
		H.kraj.hory_m.vertex_color_use_as_albedo = not zi
		H.kraj.hory_m.albedo_color = Color(0.8, 0.86, 0.93) if zi else Color.WHITE
	if zi and stopy == null:
		_stopy()
	if stopy != null:
		stopy.visible = zi
	for o in ot:
		o[2].visible = zi
	if not zi and not ot.is_empty():
		_otisky_smaz()
	for v in H.vozy.values():
		_vuz(v, true)
	for x in npc_l:
		if is_instance_valid(x[0]):
			vuz_npc(x[0], x[1], x[2], true)
	if zmena:
		H.vlaky._npc_pryc()
	H.vlaky.nebe_t = 0.0
	t = 0.0

func _osada(zi):
	# haly a prvky skladane z kvadru maji spolecny material, tady dostanou vlastni se snehem
	if m_snih_d == null:
		m_snih_d = _sh(S_CEPICE)
		m_snih_d.set_shader_parameter("od_y", 2.45)
	for k in H.osada.kusy.values() + [H.stare, H.kraj]:
		for m in k.find_children("*", "MeshInstance3D", true, false):
			if m.material_override == H.vlaky.barvy_m or m.has_meta("snih"):
				if not m.has_meta("snih"):
					var x = H.vlaky.barvy_m.duplicate()
					m.set_meta("snih", x)
					m.material_override = x
				m.get_meta("snih").next_pass = (m_snih_d if k == H.kraj else m_snih) if zi else null

# ------------------------------------------------------------ SNIH NA SILNICI A STOPY PO AUTECH
func _stopy():
	stopy = Node3D.new()
	add_child(stopy)
	var m = _sh(S_STOPY)
	var C = [[H._okruh(0.0), true], [Array(H.mesto.P), false], [H.vlaky._dalnice_body(-244.0, -1296.0), false], [[Vector2(H.kraj.BX, 146), Vector2(H.kraj.BX, 224)], false], [[Vector2(H.kraj.BX, 252), Vector2(H.kraj.BX, 402)], false], [[Vector2(-1572, 262), Vector2(-1672, 262)], false]]
	for k in H._okruhy_c() + H.osada.okruhy():
		C.append([H._okruh(0.0, 2.0, k), true])
	for o in H.osada.osy:
		C.append([o, false])
	for r in H.ROVNE:
		C.append([[r[0], r[1]], false])
	var y = 0.02
	for q in C:
		var P = q[0]
		if P.size() < 12:
			P = Array(H.vlaky.rovnomerne(P, 3.0, false))
		y += 0.0004
		# mezi kolejemi od kol a u krajnic snih zustava, ve stopach je videt asfalt
		for s in [[-4.7, -3.35], [-2.75, -1.65], [-1.1, 1.1], [1.65, 2.75], [3.35, 4.7]]:
			_pas(P, q[1], s, y, m)

var pec_n = 0
func _pas(P, uz, s, y, m):
	pec_n += 1
	var mi = MeshInstance3D.new()
	mi.mesh = H.Pec.dej("z%d" % pec_n, func(): return _pas_mesh(P, uz, s, y))
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stopy.add_child(mi)

func _pas_mesh(P, uz, s, y):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n = P.size()
	var A = []
	for i in range(n):
		var d = (P[(i + 1) % n if uz else mini(i + 1, n - 1)] - P[(i - 1 + n) % n if uz else maxi(i - 1, 0)]).normalized()
		var k = Vector2(-d.y, d.x)
		var dal = maxf(0.0, H.kraj.pruh(P[i]) - 2.2) if H.kraj.na_dalnici(P[i]) else 0.0
		var R = []
		for o in s:
			# na siroke dalnici se stopy odsunou do jizdnich pruhu
			var oo = o + signf(o) * dal if absf(o) > 1.2 else o * (1.0 + dal / 1.1)
			var w = P[i] + k * oo
			R.append(Vector3(w.x, H.mesto.zem(w.x, w.y) + y + (0.02 if dal > 0.0 else 0.0), w.y))
		A.append(R)
	for i in range(n if uz else n - 1):
		var a = A[i]
		var b = A[(i + 1) % n]
		for v in [a[0], b[0], a[1], a[1], b[0], b[1]]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	return st.commit()

# ------------------------------------------------------------ CERSTVE STOPY ZA AUTY A ZA MNOU
const S_OTISK = "shader_type spatial;
render_mode depth_draw_never, shadows_disabled, cull_disabled;
varying vec2 u;
void vertex() { u = UV; }
void fragment() {
	float v = 0.5 + 0.5 * sin(u.y * 25.1 + abs(u.x - 0.5) * 9.0);
	float kr = min(1.0, min(u.x, 1.0 - u.x) * 7.0);
	ALBEDO = mix(vec3(0.42, 0.45, 0.51), vec3(0.62, 0.66, 0.73), v);
	ALPHA = 0.8 * kr;
	ROUGHNESS = 1.0;
}"
var ot = []                  # [MultiMesh, kolikaty otisk] pro me vozy a chuzi, pro provoz
var posl = {}                # kdo -> kde naposled otiskl kolo
var krok_l = false

func _otisky_priprav():
	for n in [1800, 1400]:
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = PlaneMesh.new()
		mm.mesh.size = Vector2.ONE
		mm.instance_count = n
		var i = MultiMeshInstance3D.new()
		i.multimesh = mm
		i.material_override = _sh(S_OTISK)
		i.material_override.render_priority = 1
		i.custom_aabb = AABB(Vector3(-4000, -200, -4000), Vector3(8000, 600, 8000))
		i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(i)
		ot.append([mm, 0, i])
	_otisky_smaz()

func _otisky_smaz():
	for o in ot:
		for i in range(o[0].instance_count):
			o[0].set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -50, 0)))
	posl.clear()

func _otisk(k, a, b, sir):
	var o = ot[k]
	var d = b - a
	var m = d.length()
	if m < 0.01:
		return
	d /= m
	var x = Vector3.UP.cross(d).normalized()
	o[0].set_instance_transform(o[1] % o[0].instance_count, Transform3D(Basis(x * sir, d.cross(x), d * (m + 0.06)), (a + b) * 0.5))
	o[1] += 1

func _na_zemi(p):
	return Vector3(p.x, H.mesto.zem(p.x, p.z) + 0.045 + (0.02 if H.kraj.na_dalnici(Vector2(p.x, p.z)) else 0.0), p.z)

func _kola_stopy(id, T, typ, k, zad = 0.3):
	var q = H.vlaky.Vozidlo.TYPY[typ]["box"][0]
	var z = (q[3] - q[0]) * zad
	var w = (q[5] - q[2]) * 0.5 - 0.17
	var c = T * Vector3(0, 0, z)
	if not posl.has(id):
		posl[id] = [_na_zemi(T * Vector3(-w, 0, z)), _na_zemi(T * Vector3(w, 0, z)), c]
		return
	var l = posl[id]
	var m = c.distance_to(l[2])
	if m < 0.8:
		return
	var n = [_na_zemi(T * Vector3(-w, 0, z)), _na_zemi(T * Vector3(w, 0, z)), c]
	# jen kdyz vuz stoji na zemi a neskocil jinam
	if m < 4.0 and T.basis.y.y > 0.7 and T.origin.y - n[0].y < 1.6 and not pod_strechou(c):
		for i in range(2):
			_otisk(k, l[i], n[i], 0.2 if q[5] < 1.0 else 0.32)
	posl[id] = n

func _otisky():
	if ted != 3:
		return
	if ot.is_empty():
		_otisky_priprav()
	var ja = H.mesto._kde()
	for v in H.vozy.values():
		if v.linear_velocity.length() > 0.2:
			_kola_stopy(v.get_instance_id(), v.global_transform, v.typ, 0)
			if v.cl2 != null:
				_kola_stopy(v.cl2.get_instance_id(), v.cl2.global_transform * Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3.ZERO), v.typ, 0, 0.2)
	for n in H.vlaky.npc:
		if n["v"] > 0.2 and n["b"].global_position.distance_to(ja) < 110.0:
			_kola_stopy(n["b"].get_instance_id(), n["b"].global_transform, n["typ"], 1)
	if H.v_aute == null and H.vlaky.jedu == null:
		var p = H.hrac.global_position
		if not posl.has("ja"):
			posl["ja"] = p
		var d = p - posl["ja"]
		d.y = 0.0
		if d.length() > 0.62:
			if d.length() < 3.0 and kryto == 0.0 and not pod_strechou(p) and absf(p.y - H.mesto.zem(p.x, p.z)) < 0.25:
				krok_l = not krok_l
				d = d.normalized()
				var c = _na_zemi(p + d.cross(Vector3.UP) * (0.11 if krok_l else -0.11))
				_otisk(0, c - d * 0.14, c + d * 0.14, 0.12)
			posl["ja"] = p

# ------------------------------------------------------------ VOZY
func pod_strechou(p):
	for b in haly:
		if b.has_point(Vector3(p.x, b.position.y + 1.0, p.z)):
			return true
	return false

func lak_npc(m):
	if ted == 3 and m_snih != null:
		m.next_pass = m_snih_n

func _spina(typ, mista, sn, kdo = ""):
	# zaspinene blatniky a prahy; v zime venku lezi navrch jeste snih
	var k = typ + kdo
	if not spiny.has(k):
		var m = _sh(S_SPINA)
		var a = mista[0]
		m.set_shader_parameter("osy", Vector4(a.x, mista[1].x, a.y, H.vlaky.Vozidlo.TYPY[typ]["r"]))
		m.next_pass = sn
		spiny[k] = m
	return spiny[k]

func _kolo(k):
	for mi in [k] + k.find_children("*", "MeshInstance3D", true, false):
		if mi is MeshInstance3D and mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var m = mi.get_active_material(i)
				if not m is StandardMaterial3D:
					continue
				if m.has_meta("ciste"):
					m = m.get_meta("ciste")
				# material kola sdili i karoserie, proto zasnezena kopie
				if ted == 3 and not kolo_m.has(m):
					var x = m.duplicate()
					x.next_pass = m_kolo
					x.set_meta("ciste", m)
					kolo_m[m] = x
				mi.set_surface_override_material(i, kolo_m[m] if ted == 3 else m)

func vuz_npc(m, typ, lak, znova = false):
	if not znova:
		npc_l = npc_l.filter(func(x): return is_instance_valid(x[0]))
		npc_l.append([m, typ, lak])
	else:
		lak.next_pass = null
		lak_npc(lak)
	for k in m.get_children():
		if str(k.name).begins_with("Kolo"):
			_kolo(k)
	var a = m.get_node_or_null("Kolo_PL")
	var b = m.get_node_or_null("Kolo_ZL")
	if ted == 3 and a != null and b != null:
		lak.next_pass = _spina(typ, [a.position, b.position], m_snih_n)
	H.rek.na_npc(m, typ, lak)

func _nah(k):
	# pro dany den vzdy stejne nahodne cislo
	var x = sin(float(H.vlaky.den) * 12.9898 + k * 78.233) * 43758.5453
	return x - floor(x)

func namrzlo():
	# led na trolejich: v zime skoro kazdy druhy den
	if ted != 3:
		return false
	return _nah(3) < 0.45

func vyluka():
	# linky, ktere jezdi po troleji, ma dnes nahradni autobus
	return ted != 4 and (namrzlo() or _nah(8) < 0.12)

func _ranni_zprava():
	if psal == H.vlaky.den or H.vlaky.cas < 210.0:
		return
	psal = H.vlaky.den
	if namrzlo():
		H.tel.napis("ŠÉF", "Troleje jsou namrzlé. Trolejbusy bez baterie dneska nahrazují autobusy, protože by na ledu ztrácely proud. Tvojí 25 to nevadí, má parciální pohon. Vyjeď a za každou zastávku máš zimní bonus.")
	elif vyluka():
		H.tel.napis("ŠÉF", "Opravuje se trolejové vedení, takže místo některých trolejbusů jezdí náhradní autobusy. S 25 můžeš jezdit normálně.")

func _vuz(v, hned = false):
	# snih na karoserii, mlha a voda na sklech
	var sn = _snih_vozu(v)
	var rek = H.rek.moje if v.druh != "auto" and H.rek.je(H.rek.moje) else -1
	var kl = "%d %s %d %d %s" % [ted, v.get_child_count(), rek, H.rek.verze, v.barva.to_html()]
	if not hned and v.get_meta("sez", "") == kl:
		return
	v.set_meta("sez", kl)
	for k in ["Kolo_PL", "Kolo_PP", "Kolo_ZL", "Kolo_ZP"]:
		var q = v.find_child(k, true, false)
		if q != null:
			_kolo(q)
	var hot = {}                 # lak sdili karoserie s kapotou, plati to, co ma karoserie
	var Q = v.find_children("*", "MeshInstance3D", true, false)
	Q.sort_custom(func(a, b): return a.name == "Karoserie" and b.name != "Karoserie")
	for mi in Q:
		if mi.mesh == null:
			continue
		for i in range(mi.mesh.get_surface_count()):
			var m = mi.get_active_material(i)
			if not m is StandardMaterial3D:
				continue
			var nm = m.resource_name
			var or_ = mi.mesh.surface_get_material(i)
			if or_ != null and nm == "":
				nm = or_.resource_name
			var telo = mi.name == "Karoserie"
			var na_sklo = nm in ["sklo", "sklo_tmave"]
			if nm in ["lak", "lak2"] or rek >= 0 and (telo and nm == "guma_plast" or na_sklo and mi.name == "Skla") or m.has_meta("rek"):
				if m == or_:         # spolecny material modelu: tenhle vuz potrebuje vlastni
					m = m.duplicate()
					mi.set_surface_override_material(i, m)
				var dal : Variant = null
				if na_sklo:
					dal = m_sklo
				elif ted == 3 and nm != "guma_plast":
					dal = _spina(v.typ, _osy(v), sn, str(v.get_instance_id())) if telo else sn
				if nm == "lak" and telo and H.nater.je_dp(v.typ, m.albedo_color):
					dal = H.nater.bus_mat(v.typ, dal, true)
				if rek >= 0 and (telo or na_sklo):
					m.set_meta("rek", true)
					dal = H.rek.mat(v.typ, rek, dal)
				if telo or not hot.has(m):
					m.next_pass = dal
					hot[m] = true
			elif na_sklo:
				m.next_pass = m_sklo

func _snih_vozu(v):
	# kazdy muj vuz ma vlastni vrstvu snehu, aby mohla roztat
	if not v.has_meta("snm"):
		var m = _sh(S_CEPICE)
		m.set_shader_parameter("lok", true)
		v.set_meta("snm", m)
		v.set_meta("sneh", 0.0 if pod_strechou(v.global_position) else 1.0)
	v.get_meta("snm").set_shader_parameter("mnoz", v.get_meta("sneh"))
	return v.get_meta("snm")

func _taje(v):
	if ted != 3:
		return
	# bezici motor a topeni vuz zahrivaji, v hale taje taky; zaparkovany venku se zase zasypava
	var s = v.get_meta("sneh", 1.0)
	if pod_strechou(v.global_position):
		s -= 0.4 / 60.0
	elif v.bezi:
		s -= 0.4 / 110.0
	else:
		s += 0.4 / 100.0 * pada
	v.set_meta("sneh", clampf(s, 0.0, 1.0))
	v.get_meta("snm").set_shader_parameter("mnoz", v.get_meta("sneh"))

func _osy(v):
	# kde jsou v modelu napravy (kolo se mohlo pri nehode ztratit, proto se pamatuji)
	if not osy_m.has(v.typ):
		var s = load("res://models/" + v.typ + ".glb").instantiate()
		var a = s.find_child("Kolo_PL", true, false)
		var b = s.find_child("Kolo_ZL", true, false)
		osy_m[v.typ] = [a.position, b.position]
		s.free()
	return osy_m[v.typ]

func skla(k):
	# vlak: snih na strese, namraza na skrini a podvozku, zamlzena a mokra okna
	for mi in k.find_children("Telo", "MeshInstance3D", true, false):
		for i in range(mi.mesh.get_surface_count()):
			var m = mi.get_active_material(i)
			if not m is StandardMaterial3D or vlak_m.has(m):
				continue
			var nm = m.resource_name
			if m.transparency != 0 and m.albedo_color.a < 0.9:
				vlak_m[m] = true
			elif m.transparency == 0 and not nm.begins_with("interier") and not nm.begins_with("strop") and not nm.begins_with("reflektor") and not nm.begins_with("koncove"):
				vlak_m[m] = false
	_vlaky_snih()

func _vlaky_snih():
	for m in vlak_m:
		m.next_pass = m_sklo if vlak_m[m] else (m_vlak if ted == 3 else null)

# ------------------------------------------------------------ POCASI
func sila_ted():
	if ted == 4:
		return 0.0
	if poc != null:
		return poc
	var W = H.vlaky
	var G = RandomNumberGenerator.new()
	G.seed = int(W.den) * 131 + int(W.cas / 120.0) * 17 + 5
	if G.randf() > [0.28, 0.12, 0.4, 0.72][ted]:
		return 0.0
	return G.randf_range(0.45, 1.0)

func _krabice(R, T, c, h):
	# prevracena matice kvadru: strela sem nesmi
	var t = T * Transform3D(Basis.from_scale(h), c)
	if absf(t.basis.determinant()) < 0.000001:      # schovany vuz ma nulovou velikost
		return
	var x = t.affine_inverse()
	for i in range(3):
		R.append(Vector4(x.basis.x[i], x.basis.y[i], x.basis.z[i], x.origin[i]))

func _box(typ):
	var a = Vector3.ONE * 1e9
	var b = -a
	for q in H.vlaky.Vozidlo.TYPY[typ]["box"]:
		a = a.min(Vector3(q[0], q[1], q[2]))
		b = b.max(Vector3(q[3], q[4], q[5]))
	return [(a + b) * 0.5 - Vector3(0, 0.3, 0), (b - a) * 0.5 + Vector3(0.12, 0.42, 0.12)]

func _process(_d):
	if pad == null or not pad.visible:
		return
	var cam = get_viewport().get_camera_3d()
	if cam == null:
		return
	var k = cam.global_position
	pm.set_shader_parameter("kam", k)
	var R = PackedVector4Array()
	var MDL = Transform3D(H.vlaky.Vozidlo.MDL, Vector3.ZERO)
	for v in H.vozy.values():
		if v.global_position.distance_to(k) < 24.0:
			var q = _box(v.typ)
			_krabice(R, v.global_transform * MDL, q[0], q[1])
			if v.cl2 != null:
				_krabice(R, v.cl2.global_transform, Vector3(-3.9, 1.4, 0), Vector3(4.6, 1.95, 1.4))
	if H.vlaky.jedu != null and H.vlaky.jedu.has("tram"):
		for c in H.vlaky.jedu["tram"]["cl"]:
			_krabice(R, c["tel"].global_transform * c["tel"].get_child(0).transform, Vector3(0, 0, 0), c["tel"].get_child(0).shape.size * 0.5)
	if H.vlaky.jedu != null:
		for v in H.vlaky.vlaky:
			for a in v["auta"]:
				if a["b"].global_position.distance_to(k) < 26.0 and R.size() < 45:
					_krabice(R, a["b"].global_transform, Vector3(0, 2.1, 0), Vector3(1.6, 2.5, a["q"][2] * 0.5 + 0.7))
	for n in H.vlaky.npc:
		if n["b"].global_position.distance_to(k) < 14.0 and R.size() < 45:
			var q = _box(n["typ"])
			_krabice(R, n["b"].global_transform * MDL, q[0], q[1])
	for b in haly:
		if b.grow(20.0).has_point(k) and R.size() < 45:
			_krabice(R, Transform3D.IDENTITY, b.get_center(), b.size * 0.5)
	pm.set_shader_parameter("n", R.size() / 3)
	while R.size() < 48:
		R.append(Vector4.ZERO)
	pm.set_shader_parameter("r", R)
	pm.set_shader_parameter("kryt", kryto)

func krok(d):
	if ted >= 0:
		_otisky()
	if ted < 0:
		nastav()
		if H.vlaky.cas_r < 5.0 and ted != 4:
			H.zprava({3: "Je zima: na silnici to klouže, jezdi pomaleji. Vlaky mívají zpoždění kvůli námraze.", 1: "Je léto: lidé jezdí na dovolenou, čekej plné silnice i zastávky.", 0: "Je jaro, všude klid.", 4: "", 2: "Je podzim, sezóna skončila a na silnicích je klid."}[ted], 6.0)
	# vlaky v zime nabiraji zpozdeni pomalu a rovnomerne, at se nepotkaji jinde
	var cil = 0.0
	if ted == 3:
		cil = 3.0 + float((int(H.vlaky.den) * 5) % 9)
	namraza = move_toward(namraza, cil, d * 0.05)
	t -= d
	if t > 0.0:
		return
	t = 0.4
	_ranni_zprava()
	var s = sila_ted()
	pada = move_toward(pada, s, 0.1) if poc == null else s
	mrak = move_toward(mrak, (0.55 if ted == 3 else 0.9) * minf(1.0, s * 1.4), 0.04)
	var typ = 0 if ted == 3 else (1 if pada > 0.02 or ted != 2 else 2)
	var sila = pada if typ != 2 else 0.05
	pad.visible = sila > 0.02 and not H.stavi
	pm.set_shader_parameter("typ", typ)
	pm.set_shader_parameter("sila", sila)
	pm.set_shader_parameter("svetlo", 1.0 - 0.62 * [0.0, 0.5, 1.0, H.vlaky.tma][H.noc])
	pad.multimesh.visible_instance_count = 220 if H.easy else [500, 900, 1500][H.kval]
	m_sklo.set_shader_parameter("voda", pada if typ == 1 else (pada * 0.25 if ted == 3 else 0.0))
	m_sklo.set_shader_parameter("mlha", 0.8 if ted == 3 else (0.65 * pada if typ == 1 else 0.0))
	# mokry asfalt je tmavsi
	if ted != 3:
		for m in zeme:
			if zeme[m][0] in ["zem_asfalt", "zem_kocky"]:
				m.albedo_color = zeme[m][2] * lerpf(1.0, 0.68, pada)
				m.roughness = lerpf(1.0, 0.45, pada)
	# strecha nad hlavou (mimo vozy): pod ni nesnezi
	kryto = 0.0
	if H.v_aute == null and H.vlaky.jedu == null:
		var k = H.hrac.global_position + Vector3(0, 1.7, 0)
		if not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(k, k + Vector3(0, 9, 0), 1)).is_empty() and not pod_strechou(k):
			kryto = 5.0
	for v in H.vozy.values():
		_vuz(v)
		_taje(v)

func trenie():
	# jak moc drzi pneumatiky
	return 0.6 if ted == 3 else 1.0 - 0.18 * pada

# ------------------------------------------------------------ PLUH A DOVOLENKARI
func pluh():
	var n = H.vlaky._npc_novy("p20", Color(0.95, 0.45, 0.05))
	var b = n["b"]
	for mi in b.find_children("*", "MeshInstance3D", true, false):
		if not str(mi.name).begins_with("Kolo"):
			mi.visible = false
	var o = Color(0.95, 0.42, 0.04)
	var kv = func(p, v, c, rx = 0.0, ry = 0.0):
		var m = MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = v
		m.material_override = c if c is Material else H._barva(c)
		m.position = p
		m.rotation = Vector3(rx, ry, 0)
		m.visibility_range_end = 210.0
		b.add_child(m)
		return m
	var lak = H._barva(o)
	lak.next_pass = m_snih
	kv.call(Vector3(0, 0.75, 0.4), Vector3(1.1, 0.35, 10.0), Color(0.16, 0.16, 0.17))
	kv.call(Vector3(0, 1.55, -3.9), Vector3(2.4, 1.5, 2.2), lak)
	kv.call(Vector3(0, 2.7, -3.7), Vector3(2.3, 0.95, 1.8), Color(0.12, 0.16, 0.2))
	kv.call(Vector3(0, 3.22, -3.7), Vector3(2.4, 0.14, 2.0), lak)
	kv.call(Vector3(0, 2.0, 1.4), Vector3(2.4, 1.7, 7.2), lak)
	kv.call(Vector3(0, 2.9, 1.4), Vector3(2.1, 0.3, 6.8), Color(0.88, 0.88, 0.85))
	kv.call(Vector3(0, 0.95, 5.3), Vector3(1.5, 0.6, 0.6), Color(0.3, 0.3, 0.32))
	kv.call(Vector3(0, 0.62, -6.0), Vector3(3.3, 1.05, 0.12), Color(0.95, 0.75, 0.1), 0.25, 0.32)
	kv.call(Vector3(0, 0.16, -5.95), Vector3(3.3, 0.16, 0.2), Color(0.2, 0.2, 0.22), 0.25, 0.32)
	for x in [-0.95, 0.95]:
		var l = kv.call(Vector3(x * 0.85, 1.1, -5.03), Vector3(0.32, 0.22, 0.06), Color(1, 0.97, 0.85))
		l.material_override.emission_enabled = true
		l.material_override.emission = Color(1, 0.95, 0.8)
		var m = kv.call(Vector3(x, 3.42, -3.7), Vector3(0.26, 0.26, 0.26), Color(1, 0.55, 0.05))
		m.material_override.emission_enabled = true
		m.material_override.emission = Color(1, 0.5, 0.02)
		m.material_override.emission_energy_multiplier = 4.0
		n["maj"] = n.get("maj", []) + [m]
	var l = H.mesto._lab(b, "ÚDRŽBA SILNIC", Vector3(1.23, 2.1, 1.4), PI * 0.5, 0.6, Color.WHITE)
	l.visibility_range_end = 60.0
	l = H.mesto._lab(b, "ÚDRŽBA SILNIC", Vector3(-1.23, 2.1, 1.4), -PI * 0.5, 0.6, Color.WHITE)
	l.visibility_range_end = 60.0
	# odletujici snih od radlice
	var c = CPUParticles3D.new()
	c.mesh = SphereMesh.new()
	c.mesh.radius = 0.09
	c.mesh.height = 0.18
	c.mesh.radial_segments = 6
	c.mesh.rings = 3
	c.mesh.material = H._barva(Color(0.95, 0.97, 1.0))
	c.amount = 40
	c.lifetime = 0.8
	c.local_coords = false
	c.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	c.emission_box_extents = Vector3(1.2, 0.1, 0.2)
	c.direction = Vector3(1, 0.7, -0.3)
	c.spread = 18.0
	c.initial_velocity_min = 2.5
	c.initial_velocity_max = 5.0
	c.visibility_range_end = 70.0
	b.add_child(c)
	c.position = Vector3(0.9, 0.4, -6.0)
	n["bus"] = false
	n["pluh"] = c
	n["vmax"] = 7.0
	return n

func kufry(n):
	# dovolenkari maji na strese zavazadla
	var q = _box(n["typ"])
	var y = q[0].y + q[1].y - 0.12
	var i = 0
	for c in [Color(0.5, 0.25, 0.12), Color(0.15, 0.3, 0.5), Color(0.75, 0.2, 0.15)]:
		var m = MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = Vector3(0.95, 0.24, 0.42)
		m.material_override = H._barva(c)
		m.position = Vector3(0, y + 0.14, -0.1 + i * 0.46)
		m.visibility_range_end = 120.0
		n["b"].add_child(m)
		i += 1

func npc_krok(n):
	if n.has("maj"):
		var a = fmod(H.vlaky.cas_r, 0.7) < 0.35
		n["maj"][0].visible = a
		n["maj"][1].visible = not a
		n["pluh"].emitting = n["v"] > 1.0
