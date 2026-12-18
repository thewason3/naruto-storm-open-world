extends Control

const INK = Color("10121af2")
const BRONZE = Color("966437")
const GOLD = Color("f8cf80")
const IVORY = Color("fff2d5")
const MUTED = Color("c7c0b4")
const SKILLS = [
	["combo","J","Combo","3 golpes"],
	["rasengan","K","Rasengan","35 CH"],
	["dash","X","Esquiva","15 CH"],
	["charge","C","Cargar","Mantén"],
	["jump","Espacio","Salto","× 2"],
	["run","Shift","Carrera","Mantén"]
]
var icons = {}
var game
var font = ThemeDB.fallback_font

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for skill in SKILLS:
		icons[skill[0]] = load("res://ui/"+skill[0]+".svg")
	icons.crest = load("res://ui/crest.svg")

func plate(x,y,w,h,fill=INK,border=BRONZE,r=6):
	var box = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(1)
	box.set_corner_radius_all(r)
	draw_style_box(box,Rect2(x,y,w,h))

func word(msg,x,y,w,px=15,tint=IVORY,align=HORIZONTAL_ALIGNMENT_CENTER):
	var pos = Vector2(x,y)
	draw_string_outline(font,pos,msg,align,w,px,3,Color("090b11"))
	draw_string(font,pos,msg,align,w,px,tint)

func bar(x,y,v,col,caption):
	plate(x,y,232,21,Color("090e18"),BRONZE,3)
	var width = 228*clampf(v/100.0,0,1)
	draw_rect(Rect2(x+2,y+2,width,17),col)
	draw_rect(Rect2(x+2,y+2,width,6),Color(1,1,1,0.19))
	for j in range(1,10):
		draw_rect(Rect2(x+2+j*22.8,y+2,1,17),Color(0,0,0,0.3))
	word(caption,x+8,y+15,100,12,IVORY,HORIZONTAL_ALIGNMENT_LEFT)
	word("%d / 100"%v,x+102,y+15,120,12,IVORY,HORIZONTAL_ALIGNMENT_RIGHT)

