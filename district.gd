extends Node3D

# Local coordinates start at street level. Repeated details share draw calls.
const WOOD = "64372c"
const DARK = "283747"
const RED = "c94527"
const GOLD = "ffb94b"
const PAPER = "fff0c6"
const GLASS = "31556a"
var batches = {}
var rng = RandomNumberGenerator.new()
var solids = StaticBody3D.new()
var cube = BoxMesh.new()
var round_mesh = CylinderMesh.new()
var crown = SphereMesh.new()

func part(pos, size, color, mesh = null, angles = Vector3.ZERO):
	if mesh == null: mesh = cube
	if not batches.has(mesh): batches[mesh] = []
	batches[mesh].append([Transform3D(Basis.from_euler(angles).scaled_local(size),pos),Color(color)])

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
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = batches[mesh].size()
		for i in mm.instance_count:
			var entry = batches[mesh][i]
			mm.set_instance_transform(i,entry[0])
			mm.set_instance_color(i,entry[1])
		var group = MultiMeshInstance3D.new()
		group.multimesh = mm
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
	letters.text = caption
	letters.position = pos+Vector3(0,0,0.17)
	letters.font_size = 52
	letters.pixel_size = 0.009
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
	for i in 12:
		var a = i*2.4
		var h = i/12.0
		var radius = (1.0-h)*1.8
		var palette = ["c95e76","f28fa0","ffbabc"] if pink else ["34674a","5c953d","96bf4e"]
		part(p+Vector3(cos(a)*radius,3.2+h*2.5,sin(a)*radius),Vector3(3.1,2.28,3.1),palette[i/4],crown)

func shop(x,z,floors,caption,idx):
	var base = Vector3(x,0,z)
	var roof = ["345366","a33727","2f6765","3d425a"][idx%4]
	var wall = ["f1ca88","ffe4b5","cd7852","e5d7b6"][idx%4]
	var h = floors*3.3
	block(base+Vector3.UP*h/2,Vector3(10,h,9),wall)
	for level in floors:
		var p = base + Vector3.UP*level*3.3
		for side in [-1,1]:
			for j in [-3,0,3]:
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
	for k in 5:
		part(base+Vector3.UP*(h+0.17+k*0.27),Vector3(11.6-k*1.22,0.32,10.6-k*1.1),roof)
	collider(base+Vector3.UP*(h+0.73),Vector3(8.6,1.46,7.6))
	part(base+Vector3.UP*(h+1.52),Vector3(6,0.14,5.3),DARK)
	part(base+Vector3(1.6,h+2.15,0),Vector3(1.6,1.35,1.6),"788289",round_mesh)
	part(base+Vector3(1.6,h+2.87,0),Vector3(1.78,0.13,1.78),DARK,round_mesh)
	part(base+Vector3(0,1.26,4.74),Vector3(2.04,2.52,0.16),WOOD)
	for j in [-1,1]:
		part(base+Vector3(j*0.47,1.58,4.84),Vector3(0.8,1.42,0.06),PAPER)
		lantern(base+Vector3(j*3.56,2.18,5.41))
	for j in 12:
		var tint = RED if idx%2==0 else "234a62"
		part(base+Vector3((j-5.5)*0.72,2.85,5.31),Vector3(0.71,0.13,1.64),tint,cube,Vector3(0.23,0,0))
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
	crown.radial_segments = 10
	crown.rings = 5
	block(Vector3(0,-8,60),Vector3(96,16,84),"b99873")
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
	var names = ["RAMEN","BOTICA","ACADEMIA","CAFÉ","MERCADO","DOJO","TALLER","DANGO"]
	var i = 0
	for x in [-39,-15,15,39]:
		for z in [29,60,89]:
			if x==15 and z==60:
				shop(x,63,2,"TÉ",1)
				continue
			shop(x,z,2+i%3,names[i%8],i)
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
	# Approach roads connect the terrace to the original terrain.
	ramp(Vector3(-65.455,-7.512,46),Vector3(0,0,0.38),Vector3(38,1,10))
	ramp(Vector3(0,-6.663,114.323),Vector3(0.46,0,0),Vector3(9,1,28))
	for j in range(-42,43,4):
		if abs(j-14)>6:
			block(Vector3(-47.6,0.5,60-j),Vector3(0.5,1,4),"907c69")
		block(Vector3(47.6,0.5,60-j),Vector3(0.5,1,4),"907c69")
		if abs(j)>5:
			block(Vector3(j,0.5,101.6),Vector3(4,1,0.5),"907c69")
	pond()
	flush()

func ramp(center,angles,size):
	var slope = StaticBody3D.new()
	add_child(slope)
	slope.position = center
	slope.rotation = angles
	var shape = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	slope.add_child(shape)
	part(center,size,"d6af7e",cube,angles)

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
