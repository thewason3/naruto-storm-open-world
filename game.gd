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
	var district = preload("res://district.gd").new()
	add_child(district)
	district.build()
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky = ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("307acc")
	sky.sky_horizon_color = Color("ffe9c5")
	env.sky.sky_material = sky
	env.background_color = Color("90d3fa")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff5e5")
	env.ambient_light_energy = 0.52
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true
	env.fog_density = 0.002
	env.fog_light_color = Color("badff4")
	camera.environment = env
	add_child(camera)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-47,-32,0)
	sun.light_energy = 0.61
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 50
	add_child(sun)
	await get_tree().physics_frame
	await get_tree().physics_frame
	spawn = ground(0,60)
	arena = ground(14,54)
	teacher = load("res://assets/characters/hatake_kakashi.glb").instantiate()
	add_child(teacher)
	teacher.position = ground(0,57) + Vector3.UP
	hero = fighter("Naruto",Vector3(1.47,0,-0.72),0.0)
	rival = fighter("Sasuke",Vector3(-0.87,0,0.43),-0.24)
	for point in [ground(-18,46),ground(4,46),arena]:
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
	if not OS.has_feature("web"): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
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
	var model = load("res://assets/characters/runner.glb" if id == "Naruto" else DUO).instantiate()
	if id == "Naruto": setup_motion(model)
	body.add_child(model)
	for mesh in model.find_children("*","MeshInstance3D"):
		mesh.visible = id == "Naruto" or id in mesh.mesh.resource_name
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
	hurt = 0
	landing = 0
	last_hit = -1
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
	if clock-last_hit > 0.8 or special: combo = 0
	move_name = "rasengan" if special else ["jab","cross","kick"][combo]
	if not special: combo = (combo+1)%3
	last_hit = clock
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
	if body == hero: return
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
				hurt = 0.3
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
	var airborne = not hero.is_on_floor()
	walk(hero,dir*speed,dt)
	if hero.is_on_floor(): jumps = 0
	if airborne and hero.is_on_floor(): landing = 0.27
	animate_hero(dir.length()*speed,dt)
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
	status.text = "NARUTO    /    KONOHA     •     β 02\nVida   %d      Chakra   %d\nTiempo   %.1f s      Récord   %.1f s" % [hp,chakra,elapsed,best]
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
		objective.text += "\n%s   %d m" % [("Izquierda" if bearing<0 else "Derecha") if abs(bearing)>0.25 else "Frente",diff.length()]

# Blender timeline, in frames at 24 fps. One separator frame between clips.
const CLIPS = {
	"idle":48, "walk":20, "run":12, "jump":12, "land":8,
	"jab":8, "cross":8, "kick":8, "charge":24, "rasengan":16,
	"evade":6, "hurt":8, "fall":24
}
var animator: AnimationPlayer
var combo = 0
var last_hit = -1.0
var move_name = ""
var hurt = 0.0
var landing = 0.0

func setup_motion(model):
	setup_rasengan(model)
	animator = model.find_children("*","AnimationPlayer")[0]
	var source = animator.get_animation("Object_582")
	var library = AnimationLibrary.new()
	var start = 0
	for id in CLIPS:
		var clip = Animation.new()
		clip.length = CLIPS[id]/24.0
		for i in source.get_track_count():
			var kind = source.track_get_type(i)
			if kind not in [Animation.TYPE_ROTATION_3D, Animation.TYPE_POSITION_3D, Animation.TYPE_SCALE_3D]: continue
			var track = clip.add_track(kind)
			clip.track_set_path(track,source.track_get_path(i))
			for f in range(CLIPS[id]+1):
				var time = (start+f)/24.0
				var value
				match kind:
					Animation.TYPE_ROTATION_3D: value = source.rotation_track_interpolate(i,time)
					Animation.TYPE_POSITION_3D: value = source.position_track_interpolate(i,time)
					Animation.TYPE_SCALE_3D: value = source.scale_track_interpolate(i,time)
				# Replace vertical noise on the imported root with continuous gait cycles.
				if kind == Animation.TYPE_POSITION_3D and source.track_get_path(i).get_subname(0) == &"_rootJoint":
					var cycle = TAU*f/CLIPS[id]
					match id:
						"idle": value.z = -0.23
						"charge": value.z = -0.59
						"walk": value.z = -0.26 + 0.085*cos(2*cycle)
						"run": value.z = -0.39 - 0.13*cos(2*cycle)
						"land": value.z = -0.2 - 0.66*sin(cycle/2)
						"jump": value.z = -0.19
						"evade": value.z = -0.75
						"jab","cross","kick","rasengan","hurt": value.z = -0.23
				clip.track_insert_key(track,f/24.0,value)
				if source.track_get_key_count(i)==1: break
			if id in ["idle","charge","walk","run"] and clip.track_get_key_count(track)>2:
				var last = clip.track_get_key_count(track)-1
				var before = clip.track_get_key_value(track,last-1)
				var after = clip.track_get_key_value(track,1)
				var seam = before.slerp(after,0.5) if kind == Animation.TYPE_ROTATION_3D else before.lerp(after,0.5)
				clip.track_set_key_value(track,0,seam)
				clip.track_set_key_value(track,last,seam)
		if id in ["idle","walk","run","charge"]: clip.loop_mode = Animation.LOOP_LINEAR
		library.add_animation(id,clip)
		start += CLIPS[id]+1
	animator.add_animation_library("ninja",library)

func animate_hero(speed,dt):
	hurt -= dt
	landing -= dt
	var id = "idle"
	if phase == Phase.LOST: id = "fall"
	elif hurt > 0: id = "hurt"
	elif dodge > 0.55: id = "evade"
	elif attack > 0: id = move_name
	elif not hero.is_on_floor(): id = "jump"
	elif landing > 0: id = "land"
	elif Input.is_key_pressed(KEY_C): id = "charge"
	elif speed > 7: id = "run"
	elif speed > 0: id = "walk"
	orb.visible = id == "rasengan"
	if orb.visible:
		orb.rotate_z(dt*16)
		orb.scale = Vector3.ONE*(0.4+sin(attack*PI/0.65))
	var clip = "ninja/"+id
	if animator.assigned_animation != clip:
		animator.play(clip,0.14 if id in ["idle","run","walk"] else 0.065)

var orb = MeshInstance3D.new()

func setup_rasengan(model):
	var skeleton = model.find_children("*","Skeleton3D")[0]
	var palm = BoneAttachment3D.new()
	skeleton.add_child(palm)
	palm.bone_name = "DEF-hand.R_0676"
	palm.add_child(orb)
	orb.mesh = SphereMesh.new()
	orb.position.y = 0.38
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = BLUE
	orb.material_override = mat
	for angle in [0.0,1.1,2.2]:
		var arc = effect(Vector3.ZERO,Color.WHITE,0.62)
		arc.reparent(orb,false)
		arc.rotation.x = angle
	orb.hide()
