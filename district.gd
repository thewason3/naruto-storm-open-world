extends Node3D

# Local coordinates start at street level. Repeated details share draw calls.
const WOOD = "64372c"
const DARK = "283747"
const RED = "c94527"
const GOLD = "ffb94b"
const PAPER = "fff0c6"
const GLASS = "31556a"
var batches = {}
var buildings = []
var paths = []
var lights = []
var rng = RandomNumberGenerator.new()
var solids = StaticBody3D.new()
var cube = BoxMesh.new()
var round_mesh = CylinderMesh.new()
var crown = SphereMesh.new()

func part(pos, size, color, mesh = null, angles = Vector3.ZERO):
	if mesh == null: mesh = cube
	var detail = size.length()<3.6 and color != GLASS and not (pos.y>10 and abs(pos.x)<4)
	var cell = Vector3i(floor(pos.x/28),int(detail),floor(pos.z/28))
	if not batches.has(mesh): batches[mesh] = {}
	if not batches[mesh].has(cell): batches[mesh][cell] = []
	batches[mesh][cell].append([Transform3D(Basis.from_euler(angles).scaled_local(size),pos),Color(color)])

func block(pos,size,color):
	part(pos,size,color)
	collider(pos,size)

func collider(pos,size):
	var node = CollisionShape3D.new()
	node.shape = BoxShape3D.new()
	node.shape.size = size
	node.position = pos
	solids.add_child(node)

func flush():
	for mesh in batches:
		for cell in batches[mesh]:
			var mm = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.mesh = mesh
			mm.instance_count = batches[mesh][cell].size()
			for i in mm.instance_count:
				var entry = batches[mesh][cell][i]
				mm.set_instance_transform(i,entry[0])
				mm.set_instance_color(i,entry[1])
			var group = MultiMeshInstance3D.new()
			group.multimesh = mm
			if cell.y==1: group.visibility_range_end = 58
			var mat = StandardMaterial3D.new()
			mat.vertex_color_use_as_albedo = true
			mat.roughness = 0.88
			group.material_override = mat
			add_child(group)
	batches.clear()

func signboard(pos,caption,sign_color=RED):
	part(pos,Vector3(5.3,0.93,0.21),WOOD)
	part(pos+Vector3(0,0,0.12),Vector3(5.08,0.76,0.06),sign_color)
	var letters = Label3D.new()
	letters.visibility_range_end = 49
	letters.text = caption
	letters.position = pos+Vector3(0,0,0.17)
	letters.font_size = 52
	letters.pixel_size = minf(0.009,0.14/caption.length())
	letters.outline_size = 4
	letters.modulate = Color(PAPER)
	add_child(letters)

func lantern(p):
	part(p,Vector3(0.46,0.75,0.46),"ff592c",crown)
	for h in [-0.33,0.33]:
		part(p+Vector3.UP*h,Vector3(0.31,0.12,0.31),DARK,round_mesh)
	part(p+Vector3.UP*0.57,Vector3(0.045,0.45,0.045),WOOD)
	part(p-Vector3.UP*0.48,Vector3(0.08,0.23,0.08),GOLD)

func tree(x,z):
	var p = Vector3(x,0,z)
	block(p+Vector3.UP*0.26,Vector3(2,0.52,2),"887468")
	part(p+Vector3.UP*0.54,Vector3(1.86,0.1,1.86),"76a84d")
	part(p+Vector3.UP*2,Vector3(0.51,3.7,0.51),WOOD,round_mesh)
	collider(p+Vector3.UP*2,Vector3(0.5,4,0.5))
	var pink = rng.randf()<0.33
	for i in 8:
		var a = i*2.4
		var h = i/8.0
		var radius = (1.0-h)*1.8
		var palette = ["c95e76","f28fa0","ffbabc"] if pink else ["34674a","5c953d","96bf4e"]
		part(p+Vector3(cos(a)*radius,3.2+h*2.5,sin(a)*radius),Vector3(3.1,2.28,3.1),palette[i/3],crown)

