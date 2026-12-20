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
var vfx: CombatVFX = preload("res://vfx.gd").new()
var sfx: CombatAudio = preload("res://audio_fx.gd").new()
var enemies: Array = []
var locked_enemy = null
var lock_ring: MeshInstance3D
var hero_guard_shield: MeshInstance3D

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
const MAX_HP = 300
var hp = MAX_HP
var enemy = 360
var chakra = 100.0
var exhausted := false
var seal_time := 0.0
const SEAL_DURATION := 0.42
var feedback := ""
var feedback_t := 0.0
var rush_target

var elapsed = 0.0
var best = 0.0
var yaw = 0.0
var pitch = 0.24
var attack = 0.0
var windup = 0.0
var recovery = 0.0
var dodge = 0.0
var dodge_dir = Vector3.ZERO
var jumps = 0
var active = false
var spawn: Vector3
var arena: Vector3
var clock = 0.0

# Phase 3 Combat state (Naruto)
var guard_hp = 100.0
var guard_broken = 0.0
var guarding = false
var subs = 4
var max_subs = 4
var sub_regen = 0.0
var sub_invuln = 0.0
var chakra_dash_t = 0.0
var chakra_dash_dir = Vector3.ZERO
var air_chase_t = 0.0
var air_combo = 0
var kunai_cd = 0.0
var kunai_toggle = true
var arms = preload("res://combat_arms.gd").new()
var knockdown_t = 0.0
var getup_t = 0.0
var knock_vel = Vector3.ZERO
var last_attacker = null

# Synchronized attack window (Beta 05.1)
var atk_dur = 0.0
var atk_hit_at = 0.0
var atk_hit_done = true
var atk_dmg = 12
var atk_reach = 1.5
var atk_knock = 3.5
var atk_launch = 0.0
var atk_heavy = false
var atk_special = false
var atk_is_throw = false
var atk_hit_set := {}
var queued_action = "" # Input buffer for buttery Storm combos ("combo", "rasengan", "launch")
var hitstop_t = 0.0
var rasengan_dir = Vector3.ZERO

# AI difficulty & multi-enemy challenge (Beta 05.3)
var ai_difficulty = 0 # 0=Genin, 1=Chunin, 2=Jonin
var multi_enemy = false
var combat_blend = 0.0
var shake_t = 0.0
var shake_amp = 0.0
var step_dust_t = 0.0
var charge_sfx_t = 0.0

var district
var map_open = false
var sun = DirectionalLight3D.new()
var daylight = 0.0
var light_tick = -1
var zone = ""
var light_cell = Vector2i(-99, -99)

func _ready():
	var village = load("res://assets/world/naruto_hiddenly_village(1).glb").instantiate()
	add_child(village)
	village.scale = Vector3(112, 132, 112)
	village.position = Vector3(-315, -14, 344)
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
	for mesh in village.find_children("*", "MeshInstance3D"):
		var terrain = ShaderMaterial.new()
		terrain.shader = cliff
		terrain.set_shader_parameter("atlas", mesh.get_active_material(0).albedo_texture)
		mesh.material_override = terrain
	district = preload("res://district.gd").new()
	add_child(district)
	district.build()
	add_child(vfx)
	add_child(sfx)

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

	sun.rotation_degrees = Vector3(-47, -32, 0)
	sun.light_energy = 0.61
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 50
	add_child(sun)
	await get_tree().physics_frame
	await get_tree().physics_frame
	spawn = ground(0, 60)
	arena = ground(14, 54)
	teacher = load("res://assets/characters/hatake_kakashi.glb").instantiate()
	add_child(teacher)
	teacher.position = ground(0, 57) + Vector3.UP
	hero = fighter("Naruto", Vector3(1.47, 0, -0.72), 0.0)
	_setup_hero_guard_shield()
	_spawn_enemies()

	lock_ring = effect(Vector3.ZERO, GOLD, 0.95)
	lock_ring.hide()

	for point in [ground(-18, 46), ground(4, 46), arena]:
		var ring = effect(point + Vector3.UP, GOLD, 1.3)
		ring.rotation.x = PI / 2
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
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	reset()
	active = true

func _setup_hero_guard_shield():
	hero_guard_shield = MeshInstance3D.new()
	var sm = SphereMesh.new()
	sm.radius = 0.96
	sm.height = 1.88
	hero_guard_shield.mesh = sm
	var gmat = StandardMaterial3D.new()
	gmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gmat.albedo_color = Color(0.28, 0.85, 1.0, 0.28)
	hero_guard_shield.material_override = gmat
	hero_guard_shield.position.y = 0.95
	hero_guard_shield.visible = false
	hero.add_child(hero_guard_shield)

func _spawn_enemies():
	for e in enemies:
		if is_instance_valid(e.body):
			e.body.queue_free()
		if is_instance_valid(e):
			e.queue_free()
	enemies.clear()
	var sasuke = EnemyFighter.new()
	add_child(sasuke)
	sasuke.setup(self, "Sasuke", arena, Color.WHITE, EnemyFighter.Style.BALANCED, true)
	enemies.append(sasuke)
	rival = sasuke.body

	var ally_a = EnemyFighter.new()
	add_child(ally_a)
	ally_a.setup(self, "Ninja Ofensivo", ground(19, 51), Color("a84444"), EnemyFighter.Style.OFFENSIVE, false)
	enemies.append(ally_a)

	var ally_b = EnemyFighter.new()
	add_child(ally_b)
	ally_b.setup(self, "Ninja Defensivo", ground(10, 49), Color("446ca8"), EnemyFighter.Style.DEFENSIVE, false)
	enemies.append(ally_b)
	_sync_enemy_visibility()

func _sync_enemy_visibility():
	for i in enemies.size():
		var active_enemy = (i == 0) or multi_enemy
		enemies[i].alive = active_enemy and enemies[i].hp > 0
		enemies[i].body.visible = active_enemy and (phase != Phase.WON or enemies[i].alive)
		if not active_enemy:
			enemies[i].body.position = Vector3(0, -100, 0)

func ground(x, z):
	var hit = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x, 6, z), Vector3(x, -40, z), 1))
	if hit.is_empty():
		return Vector3(x, 0.04, z)
	return hit.position + Vector3.UP * 0.04

func has_line_of_sight(from_pos: Vector3, to_pos: Vector3) -> bool:
	var q = PhysicsRayQueryParameters3D.create(from_pos, to_pos, 1)
	var hit = get_world_3d().direct_space_state.intersect_ray(q)
	return hit.is_empty()

func add_shake(amount: float):
	shake_t = maxf(shake_t, 0.22)
	shake_amp = maxf(shake_amp, amount)

func fighter(id, offset, angle):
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
	for mesh in model.find_children("*", "MeshInstance3D"):
		if id == "Naruto" and "Naruto_face" in mesh.mesh.resource_name:
			var face_mat = mesh.mesh.surface_get_material(0).duplicate()
			face_mat.albedo_texture = preload("res://assets/characters/neutral.png")
			face_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			mesh.set_surface_override_material(0, face_mat)
		mesh.visible = id == "Naruto" or id in mesh.mesh.resource_name
		# Skinning moves the geometry outside the imported bind-pose bounds.
		if mesh.visible: mesh.custom_aabb = AABB(Vector3(-10, -10, -10), Vector3(20, 20, 20))
	model.scale = Vector3.ONE * 0.31
	model.rotation.y = angle
	model.position = -(model.transform.basis * offset)
	if id == "Naruto":
		body.add_child(orb)
		arms.bake(body, animator, "ninja")
	return body

func effect(pos, color, radius):
	var ring = MeshInstance3D.new()
	ring.mesh = TorusMesh.new()
	ring.mesh.outer_radius = radius
	ring.mesh.inner_radius = radius * 0.91
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	ring.material_override = mat
	add_child(ring)
	ring.position = pos
	return ring

func pulse(pos, color, size):
	var ring = effect(pos + Vector3.UP * 0.35, color, size)
	ring.scale = Vector3.ONE * 0.15
	var tween = create_tween()
	tween.tween_property(ring, "scale", Vector3.ONE, 0.26)
	tween.tween_callback(ring.queue_free)

