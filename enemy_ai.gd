extends Node
class_name EnemyFighter

enum Diff { GENIN, CHUNIN, JONIN }
enum Style { BALANCED, OFFENSIVE, DEFENSIVE }

const SASUKE_CLIPS = {
	"idle": 48, "walk": 20, "run": 16, "jump": 20, "land": 8,
	"jab": 8, "cross": 8, "kick": 8, "charge": 24, "chidori": 16,
	"evade": 6, "hurt": 8, "climb": 16, "fall": 24,
	"guard": 12, "launch": 10, "air_hit": 8, "throw": 8, "getup": 12
}

var id_name := "Sasuke"
var is_boss := true
var body: CharacterBody3D
var model: Node3D
var animator: AnimationPlayer
var arms = preload("res://combat_arms.gd").new()
var chidori_orb: MeshInstance3D
var guard_shield: MeshInstance3D
var bar_hp_fill: MeshInstance3D
var bar_guard_fill: MeshInstance3D
var status_label: Label3D
var sub_pips: Array[MeshInstance3D] = []
var home_pos: Vector3
var style: int = Style.BALANCED
var strafe_sign := 1.0

var hp := 100
var max_hp := 100
var chakra := 100.0
var guard_hp := 100.0
var guard_broken := 0.0
var guarding := false
var subs := 2
var max_subs := 2
var sub_regen := 0.0
var sub_cd := 0.0

# Synchronized attack state
var atk_move := ""
var fire_cd := 0.0
var fire_dir := Vector3.ZERO
var atk_timer := 0.0
var atk_dur := 0.0
var atk_hit_at := 0.0
var atk_hit_done := false
var atk_dmg := 20
var atk_reach := 2.9
var atk_knock := 5.5
var atk_heavy := false
var atk_is_throw := false

# Reaction & physics state
var hurt_t := 0.0
var knockdown_t := 0.0
var getup_t := 0.0
var dodge_t := 0.0
var dodge_dir := Vector3.ZERO
var knock_vel := Vector3.ZERO
var combo_step := 0
var ai_cd := 0.4
var ai_react_cd := 0.0
var ranged_decision_cd := 0.0
var chidori_dir := Vector3.ZERO
var ai_charge_t := 0.0
var ai_guard_t := 0.0
var ai_strafe_t := 0.0
var stuck_t := 0.0
var last_pos := Vector3.ZERO
var alive := true
var hit_flash := 0.0

func setup(parent: Node3D, p_name: String, spawn_pos: Vector3, tint: Color, p_style: int, p_boss: bool):
	id_name = p_name
	is_boss = p_boss
	home_pos = spawn_pos
	style = p_style
	body = CharacterBody3D.new()
	parent.add_child(body)
	body.collision_layer = 2
	body.collision_mask = 1
	body.floor_snap_length = 0.45
	body.position = spawn_pos
	last_pos = spawn_pos

	var shape = CollisionShape3D.new()
	shape.shape = CapsuleShape3D.new()
	shape.shape.radius = 0.32
	shape.shape.height = 1.76
	shape.position.y = 0.88
	body.add_child(shape)

	var scene_path = "res://assets/characters/sasuke_anim.glb" if ResourceLoader.exists("res://assets/characters/sasuke_anim.glb") else "res://assets/characters/naruto__sasuke_low_poly__rig__texture.glb"
	model = load(scene_path).instantiate()
	body.add_child(model)
	_setup_animations(model)
	for mesh in model.find_children("*", "MeshInstance3D"):
		mesh.visible = (scene_path.ends_with("sasuke_anim.glb")) or ("Sasuke" in mesh.mesh.resource_name)
		if mesh.visible:
			mesh.custom_aabb = AABB(Vector3(-10, -10, -10), Vector3(20, 20, 20))
			if tint != Color.WHITE:
				var base_mat = mesh.get_active_material(0)
				if base_mat:
					var dup = base_mat.duplicate()
					if dup is StandardMaterial3D:
						dup.albedo_color = dup.albedo_color.lerp(tint, 0.35)
					mesh.set_surface_override_material(0, dup)

	model.scale = Vector3.ONE * 0.31
	model.rotation.y = -0.24
	model.position = -(model.transform.basis * Vector3(-0.87, 0.0, 0.43))
	arms.bake(body, animator, "sasuke")

	# Guard chakra shield visual
	guard_shield = MeshInstance3D.new()
	var sm = SphereMesh.new()
	sm.radius = 0.95
	sm.height = 1.85
	guard_shield.mesh = sm
	var gmat = StandardMaterial3D.new()
	gmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gmat.albedo_color = Color(0.28, 0.82, 1.0, 0.28)
	guard_shield.material_override = gmat
	guard_shield.position.y = 0.95
	guard_shield.visible = false
	body.add_child(guard_shield)

	# 3D Floating HUD (HP bar, Guard bar, Sub pips, Status)
	_build_overhead_ui()
	reset(Diff.CHUNIN)

