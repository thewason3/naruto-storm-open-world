extends Control

const INK = Color("10121af2")
const BRONZE = Color("966437")
const GOLD = Color("f8cf80")
const IVORY = Color("fff2d5")
const MUTED = Color("c7c0b4")
const SKILLS = [
	["combo", "1", "Combo", "Suelo/Aire"],
	["launch", "2", "Lanzar", "Aéreo"],
	["rasengan", "3", "Rasengan", "35 CH"],
	["kunai", "4", "Kunai", "5 CH"],
	["dash", "5", "Impulso", "12 CH"],
	["guard", "V", "Bloqueo", "Mantén"],
	["sub", "6", "Tronco", "× 4"],
	["dash", "X", "Esquiva", "15 CH"],
	["charge", "C", "Cargar", "Mantén"],
	["lock", "Tab", "Fijar", "Objetivo"]
]
const DIFF_NAMES = ["GENIN", "CHUNIN", "JONIN"]
var icons = {}
var game
var font = ThemeDB.fallback_font
var click_zones: Array = [] # [{rect: Rect2, action: Callable}]

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for name in ["combo", "launch", "rasengan", "kunai", "dash", "guard", "sub", "charge", "lock", "jump", "run", "crest"]:
		icons[name] = load("res://ui/" + name + ".svg")

func _to_canvas(screen_pos: Vector2) -> Vector2:
	var vp = get_viewport().get_visible_rect().size
	if vp.x <= 0 or vp.y <= 0: return screen_pos
	return Vector2(screen_pos.x * 1280.0 / vp.x, screen_pos.y * 720.0 / vp.y)

func handle_click(screen_pos: Vector2) -> bool:
	if not game or not game.active or not visible: return false
	var pt = _to_canvas(screen_pos)
	for z in click_zones:
		if z.rect.has_point(pt):
			z.action.call()
			return true
	return false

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

func bar(x, y, v, col, caption, w = 232, h = 20, max_v = 100.0):
	plate(x, y, w, h, Color("090e18"), BRONZE, 3)
	var width = (w - 4) * clampf(v / maxf(1.0, max_v), 0, 1)
	draw_rect(Rect2(x + 2, y + 2, width, h - 4), col)
	draw_rect(Rect2(x + 2, y + 2, width, 5), Color(1, 1, 1, 0.19))
	for j in range(1, 10):
		draw_rect(Rect2(x + 2 + j * (w - 4) / 10.0, y + 2, 1, h - 4), Color(0, 0, 0, 0.3))
	word(caption, x + 7, y + h - 5, 100, 11, IVORY, HORIZONTAL_ALIGNMENT_LEFT)
	word("%d / %d" % [int(v), int(max_v)], x + w - 126, y + h - 5, 120, 11, IVORY, HORIZONTAL_ALIGNMENT_RIGHT)