const JUTSUS = [
	{"title":"Clones de sombra","cost":30,"wait":10.0},
	{"title":"Rasengan gigante","cost":55,"wait":7.0},
	{"title":"Rasenshuriken","cost":45,"wait":6.0},
]
var cooldowns = [0.0,0.0,0.0]
var clones := []
var giant := false
var wind_cast := false
var parry_time := 0.0
var parry_cd := 0.0
var training := false

func practice():
	if phase == Phase.FIGHT: return
	reset()
	training = true
	phase = Phase.FIGHT
	locked_enemy = enemies[0]
	hero.position = ground(arena.x + 9, arena.z)
	camera_y = hero.position.y
	yaw = PI/2
	face(hero,arena-hero.position)
	sfx.play_sfx("lock",1.0)

func clear_clones():
	for clone in clones: clone.queue_free()
	clones.clear()

func clone_target(body):
	for clone in clones:
		if clone.life > 0 and body.position.distance_to(clone.position) < 2.5 and has_line_of_sight(body.position+Vector3.UP,clone.position+Vector3.UP):
			return clone
	return hero

func cast_jutsu(slot):
	var skill = JUTSUS[slot]
	feedback_t = 1.1
	if phase != Phase.FIGHT:
		feedback = "Pulsa B para practicar contra Sasuke"
		return
	if cooldowns[slot] > 0:
		feedback = "%s · %.1f s" % [skill.title,cooldowns[slot]]
		return
	if chakra < skill.cost:
		feedback = "Mantén C · necesitas %d de chakra" % skill.cost
		return
	if attack > 0 or hurt > 0 or dodge > 0.55 or chakra_dash_t > 0 or air_chase_t > 0 or knockdown_t > 0 or getup_t > 0 or guard_broken > 0:
		feedback = "Espera a recuperar la postura"
		return
	var target_e = _preferred_target()
	if target_e == null: return
	if slot == 1:
		strike(true)
		if attack <= 0: return
		giant = true
		chakra -= skill.cost - 35
		atk_dmg = 62
		atk_reach = 3.4
		atk_knock = 15.0
		atk_launch = 6.0
	else:
		queued_action = ""
		face(hero,target_e.body.position-hero.position)
		chakra -= skill.cost
		atk_special = false
		atk_is_throw = slot == 2
		atk_hit_done = false
		wind_cast = slot == 2
		move_name = "throw" if wind_cast else "charge"
		atk_dur = 0.90 if wind_cast else 0.65
		atk_hit_at = 0.54 if wind_cast else 0.46
		attack = atk_dur
		if wind_cast:
			arms.hold(hero,vfx,true)
			vfx.wind_blade(arms.held)
		sfx.play_sfx("charge",1.2)
	cooldowns[slot] = skill.wait
	feedback = skill.title

func summon():
	for side in [-1,1]:
		var pos = hero.position + hero.basis.x * 1.25 * side
		if not has_line_of_sight(hero.position+Vector3.UP,pos+Vector3.UP): pos = hero.position
		var clone = preload("res://shadow_clone.gd").new()
		clone.spawn(self,side,pos)
		clones.append(clone)
	sfx.play_sfx("sub",1.0)

func reset():
	clear_clones()
	training = false
	giant = false
	wind_cast = false
	parry_time = 0
	parry_cd = 0
	cooldowns.fill(0.0)
	exhausted = false
	seal_time = 0.0
	feedback_t = 0.0
	hud_charge_t = 0.0
	hud_guard_t = 0.0
	rush_target = null
	hurt = 0.0
	landing = 0.0
	last_hit = -1.0
	combo = 0
	air_combo = 0
	motion = Vector3.ZERO
	climbing = false
	climb_tilt = 0.0
	flip = 0.0
	hero.position = spawn
	camera_y = spawn.y
	hero.velocity = Vector3.ZERO
	hero.rotation = Vector3(0, PI, 0)
	phase = Phase.BRIEF
	stage = 0
	hp = MAX_HP
	chakra = 100.0
	guard_hp = 100.0
	guard_broken = 0.0
	guarding = false
	subs = max_subs
	sub_regen = 0.0
	sub_invuln = 0.0
	chakra_dash_t = 0.0
	air_chase_t = 0.0
	kunai_cd = 0.0
	knockdown_t = 0.0
	getup_t = 0.0
	knock_vel = Vector3.ZERO
	last_attacker = null
	locked_enemy = null
	if lock_ring: lock_ring.hide()
	if hero_guard_shield: hero_guard_shield.hide()
	atk_hit_done = true
	atk_hit_set.clear()
	atk_dur = 0.0
	attack = 0.0
	move_name = ""
	queued_action = ""
	hitstop_t = 0.0
	dodge = 0.0
	windup = 0.0
	recovery = 0.0
	elapsed = 0.0
	yaw = 0.0
	pitch = 0.24
	jumps = 0
	shake_t = 0.0
	shake_amp = 0.0
	arms.discard()
	kunai_toggle = true
	vfx.clear_projectiles()
	for i in enemies.size():
		enemies[i].reset(ai_difficulty)
	_sync_enemy_visibility()
	_sync_enemy_hp_total()

func _sync_enemy_hp_total():
	var total = 0
	for i in enemies.size():
		if i == 0 or multi_enemy:
			total += enemies[i].hp
	enemy = total

func alive_enemies() -> Array:
	var out = []
	for i in enemies.size():
		if (i == 0 or multi_enemy) and enemies[i].alive:
			out.append(enemies[i])
	return out

func toggle_lock_on():
	if phase != Phase.FIGHT:
		locked_enemy = null
		return
	var candidates = alive_enemies().filter(func(e): return hero.position.distance_to(e.body.position) < 34.0)
	if candidates.is_empty():
		locked_enemy = null
		return
	candidates.sort_custom(func(a, b): return hero.position.distance_squared_to(a.body.position) < hero.position.distance_squared_to(b.body.position))
	if locked_enemy == null or locked_enemy not in candidates:
		locked_enemy = candidates[0]
		sfx.play_sfx("lock", 1.0)
	else:
		var idx = candidates.find(locked_enemy)
		if idx + 1 < candidates.size():
			locked_enemy = candidates[idx + 1]
			sfx.play_sfx("lock", 1.15)
		else:
			locked_enemy = null
			sfx.play_sfx("lock", 0.78)

var right_dragging = false
var hud_guard_t = 0.0
var hud_charge_t = 0.0

func aim_point_from_camera() -> Vector3:
	var vp = get_viewport().get_visible_rect().size
	var center = vp * 0.5
	var ray_o = camera.project_ray_origin(center)
	var ray_d = camera.project_ray_normal(center)
	var q = PhysicsRayQueryParameters3D.create(ray_o, ray_o + ray_d * 48.0, 1 | 2)
	q.exclude = [hero.get_rid()]
	var hit = get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty():
		return hit.position
	return ray_o + ray_d * 35.0

func select_enemy_at_screen_pos(screen_pos: Vector2) -> bool:
	var ray_o = camera.project_ray_origin(screen_pos)
	var ray_d = camera.project_ray_normal(screen_pos)
	var best_e = null
	var best_d = 1.9
	for e in alive_enemies():
		var p = e.body.position + Vector3.UP * 1.0
		var v = p - ray_o
		var proj = v.dot(ray_d)
		if proj < 0.5 or proj > 48.0: continue
		var perp = (v - ray_d * proj).length()
		if perp < best_d:
			best_d = perp
			best_e = e
	if best_e != null:
		locked_enemy = best_e
		sfx.play_sfx("lock", 1.05)
		return true
	return false

func trigger_skill_slot(slot_idx: int):
	match slot_idx:
		0: strike(false)
		1: do_launch_or_chase()
		2: strike(true)
		3: do_kunai_throw()
		4: do_chakra_dash()
		5: hud_guard_t = 0.75
		6: do_substitution()
		7: _do_evade()
		8: hud_charge_t = 1.0
		9: toggle_lock_on()
		10,11,12: cast_jutsu(slot_idx-10)