func _setup_animations(m: Node3D):
	var players = m.find_children("*", "AnimationPlayer")
	if players.is_empty(): return
	animator = players[0]
	var anim_names = animator.get_animation_list()
	if anim_names.is_empty(): return
	var source = animator.get_animation(anim_names[0])
	var lib = AnimationLibrary.new()
	var start = 1
	for id in SASUKE_CLIPS:
		var clip = Animation.new()
		var length_frames: int = SASUKE_CLIPS[id]
		clip.length = length_frames / 24.0
		for i in source.get_track_count():
			var kind = source.track_get_type(i)
			if kind not in [Animation.TYPE_ROTATION_3D, Animation.TYPE_POSITION_3D, Animation.TYPE_SCALE_3D]:
				continue
			var track = clip.add_track(kind)
			clip.track_set_path(track, source.track_get_path(i))
			for f in range(length_frames + 1):
				var time = (start + f) / 24.0
				var value
				match kind:
					Animation.TYPE_ROTATION_3D: value = source.rotation_track_interpolate(i, time)
					Animation.TYPE_POSITION_3D: value = source.position_track_interpolate(i, time)
					Animation.TYPE_SCALE_3D: value = source.scale_track_interpolate(i, time)
				if kind == Animation.TYPE_POSITION_3D and source.track_get_path(i).get_subname(0) == &"_rootJoint":
					var cycle = TAU * f / float(length_frames)
					match id:
						"idle": value.z = -0.073
						"charge", "guard": value.z = -0.45
						"walk": value.z = -0.39
						"run", "climb": value.z = -0.49 + 0.13 * maxf(0.0, -cos(2.0 * cycle - 1.38))
						"land": value.z = -0.09 - 0.69 * pow(sin(cycle * 0.5), 2.0)
						"jump": value.z = -0.19
						"evade": value.z = -0.75
						"jab", "cross", "kick", "chidori", "hurt", "launch", "air_hit", "throw": value.z = -0.23
						"getup": value.z = lerpf(-0.65, -0.073, float(f) / float(length_frames))
				clip.track_insert_key(track, f / 24.0, value)
				if source.track_get_key_count(i) == 1 and kind != Animation.TYPE_POSITION_3D:
					break
			if id in ["idle", "charge", "walk", "run", "climb", "guard"] and clip.track_get_key_count(track) > 2:
				var last = clip.track_get_key_count(track) - 1
				clip.track_set_key_value(track, last, clip.track_get_key_value(track, 0))
		if id in ["idle", "walk", "run", "charge", "climb", "guard"]:
			clip.loop_mode = Animation.LOOP_LINEAR
		lib.add_animation(id, clip)
		start += length_frames + 1
	animator.add_animation_library("sasuke", lib)

	# Chidori lightning orb on right hand
	var skels = m.find_children("*", "Skeleton3D")
	if not skels.is_empty():
		var skel: Skeleton3D = skels[0]
		var palm = BoneAttachment3D.new()
		for b_idx in skel.get_bone_count():
			var bn = skel.get_bone_name(b_idx)
			if "DEF-hand.R" in bn:
				palm.bone_name = bn
				break
		if palm.bone_name != "":
			skel.add_child(palm)
			chidori_orb = MeshInstance3D.new()
			chidori_orb.mesh = SphereMesh.new()
			chidori_orb.position.y = 0.36
			var cmat = StandardMaterial3D.new()
			cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			cmat.albedo_color = Color("7cf2ff")
			chidori_orb.material_override = cmat
			palm.add_child(chidori_orb)
			chidori_orb.hide()

