extends Control

const INK = Color("10121af2")
const BRONZE = Color("966437")
const GOLD = Color("f8cf80")
const IVORY = Color("fff2d5")
const MUTED = Color("c7c0b4")
const SKILLS = [
	["combo", "J", "Combo", "Suelo/Aire"],
	["launch", "L", "Lanzar", "Aéreo"],
	["rasengan", "K", "Rasengan", "35 CH"],
	["kunai", "I", "Kunai", "5 CH"],
	["dash", "U", "Impulso", "12 CH"],
	["guard", "V", "Bloqueo", "Mantén"],
	["sub", "Z", "Tronco", "× 4"],
	["dash", "X", "Esquiva", "15 CH"],
	["charge", "C", "Cargar", "Mantén"],
	["lock", "Tab", "Fijar", "Objetivo"]
]
const DIFF_NAMES = ["GENIN", "CHUNIN", "JONIN"]
var icons = {}
var game
var font = ThemeDB.fallback_font

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for name in ["combo", "launch", "rasengan", "kunai", "dash", "guard", "sub", "charge", "lock", "jump", "run", "crest"]:
		icons[name] = load("res://ui/" + name + ".svg")

func plate(x, y, w, h, fill = INK, border = BRONZE, r = 6):
	var box = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(1)
	box.set_corner_radius_all(r)
	draw_style_box(box, Rect2(x, y, w, h))

func word(msg, x, y, w, px = 15, tint = IVORY, align = HORIZONTAL_ALIGNMENT_CENTER):
	var pos = Vector2(x, y)
	draw_string_outline(font, pos, msg, align, w, px, 3, Color("090b11"))
	draw_string(font, pos, msg, align, w, px, tint)

func bar(x, y, v, col, caption, w = 232, h = 20):
	plate(x, y, w, h, Color("090e18"), BRONZE, 3)
	var width = (w - 4) * clampf(v / 100.0, 0, 1)
	draw_rect(Rect2(x + 2, y + 2, width, h - 4), col)
	draw_rect(Rect2(x + 2, y + 2, width, 5), Color(1, 1, 1, 0.19))
	for j in range(1, 10):
		draw_rect(Rect2(x + 2 + j * (w - 4) / 10.0, y + 2, 1, h - 4), Color(0, 0, 0, 0.3))
	word(caption, x + 7, y + h - 5, 100, 11, IVORY, HORIZONTAL_ALIGNMENT_LEFT)
	word("%d / 100" % v, x + w - 126, y + h - 5, 120, 11, IVORY, HORIZONTAL_ALIGNMENT_RIGHT)