func set_difficulty(diff: int):
	ai_difficulty = clampi(diff, 0, 2)
	var sub_cap = [1, 2, 4][ai_difficulty]
	for e in enemies:
		e.max_subs = sub_cap
		e.subs = mini(e.subs, sub_cap)

func toggle_multi_enemy():
	multi_enemy = !multi_enemy
	for i in range(1, enemies.size()):
		enemies[i].reset(ai_difficulty)
	_sync_enemy_visibility()
	_sync_enemy_hp_total()

func _input(event):
	if not active: return
	if event is InputEventMouseMotion:
		if right_dragging:
			yaw -= event.relative.x * 0.004
			pitch = clampf(pitch + event.relative.y * 0.004, -0.18, 1.1)
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			right_dragging = event.pressed
		if event.pressed:
			match event.button_index:
				MOUSE_BUTTON_WHEEL_UP: zoom = maxf(2.6, zoom - 0.45)
				MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(8.5, zoom + 0.45)
				MOUSE_BUTTON_LEFT:
					if overlay.handle_click(event.position):
						return
					var selected = select_enemy_at_screen_pos(event.position)
					if not selected or hero.position.distance_to(locked_enemy.body.position) <= 5.5:
						strike(false)
				MOUSE_BUTTON_MIDDLE:
					toggle_lock_on()
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_ESCAPE:
			locked_enemy = null
			right_dragging = false
		KEY_M: map_open = !map_open
		KEY_N: daylight = fmod(daylight + 0.5, 1.0)
		KEY_H:
			hud.visible = !hud.visible
			target.visible = hud.visible
		KEY_R: reset()
		KEY_B: practice()
		KEY_7: cast_jutsu(0)
		KEY_8: cast_jutsu(1)
		KEY_9: cast_jutsu(2)
		KEY_F1: set_difficulty(EnemyFighter.Diff.GENIN)
		KEY_F2: set_difficulty(EnemyFighter.Diff.CHUNIN)
		KEY_F3: set_difficulty(EnemyFighter.Diff.JONIN)
		KEY_G: toggle_multi_enemy()
		KEY_TAB: toggle_lock_on()
		KEY_F:
			if phase == Phase.BRIEF and hero.position.distance_to(teacher.position) < 4:
				phase = Phase.RUN
		KEY_SPACE:
			if knockdown_t > 0.0 and hero.is_on_floor():
				knockdown_t = 0.0
				getup_t = 0.25
				sub_invuln = 0.35
				vfx.spawn_dust(hero.position, 5, 1.0)
			elif jumps < 2 and phase != Phase.LOST and guard_broken <= 0.0 and getup_t <= 0.0:
				hero.velocity.y = 10
				jumps += 1
				if jumps == 2:
					flip = 0.48
					animator.play("ninja/jump", 0.06)
					animator.seek(0.0)
				vfx.spawn_dust(hero.position, 4, 0.85)
		KEY_1, KEY_J: strike(false)
		KEY_2, KEY_L: do_launch_or_chase()
		KEY_3, KEY_K: strike(true)
		KEY_4, KEY_I: do_kunai_throw()
		KEY_5, KEY_U: do_chakra_dash()
		KEY_6, KEY_Z: do_substitution()
		KEY_X: _do_evade()

func _input_move_dir() -> Vector3:
	return Vector3(
		int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A)),
		0,
		int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
	).normalized().rotated(Vector3.UP, yaw)

func _do_evade():
	if dodge > 0.0 or chakra < 15.0 or phase == Phase.LOST or guard_broken > 0.0:
		return
	chakra -= 15.0
	if attack > 0:
		attack = 0.0
		atk_hit_done = true
		arms.discard()
		queued_action = ""
	dodge = 0.8
	knockdown_t = 0.0
	getup_t = 0.0
	var d = _input_move_dir()
	if d == Vector3.ZERO:
		if locked_enemy != null and locked_enemy.alive:
			var to_t = locked_enemy.body.position - hero.position
			to_t.y = 0
			d = to_t.normalized().rotated(Vector3.UP, PI * 0.5) if to_t.length() > 0.1 else -hero.basis.z
		else:
			d = -hero.basis.z
	dodge_dir = d.normalized()
	face(hero, dodge_dir)
	pulse(hero.position, BLUE, 1.6)
	vfx.spawn_dust(hero.position, 6, 1.0)
	sfx.play_sfx("dash", 1.1)

func do_substitution() -> bool:
	if subs <= 0 or phase == Phase.LOST or sub_invuln > 0.0:
		return false
	if phase != Phase.FIGHT and hurt <= 0.0 and knockdown_t <= 0.0:
		return false
	subs -= 1
	sub_invuln = 0.52
	hurt = 0.0
	knockdown_t = 0.0
	getup_t = 0.0
	guard_broken = 0.0
	knock_vel = Vector3.ZERO
	attack = 0.0
	atk_hit_done = true
	var old_pos = hero.position
	vfx.spawn_substitution_log(old_pos)
	sfx.play_sfx("sub", 1.0)
	var ref_enemy = last_attacker if (last_attacker != null and last_attacker.alive) else locked_enemy
	if ref_enemy == null:
		var al = alive_enemies()
		if not al.is_empty(): ref_enemy = al[0]
	if ref_enemy != null:
		var behind = ref_enemy.body.position - ref_enemy.body.basis.z * 2.25
		behind.y = maxf(ref_enemy.body.position.y + 0.05, old_pos.y)
		if has_line_of_sight(ref_enemy.body.position + Vector3.UP * 0.9, behind + Vector3.UP * 0.9):
			hero.position = behind
		else:
			hero.position = old_pos - hero.basis.z * 2.2 + Vector3.UP * 0.2
		face(hero, ref_enemy.body.position - hero.position)
	else:
		hero.position = old_pos - hero.basis.z * 2.5 + Vector3.UP * 0.2
	return true

func do_chakra_dash() -> bool:
	if exhausted or chakra < 12.0 or phase == Phase.LOST or guard_broken > 0.0 or knockdown_t > 0.0 or getup_t > 0.0:
		return false
	chakra -= 12.0
	# Storm-style combo cancel: Chakra Dash cancels recovery to extend combos!
	attack = 0.0
	atk_hit_done = true
	chakra_dash_t = 0.30
	var target_e = _preferred_target()
	if target_e != null and hero.position.distance_to(target_e.body.position) < 28.0:
		var to_e = target_e.body.position - hero.position
		to_e.y = 0
		chakra_dash_dir = to_e.normalized() if to_e.length() > 0.1 else hero.basis.z
	else:
		var d = _input_move_dir()
		chakra_dash_dir = d if d != Vector3.ZERO else hero.basis.z
	face(hero, chakra_dash_dir)
	pulse(hero.position, BLUE, 1.5)
	vfx.spawn_chakra_aura(hero.position, BLUE, 6)
	vfx.spawn_dust(hero.position, 5, 1.0)
	sfx.play_sfx("dash", 1.25)
	return true

func do_kunai_throw() -> bool:
	if attack > 0 or hurt > 0 or dodge > 0.55 or exhausted or kunai_cd > 0.0 or chakra < 5.0 or phase == Phase.LOST or guard_broken > 0.0 or knockdown_t > 0.0 or getup_t > 0.0:
		return false
	chakra -= 5.0
	kunai_cd = 0.52
	attack = 0.50
	atk_dur = attack
	atk_hit_at = 0.30
	atk_hit_done = false
	atk_is_throw = true
	atk_special = false
	wind_cast = false
	move_name = "throw"
	var t_aim = _preferred_target()
	if t_aim != null and hero.position.distance_to(t_aim.body.position) < 34.0:
		face(hero, t_aim.body.position - hero.position)
	arms.hold(hero, vfx, kunai_toggle)
	return true