func _build_overhead_ui():
	var ui_root = Node3D.new()
	ui_root.position = Vector3(0, 2.22, 0)
	body.add_child(ui_root)

	# HP bar background + fill (billboarded via Label3D / simple quad)
	var bg = MeshInstance3D.new()
	var q_bg = QuadMesh.new()
	q_bg.size = Vector2(1.16, 0.13)
	bg.mesh = q_bg
	var mb = StandardMaterial3D.new()
	mb.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mb.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mb.no_depth_test = true
	mb.albedo_color = Color("0d111aee")
	bg.material_override = mb
	ui_root.add_child(bg)

	bar_hp_fill = MeshInstance3D.new()
	var q_hp = QuadMesh.new()
	q_hp.size = Vector2(1.10, 0.085)
	bar_hp_fill.mesh = q_hp
	var mh = StandardMaterial3D.new()
	mh.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mh.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mh.no_depth_test = true
	mh.albedo_color = Color("e34234")
	bar_hp_fill.material_override = mh
	bar_hp_fill.position = Vector3(0, 0, 0.002)
	ui_root.add_child(bar_hp_fill)

	bar_guard_fill = MeshInstance3D.new()
	var q_gd = QuadMesh.new()
	q_gd.size = Vector2(1.10, 0.035)
	bar_guard_fill.mesh = q_gd
	var mg = StandardMaterial3D.new()
	mg.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mg.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mg.no_depth_test = true
	mg.albedo_color = Color("52d7ff")
	bar_guard_fill.material_override = mg
	bar_guard_fill.position = Vector3(0, -0.095, 0.002)
	ui_root.add_child(bar_guard_fill)

	sub_pips.clear()
	for i in 4:
		var pip = MeshInstance3D.new()
		var qp = QuadMesh.new()
		qp.size = Vector2(0.18, 0.05)
		pip.mesh = qp
		var mp = StandardMaterial3D.new()
		mp.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mp.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mp.no_depth_test = true
		mp.albedo_color = Color("d89b52")
		pip.material_override = mp
		pip.position = Vector3(-0.36 + i * 0.24, -0.165, 0.002)
		ui_root.add_child(pip)
		sub_pips.append(pip)

	status_label = Label3D.new()
	status_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	status_label.no_depth_test = true
	status_label.font_size = 26
	status_label.pixel_size = 0.005
	status_label.position = Vector3(0, 0.24, 0)
	status_label.text = id_name
	ui_root.add_child(status_label)

func reset(diff: int):
	arms.discard()
	fire_cd = 0
	alive = true
	max_hp = 360 if is_boss else 115
	hp = max_hp
	chakra = 100.0
	guard_hp = 100.0
	guard_broken = 0.0
	guarding = false
	max_subs = [1, 2, 4][clampi(diff, 0, 2)]
	subs = max_subs
	sub_regen = 0.0
	sub_cd = 0.0
	atk_move = ""
	atk_timer = 0.0
	atk_dur = 0.0
	atk_hit_done = false
	hurt_t = 0.0
	knockdown_t = 0.0
	getup_t = 0.0
	dodge_t = 0.0
	knock_vel = Vector3.ZERO
	combo_step = 0
	ai_cd = 0.35
	ranged_decision_cd = 0.0
	ai_react_cd = 0.6
	ai_charge_t = 0.0
	ai_guard_t = 0.0
	ai_strafe_t = 0.0
	stuck_t = 0.0
	body.position = home_pos
	last_pos = home_pos
	body.velocity = Vector3.ZERO
	body.rotation = Vector3.ZERO
	body.show()
	if guard_shield: guard_shield.hide()
	if chidori_orb: chidori_orb.hide()
	_update_overhead(false)

func is_airborne() -> bool:
	return not body.is_on_floor() and body.position.y > home_pos.y + 0.45

func is_downed() -> bool:
	return knockdown_t > 0.0 or getup_t > 0.0

func can_act() -> bool:
	return alive and hurt_t <= 0.0 and knockdown_t <= 0.0 and getup_t <= 0.0 and guard_broken <= 0.0 and atk_timer <= 0.0 and dodge_t <= 0.0

