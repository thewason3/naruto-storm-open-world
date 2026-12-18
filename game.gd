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
var overlay = preload("res://hud.gd").new()
var motion = Vector3.ZERO
var zoom = 5.0
var arm_length = 5.0
var camera_y = 0.0
var climb_tilt = 0.0
var climbing = false
var water_step = false
var flip = 0.0
var visual_origin: Vector3
var camera_probe = SphereShape3D.new()
var objective = ""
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

var district
var map_open = false
var sun = DirectionalLight3D.new()
var daylight = 0.0
var light_tick = -1
var zone = ""
var light_cell = Vector2i(-99,-99)

func _ready():
	var village = load("res://assets/world/naruto_hiddenly_village(1).glb").instantiate()
	add_child(village)
	village.scale = Vector3(112,132,112)
	village.position = Vector3(-315,-14,344)
	# Keep the mountain relief from the reference, clearing the rebuilt city footprint.
	var cliff = Shader.new()
	cliff.code = """
	shader_type spatial;
	render_mode unshaded, cull_disabled;
	uniform sampler2D atlas : source_color, filter_linear_mipmap;
	varying float depth;
	void vertex(){ depth = (MODEL_MATRIX * vec4(VERTEX, 1.0)).z; }
	void fragment(){
		if(depth > -42.0) discard;
		ALBEDO = texture(atlas,UV).rgb;
	}
	"""
	for mesh in village.find_children("*","MeshInstance3D"):
		var terrain = ShaderMaterial.new()
		terrain.shader = cliff
		terrain.set_shader_parameter("atlas",mesh.get_active_material(0).albedo_texture)
		mesh.material_override = terrain
	district = preload("res://district.gd").new()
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
	overlay.game = self
	hud.add_child(overlay)
	visual_origin = hero.get_child(1).position
	camera_probe.radius = 0.18
	if not OS.has_feature("web"): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	reset()
	active = true

func ground(x,z):
	var hit = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x,6,z),Vector3(x,-40,z)))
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
		if id == "Naruto" and "Naruto_face" in mesh.mesh.resource_name:
			var face_mat = mesh.mesh.surface_get_material(0).duplicate()
			face_mat.albedo_texture = preload("res://assets/characters/neutral.png")
			face_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			mesh.set_surface_override_material(0,face_mat)
		mesh.visible = id == "Naruto" or id in mesh.mesh.resource_name
		# Skinning moves the geometry outside the imported bind-pose bounds.
		if mesh.visible: mesh.custom_aabb = AABB(Vector3(-10,-10,-10),Vector3(20,20,20))
	model.scale = Vector3.ONE*0.31
	model.rotation.y = angle
	model.position = -(model.transform.basis*offset)
	return body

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
	motion = Vector3.ZERO
	climbing = false
	climb_tilt = 0.0
	flip = 0.0
	hero.position = spawn
	camera_y = spawn.y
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
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP: zoom = maxf(2.6,zoom-0.45)
			MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(8.5,zoom+0.45)
			MOUSE_BUTTON_LEFT: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		KEY_M: map_open = !map_open
		KEY_N: daylight = fmod(daylight+0.5,1.0)
		KEY_H:
			hud.visible = !hud.visible
			target.visible = hud.visible
		KEY_R: reset()
		KEY_F:
			if phase == Phase.BRIEF and hero.position.distance_to(teacher.position)<4:
				phase = Phase.RUN
		KEY_SPACE:
			if jumps < 2 and phase != Phase.LOST:
				hero.velocity.y = 10
				jumps += 1
				if jumps == 2:
					flip = 0.48
					animator.play("ninja/jump",0.06)
					animator.seek(0.0)
		KEY_X:
			if dodge <= 0 and chakra >= 15 and phase != Phase.LOST:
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

func bridge_crossing(p):
	return absf(p.z-110)<6.6 and absf(wrapf(p.x,-18,18))<3 and absf(p.x)<76

func update_day(dt):
	daylight = fmod(daylight+dt/720.0,1.0)
	var tick = int(daylight*720)
	if tick == light_tick: return
	light_tick = tick
	var light = smoothstep(-0.46,0.55,cos(daylight*TAU))
	sun.light_energy = lerpf(0.1,0.46,light)
	sun.rotation_degrees.x = -20-27*light
	sun.light_color = Color("f2af82").lerp(Color.WHITE,absf(2*light-1))
	var env = camera.environment
	env.ambient_light_color = Color("8299d8").lerp(Color("fff5e5"),light)
	env.sky.sky_material.sky_top_color = Color("071331").lerp(Color("307acc"),light)
	env.sky.sky_material.sky_horizon_color = Color("34466e").lerp(Color("ffe9c5"),light)
	env.fog_light_color = Color("354365").lerp(Color("badff4"),light)