func _draw():
	if not game or not game.active: return
	var g = game
	# Left player plate (HP, Chakra, Guard, 4 Substitution Logs)
	plate(39, 20, 326, 124)
	plate(42, 23, 320, 118, Color("181d29"), Color("53412d"))
	word("NARUTO", 112, 44, 141, 17, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	word("KONOHA", 268, 43, 76, 12, MUTED)
	bar(104, 51, g.hp, Color("b43132"), "VIDA", 244, 19)
	bar(104, 74, g.chakra, Color("1379b2"), "CHAKRA", 244, 19)
	var g_col = Color("ff4747") if g.guard_broken > 0.0 else (Color("ffca59") if g.guard_hp < 35.0 else Color("2db5d8"))
	bar(104, 97, g.guard_hp, g_col, "ROTA" if g.guard_broken > 0.0 else "DEFENSA", 244, 15)
	# 4 Substitution log pips
	word("TRONCOS", 104, 130, 74, 11, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	for i in g.max_subs:
		var px = 180 + i * 42
		var active_sub = i < g.subs
		plate(px, 118, 36, 14, Color("9a6233") if active_sub else Color("11141d"), GOLD if active_sub else BRONZE, 3)
		if active_sub:
			draw_rect(Rect2(px + 3, 121, 30, 3), Color("e5be8a"))

	var center = Vector2(64, 76)
	draw_circle(center, 46, INK)
	for i in 32:
		var u = Vector2.from_angle(TAU * i / 32)
		draw_line(center + u * 39, center + u * (45 if i % 4 == 0 else 42), GOLD, 2, true)
	draw_circle(center, 39, BRONZE)
	draw_circle(center, 37, GOLD)
	draw_circle(center, 35, INK)
	for y in range(-32, 33):
		var dx = floor(sqrt(33 * 33 - y * y))
		draw_texture_rect_region(icons.crest, Rect2(64 - dx, 76 + y, dx * 2, 1), Rect2((33 - dx) * 192 / 66.0, (33 + y) * 192 / 66.0, dx * 384 / 66.0, 192 / 66.0))

	# Right mission & difficulty plate
	plate(912, 20, 344, 140)
	plate(916, 24, 336, 132, Color("181d29"), Color("53412d"))
	word("RANGO D", 932, 46, 86, 13, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	word("IA: %s  ·  %s" % [DIFF_NAMES[g.ai_difficulty], "1v3" if g.multi_enemy else "1v1"], 1020, 46, 220, 13, Color("88dfff"), HORIZONTAL_ALIGNMENT_RIGHT)
	draw_line(Vector2(930, 55), Vector2(1240, 55), BRONZE, 1)
	var lines = g.objective.split("\n")
	for i in lines.size():
		word(lines[i], 924, 78 + i * 21, 320, 15 if i == 0 else 13, IVORY if i == 0 else GOLD)
	word("%.1f s   /   Récord %.1f s" % [g.elapsed, g.best], 924, 126, 320, 12, MUTED)
	word("1/2/3 Dificultad    ·    G Modo %s" % ("1v1" if g.multi_enemy else "1v3"), 924, 146, 320, 12, GOLD)

	# Top center camera & zone bar
	plate(526, 18, 228, 30)
	word("Q   ‹   CÁMARA   ›   E", 526, 38, 228, 14, GOLD)
	var area = g.zone
	if area.is_empty():
		var pos = g.hero.position
		if pos.z > 103: area = "Ribera sur"
		elif pos.x < -50: area = "Barrio Uchiha"
		elif pos.x > 50: area = "Artesanos"
		elif pos.z < 18: area = "Distrito del Hokage"
		else: area = "Mercado central"
	plate(468, 54, 344, 28)
	word(area + "   ·   M Mapa   N Luz", 470, 73, 340, 13, GOLD)

	# Bottom compact RPG skill bar (10 skills)
	var bar_w = 780
	var bar_x = (1280 - bar_w) / 2
	plate(bar_x, 592, bar_w, 118)
	plate(bar_x + 4, 596, bar_w - 8, 110, Color("181b26"), Color("58432d"))
	var key_codes = [KEY_J, KEY_L, KEY_K, KEY_I, KEY_U, KEY_V, KEY_Z, KEY_X, KEY_C, KEY_TAB]
	for i in SKILLS.size():
		var skill = SKILLS[i]
		var sx = bar_x + 16 + i * 75
		var cooldown = 0.0
		if i in [0, 1, 2]: cooldown = g.attack
		elif i == 3: cooldown = g.kunai_cd
		elif i == 7: cooldown = g.dodge
		var blocked = (i == 2 and g.chakra < 35) or (i == 3 and g.chakra < 5) or (i == 4 and g.chakra < 12) or (i == 6 and g.subs <= 0) or (i == 7 and g.chakra < 15) or (i == 5 and g.guard_broken > 0.0)
		var pressed = Input.is_key_pressed(key_codes[i]) or (i == 5 and g.guarding) or (i == 9 and g.locked_enemy != null)
		plate(sx - 3, 605, 62, 62, Color("2a2020"), GOLD if pressed else BRONZE)
		draw_texture_rect(icons[skill[0]], Rect2(sx, 608, 56, 56), false)
		if cooldown > 0.0 or blocked:
			draw_rect(Rect2(sx, 608, 56, 56), Color("10111bc0"))
			word("%.1f" % cooldown if cooldown > 0.0 else "—", sx, 646, 56, 18)
		plate(sx + 6, 599, 44, 18, GOLD if pressed else INK, GOLD, 4)
		word(skill[1], sx + 6, 612, 44, 11)
		word(skill[2], sx - 9, 681, 74, 12, IVORY)
		var sub_txt = ("× %d" % g.subs) if i == 6 else skill[3]
		word(sub_txt, sx - 9, 697, 74, 11, Color("88dfff") if i in [2, 3, 4, 7] else MUTED)

	# Bottom left & right quick control hints
	plate(16, 641, 220, 66)
	word("WASD Mover   F Hablar", 16, 665, 220, 13)
	word("H Ocultar   R Reiniciar", 16, 688, 220, 13, MUTED)
	plate(1044, 641, 220, 66)
	var hint = "Shift+W Trepar · Esp ×2"
	if g.climbing: hint = "Trepando  −16 CH/s"
	elif g.water_step: hint = "Sobre agua  −10 CH/s"
	elif g.knockdown_t > 0.0: hint = "Espacio  Recuperarse"
	word(hint, 1044, 665, 220, 13, GOLD)
	word("Rueda Zoom · Clic Der Bloq", 1044, 688, 220, 13, MUTED)

	if g.map_open: village_map(g)

func village_map(g):
	plate(249, 29, 782, 654, Color("141922fa"), GOLD, 12)
	word("K O N O H A     /     GUÍA DE LA ALDEA", 274, 67, 732, 22, GOLD)
	var origin = Vector2(640, 204)
	var scale_map = 2.45
	plate(379, 99, 522, 461, Color("393c39"), BRONZE)
	draw_rect(Rect2(383, origin.y + 104 * scale_map, 514, 28), Color("388692"))
	for x in [-72, -36, 0, 36, 72]:
		draw_rect(Rect2(origin.x + x * scale_map - 5, origin.y + 103 * scale_map, 10, 33), GOLD)
	for pair in g.district.paths:
		var a = origin + Vector2(pair[0].x, pair[0].z) * scale_map
		var b = origin + Vector2(pair[1].x, pair[1].z) * scale_map
		draw_line(a, b, GOLD, 3)
	for house in g.district.buildings:
		var center = origin + Vector2(house.pos.x, house.pos.z) * scale_map
		draw_rect(Rect2(center - Vector2(12, 10), Vector2(24, 20)), Color("b4523b"))
		draw_rect(Rect2(center + Vector2(-3, 8), Vector2(6, 4)), IVORY)
		var key = ["HOKAGE", "ACADEMIA", "ICHIRAKU", "HOSPITAL", "SALA UCHIHA", "DOJO"].find(house.name)
		if key >= 0: word(str(key + 1), center.x - 12, center.y + 6, 24, 15)
	var pos = g.hero.position
	var dot = origin + Vector2(pos.x, pos.z) * scale_map
	draw_circle(dot, 7, INK)
	draw_circle(dot, 5, Color("60fffa"))
	draw_line(dot, dot + Vector2.UP.rotated(-g.yaw) * 16, Color("60fffa"), 3)
	word("1  Hokage      2  Academia      3  Ichiraku      4  Hospital      5  Uchiha      6  Dojo", 259, 597, 762, 16)
	word("Dorado   Pasarelas de techo     ·     Blanco   Entradas     ·     Turquesa   Tu posición", 259, 630, 762, 15, GOLD)
	word("M    Cerrar mapa", 260, 661, 760, 15)