func _update_overhead(is_locked: bool):
	if not alive:
		status_label.text = ""
		return
	var hp_ratio = clampf(float(hp) / float(max_hp), 0.0, 1.0)
	bar_hp_fill.scale.x = maxf(0.001, hp_ratio)
	var gd_ratio = clampf(guard_hp / 100.0, 0.0, 1.0)
	bar_guard_fill.scale.x = maxf(0.001, gd_ratio)
	bar_guard_fill.visible = guarding or guard_hp < 99.0 or guard_broken > 0.0
	var gmat = bar_guard_fill.material_override as StandardMaterial3D
	if gmat:
		gmat.albedo_color = Color("ff4747") if guard_broken > 0.0 else (Color("ffca59") if guard_hp < 35.0 else Color("52d7ff"))
	for i in sub_pips.size():
		sub_pips[i].visible = i < max_subs
		var pmat = sub_pips[i].material_override as StandardMaterial3D
		if pmat:
			pmat.albedo_color = Color("e8a958") if i < subs else Color("2b2d38")
	if guard_broken > 0.0:
		status_label.text = "¡DEFENSA ROTA!"
		status_label.modulate = Color("ffca59")
	elif atk_timer > 0.0 and not atk_hit_done:
		status_label.text = "¡CHIDORI!" if atk_move == "chidori" else "¡ESQUIVA!"
		status_label.modulate = Color("7cf2ff") if atk_move == "chidori" else Color("ff634f")
	elif is_locked:
		status_label.text = "◈ %s  %d PV" % [id_name.to_upper(), hp]
		status_label.modulate = Color("ffca59")
	else:
		status_label.text = "%s  %d PV" % [id_name.to_upper(), hp]
		status_label.modulate = Color("fff2d5")

func receive_hit(game, dmg: int, knock_dir: Vector3, knock_force: float, launch_y: float, is_heavy: bool, can_sub := true) -> String:
	if not alive or getup_t > 0.0:
		return "invuln"
	# Smart AI Substitution (Kawarimi) if available and off cooldown
	var diff: int = game.ai_difficulty
	var sub_chance = [0.05, 0.28, 0.62][diff]
	if can_sub and subs > 0 and sub_cd <= 0.0 and not is_downed() and guard_broken <= 0.0 and (is_heavy or hurt_t > 0.0):
		if randf() < sub_chance:
			subs -= 1
			sub_cd = 2.4 if diff < 2 else 1.4
			var old_pos = body.position
			game.vfx.spawn_substitution_log(old_pos)
			game.sfx.play_sfx("sub", 1.05)
			# Teleport behind Naruto safely
			var behind = game.hero.position - game.hero.basis.z * 2.2
			behind.y = maxf(game.hero.position.y, body.position.y)
			if game.has_line_of_sight(game.hero.position + Vector3.UP * 0.9, behind + Vector3.UP * 0.9):
				body.position = behind
			else:
				body.position = old_pos + Vector3(randf_range(-2.2, 2.2), 0.3, randf_range(-2.2, 2.2))
			hurt_t = 0.0
			atk_timer = 0.0
			guarding = false
			knock_vel = Vector3.ZERO
			ai_cd = 0.12
			return "sub"

	# Guard check
	if guarding and guard_broken <= 0.0 and not is_downed():
		var chip = int(round(dmg * 0.2))
		var guard_dmg = float(dmg) * (1.85 if is_heavy else 1.15)
		guard_hp = maxf(0.0, guard_hp - guard_dmg)
		hp = maxi(1, hp - chip)
		knock_vel = knock_dir * (knock_force * 0.45)
		game.vfx.spawn_burst(body.position + Vector3.UP * 1.0, Color("52d7ff"), 6, 4.0, 0.55, 1.0)
		if guard_hp <= 0.0:
			guarding = false
			guard_broken = 1.65
			hurt_t = 0.6
			game.vfx.spawn_guard_break(body.position)
			game.sfx.play_sfx("guard_break", 1.0, -2.0)
			game.add_shake(0.28)
			return "guard_break"
		game.sfx.play_sfx("guard", randf_range(0.95, 1.1))
		return "blocked"

	# Clean hit
	ai_guard_t = 0.0
	ai_cd = maxf(ai_cd, 0.65 if diff == Diff.GENIN else 0.38)
	hp = maxi(0, hp - dmg)
	atk_timer = 0.0
	ai_charge_t = 0.0
	guarding = false
	hit_flash = 0.16
	knock_vel = knock_dir * knock_force
	if launch_y > 0.1:
		body.velocity.y = launch_y
		hurt_t = 0.55
		knockdown_t = 0.0
	elif is_heavy:
		body.velocity.y = maxf(body.velocity.y, 4.2)
		knockdown_t = 1.05
		hurt_t = 0.35
	else:
		hurt_t = 0.34
	if hp <= 0:
		alive = false
		knockdown_t = 1.8
		atk_timer = 0.0
		guarding = false
		if guard_shield: guard_shield.hide()
		if chidori_orb: chidori_orb.hide()
		if animator and animator.has_animation("sasuke/fall"):
			animator.play("sasuke/fall", 0.08)
		_update_overhead(false)
	return "hit"