func do_launch_or_chase():
	if phase == Phase.LOST or guard_broken > 0.0 or knockdown_t > 0.0 or getup_t > 0.0:
		return
	var target_e = _preferred_target()
	# Air Chase if target is airborne!
	if target_e != null and target_e.is_airborne() and hero.position.distance_to(target_e.body.position) < 14.0:
		air_chase_t = 0.24
		attack = 0.0
		atk_hit_done = true
		queued_action = ""
		var to_e = (target_e.body.position + Vector3.UP * 0.2) - hero.position
		face(hero, to_e)
		hero.velocity = to_e.normalized() * 17.0
		hero.velocity.y = maxf(hero.velocity.y, 7.4)
		jumps = 1
		vfx.spawn_chakra_aura(hero.position, GOLD, 5)
		sfx.play_sfx("dash", 1.35)
		return
	# Storm cancel: allow launching right after a melee hit lands, or buffer if mid-windup
	if attack > 0.0 and not (atk_hit_done and not atk_special):
		queued_action = "launch"
		return
	# Launcher uppercut
	queued_action = ""
	move_name = "launch"
	attack = 0.36
	atk_dur = 0.36
	atk_hit_at = 0.14
	atk_hit_done = false
	atk_hit_set.clear()
	atk_dmg = 14
	atk_reach = 2.95
	atk_knock = 2.2
	atk_launch = 10.8
	atk_heavy = false
	atk_special = false
	atk_is_throw = false
	if target_e != null and hero.position.distance_to(target_e.body.position) < 6.0:
		face(hero, target_e.body.position - hero.position)
	sfx.play_sfx("swing", 1.2)

func _preferred_target():
	if locked_enemy != null and locked_enemy.alive:
		return locked_enemy
	var al = alive_enemies()
	if al.is_empty(): return null
	al.sort_custom(func(a, b): return hero.position.distance_squared_to(a.body.position) < hero.position.distance_squared_to(b.body.position))
	return al[0]

func strike(special):
	if phase == Phase.LOST or guard_broken > 0.0 or knockdown_t > 0.0 or getup_t > 0.0:
		return
	if special and chakra < 35.0:
		feedback = "Rasengan requiere 35 de chakra · Mantén C"
		feedback_t = 1.1
		return
	if hurt > 0 or dodge > 0.55 or chakra_dash_t > 0:
		queued_action = "rasengan" if special else "combo"
		return
	# Storm cancel & input buffering:
	# - Rasengan cancels melee recovery right after impact (combo -> Rasengan!)
	# - Pressing Combo during late animation buffers the next hit seamlessly!
	if attack > 0.0:
		if special and atk_hit_done and not atk_special:
			pass # Allow immediate combo-to-Rasengan cancel!
		elif not special and atk_hit_done and not atk_special and attack <= 0.14:
			pass # Tight Storm combo chain window!
		else:
			queued_action = "rasengan" if special else "combo"
			return

	queued_action = ""
	var airborne = not hero.is_on_floor() and not climbing and not water_step
	var t = _preferred_target()
	if special:
		combo = 0
		air_combo = 0
		# Wind-up, a bounded dash, then a palm strike. Never retarget mid-cast.
		rush_target = null
		rasengan_dir = hero.basis.z
		var travel = 4.0
		if t != null and hero.position.distance_to(t.body.position) <= 18.0:
			if not has_line_of_sight(hero.position + Vector3.UP, t.body.position + Vector3.UP):
				feedback = "Rasengan · Camino bloqueado"
				feedback_t = 0.9
				return
			rush_target = t
			var delta = t.body.position - hero.position
			delta.y = 0
			travel = maxf(0.0, delta.length() - 1.35)
			if delta.length() > 0.05:
				rasengan_dir = delta.normalized()
				face(hero, rasengan_dir)
		giant = false
		move_name = "rasengan"
		atk_hit_at = 0.36 + travel / 26.0
		atk_dur = atk_hit_at + 0.26
		attack = atk_dur
		atk_dmg = 38
		atk_reach = 2.65
		atk_knock = 11.5
		atk_launch = 3.8
		atk_heavy = true
		atk_special = true
		chakra -= 35.0
		vfx.spawn_chakra_aura(hero.position, BLUE, 8)
		sfx.play_sfx("rasengan", 1.0, -2.0)
	elif airborne:
		move_name = "air_hit"
		air_combo = (air_combo + 1) % 3
		var is_finisher = (air_combo == 0)
		attack = 0.26
		atk_dur = 0.26
		atk_hit_at = 0.10
		atk_dmg = 16 if is_finisher else 12
		atk_reach = 2.95
		atk_knock = 8.5 if is_finisher else 2.2
		atk_launch = -5.5 if is_finisher else 4.2
		atk_heavy = is_finisher
		atk_special = false
		hero.velocity.y = maxf(hero.velocity.y, 4.4)
		sfx.play_sfx("swing", 1.15)
	else:
		if clock - last_hit > 0.95:
			combo = 0
		move_name = ["jab", "cross", "kick"][combo]
		var is_finisher = (combo == 2)
		combo = (combo + 1) % 3
		attack = 0.44 if is_finisher else 0.38
		atk_dur = attack
		atk_hit_at = attack * 0.5
		atk_dmg = 18 if is_finisher else 12
		atk_reach = 1.75 if is_finisher else 1.5
		atk_knock = 8.2 if is_finisher else 2.6
		atk_launch = 0.0
		atk_heavy = is_finisher
		atk_special = false
		sfx.play_sfx("swing", 0.95 + combo * 0.08)

	last_hit = clock
	atk_hit_done = false
	atk_is_throw = false
	atk_hit_set.clear()
	if t != null and hero.position.distance_to(t.body.position) < maxf(atk_reach + 3.0, 7.5):
		face(hero, t.body.position - hero.position)

func _resolve_hero_attack():
	atk_hit_done = true
	if move_name == "charge":
		summon()
		return
	if atk_is_throw:
		var weapon = arms.release(animator)
		var origin = weapon.global_position
		var t_aim = _preferred_target()
		var aim = hero.basis.z
		if t_aim != null and hero.position.distance_to(t_aim.body.position) < 34.0:
			aim = ((t_aim.body.position + Vector3.UP * 1.05) - origin).normalized()
		if wind_cast:
			vfx.launch(weapon,aim,hero,44,true,"wind")
			sfx.play_sfx("rasengan",1.25)
			return
		vfx.launch(weapon, aim, hero, 8, kunai_toggle)
		sfx.play_sfx("kunai", 1.05)
		kunai_toggle = !kunai_toggle
		return

	pulse(hero.position, BLUE if atk_special else GOLD, atk_reach * (0.95 if atk_special else 0.65))
	if atk_special:
		animator.seek(0.625 * CLIPS.rasengan / 24.0,true)
		var blast_pos = hero.global_transform * (arms.grip() + Vector3.BACK * 0.1)
		pulse(blast_pos, Color.WHITE, 2.2)
		vfx.spawn_burst(blast_pos, BLUE, 20, 9.0, 1.15, 2.6)
		vfx.spawn_burst(blast_pos, Color.WHITE, 10, 6.0, 0.75, 2.0)
	# Allow starting the duel immediately if the player attacks Sasuke directly in Konoha
	if phase in [Phase.BRIEF, Phase.RUN]:
		var near = _preferred_target()
		if near != null and hero.position.distance_to(near.body.position) < maxf(atk_reach + 1.5, 6.0):
			phase = Phase.FIGHT
			locked_enemy = near
	if phase != Phase.FIGHT:
		return
	var fwd = hero.basis.z
	for e in alive_enemies():
		if atk_hit_set.has(e): continue
		var delta = e.body.position - hero.position
		var dist = delta.length()
		if dist >= atk_reach: continue
		# Wall / obstacle occlusion check (Beta 05.1)
		if not has_line_of_sight(hero.position + Vector3.UP * 1.0, e.body.position + Vector3.UP * 1.0):
			continue
		var flat = Vector3(delta.x, 0.0, delta.z)
		var dir = flat.normalized() if flat.length() > 0.001 else fwd
		if fwd.dot(dir) < 0.15 and flat.length() > 1.05:
			continue
		atk_hit_set[e] = true
		var before = e.hp
		var res = e.receive_hit(self, atk_dmg, dir, atk_knock, atk_launch, atk_heavy, not atk_special)
		var label = {"blocked":"Bloqueo", "guard_break":"Guardia rota", "sub":"Sustitución", "invuln":"Recuperación"}.get(res, "Rasengan" if atk_special else "Golpe")
		if giant and atk_special and res == "hit": label = "Rasengan gigante"
		feedback = "%s · %s · −%d PV" % [e.id_name, label, before - e.hp]
		feedback_t = 0.85
		if res == "hit":
			pulse(e.body.position, BLUE if atk_special else RED, 1.6 if atk_special else (1.35 if atk_heavy else 0.95))
			vfx.spawn_burst(e.body.position + Vector3.UP * 1.0, BLUE if atk_special else GOLD, 16 if atk_special else (10 if atk_heavy else 6), 8.0 if atk_special else 5.2, 1.0 if atk_special else 0.6, 2.0)
			if atk_heavy or atk_special:
				sfx.play_sfx("hit_heavy", 0.92 if atk_special else 1.0, -1.5)
				add_shake(0.38 if atk_special else 0.20)
				hitstop_t = 0.085 if atk_special else 0.055
			else:
				sfx.play_sfx("hit_light", randf_range(0.95, 1.12))
				hitstop_t = 0.028
	_sync_enemy_hp_total()
	_check_victory()