func _draw():
	if not game or not game.active: return
	var g = game
	plate(39,24,311,96)
	plate(42,27,305,90,Color("181d29"),Color("53412d"))
	word("NARUTO",111,50,141,18,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
	word("KONOHA",255,49,76,12,MUTED)
	bar(103,58,g.hp,Color("b43132"),"VIDA")
	bar(103,84,g.chakra,Color("1379b2"),"CHAKRA")
	var center = Vector2(64,72)
	draw_circle(center,48,INK)
	for i in 32:
		var u = Vector2.from_angle(TAU*i/32)
		draw_line(center+u*41,center+u*(47 if i%4==0 else 44),GOLD,2,true)
	draw_circle(center,41,BRONZE)
	draw_circle(center,39,GOLD)
	draw_circle(center,37,INK)
	for y in range(-34,35):
		var dx = floor(sqrt(35*35-y*y))
		draw_texture_rect_region(icons.crest,Rect2(64-dx,72+y,dx*2,1),Rect2((35-dx)*192/70.0,(35+y)*192/70.0,dx*384/70.0,192/70.0))
	plate(923,24,333,127)
	plate(927,28,325,119,Color("181d29"),Color("53412d"))
	word("RANGO   D",945,51,90,13,GOLD,HORIZONTAL_ALIGNMENT_LEFT)
	word("LA RUTA DE LOS SELLOS",1030,51,205,14)
	draw_line(Vector2(942,61),Vector2(1237,61),BRONZE,1)
	var lines = g.objective.split("\n")
	for i in lines.size():
		word(lines[i],932,84+i*22,315,16 if i==0 else 14,IVORY if i==0 else GOLD)
	word("%.1f s     /     Récord   %.1f s"%[g.elapsed,g.best],933,137,313,13,MUTED)
	plate(526,20,228,32)
	word("Q    ‹     CÁMARA     ›    E",526,42,228,15,GOLD)
	plate(355,576,570,132)
	plate(359,580,562,124,Color("181b26"),Color("58432d"))
	for i in SKILLS.size():
		var skill = SKILLS[i]
		var x = 385+i*89
		var cooldown = g.attack if i<2 else (g.dodge if i==2 else 0.0)
		var blocked = (i==1 and g.chakra<35) or (i==2 and g.chakra<15) or (i==4 and g.jumps>=2)
		var pressed = Input.is_key_pressed([KEY_J,KEY_K,KEY_X,KEY_C,KEY_SPACE,KEY_SHIFT][i])
		plate(x-4,589,73,73,Color("2a2020"),GOLD if pressed else BRONZE)
		draw_texture_rect(icons[skill[0]],Rect2(x,593,65,65),false)
		if cooldown>0 or blocked:
			draw_rect(Rect2(x,593,65,65),Color("10111bc0"))
			word("%.1f"%cooldown if cooldown>0 else "—",x,640,65,22)
		plate(x+8,583,49,21,GOLD if pressed else INK,GOLD,4)
		word(skill[1],x+8,598,49,12)
		word(skill[2],x-12,678,89,14,IVORY)
		word(skill[3],x-12,696,89,12,Color("88dfff") if i in [1,2] else MUTED)
	plate(22,641,222,62)
	word("WASD   Mover     F   Hablar",22,666,222,14)
	word("H   Ocultar     R   Reiniciar",22,689,222,14,MUTED)
	plate(1036,641,222,62)
	var hint = "Shift + W    Trepar"
	if g.climbing: hint = "Trepando    −16 CH/s"
	elif g.water_step: hint = "Sobre el agua    −10 CH/s"
	elif Vector2(g.hero.position.x-16,g.hero.position.z-73).length()<9: hint = "Shift    Correr sobre agua"
	word(hint,1036,666,222,14,GOLD)
	word("Rueda   Acercar / alejar",1036,689,222,14,MUTED)
	var area = g.zone
	if area.is_empty():
		var pos = g.hero.position
		if pos.z>103: area = "Ribera sur"
		elif pos.x < -50: area = "Barrio Uchiha"
		elif pos.x > 50: area = "Artesanos"
		elif pos.z < 18: area = "Distrito del Hokage"
		else: area = "Mercado central"
	plate(477,59,326,29)
	word(area+"    ·    M  Mapa    N  Luz",479,79,322,14,GOLD)
	if g.map_open: village_map(g)

func village_map(g):
	plate(249,29,782,654,Color("141922fa"),GOLD,12)
	word("K O N O H A     /     GUÍA DE LA ALDEA",274,67,732,22,GOLD)
	var origin = Vector2(640,204)
	var scale_map = 2.45
	plate(379,99,522,461,Color("393c39"),BRONZE)
	draw_rect(Rect2(383,origin.y+104*scale_map,514,28),Color("388692"))
	for x in [-72,-36,0,36,72]:
		draw_rect(Rect2(origin.x+x*scale_map-5,origin.y+103*scale_map,10,33),GOLD)
	for pair in g.district.paths:
		var a = origin + Vector2(pair[0].x,pair[0].z)*scale_map
		var b = origin + Vector2(pair[1].x,pair[1].z)*scale_map
		draw_line(a,b,GOLD,3)
	for house in g.district.buildings:
		var center = origin+Vector2(house.pos.x,house.pos.z)*scale_map
		draw_rect(Rect2(center-Vector2(12,10),Vector2(24,20)),Color("b4523b"))
		draw_rect(Rect2(center+Vector2(-3,8),Vector2(6,4)),IVORY)
		var key = ["HOKAGE","ACADEMIA","ICHIRAKU","HOSPITAL","SALA UCHIHA","DOJO"].find(house.name)
		if key>=0: word(str(key+1),center.x-12,center.y+6,24,15)
	var pos = g.hero.position
	var dot = origin+Vector2(pos.x,pos.z)*scale_map
	draw_circle(dot,7,INK)
	draw_circle(dot,5,Color("60fffa"))
	draw_line(dot,dot+Vector2.UP.rotated(-g.yaw)*16,Color("60fffa"),3)
	word("1  Hokage      2  Academia      3  Ichiraku      4  Hospital      5  Uchiha      6  Dojo",259,597,762,16)
	word("Dorado   Pasarelas de techo     ·     Blanco   Entradas     ·     Turquesa   Tu posición",259,630,762,15,GOLD)
	word("M    Cerrar mapa",260,661,760,15)