func shop(x,z,floors,caption,idx):
	var base = Vector3(x,0,z)
	var roof = ["345366","a33727","2f6765","3d425a"][idx%4]
	var wall = ["f1ca88","ffe4b5","cd7852","e5d7b6"][idx%4]
	var h = floors*3.3
	shell(base,caption,wall)
	if h>3.3: block(base+Vector3.UP*(h+3.3)/2,Vector3(10,h-3.3,9),wall)
	for level in floors:
		var p = base + Vector3.UP*level*3.3
		for side in [-1,1]:
			for j in [-3,0,3]:
				if level==0 and j==0 and side==1: continue
				var glass = GLASS if (idx+j+level)%3 else "ffcf77"
				var w = p+Vector3(j,1.62,side*4.53)
				part(w,Vector3(2.27,1.79,0.12),WOOD)
				part(w+Vector3(0,0,side*0.08),Vector3(2.05,1.56,0.08),glass)
				part(w+Vector3(0,0,side*0.14),Vector3(0.09,1.65,0.07),WOOD)
				part(w+Vector3(0,0.26,side*0.14),Vector3(2.1,0.09,0.07),WOOD)
				var s = p+Vector3(side*5.06,1.64,j*0.9)
				part(s,Vector3(0.15,1.64,1.93),WOOD)
				part(s+Vector3(side*0.09,0,0),Vector3(0.09,1.43,1.72),glass)
				part(s+Vector3(side*0.15,0,0),Vector3(0.09,1.55,0.09),WOOD)
			for end in [-1,1]:
				part(p+Vector3(side*4.94,1.65,end*4.44),Vector3(0.28,3.3,0.28),WOOD)
		part(p+Vector3.UP*3.03,Vector3(10.46,0.3,9.44),WOOD)
		part(p+Vector3.UP*3.24,Vector3(10.9,0.2,9.9),roof)
		if level > 0:
			part(p+Vector3(0,0.86,5.04),Vector3(9.8,0.1,0.1),DARK)
			for j in range(-8,9):
				part(p+Vector3(j*0.59,0.44,5.04),Vector3(0.055,0.84,0.055),WOOD)
	# A flat ridge and rolled tile edges give runners continuous footing.
	var top = h+0.46
	part(base+Vector3.UP*(h+0.21),Vector3(11.5,0.46,10.6),roof)
	collider(base+Vector3.UP*(h+0.23),Vector3(10,0.46,9))
	for side in [-1,1]:
		part(base+Vector3(0,h+0.18,side*5.25),Vector3(11.8,0.34,0.26),DARK)
		part(base+Vector3(side*5.63,h+0.18,0),Vector3(0.26,0.34,10.6),DARK)
		for j in 14:
			part(base+Vector3(j*0.8-5.2,h+0.42,side*3.55),Vector3(0.13,0.12,3.56),roof)
		part(base+Vector3(side*1.32,1.39,4.56),Vector3(0.22,2.8,0.4),WOOD)
	buildings.append({"name":caption,"pos":base,"top":top})
	if idx%3==1:
		part(base+Vector3(-3.45,top+0.85,-2.9),Vector3(1.28,1.7,1.28),"667079",round_mesh)
		part(base+Vector3(-3.45,top+1.74,-2.9),Vector3(1.45,0.15,1.45),DARK,round_mesh)
		collider(base+Vector3(-3.45,top+0.9,-2.9),Vector3(1.25,1.8,1.25))
	for j in [-1,1]:
		lantern(base+Vector3(j*3.56,2.18,5.41))
	for j in 12:
		var tint = RED if idx%2==0 else "234a62"
		part(base+Vector3((j-5.5)*0.72,2.85,5.31),Vector3(0.71,0.13,1.64),tint,cube,Vector3(0.23,0,0))
		if j in [5,6]: continue
		part(base+Vector3((j-5.5)*0.72,2.39,6.08),Vector3(0.69,0.53,0.08),tint)
		part(base+Vector3((j-5.5)*0.72,2.22,6.13),Vector3(0.67,0.045,0.04),GOLD)
	signboard(base+Vector3(0,3.55,5.19),caption,roof)