func _check_victory():
	if phase == Phase.FIGHT and alive_enemies().is_empty():
		clear_clones()
		phase = Phase.WON
		locked_enemy = null
		if lock_ring: lock_ring.hide()
		if not training and (best == 0.0 or elapsed < best):
			best = elapsed

func hero_receive_hit(attacker, dmg: int, knock_dir: Vector3, knock_force: float, is_heavy: bool):
	if phase in [Phase.LOST,Phase.WON] or sub_invuln > 0.0 or dodge > 0.49 or getup_t > 0.0:
		return
	if knockdown_t > 0.0 or hurt > 0.0:
		return
	if ai_difficulty == 0:
		dmg = maxi(1, roundi(dmg * 0.60))
	last_attacker = attacker
	# Guard block check
	if guarding and guard_broken <= 0.0 and knockdown_t <= 0.0:
		if parry_time > 0:
			parry_time = 0.0
			chakra = minf(100,chakra+12)
			if attacker != null:
				attacker.guard_broken = 0.88
				attacker.atk_timer = 0
				attacker.ai_guard_t = 0
			feedback = "Bloqueo perfecto · +12 de chakra"
			feedback_t = 1.0
			vfx.spawn_burst(hero.position+Vector3.UP,GOLD,14,5.0)
			sfx.play_sfx("guard",1.4)
			return
		var chip = int(round(dmg * 0.2))
		var gd_dmg = float(dmg) * (1.75 if is_heavy else 1.1)
		guard_hp = maxf(0.0, guard_hp - gd_dmg)
		hp = maxi(1, hp - chip)
		knock_vel = knock_dir * (knock_force * 0.4)
		vfx.spawn_burst(hero.position + Vector3.UP * 1.0, BLUE, 6, 4.0, 0.55, 1.0)
		if guard_hp <= 0.0:
			guarding = false
			guard_broken = 1.6
			hurt = 0.55
			vfx.spawn_guard_break(hero.position)
			sfx.play_sfx("guard_break", 1.0, -2.0)
			add_shake(0.30)
		else:
			sfx.play_sfx("guard", 1.0)
		return

	hp = maxi(0, hp - dmg)
	hurt = 0.34
	attack = 0.0
	atk_hit_done = true
	chakra_dash_t = 0.0
	knock_vel = knock_dir * knock_force
	vfx.spawn_burst(hero.position + Vector3.UP * 1.0, RED, 8 if is_heavy else 5, 5.2, 0.7, 1.5)
	if is_heavy:
		hero.velocity.y = maxf(hero.velocity.y, 4.4)
		knockdown_t = 0.95
		sfx.play_sfx("knockdown", 1.0, -2.0)
		add_shake(0.26)
	else:
		sfx.play_sfx("hit_light", 0.88)
	if hp <= 0:
		clear_clones()
		phase = Phase.LOST
		locked_enemy = null
		if lock_ring: lock_ring.hide()

func _on_projectile_hit(pr: Dictionary, pos: Vector3) -> bool:
	if pr.owner == hero:
		if phase != Phase.FIGHT: return false
		for e in alive_enemies():
			if pos.distance_to(e.body.position + Vector3.UP * 1.0) < (1.22 if pr.kind == "wind" else 0.88) and has_line_of_sight(pos,e.body.position+Vector3.UP):
				var d = Vector3(pr.vel.x, 0, pr.vel.z).normalized()
				var wind = pr.kind == "wind"
				var before = e.hp
				var res = e.receive_hit(self, pr.dmg, d, 9.0 if wind else 2.6, 0.0, wind, false)
				if wind:
					vfx.spawn_burst(pos,Color("bafcff"),25,9.0)
					pulse(pos,BLUE,2.7)
					feedback = "Rasenshuriken · −%d PV" % (before-e.hp)
					feedback_t = 1.0
				if res == "hit":
					vfx.spawn_burst(pos, GOLD, 6, 4.5, 0.5, 1.2)
					sfx.play_sfx("hit_light", 1.2)
				_sync_enemy_hp_total()
				_check_victory()
				return true
	else:
		for clone in clones:
			if clone.life > 0 and pos.distance_to(clone.position+Vector3.UP) < 0.82:
				clone.life = 0
				return true
		if pos.distance_to(hero.position + Vector3.UP * 1.0) < (1.18 if pr.kind == "fire" else 0.88):
			var d = Vector3(pr.vel.x, 0, pr.vel.z).normalized()
			if pr.kind == "fire":
				vfx.spawn_burst(pos,Color("ff792b"),20,7.0)
			hero_receive_hit(null, pr.dmg, d, 6.5 if pr.kind == "fire" else 2.5, pr.kind == "fire")
			return true
	return false

func face(body, dir):
	if abs(dir.x) + abs(dir.z) > 0.001:
		body.rotation.y = atan2(dir.x, dir.z)

func walk(body, dir, dt):
	body.velocity.x = dir.x
	body.velocity.z = dir.z
	body.velocity.y -= 24 * dt
	body.move_and_slide()

func duel(dt):
	for clone in clones.duplicate():
		clone.step(self,dt)
		if clone.life <= 0:
			vfx.spawn_burst(clone.position+Vector3.UP,Color.WHITE,9,3.0)
			clones.erase(clone)
			clone.queue_free()
	var al = alive_enemies()
	if al.is_empty():
		_check_victory()
		return
	# Release lock if locked enemy died or went too far
	if locked_enemy != null and (not locked_enemy.alive or hero.position.distance_to(locked_enemy.body.position) > 36.0):
		locked_enemy = null
	# Coordinate attack slots: 1 active attacker on Genin/Chunin, up to 2 on Jonin
	var max_attackers = 2 if ai_difficulty == EnemyFighter.Diff.JONIN else 1
	al.sort_custom(func(a, b): return hero.position.distance_squared_to(a.body.position) < hero.position.distance_squared_to(b.body.position))
	var active_windup = false
	for idx in enemies.size():
		if idx > 0 and not multi_enemy: continue
		var e = enemies[idx]
		var slot = e in al and al.find(e) < max_attackers
		e.step(self, dt, slot, e == locked_enemy)
		if e.alive and e.atk_timer > 0.0 and not e.atk_hit_done:
			active_windup = true
	windup = 0.2 if active_windup else 0.0
	_sync_enemy_hp_total()

func bridge_crossing(p):
	return absf(p.z - 110) < 6.6 and absf(wrapf(p.x, -18, 18)) < 3 and absf(p.x) < 76

