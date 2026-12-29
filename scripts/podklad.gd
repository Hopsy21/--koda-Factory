extends Control
# tmava desticka presne pod textem popisku (misto obrysu pismen)
var l: Label = null
var vlevo = 0.0              # misto navic vlevo (sipka navigace)
var barva = Color(0.055, 0.065, 0.075, 0.68)
var prouzek = null           # barevny prouzek vlevo
var _k = ""
var sirka = 0.0

func _ready():
	l = get_parent()
	show_behind_parent = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_d):
	if not l.is_visible_in_tree():
		return
	var k = "%s|%s" % [l.text, l.size]
	if k != _k:
		_k = k
		queue_redraw()

func _draw():
	if l.text.strip_edges() == "":
		sirka = 0.0
		return
	var F = l.get_theme_font("font")
	var v = l.get_theme_font_size("font_size")
	var t = F.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, l.size.x if l.autowrap_mode != TextServer.AUTOWRAP_OFF else -1, v)
	var n = maxi(1, l.get_line_count())
	var h = n * l.get_line_height()
	sirka = minf(t.x, l.size.x) if l.autowrap_mode != TextServer.AUTOWRAP_OFF else t.x
	var x = {0: 0.0, 1: (l.size.x - sirka) * 0.5, 2: l.size.x - sirka}.get(l.horizontal_alignment, 0.0)
	var s = StyleBoxFlat.new()
	s.bg_color = barva
	s.set_corner_radius_all(12)
	var r = Rect2(x - 16 - vlevo, -7, sirka + 32 + vlevo, h + 14)
	draw_style_box(s, r)
	if prouzek != null:
		s = StyleBoxFlat.new()
		s.bg_color = prouzek
		s.set_corner_radius_all(2)
		draw_style_box(s, Rect2(r.position + Vector2(6, 9), Vector2(4, r.size.y - 18)))