func gate(z):
	for side in [-1,1]:
		var p = Vector3(5.4*side,0,z)
		block(p+Vector3.UP*3.6,Vector3(0.78,7.2,0.78),RED)
		part(p+Vector3.UP*0.7,Vector3(1.04,1.4,1.04),DARK)
		for y in [1.42,5.65,6.97]:
			part(p+Vector3.UP*y,Vector3(0.96,0.16,0.96),GOLD)
		lantern(p+Vector3(-side*1.06,4.77,0))
	for y in [5.55,7.15]:
		part(Vector3(0,y,z),Vector3(14,0.44,0.65),RED)
	part(Vector3(0,7.55,z),Vector3(15,0.44,1.27),DARK)
	for side in [-1,1]:
		part(Vector3(side*8.4,7.78,z),Vector3(2.1,0.46,1.28),DARK,cube,Vector3(0,0,side*0.24))
	signboard(Vector3(0,6.35,z+0.38),"K O N O H A",DARK)

func build():
	rng.seed = 27
	add_child(solids)
	position.y = 2
	round_mesh.top_radius = 0.5
	round_mesh.bottom_radius = 0.5
	round_mesh.height = 1
	round_mesh.radial_segments = 12
	crown.radial_segments = 8
	crown.rings = 3
	block(Vector3(0,-5,51),Vector3(222,10,204),"b99873")
	part(Vector3(0,-0.55,51),Vector3(274,1,248),"719655")
	for x in range(-47,48,2):
		for z in range(19,102,2):
			var road = abs(x)<6 or abs(z-46)<6 or abs(z-74)<6 or abs(abs(x)-26)<5
			var tones = ["c99f72","cfa878","cba375"] if road else ["ad9986","b39f8c","b19c89"]
			part(Vector3(x,-0.034,z),Vector3(1.97,0.08,1.97),tones[rng.randi_range(0,2)])
	for side in [-1,1]:
		for x in [6,21,31]:
			part(Vector3(x*side,0.013,60),Vector3(0.23,0.025,84),"8c7766")
		for z in [40,52,68,80]:
			part(Vector3(side*27,0.014,z),Vector3(42,0.024,0.21),"8c7766")
		for z in [23,38,65,82,98]:
			tree(8*side,z)
			tree(31*side,z)
		for z in [39,54,67,81]:
			var post = Vector3(side*6.7,0,z)
			block(post+Vector3.UP*2,Vector3(0.18,4,0.18),DARK)
			part(post+Vector3.UP*4,Vector3(1.94,0.16,0.2),WOOD)
			lantern(post+Vector3(-side*0.72,3.28,0))
	var names = ["BOTICA","TALLER","CASA DEL RÍO","ICHIRAKU","MERCADO","DANGO","DOJO","TÉ","CASA DE BAÑOS","HOSPITAL","POSADA","FLORISTERÍA"]
	var i = 0
	for x in [-39,-15,15,39]:
		for z in [29,60,89]:
			shop(x,63 if x==15 and z==60 else z,2+int(abs(x)==39),names[i],i)
			i+=1
	for z in [41,66,78]:
		for j in range(-8,9):
			var t = j/8.0
			var p = Vector3(j*0.79,5.2+t*t,z)
			part(p,Vector3(0.84,0.04,0.04),DARK,cube,Vector3(0,0,0.31*t))
			if j%2 == 0: lantern(p-Vector3.UP*0.72)
	for side in [-1,1]:
		for z in [26,58,90]:
			var bench = Vector3(side*8.5,0,z)
			for j in range(-2,3):
				part(bench+Vector3(j*0.19,0.53,0),Vector3(0.17,0.12,3.4),WOOD)
			for j in [-1,1]:
				part(bench+Vector3(0,0.26,j*1.3),Vector3(0.84,0.5,0.15),DARK)
			collider(bench+Vector3.UP*0.29,Vector3(0.95,0.58,3.4))
		for z in range(19,102):
			if abs(z-46)>6 and abs(z-74)>6:
				part(Vector3(5.6*side,0.019,z),Vector3(0.38,0.04,0.97),"786155")
		for z in [19,101]:
			for j in range(10,47,4):
				tree(j*side,z)
	gate(35)
	gate(96)
	# Low training platforms and jumping steps leading to the rooftops.
	for side in [-1,1]:
		for j in 3:
			var h = 1.6+j*2.2
			block(Vector3(side*(18-j*3),h/2,82),Vector3(2.7,h,2.6),WOOD)
			part(Vector3(side*(18-j*3),h,82),Vector3(2.85,0.09,2.75),"be8051")
	pond()
	neighborhoods()
	flush()