func _steer_around_walls(space: PhysicsDirectSpaceState3D, desired_dir: Vector3) -> Vector3:
	if desired_dir.length_squared() < 0.001:
		return Vector3.ZERO
	var flat = Vector3(desired_dir.x, 0.0, desired_dir.z).normalized()
	var origin = body.position + Vector3.UP * 0.9
	var q_front = PhysicsRayQueryParameters3D.create(origin, origin + flat * 1.55, 1)
	if space.intersect_ray(q_front).is_empty():
		return flat
	# Try left and right 55-degree feelers to steer cleanly around buildings/corners
	for ang in [0.95, -0.95, 1.55, -1.55]:
		var cand = flat.rotated(Vector3.UP, ang)
		var q = PhysicsRayQueryParameters3D.create(origin, origin + cand * 1.85, 1)
		if space.intersect_ray(q).is_empty():
			return cand
	return -flat * 0.5

func step(game, dt: float, has_attack_slot: bool, is_locked: bool):
	var space = game.get_world_3d().direct_space_state
	sub_cd = maxf(0.0, sub_cd - dt)
	hit_flash = maxf(0.0, hit_flash - dt)
	if not alive:
		knockdown_t = maxf(0.0, knockdown_t - dt)
		knock_vel = knock_vel.move_toward(Vector3.ZERO, 14.0 * dt)
		body.velocity.x = knock_vel.x
		body.velocity.z = knock_vel.z
		body.velocity.y -= 24.0 * dt
		body.move_and_slide()
		_animate(0.0, dt)
		_update_overhead(false)
		return

	# Regen substitution & guard slowly
	if subs < max_subs and hurt_t <= 0.0:
		var rate = [7.5, 5.5, 4.0][game.ai_difficulty]
		sub_regen += dt
		if sub_regen >= rate:
			sub_regen = 0.0
			subs += 1
	if not guarding and guard_broken <= 0.0:
		guard_hp = minf(100.0, guard_hp + 16.0 * dt)
	if guard_broken > 0.0:
		guard_broken -= dt
		if guard_broken <= 0.0:
			guard_hp = 60.0

	fire_cd = maxf(0,fire_cd-dt)
	var foe = game.clone_target(body)
	var to_hero = foe.position - body.position
	var dist = to_hero.length()
	var flat_to = Vector3(to_hero.x, 0.0, to_hero.z)
	var flat_dist = flat_to.length()
	var dir_to = flat_to.normalized() if flat_dist > 0.001 else Vector3.FORWARD

	# Timers
	hurt_t = maxf(0.0, hurt_t - dt)
	ai_cd = maxf(0.0, ai_cd - dt)
	ranged_decision_cd = maxf(0, ranged_decision_cd - dt)
	ai_react_cd = maxf(0.0, ai_react_cd - dt)
	ai_strafe_t = maxf(0.0, ai_strafe_t - dt)
	dodge_t = maxf(0.0, dodge_t - dt)

	# Knockdown & recovery (always decrements so enemy can never get stuck knocked down)
	if knockdown_t > 0.0:
		knockdown_t -= dt * (1.0 if body.is_on_floor() else 0.65)
		if knockdown_t <= 0.0:
			getup_t = 0.42
		knock_vel = knock_vel.move_toward(Vector3.ZERO, 12.0 * dt)
		body.velocity.x = knock_vel.x
		body.velocity.z = knock_vel.z
		body.velocity.y -= 24.0 * dt
		body.move_and_slide()
		_animate(0.0, dt)
		_update_overhead(is_locked)
		return

	if getup_t > 0.0:
		getup_t -= dt
		body.velocity.x = 0.0
		body.velocity.z = 0.0
		body.velocity.y -= 24.0 * dt
		body.move_and_slide()
		_animate(0.0, dt)
		_update_overhead(is_locked)
		return

	var move := Vector3.ZERO
	var diff: int = game.ai_difficulty

	# Active attack execution with synchronized impact window
	if atk_timer > 0.0:
		atk_timer -= dt
		var elapsed_atk = atk_dur - atk_timer
		game.face(body, fire_dir if atk_move == "charge" else (chidori_dir if atk_move == "chidori" else flat_to))
		if atk_move == "charge" and not atk_hit_done and int(elapsed_atk*60)%4 == 0:
			game.vfx.spawn_burst(body.position+Vector3.UP*1.4+fire_dir*0.3,Color("ff9725"),2,0.95)
		if atk_move == "chidori" and elapsed_atk < atk_hit_at:
			if elapsed_atk >= 0.24:
				move = chidori_dir * minf(19.0, maxf(0.0, flat_to.dot(chidori_dir) - 1.15) / dt)
		elif atk_move in ["jab", "cross", "kick"] and elapsed_atk < atk_hit_at:
			move = dir_to * clampf((flat_dist-0.95)/maxf(dt,atk_hit_at-elapsed_atk),0.0,6.5)
		if not atk_hit_done and elapsed_atk >= atk_hit_at:
			atk_hit_done = true
			if atk_move == "charge":
				game.vfx.fireball(body,fire_dir)
				game.sfx.play_sfx("rasengan",0.68)
			elif atk_is_throw:
				var weapon = arms.release(animator)
				var aim = foe.position + Vector3.UP - weapon.global_position
				game.vfx.launch(weapon, aim, body, 10, true)
				game.sfx.play_sfx("kunai", 0.95)
			else:
				game.sfx.play_sfx("swing", 0.95)
				game.pulse(body.position, Color("7cf2ff") if atk_move == "chidori" else Color("ff634f"), atk_reach * 0.72)
				# Accurate hit check: distance + facing + line-of-sight (no hitting through walls!)
				if dist < atk_reach and game.has_line_of_sight(body.position + Vector3.UP * 1.0, foe.position + Vector3.UP * 1.0):
					var fwd = body.basis.z
					if fwd.dot(dir_to) > 0.25 or flat_dist < 1.15:
						if foe == game.hero:
							game.hero_receive_hit(self, atk_dmg, dir_to, atk_knock, atk_heavy)
						else:
							foe.life = 0
		if atk_timer <= 0.0:
			ai_cd = [1.05, 0.52, 0.22][diff]
			# Below half health, link the jab to a cross, then leave a larger opening.
			if is_boss and hp <= max_hp / 2 and guard_broken <= 0:
				if atk_move == "jab" and flat_dist < 2.1: ai_cd = 0.12
				if atk_move == "cross": ai_cd += 0.55
			atk_move = ""
	elif hurt_t > 0.0 or guard_broken > 0.0:
		guarding = false
		knock_vel = knock_vel.move_toward(Vector3.ZERO, 14.0 * dt)
		move = Vector3.ZERO # knock_vel is added below
	elif dodge_t > 0.0:
		guarding = false
		move = _steer_around_walls(space, dodge_dir) * 11.5
	elif ai_charge_t > 0.0:
		ai_charge_t -= dt
		chakra = minf(100.0, chakra + 30.0 * dt)
		if int(game.clock * 12) % 3 == 0:
			game.vfx.spawn_chakra_aura(body.position, Color("7cf2ff"), 1)
		game.face(body, flat_to)
		if flat_dist < 3.6 or chakra >= 88.0:
			ai_charge_t = 0.0
	elif ai_guard_t > 0.0:
		ai_guard_t -= dt
		guarding = true
		game.face(body, flat_to)
		if ai_guard_t <= 0.0:
			guarding = false
	else:
		guarding = false
		game.face(body, flat_to)
		# Reactive defense checked ONCE per attack reaction window (never spammed per frame!)
		if game.attack > 0.0 and flat_dist < 4.5 and ai_react_cd <= 0.0:
			ai_react_cd = [2.2, 1.5, 0.95][diff]
			var guard_prob = [0.12, 0.26, 0.45][diff] + (0.12 if style == Style.DEFENSIVE else 0.0)
			var evade_prob = [0.08, 0.16, 0.28][diff] + (0.10 if style == Style.OFFENSIVE else 0.0)
			var roll = randf()
			if roll < guard_prob and guard_hp > 25.0:
				ai_guard_t = 0.36
				ai_cd = 0.40
			elif roll < guard_prob + evade_prob and chakra >= 12.0:
				chakra -= 12.0
				dodge_t = 0.22
				dodge_dir = dir_to.rotated(Vector3.UP, PI * 0.5 * strafe_sign)
				strafe_sign = -strafe_sign
				game.vfx.spawn_dust(body.position, 4, 0.8)
				game.sfx.play_sfx("dash", 1.15)
				ai_cd = 0.35
		# Chakra recharge when safe and low
		elif chakra < 30.0 and flat_dist > 7.0 and ai_cd <= 0.0:
			ai_charge_t = 1.2
			ai_cd = 0.4
		# Offensive decisions (if this enemy has an attack slot)
		elif has_attack_slot and ai_cd <= 0.0:
			var has_los = game.has_line_of_sight(body.position + Vector3.UP * 1.0, foe.position + Vector3.UP * 1.0)
			if flat_dist < 2.55 and has_los:
				_start_melee(diff)
			elif is_boss and fire_cd <= 0 and flat_dist >= 6 and flat_dist < 18 and chakra >= 25 and has_los:
				start_fire(dir_to)
			elif ranged_decision_cd <= 0 and flat_dist >= 3.2 and flat_dist < 8.5 and chakra >= 30.0 and has_los and randf() < [0.12, 0.28, 0.45][diff]:
				chidori_dir = dir_to
				_start_chidori()
			elif ranged_decision_cd <= 0 and flat_dist >= 5.5 and flat_dist < 16.0 and chakra >= 10.0 and has_los and randf() < [0.14, 0.26, 0.38][diff]:
				_start_throw(game.vfx)
			else:
				if ranged_decision_cd <= 0:
					ranged_decision_cd = 0.45
				var chase_spd = [5.2, 6.2, 7.2][diff]
				move = _steer_around_walls(space, dir_to) * chase_spd
		else:
			# Flank / circle around the player cleanly in multi-enemy or cooldown states
			if ai_strafe_t <= 0.0:
				ai_strafe_t = randf_range(0.9, 1.8)
				strafe_sign = -strafe_sign
			var desired_r = 4.6 if not has_attack_slot else 2.2
			var radial = dir_to * clampf(flat_dist - desired_r, -1.0, 1.0)
			var tangent = dir_to.rotated(Vector3.UP, PI * 0.5 * strafe_sign) * 0.85
			move = _steer_around_walls(space, (radial + tangent).normalized()) * 4.4

	# Apply movement & gravity
	knock_vel = knock_vel.move_toward(Vector3.ZERO, 16.0 * dt)
	var final_v = move + knock_vel
	body.velocity.x = final_v.x
	body.velocity.z = final_v.z
	body.velocity.y -= 24.0 * dt
	body.move_and_slide()

	# Anti-stuck & arena tether safeguard (never falls off world or clips permanently)
	if move.length() > 1.0 and body.position.distance_to(last_pos) < 0.03 * dt * 60.0:
		stuck_t += dt
		if stuck_t > 0.9:
			body.velocity.y = 7.5
			strafe_sign = -strafe_sign
			stuck_t = 0.0
	else:
		stuck_t = 0.0
	last_pos = body.position

	if body.position.y < -30.0 or body.position.distance_to(home_pos) > 48.0:
		body.position = home_pos
		body.velocity = Vector3.ZERO
		knock_vel = Vector3.ZERO

	if guard_shield:
		guard_shield.visible = guarding and guard_broken <= 0.0
		if guard_shield.visible:
			var smat = guard_shield.material_override as StandardMaterial3D
			if smat:
				smat.albedo_color = Color(1.0, 0.78, 0.25, 0.34) if guard_hp < 35.0 else Color(0.28, 0.82, 1.0, 0.28)

	var horiz_spd = Vector2(body.get_real_velocity().x, body.get_real_velocity().z).length()
	_animate(horiz_spd, dt)
	_update_overhead(is_locked)