func _physics_process(dt):
	if not active: return
	clock += dt
	update_day(dt)
	yaw += (int(Input.is_key_pressed(KEY_Q))-int(Input.is_key_pressed(KEY_E)))*dt*2.35
	attack -= dt
	dodge -= dt
	var dir = Vector3(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),0,int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized().rotated(Vector3.UP,yaw)
	var speed = 8.0 if Input.is_key_pressed(KEY_SHIFT) else 3.3
	if Input.is_key_pressed(KEY_C):
		chakra = minf(100,chakra+dt*32)
		speed = 1
	if dodge > 0.55:
		speed = 17
		if dir == Vector3.ZERO: dir = -hero.basis.z
	elif attack <= 0 and dir != Vector3.ZERO:
		hero.rotation.y = lerp_angle(hero.rotation.y,atan2(dir.x,dir.z),1.0-exp(-22*dt))
	if phase == Phase.LOST: dir = Vector3.ZERO
	var airborne = not hero.is_on_floor()
	var accel = 88.0 if hero.is_on_floor() else 48.0
	if dir.is_zero_approx() and hero.is_on_floor(): accel = 200.0
	motion = motion.move_toward(dir*speed,accel*dt)
	if dodge > 0.55 or phase == Phase.LOST: motion = dir*speed
	var sprint = speed == 8.0 and dir != Vector3.ZERO and chakra > 0
	climbing = sprint and hero.is_on_wall() and hero.get_wall_normal().dot(dir)<-0.6
	if climbing:
		face(hero,-hero.get_wall_normal())
		hero.velocity.y = 5.6
		chakra = maxf(0,chakra-16*dt)
		jumps = 1
	var pond = Vector2(hero.position.x-16,hero.position.z-73).length()<4.95
	var river = absf(hero.position.z-110)<5.5
	var bridge = bridge_crossing(hero.position)
	pond = pond or (river and not bridge)
	water_step = pond and sprint and hero.position.y<2.48 and hero.velocity.y<=0
	if water_step:
		hero.position.y = move_toward(hero.position.y,2.38,dt*4)
		hero.velocity.y = 24*dt
		chakra = maxf(0,chakra-10*dt)
		jumps = 0
	elif pond and hero.position.y < 2.3:
		motion = motion.limit_length(2.6)
	walk(hero,motion,dt)
	var visual = hero.get_child(1)
	flip = maxf(0,flip-dt) if not hero.is_on_floor() and not climbing else 0.0
	var rotation_x = TAU*(1.0-flip/0.48) if flip>0 else 0.0
	climb_tilt = lerpf(climb_tilt,-PI/2 if climbing else 0.0,1.0-exp(-18*dt))
	rotation_x += climb_tilt
	visual.rotation.x = rotation_x
	var center = Vector3.UP*0.9
	visual.position = center+(visual_origin-center).rotated(Vector3.RIGHT,rotation_x)
	# As the feet rotate onto a wall, bring the sole plane to the capsule edge.
	visual.position.z -= 0.58*sin(-climb_tilt)
	if hero.is_on_floor(): jumps = 0
	if airborne and hero.is_on_floor(): landing = 0.27
	var actual = hero.get_real_velocity()
	animate_hero(absf(actual.y) if climbing else Vector2(actual.x,actual.z).length(),dt)
	if hero.position.y < -33: reset()
	if phase in [Phase.RUN,Phase.FIGHT]: elapsed += dt
	if phase == Phase.RUN and hero.position.distance_to(gates[stage].position)<2.5:
		pulse(hero.position,GOLD,2)
		stage += 1
		if stage == gates.size(): phase = Phase.FIGHT
	if phase == Phase.FIGHT: duel(dt)
	camera_y = lerpf(camera_y,hero.position.y,1.0-exp(-13*dt))
	var focus = Vector3(hero.position.x,camera_y+1.45,hero.position.z)
	var axis = Vector3(0,sin(pitch),cos(pitch)).rotated(Vector3.UP,yaw)
	var probe = PhysicsShapeQueryParameters3D.new()
	probe.shape = camera_probe
	probe.transform = Transform3D(Basis.IDENTITY,focus)
	probe.motion = axis*zoom
	probe.collision_mask = 1
	var cell = Vector2i(floor(hero.position.x/5),floor(hero.position.z/5))
	if cell != light_cell:
		light_cell = cell
		for lamp in district.lights:
			lamp.visible = lamp.global_position.distance_squared_to(hero.position)<225
	zone = district.location(hero.position)
	if zone != "":
		probe.motion = axis*minf(zoom,3.1)
	var limit = get_world_3d().direct_space_state.cast_motion(probe)[0]*probe.motion.length()
	arm_length = minf(limit,lerpf(arm_length,limit,1.0-exp(-8*dt)))
	camera.position = focus+axis*maxf(0.12,arm_length)
	camera.look_at(focus)
	camera.fov = lerpf(camera.fov,79 if sprint else 70,1.0-exp(-5*dt))
	update_ui()