func pond():
	var center = Vector3(16,0,73)
	part(center+Vector3.UP*0.17,Vector3(10.2,0.34,10.2),"256972",round_mesh)
	part(center+Vector3.UP*0.35,Vector3(9.96,0.025,9.96),"39b8bf",round_mesh)
	for i in 32:
		var p = center+Vector3(cos(TAU*i/32)*5,0.08,sin(TAU*i/32)*5)
		part(p,Vector3(1.2,0.58,0.96),"8e8d75",crown)
	for i in 18:
		var a = i*2.4
		var p = center+Vector3(cos(a),0,sin(a))*rng.randf_range(0.6,4.2)
		part(p+Vector3.UP*0.37,Vector3(0.62,0.012,0.04),"91ebdc")

func shell(p,title,paint):
	# The 2.4 m opening is clear through the front wall, all the way to the street.
	for side in [-1,1]:
		block(p+Vector3(4.87*side,1.6,0),Vector3(0.26,3.2,9),paint)
		block(p+Vector3(3.1*side,1.6,4.36),Vector3(3.8,3.2,0.28),paint)
		for j in [-3,0,3]:
			part(p+Vector3(side*4.7,1.57,j),Vector3(0.06,2,2.32),WOOD)
			part(p+Vector3(side*4.65,1.57,j),Vector3(0.055,1.78,2.1),PAPER)
			for k in [-0.62,0,0.62]:
				part(p+Vector3(side*4.59,1.57,j+k),Vector3(0.05,1.81,0.04),WOOD)
	block(p+Vector3(0,1.6,-4.37),Vector3(10,3.2,0.26),paint)
	block(p+Vector3(0,3.15,0),Vector3(10,0.3,9),WOOD)
	block(p+Vector3(0,2.81,4.36),Vector3(2.42,0.38,0.28),WOOD)
	for j in 15:
		part(p+Vector3(0,0.025,j*0.57-4),Vector3(9.68,0.04,0.56),"b78154" if j%2 else "c89261")
	for j in [-3,0,3]:
		part(p+Vector3(j,2.85,0),Vector3(0.19,0.27,8.6),DARK)
		part(p+Vector3(j,2.63,0),Vector3(0.69,0.22,0.69),PAPER)
	signboard(p+Vector3(0,2.18,-4.04),title,DARK)
	var lamp = OmniLight3D.new()
	lamp.position = p+Vector3(0,2.45,0)
	lamp.light_color = Color("ffde9f")
	lamp.light_energy = 0.78
	lamp.omni_range = 6.3
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 9
	lamp.distance_fade_length = 5
	lights.append(lamp)
	lamp.visible = false
	add_child(lamp)
	match title:
		"ACADEMIA","BIBLIOTECA":
			part(p+Vector3(0,1.45,-3.82),Vector3(5.8,1.4,0.1),"25413e")
			for x in [-2.5,2.5]:
				for z in [-1.4,0.65,2.45]:
					table(p+Vector3(x,0,z),2)
					block(p+Vector3(x,0.23,z+0.59),Vector3(1.52,0.46,0.4),WOOD)
		"HOSPITAL","CLÍNICA","CASA DEL RÍO","POSADA","CASA UCHIHA","RESIDENCIA":
			for x in [-2.8,2.8]:
				block(p+Vector3(x,0.32,-1.8),Vector3(2,0.64,3.45),PAPER)
				part(p+Vector3(x,0.7,-1.38),Vector3(2.04,0.14,2.64),"538a96")
				part(p+Vector3(x,0.77,-3),Vector3(1.52,0.27,0.69),"fff8da")
				table(p+Vector3(x,0,2.36),1.9)
		"DOJO","SALA UCHIHA","ENTRENAMIENTO":
			part(p+Vector3.UP*0.06,Vector3(7,0.035,6),"81965e")
			for x in [-3,0,3]:
				dummy(p+Vector3(x,0,-2.64))
		"HOKAGE":
			table(p+Vector3(0,0,-1.72),4.5)
			block(p+Vector3(0,0.73,-2.91),Vector3(1.22,1.46,0.41),RED)
			part(p+Vector3(0,0.06,1.36),Vector3(2.4,0.03,5.6),RED)
			for side in [-1,1]: shelf(p+Vector3(side*3.7,0,-3.6))
		_:
			var food = title in ["ICHIRAKU","DANGO","TÉ","SUSHI","BENTO"]
			block(p+Vector3(0,0.48,-1.32),Vector3(6.5,0.96,0.89),WOOD)
			part(p+Vector3(0,1,-1.32),Vector3(6.74,0.09,1.03),"d79753")
			for x in [-2.5,-1.25,0,1.25,2.5]:
				if food:
					part(p+Vector3(x,0.29,-0.26),Vector3(0.18,0.58,0.18),DARK,round_mesh)
					part(p+Vector3(x,0.61,-0.26),Vector3(0.61,0.16,0.61),RED,round_mesh)
					part(p+Vector3(x,1.09,-1.26),Vector3(0.52,0.32,0.52),PAPER,crown)
					part(p+Vector3(x,1.21,-1.26),Vector3(0.44,0.04,0.44),GOLD,round_mesh)
				else:
					part(p+Vector3(x,1.18,-1.24),Vector3(0.32,0.32,0.32),GOLD,round_mesh)
			for x in [-3.4,3.4]: shelf(p+Vector3(x,0,-3.69))