func update_day(dt):
	daylight = fmod(daylight + dt / 720.0, 1.0)
	var tick = int(daylight * 720)
	if tick == light_tick: return
	light_tick = tick
	var light = smoothstep(-0.46, 0.55, cos(daylight * TAU))
	sun.light_energy = lerpf(0.1, 0.46, light)
	sun.rotation_degrees.x = -20 - 27 * light
	sun.light_color = Color("f2af82").lerp(Color.WHITE, absf(2 * light - 1))
	var env = camera.environment
	env.ambient_light_color = Color("8299d8").lerp(Color("fff5e5"), light)
	env.sky.sky_material.sky_top_color = Color("071331").lerp(Color("307acc"), light)
	env.sky.sky_material.sky_horizon_color = Color("34466e").lerp(Color("ffe9c5"), light)
	env.fog_light_color = Color("354365").lerp(Color("badff4"), light)

func _physics_process(dt):
	if not active: return
	clock += dt
	update_day(dt)
	yaw += (int(Input.is_key_pressed(KEY_Q)) - int(Input.is_key_pressed(KEY_E))) * dt * 2.35
	feedback_t = maxf(0, feedback_t - dt)
	if chakra <= 0:
		exhausted = true
	elif chakra >= 15:
		exhausted = false
	if hitstop_t <= 0:
		attack = maxf(0.0, attack - dt)
	dodge = maxf(0.0, dodge - dt)
	kunai_cd = maxf(0.0, kunai_cd - dt)
	sub_invuln = maxf(0.0, sub_invuln - dt)
	chakra_dash_t = maxf(0.0, chakra_dash_t - dt)
	air_chase_t = maxf(0.0, air_chase_t - dt)
	shake_t = maxf(0.0, shake_t - dt)
	step_dust_t = maxf(0.0, step_dust_t - dt)
	charge_sfx_t = maxf(0.0, charge_sfx_t - dt)
	hud_guard_t = maxf(0.0, hud_guard_t - dt)
	hud_charge_t = maxf(0.0, hud_charge_t - dt)

	# Substitution log regeneration
	if subs < max_subs and hurt <= 0.0:
		sub_regen += dt
		if sub_regen >= 5.0:
			sub_regen = 0.0
			subs += 1

	# Impact hitstop freeze-frame (signature Naruto Storm punchy feel)
	if hitstop_t > 0.0:
		hitstop_t = maxf(0.0, hitstop_t - dt)
		shake_t = maxf(0.0, shake_t - dt)
		vfx.step(dt * 0.35, get_world_3d().direct_space_state, _on_projectile_hit)
		update_ui()
		return

	for i in cooldowns.size(): cooldowns[i] = maxf(0,cooldowns[i]-dt)
	parry_time = maxf(0,parry_time-dt)
	parry_cd = maxf(0,parry_cd-dt)
	# Consume buffered Storm combo/jutsu input seamlessly
	if queued_action != "" and hurt <= 0 and dodge <= 0.55 and chakra_dash_t <= 0 and (attack <= 0.0 or (atk_hit_done and not atk_special and attack <= 0.10)):
		var act = queued_action
		queued_action = ""
		if act == "rasengan": strike(true)
		elif act == "launch": do_launch_or_chase()
		elif act == "combo": strike(false)

	# Synchronized attack impact trigger (Beta 05.1 + Storm Rasengan rush-to-contact)
	if not atk_hit_done and atk_dur > 0.0:
		var atk_elapsed = atk_dur - attack
		if atk_special and atk_elapsed >= 0.36 and rush_target != null and rush_target.alive and hero.position.distance_to(rush_target.body.position) <= 1.55:
			attack = minf(attack, 0.26)
			_resolve_hero_attack()
		elif atk_elapsed >= atk_hit_at:
			_resolve_hero_attack()

	# Guard & guard break recovery
	if guard_broken > 0.0:
		guard_broken = maxf(0.0, guard_broken - dt)
		guarding = false
		if guard_broken <= 0.0:
			guard_hp = 60.0
	else:
		var want_guard = (Input.is_key_pressed(KEY_V) or (right_dragging and phase == Phase.FIGHT) or hud_guard_t > 0.0) and attack <= 0.0 and dodge <= 0.55 and knockdown_t <= 0.0 and getup_t <= 0.0 and hero.is_on_floor() and phase != Phase.LOST
		if want_guard and not guarding and parry_cd <= 0:
			parry_time = 0.18
			parry_cd = 1.1
		if not want_guard: parry_time = 0
		guarding = want_guard
		if not guarding:
			guard_hp = minf(100.0, guard_hp + 18.0 * dt)

	if hero_guard_shield:
		hero_guard_shield.visible = guarding and guard_broken <= 0.0
		if hero_guard_shield.visible:
			var smat = hero_guard_shield.material_override as StandardMaterial3D
			if smat:
				smat.albedo_color = Color(1.0, 0.78, 0.25, 0.34) if guard_hp < 35.0 else Color(0.28, 0.85, 1.0, 0.28)

	# Knockdown & getup timers
	if knockdown_t > 0.0:
		knockdown_t -= dt * (1.0 if hero.is_on_floor() else 0.65)
		if knockdown_t <= 0.0:
			getup_t = 0.40
	elif getup_t > 0.0:
		getup_t = maxf(0.0, getup_t - dt)

	var dir = _input_move_dir()
	var speed = 8.0 if Input.is_key_pressed(KEY_SHIFT) else 3.3
	var charging = (Input.is_key_pressed(KEY_C) or hud_charge_t > 0.0) and not guarding and knockdown_t <= 0.0 and getup_t <= 0.0 and guard_broken <= 0.0 and attack <= 0 and hurt <= 0 and dodge <= 0.55 and phase != Phase.LOST
	seal_time = minf(SEAL_DURATION, seal_time + dt) if charging else 0.0
	if charging:
		if seal_time >= SEAL_DURATION:
			chakra = minf(100, chakra + dt * 32)
		speed = 1.0
		if int(clock * 15) % 2 == 0:
			vfx.spawn_chakra_aura(hero.position, BLUE, 1)
		if charge_sfx_t <= 0.0:
			sfx.play_sfx("charge", 1.0, -10.0)
			charge_sfx_t = 0.24
	if guarding:
		speed = 0.0
		if locked_enemy != null and locked_enemy.alive:
			face(hero, locked_enemy.body.position - hero.position)
	if chakra_dash_t > 0.0:
		speed = 19.5
		dir = chakra_dash_dir
		if int(clock * 30) % 2 == 0:
			vfx.spawn_chakra_aura(hero.position, BLUE, 1)
		var pt = _preferred_target()
		if pt != null and hero.position.distance_to(pt.body.position) < 2.0:
			chakra_dash_t = 0.0
	elif atk_special and not atk_hit_done and attack > 0.0:
		dir = rasengan_dir
		speed = 26.0 if atk_dur - attack >= 0.36 else 0.0
		if rush_target != null and rush_target.alive:
			var offset = rush_target.body.position - hero.position
			offset.y = 0
			if offset.length() > 0.05 and offset.normalized().dot(rasengan_dir) > 0.45:
				dir = offset.normalized()
				face(hero, dir)
			speed = minf(speed, maxf(0, offset.length() - 1.35) / dt)
		if int(clock * 30) % 2 == 0:
			vfx.spawn_chakra_aura(hero.position, BLUE, 2)
			vfx.spawn_dust(hero.position, 1, 0.7)
	elif atk_special and attack > 0.0:
		motion = Vector3.ZERO
		speed = 0.0
	elif attack > 0 and move_name == "charge":
		speed = 0
	elif attack > 0.0 and not atk_hit_done and not atk_is_throw:
		# Storm melee step-in magnetism so combos glue onto the enemy
		var pt = _preferred_target()
		if pt != null:
			var to_p = pt.body.position - hero.position
			to_p.y = 0
			var d_len = to_p.length()
			if d_len > 0.98 and d_len < 5.5 and has_line_of_sight(hero.position + Vector3.UP * 1.0, pt.body.position + Vector3.UP * 1.0):
				dir = to_p.normalized()
				face(hero, dir)
				speed = minf(8.5,(d_len-0.95)/dt)
			else:
				speed = 1.5
	elif dodge > 0.55:
		speed = 17.5
		dir = dodge_dir if dodge_dir != Vector3.ZERO else -hero.basis.z
	elif attack <= 0.0 and dir != Vector3.ZERO and knockdown_t <= 0.0 and getup_t <= 0.0 and guard_broken <= 0.0:
		hero.rotation.y = lerp_angle(hero.rotation.y, atan2(dir.x, dir.z), 1.0 - exp(-22 * dt))

	if phase == Phase.LOST or knockdown_t > 0.0 or getup_t > 0.0 or guard_broken > 0.0:
		dir = Vector3.ZERO
	var airborne = not hero.is_on_floor()
	var accel = 88.0 if hero.is_on_floor() else 48.0
	if dir.is_zero_approx() and hero.is_on_floor(): accel = 200.0
	motion = motion.move_toward(dir * speed, accel * dt)
	if dodge > 0.55 or chakra_dash_t > 0.0 or (atk_special and not atk_hit_done) or phase == Phase.LOST:
		motion = dir * speed
	knock_vel = knock_vel.move_toward(Vector3.ZERO, 16.0 * dt)
	var move_total = motion + knock_vel
	if air_chase_t > 0.0:
		move_total = Vector3(hero.velocity.x, 0.0, hero.velocity.z)

	var sprint = speed == 8.0 and dir != Vector3.ZERO and chakra > 0 and not exhausted and not guarding
	climbing = sprint and hero.is_on_wall() and hero.get_wall_normal().dot(dir) < -0.6
	if climbing:
		face(hero, -hero.get_wall_normal())
		hero.velocity.y = 5.6
		chakra = maxf(0, chakra - 16 * dt)
		jumps = 1
	var pond = Vector2(hero.position.x - 16, hero.position.z - 73).length() < 4.95
	var river = absf(hero.position.z - 110) < 5.5
	var bridge = bridge_crossing(hero.position)
	pond = pond or (river and not bridge)
	water_step = pond and sprint and hero.position.y < 2.48 and hero.velocity.y <= 0
	if water_step:
		hero.position.y = move_toward(hero.position.y, 2.38, dt * 4)
		hero.velocity.y = 24 * dt
		chakra = maxf(0, chakra - 10 * dt)
		jumps = 0
	elif pond and hero.position.y < 2.3:
		move_total = move_total.limit_length(2.6)

	walk(hero, move_total, dt)
	var visual = hero.get_child(1)
	flip = maxf(0, flip - dt) if not hero.is_on_floor() and not climbing else 0.0
	var rotation_x = TAU * (1.0 - flip / 0.48) if flip > 0 else 0.0
	climb_tilt = lerpf(climb_tilt, -PI / 2 if climbing else 0.0, 1.0 - exp(-18 * dt))
	rotation_x += climb_tilt
	visual.rotation.x = rotation_x
	var center = Vector3.UP * 0.9
	visual.position = center + (visual_origin - center).rotated(Vector3.RIGHT, rotation_x)
	# As the feet rotate onto a wall, bring the sole plane to the capsule edge.
	visual.position.z -= 0.58 * sin(-climb_tilt)
	if hero.is_on_floor():
		jumps = 0
		air_combo = 0
	if airborne and hero.is_on_floor():
		landing = 0.27
		vfx.spawn_dust(hero.position, 6, 1.1)
		sfx.play_sfx("land", 1.0, -9.0)
	var actual = hero.get_real_velocity()
	var spd_now = absf(actual.y) if climbing else Vector2(actual.x, actual.z).length()
	if sprint and hero.is_on_floor() and spd_now > 5.5 and step_dust_t <= 0.0:
		vfx.spawn_dust(hero.position, 2, 0.55)
		step_dust_t = 0.24
	animate_hero(spd_now, dt)
	if hero.position.y < -33: reset()
	if phase in [Phase.RUN, Phase.FIGHT]: elapsed += dt
	if phase == Phase.RUN and hero.position.distance_to(gates[stage].position) < 2.5:
		pulse(hero.position, GOLD, 2)
		stage += 1
		if stage == gates.size():
			phase = Phase.FIGHT
			# Auto-lock onto Sasuke when entering the duel for immediate Storm feel
			if not enemies.is_empty() and enemies[0].alive:
				locked_enemy = enemies[0]
				sfx.play_sfx("lock", 1.0)
	if phase == Phase.FIGHT:
		duel(dt)
	vfx.step(dt, get_world_3d().direct_space_state, _on_projectile_hit)

	# Lock-on visual ring
	if lock_ring:
		if locked_enemy != null and locked_enemy.alive and phase == Phase.FIGHT:
			lock_ring.show()
			lock_ring.position = locked_enemy.body.position + Vector3.UP * 0.14
			lock_ring.rotation.y += dt * 3.5
		else:
			lock_ring.hide()

	# Dynamic combat camera (Beta 05.1 + 05.4 smooth exploration<->combat transition)
	combat_blend = lerpf(combat_blend, 1.0 if (phase == Phase.FIGHT and locked_enemy != null and locked_enemy.alive) else 0.0, 1.0 - exp(-6.0 * dt))
	if combat_blend > 0.05 and locked_enemy != null and locked_enemy.alive:
		var to_lock = locked_enemy.body.position - hero.position
		var desired_yaw = atan2(-to_lock.x, -to_lock.z) + 0.52 * (1.0-smoothstep(1.2,6.0,to_lock.length()))
		if not Input.is_key_pressed(KEY_Q) and not Input.is_key_pressed(KEY_E):
			yaw = lerp_angle(yaw, desired_yaw, 1.0 - exp(-4.8 * combat_blend * dt))

	camera_y = lerpf(camera_y, hero.position.y, 1.0 - exp(-13 * dt))
	var focus = Vector3(hero.position.x, camera_y + 1.45, hero.position.z)
	if combat_blend > 0.01 and locked_enemy != null and locked_enemy.alive:
		# Keep the player in frame even at the far end of a ranged duel.
		var mid = hero.position + ((locked_enemy.body.position-hero.position)*0.28).limit_length(1.15)
		mid += Vector3.RIGHT.rotated(Vector3.UP,yaw)*0.62
		focus = focus.lerp(Vector3(mid.x, lerpf(camera_y, locked_enemy.body.position.y, 0.25) + 1.03, mid.z), combat_blend)
	var eff_zoom = lerpf(zoom, clampf(zoom + 0.65, 4.4, 7.6), combat_blend)
	var axis = Vector3(0, sin(pitch), cos(pitch)).rotated(Vector3.UP, yaw)
	var probe = PhysicsShapeQueryParameters3D.new()
	probe.shape = camera_probe
	probe.transform = Transform3D(Basis.IDENTITY, focus)
	probe.motion = axis * eff_zoom
	probe.collision_mask = 1
	var cell = Vector2i(floor(hero.position.x / 5), floor(hero.position.z / 5))
	if cell != light_cell:
		light_cell = cell
		for lamp in district.lights:
			lamp.visible = lamp.global_position.distance_squared_to(hero.position) < 225
	zone = district.location(hero.position)
	if zone != "":
		probe.motion = axis * minf(eff_zoom, 3.1)
	var limit = get_world_3d().direct_space_state.cast_motion(probe)[0] * probe.motion.length()
	arm_length = minf(limit, lerpf(arm_length, limit, 1.0 - exp(-8 * dt)))
	var shake_off = Vector3.ZERO
	if shake_t > 0.0:
		var s = shake_amp * (shake_t / 0.22)
		shake_off = Vector3(randf_range(-s, s), randf_range(-s, s), 0.0)
	camera.position = focus + axis * maxf(0.12, arm_length) + shake_off
	camera.look_at(focus)
	var target_fov = 82.0 if chakra_dash_t > 0.0 else (79.0 if sprint else (73.5 if combat_blend > 0.5 else 70.0))
	camera.fov = lerpf(camera.fov, target_fov, 1.0 - exp(-5 * dt))
	update_ui()

