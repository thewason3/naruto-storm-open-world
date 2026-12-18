extends Node3D

const DUO = "res://assets/characters/naruto__sasuke_low_poly__rig__texture.glb"
const GOLD = Color("ffca59")
const BLUE = Color("47edff")
const RED = Color("ff634f")
enum Phase { BRIEF, RUN, FIGHT, WON, LOST }
var phase = Phase.BRIEF
var hero: CharacterBody3D
var rival: CharacterBody3D
var teacher: Node3D
var camera = Camera3D.new()
var hud = CanvasLayer.new()
var status = Label.new()
var objective = Label.new()
var target = Label3D.new()
var gates = []
var stage = 0
var hp = 100
var enemy = 100
var chakra = 100.0
var elapsed = 0.0
var best = 0.0
var yaw = 0.0
var pitch = 0.24
var attack = 0.0
var windup = 0.0
var recovery = 0.0
var dodge = 0.0
var jumps = 0
var active = false
var spawn: Vector3
var arena: Vector3
var clock = 0.0

func _ready():
	var village = load("res://assets/world/naruto_hiddenly_village(1).glb").instantiate()
	add_child(village)
	village.scale = Vector3.ONE * 100
	village.position = Vector3(-221,0,368)
	for mesh in village.find_children("*","MeshInstance3D"):
		mesh.create_trimesh_collision()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("90d3fa")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff5e5")
	env.ambient_light_energy = 0.85
	env.fog_enabled = true
	env.fog_density = 0.002
	env.fog_light_color = Color("badff4")
	camera.environment = env
	add_child(camera)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52,-35,0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 50
	add_child(sun)
	await get_tree().physics_frame
	await get_tree().physics_frame
	spawn = ground(0,56)
	arena = ground(14,54)
	teacher = load("res://assets/characters/hatake_kakashi.glb").instantiate()
	add_child(teacher)
	teacher.position = ground(0,53) + Vector3.UP
	hero = fighter("Naruto",Vector3(1.47,0,-0.72),-0.4)
	rival = fighter("Sasuke",Vector3(-0.87,0,0.43),-0.24)
	for point in [ground(-10,46),ground(5,46),arena]:
		var ring = effect(point+Vector3.UP, GOLD, 1.3)
		ring.rotation.x = PI/2
		gates.append(ring)
	add_child(target)
	target.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	target.no_depth_test = true
	target.fixed_size = true
	target.pixel_size = 0.0011
	target.modulate = GOLD
	target.font_size = 28
	add_child(hud)
	panel(status,Vector2(24,22),Vector2(320,100),BLUE)
	panel(objective,Vector2(816,22),Vector2(440,100),GOLD)
	var help = Label.new()
	panel(help,Vector2(100,650),Vector2(1080,46),Color.WHITE)
	help.text = "WASD  Mover    Shift  Correr    Espacio ×2  Saltar    J  Golpe    K  Rasengan    Q  Esquiva    C  Chakra    H  HUD    R  Reiniciar"
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	reset()
	active = true

func ground(x,z):
	var hit = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x,100,z),Vector3(x,-40,z)))
	return hit.position + Vector3.UP*0.04

func fighter(id,offset,angle):
	var body = CharacterBody3D.new()
	add_child(body)
	body.collision_layer = 2
	body.collision_mask = 1
	body.floor_snap_length = 0.45
	var shape = CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	shape.shape.radius = 0.32
	shape.shape.height = 1.76
	shape.position.y = 0.88
	body.add_child(shape)
	var model = load(DUO).instantiate()
	body.add_child(model)
	for mesh in model.find_children("*","MeshInstance3D"):
		mesh.visible = id in mesh.mesh.resource_name
	model.scale = Vector3.ONE*0.31
	model.rotation.y = angle
	model.position = -(model.transform.basis*offset)
	return body

func panel(label,pos,dimensions,tint):
	hud.add_child(label)
	label.position = pos
	label.custom_minimum_size = dimensions
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color",tint)
	var bg = StyleBoxFlat.new()
	bg.bg_color = Color("10192ee8")
	bg.border_color = tint
	bg.border_width_left = 4
	bg.set_corner_radius_all(8)
	label.add_theme_stylebox_override("normal",bg)

func effect(pos,color,radius):
	var ring = MeshInstance3D.new()
	ring.mesh = TorusMesh.new()
	ring.mesh.outer_radius = radius
	ring.mesh.inner_radius = radius*0.91
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	ring.material_override = mat
	add_child(ring)
	ring.position = pos
	return ring

func pulse(pos,color,size):
	var ring = effect(pos+Vector3.UP*0.35,color,size)
	ring.scale = Vector3.ONE*0.15
	var tween = create_tween()
	tween.tween_property(ring,"scale",Vector3.ONE,0.26)
	tween.tween_callback(ring.queue_free)

func reset():
	hero.position = spawn
	rival.position = arena
	for body in [hero,rival]:
		body.velocity = Vector3.ZERO
		body.rotation = Vector3.ZERO
	hero.rotation.y = PI
	rival.show()
	phase = Phase.BRIEF
	stage = 0
	hp = 100
	enemy = 100
	chakra = 100
	elapsed = 0
	windup = 0
	recovery = 0
	attack = 0
	dodge = 0
	yaw = 0
	pitch = 0.24
	jumps = 0