func table(p,width):
	block(p+Vector3.UP*0.77,Vector3(width,0.16,0.86),WOOD)
	for side in [-1,1]:
		part(p+Vector3(side*(width/2-0.18),0.39,0),Vector3(0.14,0.78,0.62),DARK)
	part(p+Vector3.UP*0.87,Vector3(0.54,0.03,0.37),PAPER)

func shelf(p):
	block(p+Vector3.UP*1.22,Vector3(1.84,2.44,0.67),WOOD)
	for row in 4:
		for j in 6:
			part(p+Vector3(j*0.26-0.65,0.4+row*0.56,0.36),Vector3(0.22,0.43,0.18),[RED,PAPER,"396667",GOLD][(row+j)%4])

func dummy(p):
	block(p+Vector3.UP,Vector3(0.37,2,0.37),WOOD)
	part(p+Vector3.UP*1.26,Vector3(1.6,0.16,0.19),WOOD)
	for j in 4:
		part(p+Vector3(0,1.5,0.23+j*0.03),Vector3.ONE*(0.87-j*0.21),RED if j%2 else PAPER,round_mesh,Vector3(PI/2,0,0))

func neighborhoods():
	# North civic quarter, west clan houses, east workshops and riverfront.
	for side in [-1,1]:
		for x in [15,39]:
			for z in [-17,5]:
				var title = "BIBLIOTECA" if side<0 else "RESIDENCIA"
				if z==5: title = "ACADEMIA" if x==15 and side<0 else "CLÍNICA"
				shop(x*side,z,2 if x==15 else 3,title,4+int(side))
		for row in 5:
			var z = [-15,11,36,62,88][row]
			for col in 3:
				var x = (58+col*15)*side
				if row==2 and col==1: continue
				var title = ["RESIDENCIA","SUSHI","TALLER","BENTO","MERCADO"][(row+col)%5]
				if side<0: title = "SALA UCHIHA" if row==1 and col==1 else "CASA UCHIHA"
				shop(x,z,2+int(col==0),title,3 if side<0 else row+col)
				if side<0:
					var crest = Vector3(x,5.2,z+4.85)
					part(crest+Vector3.DOWN*0.48,Vector3(0.18,1.15,0.12),PAPER)
					part(crest,Vector3(1.56,1.56,0.23),RED,crown)
					part(crest+Vector3(0,-0.31,0.12),Vector3(1.26,0.65,0.12),PAPER,crown)
		for j in range(-27,104,10):
			tree(side*48,j)
			tree(side*98,j)
		for x in [26,50,66,82]:
			part(Vector3(side*x,0.006,37),Vector3(5.8,0.009,131),"e2b981")
		for z in [-27,-4,22,48,75,99]:
			part(Vector3(side*74,0.014,z),Vector3(51,0.02,5.5),"dfb783")
		for x in [15,39,58,73,88]:
			var row = buildings.filter(func(b): return b.pos.x==side*x)
			row.sort_custom(func(a,b): return a.pos.z<b.pos.z)
			for i in range(row.size()-1):
				if row[i+1].pos.z-row[i].pos.z<36:
					bridge(row[i],row[i+1])
		for z in [29,89]:
			var a = find_house(side*39,z)
			var b = find_house(side*58,36 if z==29 else 88)
			bridge(a,b)
		for z in [-15,88]:
			bridge(find_house(side*73,z),find_house(side*88,z))
		for i in 5:
			dummy(Vector3(side*73+(i-2)*2.6,0,34))
		signboard(Vector3(side*73,2.85,31),"ENTRENAMIENTO",RED)
		for x in [-2.47,2.47]: block(Vector3(side*73+x,1.35,31),Vector3(0.15,2.7,0.2),WOOD)
	flush()
	hokage()
	for side in [-1,1]:
		for j in 5:
			var p = Vector3(side*(19+18*j),0,-30)
			var h = 12+3*(j%3)
			var tile = ["25706e","a7412d","435474"][j%3]
			shell(p,"RESIDENCIA","fbce90")
			buildings.append({"pos":p,"name":"RESIDENCIA","top":h+0.65})
			for level in range(3,h,3):
				part(p+Vector3.UP*(level+1.55),Vector3(12,3,12),"e9ba83",round_mesh)
				part(p+Vector3.UP*(level+0.22),Vector3(13,0.4,13),tile,round_mesh)
				for k in 12:
					var a = TAU*(k+0.5)/12
					part(p+Vector3(5.84*sin(a),level+1.61,5.84*cos(a)),Vector3(2.46,1.4,0.19),GLASS,cube,Vector3(0,a,0))
			part(p+Vector3.UP*(h+0.3),Vector3(14,0.7,14),tile,round_mesh)
			var column = CollisionShape3D.new()
			column.shape = CylinderShape3D.new()
			column.shape.radius = 6
			column.shape.height = h-2.35
			column.position = p+Vector3.UP*(3+column.shape.height/2)
			solids.add_child(column)
			signboard(p+Vector3(0,3.25,6.44),"RESIDENCIA",tile)
	for x in range(-100,101,8):
		tree(x,-38)
		if abs(x)>6: tree(x,132+rng.randi_range(-3,3))
	for side in [-1,1]:
		block(Vector3(104*side,5,49),Vector3(2,10,184),"c9a37c")
		block(Vector3(104*side,10.3,49),Vector3(3,0.65,184),DARK)
		block(Vector3(55*side,5,141),Vector3(98,10,2),"c9a37c")
		block(Vector3(55*side,10.3,141),Vector3(99,0.65,3),DARK)
		for j in range(-37,142,12):
			part(Vector3(102.83*side,4.9,j),Vector3(0.58,10,1.1),WOOD)
		for i in range(12,102,6):
			tree(side*i,121+rng.randi_range(-2,2))
	block(Vector3(0,6,-41),Vector3(210,12,2),"ab8164")
	block(Vector3(0,12,-41),Vector3(210,0.6,3),DARK)
	gate(141)
	block(Vector3(0,-0.47,160),Vector3(16,0.9,16),"d3b27c")
	for side in [-1,1]:
		for i in range(145,169,5): tree(side*7,i)
	# Forest boundary beyond the gates.
	for side in [-1,1]:
		collider(Vector3(side*109,16,50),Vector3(1,46,240))
		collider(Vector3(0,16,60+side*108),Vector3(224,46,1))
	river()