func update_ui():
	for i in gates.size(): gates[i].visible = phase == Phase.RUN and stage == i
	overlay.queue_redraw()
	target.modulate = GOLD
	target.position = teacher.position + Vector3.UP * 1.4
	target.text = "KAKASHI"
	match phase:
		Phase.BRIEF:
			objective = "Habla con Kakashi  [F]"
		Phase.RUN:
			target.position = gates[stage].position + Vector3.UP * 1.8
			target.text = "SELLO  %d" % (stage + 1)
			objective = "Cruza los aros dorados     %d / 3" % stage
		Phase.FIGHT:
			var t = _preferred_target()
			if t != null:
				target.position = t.body.position + Vector3.UP * 2.55
				target.text = ""
				var alive_n = alive_enemies().size()
				var label_target = t.id_name if alive_n == 1 else ("%d rivales" % alive_n)
				objective = "Derrota a %s    •    %d PV" % [label_target, enemy]
		Phase.WON, Phase.LOST:
			target.text = ""
			objective = ("MISIÓN CUMPLIDA" if phase == Phase.WON else "DERROTA") + "\nR   Repetir el reto"
	if target.text != "":
		var diff = target.position - hero.position
		var bearing = wrapf(atan2(diff.x, -diff.z) + yaw, -PI, PI)
		objective += "\n%s   %d m" % [("Izquierda" if bearing < 0 else "Derecha") if abs(bearing) > 0.25 else "Frente", diff.length()]
	elif phase == Phase.FIGHT:
		var t = _preferred_target()
		if t != null:
			var lock_txt = "Fijado: " + t.id_name if locked_enemy != null else "Tab  Fijar objetivo"
			objective += "\n%s   ·   %d m" % [lock_txt, hero.position.distance_to(t.body.position)]