func _start_melee(diff: int):
	var moves = ["jab", "cross", "kick"]
	atk_move = moves[combo_step % 3]
	combo_step = (combo_step + 1) % 3
	atk_is_throw = false
	atk_heavy = (atk_move == "kick")
	atk_dur = 0.56 if diff == Diff.GENIN else (0.44 if diff == Diff.CHUNIN else 0.36)
	atk_hit_at = atk_dur * 0.52
	atk_timer = atk_dur
	atk_hit_done = false
	atk_dmg = 18 if atk_heavy else 12
	atk_reach = 1.75 if atk_heavy else 1.5
	atk_knock = 7.2 if atk_heavy else 3.2

func start_fire(dir):
	fire_dir = dir
	fire_cd = 8.0
	chakra -= 25
	atk_move = "charge"
	atk_dur = 1.28
	atk_hit_at = 0.82
	atk_timer = atk_dur
	atk_is_throw = false
	atk_hit_done = false

func _start_chidori():
	chakra = maxf(0.0, chakra - 30.0)
	atk_move = "chidori"
	atk_is_throw = false
	atk_heavy = true
	atk_dur = 1.06
	atk_hit_at = 0.56
	atk_timer = atk_dur
	atk_hit_done = false
	atk_dmg = 24
	atk_reach = 3.6
	atk_knock = 9.5