func find_house(x,z):
	for house in buildings:
		if house.pos.x==x and house.pos.z==z: return house
	return {}

func bridge(a,b):
	var delta = b.pos-a.pos
	var center = (a.pos+b.pos)/2 + Vector3.UP*(a.top-0.13)
	var angle = atan2(delta.x,delta.z)
	var length = delta.length()-8.0
	var size = Vector3(2.35,0.26,length)
	var shape = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	shape.position = center
	shape.rotation.y = angle
	solids.add_child(shape)
	part(center,size,WOOD,cube,Vector3(0,angle,0))
	var basis = Basis(Vector3.UP,angle)
	for j in range(int(length*2)):
		part(center+basis*Vector3(0,0.138,j*0.5-length/2+0.25),Vector3(2.28,0.02,0.47),"ba7852",cube,Vector3(0,angle,0))
	for side in [-1,1]:
		part(center+basis*Vector3(side*1.11,-0.12,0),Vector3(0.13,0.52,length),RED,cube,Vector3(0,angle,0))
	paths.append([a.pos,b.pos])

func hokage():
	var p = Vector3(0,0,-17)
	shell(p,"HOKAGE", "ecb378")
	buildings.append({"pos":p,"top":17.0,"name":"HOKAGE"})
	for j in 4:
		var d = 20-j*2.6
		var y = 3.3+j*3.4
		part(p+Vector3.UP*(y+1.65),Vector3(d,3.32,d),RED if j%2==0 else "f2c385",round_mesh)
		part(p+Vector3.UP*y,Vector3(d+2,0.36,d+2),DARK,round_mesh)
		part(p+Vector3.UP*(y+0.28),Vector3(d+1.7,0.26,d+1.7),"b9351a",round_mesh)
		for k in 24:
			var a = TAU*k/24
			part(p+Vector3(sin(a)*d*0.49,y+1.68,cos(a)*d*0.49),Vector3(d*0.094,1.35,0.55),GLASS,cube,Vector3(0,a,0))
		var body = CollisionShape3D.new()
		body.shape = CylinderShape3D.new()
		body.shape.radius = d/2
		body.shape.height = 3.4
		body.position = p+Vector3.UP*(y+1.7)
		solids.add_child(body)
	part(p+Vector3.UP*16.91,Vector3(13,0.2,13),RED,round_mesh)
	var crest = p+Vector3(0,11.8,9.9)
	for i in 3:
		var d = 6.2-i*0.45
		part(crest+Vector3(0,0,i*0.1),Vector3(d,0.24,d),[DARK,GOLD,RED][i],round_mesh,Vector3(PI/2,0,0))
	# Painted fire kanji on the tower.
	for stroke in [[0,0.85,1.9,0],[-0.74,-0.85,2.5,-0.72],[0.74,-0.85,2.5,0.72],[-1.35,0.54,1.16,0.46],[1.35,0.54,1.16,-0.74]]:
		part(crest+Vector3(stroke[0],stroke[1],0.38),Vector3(0.38,stroke[2],0.15),PAPER,cube,Vector3(0,0,stroke[3]))
	for side in [-1,1]:
		block(p+Vector3(side*6,1.65,0),Vector3(2.2,3.3,6),RED)
		lantern(p+Vector3(side*2,2.34,5))
	signboard(p+Vector3(0,3.56,5.05),"HOKAGE")

