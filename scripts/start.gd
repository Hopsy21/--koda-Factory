extends CanvasLayer
# Nacitaci obrazovka: hned po spusteni ukaze obrazek a prubeh, svet se zatim stavi po castech.
const RADY = ["Dveře vozu otevřeš a zavřeš tlačítky vlevo.", "V telefonu můžeš šéfovi napsat vlastními slovy.",
	"Na linku 90 z města domů přijď ve 20:30 nebo ve 22:00.", "Fotku z foťáku můžeš dát na Trolejku.",
	"Kamarád, který jde s tebou, se ve voze sveze.", "Roční období se dá v nastavení vypnout."]
var M = null
var pruh = null
var text = null
var proc = null
var p = 0.0
var cil = 0.05

func _ready():
	layer = 100
	var o = TextureRect.new()
	o.texture = load("res://telefon/s_%s.jpg" % ["namesti", "depo", "t89", "zima", "nadrazi"][randi() % 5])
	o.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	o.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(o)
	o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var g = GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(0.03, 0.05, 0.09, 0.25))
	g.gradient.set_color(1, Color(0.03, 0.05, 0.09, 0.96))
	g.fill_from = Vector2(0.5, 0.25)
	g.fill_to = Vector2(0.5, 0.95)
	var t = TextureRect.new()
	t.texture = g
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(t)
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	v.offset_left = 90
	v.offset_right = -90
	v.offset_top = -230
	v.offset_bottom = -50
	_radek(v, "RYS AUTO FACTORY", 46, Color.WHITE)
	var h = HBoxContainer.new()
	v.add_child(h)
	text = _radek(h, "Načítám hru", 22, Color(0.85, 0.9, 0.95))
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	proc = _radek(h, "0 %", 22, Color(0.85, 0.9, 0.95))
	pruh = ProgressBar.new()
	pruh.show_percentage = false
	pruh.max_value = 1.0
	pruh.step = 0.0
	pruh.custom_minimum_size = Vector2(0, 14)
	for q in [["background", Color(1, 1, 1, 0.18)], ["fill", Color(0.2, 0.75, 0.38)]]:
		var s = StyleBoxFlat.new()
		s.bg_color = q[1]
		s.set_corner_radius_all(7)
		pruh.add_theme_stylebox_override(q[0], s)
	v.add_child(pruh)
	_radek(v, RADY[randi() % RADY.size()], 19, Color(0.7, 0.77, 0.85))
	get_tree().root.disable_3d = true
	preload("res://scripts/denik.gd").zacatek()
	ResourceLoader.load_threaded_request("res://main.tscn")

func _radek(u, s, vel, c):
	var l = Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", vel)
	l.add_theme_color_override("font_color", c)
	u.add_child(l)
	return l

func _process(delta):
	p = move_toward(p, cil, delta * 0.08 if M == null else 1.0)
	pruh.value = p
	proc.text = "%d %%" % int(p * 100.0)
	if M == null and ResourceLoader.load_threaded_get_status("res://main.tscn") == ResourceLoader.THREAD_LOAD_LOADED:
		M = ResourceLoader.load_threaded_get("res://main.tscn").instantiate()
		M.nacita = self
		M.process_mode = Node.PROCESS_MODE_DISABLED
		get_tree().root.add_child(M)

func krok(k, s):
	text.text = s
	cil = k
	p = k
	pruh.value = k
	proc.text = "%d %%" % int(k * 100.0)
	await get_tree().process_frame
	await get_tree().process_frame

func hotovo():
	await krok(0.97, "Připravuji grafiku, po instalaci to poprvé trvá déle")
	get_tree().current_scene = M
	M.process_mode = Node.PROCESS_MODE_INHERIT
	get_tree().root.disable_3d = false
	for i in range(3):         # prvni snimky sveta jsou pomale, schova je obrazek
		await get_tree().process_frame
	queue_free()

func _notification(w):
	if w == NOTIFICATION_APPLICATION_PAUSED:       # odchod do pozadi behem nacitani neni pad
		preload("res://scripts/denik.gd").v_poradku()