func _start_throw(effects):
	arms.hold(body, effects, true)
	chakra = maxf(0.0, chakra - 10.0)
	atk_move = "throw"
	atk_is_throw = true
	atk_heavy = false
	atk_dur = 0.60
	atk_hit_at = 0.36
	atk_timer = atk_dur
	atk_hit_done = false
	atk_dmg = 10
	atk_reach = 18.0
	atk_knock = 2.5

func _animate(speed: float, dt: float):
	if not animator: return
	var id = "idle"
	if not alive or knockdown_t > 0.0: id = "fall"
	elif getup_t > 0.0: id = "getup"
	elif hurt_t > 0.0 or guard_broken > 0.0: id = "hurt"
	elif dodge_t > 0.0: id = "evade"
	elif atk_timer > 0.0 and atk_move != "": id = atk_move
	elif guarding: id = "guard"
	elif not body.is_on_floor(): id = "jump"
	elif ai_charge_t > 0.0: id = "charge"
	elif speed > 3.6: id = "run"
	elif speed > 0.18: id = "walk"

	animator.speed_scale = 1.0
	if atk_timer > 0 and id == atk_move:
		animator.speed_scale = 0.0
	if id in ["walk", "run"]:
		var stride = (10.8 if id == "run" else 5.5) * 0.31
		animator.speed_scale = clampf(speed * SASUKE_CLIPS[id] / (24.0 * stride), 0.25, 2.0)

	if chidori_orb:
		chidori_orb.visible = (id == "chidori")
		if chidori_orb.visible:
			chidori_orb.rotate_z(dt * 24.0)
			chidori_orb.scale = Vector3.ONE * (0.45 + 0.35 * absf(sin(atk_timer * 22.0)))

	var clip = "sasuke/" + id
	if animator.has_animation(clip) and animator.assigned_animation != clip:
		var blend = 0.12 if id in ["idle", "walk", "run"] else 0.06
		animator.play(clip, 0.0 if id == atk_move and atk_timer > 0 else blend)
	if atk_timer > 0 and id == atk_move:
		animator.seek((1.0-atk_timer/atk_dur)*SASUKE_CLIPS[id]/24.0,true)
	if arms.held:
		if atk_is_throw and atk_timer > 0: arms.follow()
		else: arms.discard()