func river():
	part(Vector3(0,0.12,110),Vector3(206,0.3,11),"369eac")
	for i in 220:
		part(Vector3(rng.randf_range(-102,102),0.285,rng.randf_range(105,115)),Vector3(rng.randf_range(0.2,2.5),0.015,0.06),"83d7d4")
	for x in [-72,-36,0,36,72]:
		block(Vector3(x,0.16,110),Vector3(6,0.4,11),WOOD)
		for side in [-1,1]:
			var incline = CollisionShape3D.new()
			incline.shape = BoxShape3D.new()
			incline.shape.size = Vector3(6,0.1,1.065)
			incline.position = Vector3(x,0.132,110+side*5.983)
			incline.rotation.x = side*atan(0.36)
			solids.add_child(incline)
		for j in 26:
			part(Vector3(x,0.36*minf(1.0,(minf(j,25-j)+0.5)*0.5),103.75+0.5*j),Vector3(6,0.045,0.47),"c57e4b")
		for side in [-1,1]:
			for z in range(104,117,3):
				part(Vector3(x+side*2.88,0.83,z),Vector3(0.22,1.52,0.22),RED)
			block(Vector3(x+side*2.88,1.28,110),Vector3(0.19,0.17,12.6),RED)

func location(world_pos):
	var local = world_pos-position
	for house in buildings:
		var d = local-house.pos
		if abs(d.x)<5 and abs(d.z)<4.5 and d.y < 3: return house.name
	return ""