func _draw():
	if not game or not game.active: return
	var g = game
	click_zones.clear()

	# Left player plate (HP, Chakra, Guard, 4 Substitution Logs)
	plate(39, 20, 326, 124)
	plate(42, 23, 320, 118, Color("181d29"), Color("53412d"))
	word("NARUTO", 112, 44, 141, 17, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	word("KONOHA", 268, 43, 76, 12, MUTED)
	bar(104, 51, g.hp, Color("b43132"), "VIDA", 244, 19,g.MAX_HP)
	bar(104, 74, g.chakra, Color("1379b2"), "AGOTADO · C" if g.exhausted else ("SELLOS" if g.seal_time > 0 and g.seal_time < g.SEAL_DURATION else "CHAKRA"), 244, 19)
	var g_col = Color("ff4747") if g.guard_broken > 0.0 else (Color("ffca59") if g.guard_hp < 35.0 else Color("2db5d8"))
	bar(104, 97, g.guard_hp, g_col, "ROTA" if g.guard_broken > 0.0 else "DEFENSA", 244, 15)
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

	# Top center: WoW/Albion Target Frame when an enemy is selected, otherwise camera & zone bar
	if g.locked_enemy != null and g.locked_enemy.alive and g.phase == g.Phase.FIGHT:
		var t = g.locked_enemy
		plate(456, 18, 368, 84, INK, GOLD, 8)
		plate(460, 22, 360, 76, Color("1b1822"), Color("6c4d2f"), 6)
		word("◈  " + t.id_name.to_upper(), 472, 41, 210, 15, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
		word("%d m  ·  Tab cambiar" % int(g.hero.position.distance_to(t.body.position)), 660, 40, 148, 12, MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
		bar(472, 47, t.hp, Color("d43a3a"), "OBJETIVO", 336, 18, t.max_hp)
		var tg_col = Color("ff4747") if t.guard_broken > 0.0 else Color("49c9f0")
		bar(472, 69, t.guard_hp, tg_col, "ROTA" if t.guard_broken > 0.0 else "DEFENSA", 218, 14)
		for i in t.max_subs:
			var spx = 698 + i * 27
			plate(spx, 70, 23, 12, Color("9a6233") if i < t.subs else Color("11141d"), GOLD if i < t.subs else BRONZE, 3)
	else:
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

	var rival = g.locked_enemy
	if rival != null and rival.atk_move == "charge" and rival.atk_timer > 0 and not rival.atk_hit_done:
		plate(456,108,368,32,Color("481921"),Color("ffab54"))
		word("Katon · Muévete de lado o interrumpe",456,128,368,14,GOLD)
		draw_rect(Rect2(460,135,360*(rival.atk_dur-rival.atk_timer)/rival.atk_hit_at,3),Color("ff9e49"))
	elif rival != null and rival.atk_move == "chidori" and rival.atk_timer > 0 and not rival.atk_hit_done:
		plate(456, 108, 368, 28)
		word("Chidori · Esquiva de lado con X", 456, 127, 368, 14, GOLD)
	elif g.feedback_t > 0:
		plate(456, 108, 368, 28)
		word(g.feedback, 456, 127, 368, 14, GOLD)

	# Right mission & clickable AI difficulty / 1v1-1v3 plate
	plate(912, 20, 344, 144)
	plate(916, 24, 336, 136, Color("181d29"), Color("53412d"))
	word("PRÁCTICA" if g.training else "RANGO D", 930, 45, 84, 13, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	word("IA: %s · %s" % [DIFF_NAMES[g.ai_difficulty], "1v3" if g.multi_enemy else "1v1"], 1018, 45, 220, 13, Color("88dfff"), HORIZONTAL_ALIGNMENT_RIGHT)
	draw_line(Vector2(930, 54), Vector2(1240, 54), BRONZE, 1)
	var lines = g.objective.split("\n")
	for i in lines.size():
		word(lines[i], 924, 75 + i * 20, 320, 15 if i == 0 else 13, IVORY if i == 0 else GOLD)
	word("%.1f s   /   Récord %.1f s" % [g.elapsed, g.best], 924, 120, 320, 12, MUTED)

	# Clickable Difficulty + 1v1/1v3 buttons
	for d in 3:
		var bx = 928 + d * 76
		var r = Rect2(bx, 130, 70, 22)
		var active_d = g.ai_difficulty == d
		plate(r.position.x, r.position.y, r.size.x, r.size.y, Color("3c2d1f") if active_d else Color("111520"), GOLD if active_d else BRONZE, 4)
		word(DIFF_NAMES[d], r.position.x, r.position.y + 15, r.size.x, 11, GOLD if active_d else MUTED)
		var d_idx = d
		click_zones.append({"rect": r, "action": func(): g.set_difficulty(d_idx)})
	var rm = Rect2(1158, 130, 82, 22)
	plate(rm.position.x, rm.position.y, rm.size.x, rm.size.y, Color("3b1e24") if g.multi_enemy else Color("111520"), GOLD if g.multi_enemy else BRONZE, 4)
	word("1v3 [G]" if g.multi_enemy else "1v1 [G]", rm.position.x, rm.position.y + 15, rm.size.x, 11, GOLD if g.multi_enemy else IVORY)
	click_zones.append({"rect": rm, "action": func(): g.toggle_multi_enemy()})

	if g.phase != g.Phase.FIGHT:
		plate(482,539,316,39,Color("152638"),GOLD)
		word("B    ·    Practicar contra Sasuke",482,564,316,16,GOLD)
		click_zones.append({"rect":Rect2(482,539,316,39),"action":func(): g.practice()})
	else:
		for i in g.JUTSUS.size():
			var slot = i
			var skill = g.JUTSUS[i]
			var left = 306 + 224*i
			var wait = g.cooldowns[i]
			var ready = wait <= 0 and g.chakra >= skill.cost
			var tint = GOLD if ready else MUTED
			plate(left,533,218,51,Color("151e2d"),GOLD if ready else BRONZE)
			plate(left+7,543,29,30,INK,tint)
			word(str(7+i),left+7,564,29,16,tint)
			var emblem = Vector2(left+60,558)
			if i == 0:
				for n in [-1,1,0]:
					var c = emblem + Vector2(n*10,abs(n)*5)
					var color = Color("ffaf50") if n == 0 else Color("91bdde")
					draw_circle(c-Vector2(0,7),4,color)
					draw_arc(c+Vector2(0,7),7,PI,TAU,12,color,4)
			else:
				if i == 2:
					for j in 4:
						var d = Vector2.RIGHT.rotated(j*PI/2+g.clock)
						draw_colored_polygon(PackedVector2Array([emblem+d*20,emblem+d.orthogonal()*6,emblem-d.orthogonal()*6]),Color("93f7ff"))
				var icon_size = 35 if i == 1 else 20
				draw_texture_rect(icons.rasengan,Rect2(emblem-Vector2.ONE*icon_size/2,Vector2.ONE*icon_size),false)
			word(skill.title,left+80,553,135,13,tint)
			var status = "%.1f s" % wait if wait > 0 else "%d CH" % skill.cost
			word(status,left+80,573,135,12,Color("8ce8ff") if ready else MUTED)
			if wait > 0: draw_rect(Rect2(left+4,579,210*(1-wait/skill.wait),2),Color("64cef7"))
			click_zones.append({"rect":Rect2(left,533,218,51),"action":func(): g.cast_jutsu(slot)})

	# Bottom compact RPG skill bar (10 clickable skills with 1-6 near WASD)
	var bar_w = 780
	var bar_x = (1280 - bar_w) / 2
	plate(bar_x, 592, bar_w, 118)
	plate(bar_x + 4, 596, bar_w - 8, 110, Color("181b26"), Color("58432d"))
	var key_pairs = [
		[KEY_1, KEY_J], [KEY_2, KEY_L], [KEY_3, KEY_K], [KEY_4, KEY_I], [KEY_5, KEY_U],
		[KEY_V, KEY_V], [KEY_6, KEY_Z], [KEY_X, KEY_X], [KEY_C, KEY_C], [KEY_TAB, KEY_TAB]
	]
	for i in SKILLS.size():
		var skill = SKILLS[i]
		var sx = bar_x + 16 + i * 75
		var slot_rect = Rect2(sx - 4, 602, 66, 98)
		var s_idx = i
		click_zones.append({"rect": slot_rect, "action": func(): g.trigger_skill_slot(s_idx)})

		var cooldown = 0.0
		if i in [0, 1, 2]: cooldown = g.attack
		elif i == 3: cooldown = g.kunai_cd
		elif i == 7: cooldown = g.dodge
		var blocked = (i == 2 and g.chakra < 35) or (i == 3 and g.chakra < 5) or (i == 4 and g.chakra < 12) or (i == 6 and g.subs <= 0) or (i == 7 and g.chakra < 15) or (i == 5 and g.guard_broken > 0.0)
		var kp = key_pairs[i]
		var pressed = Input.is_key_pressed(kp[0]) or Input.is_key_pressed(kp[1]) or (i == 5 and g.guarding) or (i == 9 and g.locked_enemy != null)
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
	plate(16, 641, 224, 66)
	word("WASD Mover · F Hablar", 16, 665, 224, 13)
	word("Clic Der Cámara · H/R UI", 16, 688, 224, 13, MUTED)
	plate(1040, 641, 224, 66)
	var hint = "Clic en rival o poderes"
	if g.climbing: hint = "Trepando  −16 CH/s"
	elif g.water_step: hint = "Sobre agua  −10 CH/s"
	elif g.knockdown_t > 0.0: hint = "Espacio  Recuperarse"
	word(hint, 1040, 665, 224, 13, GOLD)
	word("1-6 Poderes · Shift+W Trepar", 1040, 688, 224, 13, MUTED)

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