# Blender timeline, in frames at 24 fps. One separator frame between clips.
const CLIPS = {
	"idle": 48, "walk": 20, "run": 16, "jump": 20, "land": 8,
	"jab": 8, "cross": 8, "kick": 8, "charge": 24, "rasengan": 16,
	"evade": 6, "hurt": 8, "climb": 16, "fall": 24,
	"guard": 12, "launch": 10, "air_hit": 8, "throw": 8, "getup": 12
}
var animator: AnimationPlayer
var combo = 0
var last_hit = -1.0
var move_name = ""
var hurt = 0.0
var landing = 0.0

func setup_motion(model):
	setup_rasengan()
	animator = model.find_children("*", "AnimationPlayer")[0]
	var source = animator.get_animation("Object_582")
	var library = AnimationLibrary.new()
	var start = 1 # Blender starts the timeline on frame one.
	for id in CLIPS:
		var clip = Animation.new()
		clip.length = CLIPS[id] / 24.0
		for i in source.get_track_count():
			var kind = source.track_get_type(i)
			if kind not in [Animation.TYPE_ROTATION_3D, Animation.TYPE_POSITION_3D, Animation.TYPE_SCALE_3D]: continue
			var track = clip.add_track(kind)
			clip.track_set_path(track, source.track_get_path(i))
			for f in range(CLIPS[id] + 1):
				var time = (start + f) / 24.0
				var value
				match kind:
					Animation.TYPE_ROTATION_3D: value = source.rotation_track_interpolate(i, time)
					Animation.TYPE_POSITION_3D: value = source.position_track_interpolate(i, time)
					Animation.TYPE_SCALE_3D: value = source.scale_track_interpolate(i, time)
				# Keep the stance height consistent with the ankle targets in Blender.
				if kind == Animation.TYPE_POSITION_3D and source.track_get_path(i).get_subname(0) == &"_rootJoint":
					var cycle = TAU * f / CLIPS[id]
					match id:
						"idle": value.z = -0.073
						"charge", "guard": value.z = -0.59 if id == "charge" else -0.45
						"walk": value.z = -0.39
						"run", "climb": value.z = -0.49 + 0.13 * maxf(0, -cos(2 * cycle - 1.38))
						"land": value.z = -0.09 - 0.69 * pow(sin(cycle / 2), 2)
						"jump": value.z = -0.19
						"evade": value.z = -0.75
						"jab", "cross", "kick", "rasengan", "hurt", "launch", "air_hit", "throw": value.z = -0.23
						"getup": value.z = lerpf(-0.65, -0.073, float(f) / float(CLIPS[id]))
				clip.track_insert_key(track, f / 24.0, value)
				if source.track_get_key_count(i) == 1 and kind != Animation.TYPE_POSITION_3D: break
			if id in ["idle", "charge", "walk", "run", "climb", "guard"] and clip.track_get_key_count(track) > 2:
				var last = clip.track_get_key_count(track) - 1
				var seam = clip.track_get_key_value(track, 0)
				clip.track_set_key_value(track, last, seam)
		if id in ["idle", "walk", "run", "charge", "climb", "guard"]: clip.loop_mode = Animation.LOOP_LINEAR
		library.add_animation(id, clip)
		start += CLIPS[id] + 1
	animator.add_animation_library("ninja", library)

func animate_hero(speed, dt):
	hurt = maxf(0.0, hurt - dt)
	landing = maxf(0.0, landing - dt)
	var id = "idle"
	if phase == Phase.LOST or knockdown_t > 0.0: id = "fall"
	elif getup_t > 0.0: id = "getup"
	elif hurt > 0.0 or guard_broken > 0.0: id = "hurt"
	elif dodge > 0.55 or chakra_dash_t > 0.0: id = "evade"
	elif attack > 0.0 and move_name != "": id = move_name
	elif guarding: id = "guard"
	elif climbing: id = "climb"
	elif water_step: id = "run"
	elif not hero.is_on_floor(): id = "jump"
	elif landing > 0.0: id = "land"
	elif seal_time > 0: id = "charge"
	elif speed > 3.6: id = "run"
	elif speed > 0.15: id = "walk"
	animator.speed_scale = 1.0
	# A full cycle advances by the stride length authored in Blender at 0.31 scale.
	if id in ["walk", "run", "climb"]:
		var stride = {"walk": 5.5, "run": 10.8, "climb": 8.5}[id] * 0.31
		animator.speed_scale = clampf(speed * CLIPS[id] / (24.0 * stride), 0.18, 2.0)

	orb.visible = id == "rasengan" and (not atk_hit_done or attack > 0.20)
	if orb.visible:
		orb.rotate_z(dt * 22)
		var p = clampf(attack / maxf(0.1, atk_dur), 0.0, 1.0)
		orb.scale = Vector3.ONE * (2.35 if giant else 1.0) * (0.25 + smoothstep(0.0, 0.25, 1.0-p))
	var clip = "ninja/" + id
	if animator.assigned_animation != clip:
		# A timed blend freezes at its first pose while speed_scale is zero.
		var blend = 0.14 if id in ["idle", "run", "walk"] else 0.065
		animator.play(clip, 0.0 if id == move_name and attack > 0 else blend)

	if id in ["jab", "cross", "kick", "rasengan", "air_hit", "launch", "throw"]:
		animator.speed_scale = 0
		var progress = (atk_dur - attack) / atk_dur
		if id == "rasengan":
			progress = 0.625 * (atk_dur - attack) / atk_hit_at if not atk_hit_done else 1.0 - 0.375 * attack / 0.26
		animator.seek(progress * CLIPS[id] / 24.0, true)
	if arms.held:
		if atk_is_throw and not atk_hit_done: arms.follow()
		else: arms.discard()
	if orb.visible:
		orb.position = arms.grip() + Vector3(0,0.06,0.32 if giant else 0.10)


var orb = MeshInstance3D.new()

func setup_rasengan():
	orb.mesh = SphereMesh.new()
	orb.mesh.radius = 0.15
	orb.mesh.height = 0.30
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://rasengan.gdshader")
	orb.material_override = mat
	for angle in [0.0, 1.1, 2.2]:
		var arc = effect(Vector3.ZERO, Color("b0faff"), 0.17)
		arc.mesh.inner_radius = 0.166
		arc.reparent(orb, false)
		arc.rotation.x = angle
	orb.hide()