func update_ui():
	for i in gates.size(): gates[i].visible = phase == Phase.RUN and stage == i
	overlay.queue_redraw()
	target.modulate = GOLD
	target.position = teacher.position+Vector3.UP*1.4
	target.text = "KAKASHI"
	match phase:
		Phase.BRIEF:
			objective = "Habla con Kakashi  [F]"
		Phase.RUN:
			target.position = gates[stage].position+Vector3.UP*1.8
			target.text = "SELLO  %d" % (stage+1)
			objective = "Cruza los aros dorados     %d / 3" % stage
		Phase.FIGHT:
			target.position = rival.position+Vector3.UP*2.4
			target.text = "¡ESQUIVA!" if windup>0 else "SASUKE"
			target.modulate = RED
			objective = "Derrota a Sasuke    •    %d PV" % enemy
		Phase.WON,Phase.LOST:
			target.text = ""
			objective = ("MISIÓN CUMPLIDA" if phase == Phase.WON else "DERROTA") + "\nR   Repetir el reto"
	if target.text != "":
		var diff = target.position-hero.position
		var bearing = wrapf(atan2(diff.x,-diff.z)+yaw,-PI,PI)
		objective += "\n%s   %d m" % [("Izquierda" if bearing<0 else "Derecha") if abs(bearing)>0.25 else "Frente",diff.length()]

# Blender timeline, in frames at 24 fps. One separator frame between clips.
const CLIPS = {
	"idle":48, "walk":20, "run":16, "jump":20, "land":8,
	"jab":8, "cross":8, "kick":8, "charge":24, "rasengan":16,
	"evade":6, "hurt":8, "climb":16, "fall":24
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
	var start = 1 # Blender starts the timeline on frame one.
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
				# Keep the stance height consistent with the ankle targets in Blender.
				if kind == Animation.TYPE_POSITION_3D and source.track_get_path(i).get_subname(0) == &"_rootJoint":
					var cycle = TAU*f/CLIPS[id]
					match id:
						"idle": value.z = -0.073
						"charge": value.z = -0.59
						"walk": value.z = -0.39
						"run","climb": value.z = -0.49 + 0.13*maxf(0,-cos(2*cycle-1.38))
						"land": value.z = -0.09 - 0.69*pow(sin(cycle/2),2)
						"jump": value.z = -0.19
						"evade": value.z = -0.75
						"jab","cross","kick","rasengan","hurt": value.z = -0.23
				clip.track_insert_key(track,f/24.0,value)
				if source.track_get_key_count(i)==1 and kind != Animation.TYPE_POSITION_3D: break
			if id in ["idle","charge","walk","run","climb"] and clip.track_get_key_count(track)>2:
				var last = clip.track_get_key_count(track)-1
				var seam = clip.track_get_key_value(track,0)
				clip.track_set_key_value(track,last,seam)
		if id in ["idle","walk","run","charge","climb"]: clip.loop_mode = Animation.LOOP_LINEAR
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
	elif climbing: id = "climb"
	elif water_step: id = "run"
	elif not hero.is_on_floor(): id = "jump"
	elif landing > 0: id = "land"
	elif Input.is_key_pressed(KEY_C): id = "charge"
	elif speed > 3.6: id = "run"
	elif speed > 0.15: id = "walk"
	animator.speed_scale = 1.0
	# A full cycle advances by the stride length authored in Blender at 0.31 scale.
	if id in ["walk","run","climb"]:
		var stride = {"walk":5.5,"run":10.8,"climb":8.5}[id]*0.31
		animator.speed_scale = clampf(speed*CLIPS[id]/(24.0*stride),0.18,2.0)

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