func _input(event):
	if not active: return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x*0.003
		pitch = clampf(pitch+event.relative.y*0.003,-0.18,1.1)
	if event is InputEventMouseButton: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		KEY_H:
			hud.visible = !hud.visible
			target.visible = hud.visible
		KEY_R: reset()
		KEY_E:
			if phase == Phase.BRIEF and hero.position.distance_to(teacher.position)<4:
				phase = Phase.RUN
		KEY_SPACE:
			if jumps < 2 and phase != Phase.LOST:
				hero.velocity.y = 10
				jumps += 1
		KEY_Q:
			if dodge <= 0 and chakra >= 15:
				chakra -= 15
				dodge = 0.8
				pulse(hero.position,BLUE,1.6)
		KEY_J,KEY_K: strike(event.keycode == KEY_K)

func strike(special):
	if attack > 0 or phase == Phase.LOST or (special and chakra < 35): return
	attack = 0.65 if special else 0.31
	if special: chakra -= 35
	var reach = 5.0 if special else 2.7
	pulse(hero.position,BLUE if special else GOLD,reach)
	if phase == Phase.FIGHT and hero.position.distance_to(rival.position)<reach:
		face(hero,rival.position-hero.position)
		enemy = maxi(0,enemy-(34 if special else 12))
		pulse(rival.position,RED,1.2)
		if enemy == 0:
			phase = Phase.WON
			rival.hide()
			if best == 0 or elapsed < best: best = elapsed

func face(body,dir):
	if abs(dir.x)+abs(dir.z)>0.001:
		body.rotation.y = atan2(dir.x,dir.z)

func walk(body,dir,dt):
	body.velocity.x = dir.x
	body.velocity.z = dir.z
	body.velocity.y -= 24*dt
	body.move_and_slide()
	var visual = body.get_child(1)
	visual.rotation.x = minf(dir.length()*0.018,0.23)
	visual.position.y = abs(sin(clock*12))*minf(0.09,dir.length()*0.012)

func duel(dt):
	var delta_pos = hero.position-rival.position
	var distance = delta_pos.length()
	delta_pos.y = 0
	face(rival,delta_pos)
	var move = Vector3.ZERO
	recovery -= dt
	if windup > 0:
		windup -= dt
		if windup <= 0:
			pulse(rival.position,RED,3.2)
			if distance < 3.2 and dodge < 0.49:
				hp -= 20
				if hp <= 0: phase = Phase.LOST
			recovery = 0.65
	elif recovery <= 0:
		if distance < 2.3:
			windup = 0.55
		else:
			move = delta_pos.normalized()*5.8
	walk(rival,move,dt)
	if rival.position.y < -32 or rival.position.distance_to(arena)>35:
		rival.position = arena
		rival.velocity = Vector3.ZERO

func _physics_process(dt):
	if not active: return
	clock += dt
	attack -= dt
	dodge -= dt
	var dir = Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized().rotated(Vector3.UP,yaw)
	var speed = 11 if Input.is_key_pressed(KEY_SHIFT) else 6
	if Input.is_key_pressed(KEY_C):
		chakra = minf(100,chakra+dt*32)
		speed = 1
	if dodge > 0.55:
		speed = 17
		if dir == Vector3.ZERO: dir = -hero.basis.z
	elif attack <= 0: face(hero,dir)
	if phase == Phase.LOST: dir = Vector3.ZERO
	walk(hero,dir*speed,dt)
	if hero.is_on_floor(): jumps = 0
	hero.get_child(1).rotation.z = -0.25 if attack > 0.16 else 0.0
	if hero.position.y < -33: reset()
	if phase in [Phase.RUN,Phase.FIGHT]: elapsed += dt
	if phase == Phase.RUN and hero.position.distance_to(gates[stage].position)<2.5:
		pulse(hero.position,GOLD,2)
		stage += 1
		if stage == gates.size(): phase = Phase.FIGHT
	if phase == Phase.FIGHT: duel(dt)
	var focus = hero.position+Vector3.UP*1.45
	var end = focus+Vector3(0,sin(pitch),cos(pitch)).rotated(Vector3.UP,yaw)*5
	var query = PhysicsRayQueryParameters3D.create(focus,end,1)
	var hit = get_world_3d().direct_space_state.intersect_ray(query)
	camera.position = end if !hit else hit.position.lerp(focus,0.08)
	if camera.position.distance_to(focus)>0.01: camera.look_at(focus)
	update_ui()

func update_ui():
	for i in gates.size(): gates[i].visible = phase == Phase.RUN and stage == i
	status.text = "NARUTO    /    KONOHA     •     β 01\nVida   %d      Chakra   %d\nTiempo   %.1f s      Récord   %.1f s" % [hp,chakra,elapsed,best]
	target.modulate = GOLD
	target.position = teacher.position+Vector3.UP*1.4
	target.text = "KAKASHI"
	match phase:
		Phase.BRIEF:
			objective.text = "RANGO D    /    La ruta de los sellos\nAcércate a Kakashi y pulsa E"
		Phase.RUN:
			target.position = gates[stage].position+Vector3.UP*1.8
			target.text = "SELLO  %d" % (stage+1)
			objective.text = "Cruza los tres aros dorados    %d / 3\nDespués, vence a Sasuke" % stage
		Phase.FIGHT:
			target.position = rival.position+Vector3.UP*2.4
			target.text = "¡ESQUIVA!" if windup>0 else "SASUKE"
			target.modulate = RED
			objective.text = "DUELO    /    Sasuke   %d PV\nK   Rasengan  −35     Q   Esquiva  −15" % enemy
		Phase.WON,Phase.LOST:
			target.text = ""
			objective.text = ("MISIÓN CUMPLIDA" if phase == Phase.WON else "DERROTA") + "\nR   Repetir el reto"
	if target.text != "":
		var diff = target.position-hero.position
		var bearing = wrapf(atan2(diff.x,-diff.z)+yaw,-PI,PI)
		objective.text += "\n%s   %d m" % [("←" if bearing<0 else "→") if abs(bearing)>0.25 else "↑",diff.length()]
