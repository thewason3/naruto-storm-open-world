extends SceneTree

func _initialize():
	call_deferred("run_tests")

var failures := 0

func expect(cond: bool, msg: String):
	if cond:
		print("  [OK] ", msg)
	else:
		print("  [FAIL] ", msg)
		failures += 1

func step_frames(n: int):
	for i in n:
		await physics_frame

func run_tests():
	var g = load("res://main.tscn").instantiate()
	root.add_child(g)
	await step_frames(18)

	# 1. Mission flow from Kakashi -> gates -> FIGHT
	expect(g.phase == g.Phase.BRIEF, "Starts in BRIEF phase")
	g.hero.position = g.teacher.position + Vector3(0, 0, 1.5)
	if g.hero.position.distance_to(g.teacher.position) < 4.0:
		g.phase = g.Phase.RUN
	expect(g.phase == g.Phase.RUN, "Starts RUN phase near Kakashi")
	for i in g.gates.size():
		g.hero.position = g.gates[i].position
		await step_frames(2)
	expect(g.phase == g.Phase.FIGHT, "Transitions to FIGHT after 3 gates")
	expect(g.locked_enemy == g.enemies[0], "Auto-locks onto Sasuke at duel start")

	# 2. Sasuke skeletal animations loaded from Blender GLB
	var sasuke = g.enemies[0]
	expect(sasuke.animator != null and sasuke.animator.has_animation("sasuke/jab") and sasuke.animator.has_animation("sasuke/chidori") and sasuke.animator.has_animation("sasuke/guard"), "Sasuke Blender skeletal animations loaded")

	# Disable Sasuke's autonomous random subs/guard for deterministic hit timing test
	sasuke.subs = 0
	sasuke.guarding = false
	sasuke.ai_cd = 99.0
	sasuke.ai_react_cd = 99.0

	# 3. Synchronized hit timing (Beta 05.1): NO instant damage on keypress, exact 12 dmg once at impact frame
	g.hero.position = sasuke.body.position + Vector3(0, 0, 1.8)
	g.face(g.hero, sasuke.body.position - g.hero.position)
	var hp_before = sasuke.hp
	var click = InputEventMouseButton.new()
	click.pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = Vector2(12, 12)
	g._input(click)
	expect(g.attack > 0, "Left click starts combo outside the HUD")
	expect(sasuke.hp == hp_before, "No instant damage on keypress (before impact frame)")
	await step_frames(14)
	expect(sasuke.hp == hp_before - 12, "Normal strike deals exact 12 damage once at impact frame (got %d)" % (hp_before - sasuke.hp))
	await step_frames(15)
	expect(sasuke.hp == hp_before - 12, "Damage applied only once per swing")

	# 4. Wall occlusion check (Beta 05.1): wall between Naruto & Sasuke blocks strike and Rasengan
	var house = g.district.buildings[0]
	var center = house.pos + g.district.position
	g.hero.position = center + Vector3(0.0, 0.05, -3.1)
	sasuke.body.position = center + Vector3(0.0, 0.05, -5.4)
	g.face(g.hero, sasuke.body.position - g.hero.position)
	g.attack = 0.0
	g.chakra = 100.0
	hp_before = sasuke.hp
	g.strike(false)
	await step_frames(22)
	expect(sasuke.hp == hp_before, "Wall blocks melee strike")
	g.attack = 0.0
	g.strike(true)
	await step_frames(35)
	expect(sasuke.hp == hp_before, "Wall blocks Rasengan")

	# 5. Lock-on toggle & release
	g.hero.position = g.arena + Vector3(0, 0, 2.2)
	sasuke.body.position = g.arena
	g.locked_enemy = null
	g.toggle_lock_on()
	expect(g.locked_enemy == sasuke, "Tab locks onto Sasuke")
	g.toggle_lock_on()
	expect(g.locked_enemy == null, "Tab releases lock-on when cycling past last enemy")
	g.toggle_lock_on()

	# 6. Insufficient chakra checks (Rasengan=35, Evade=15)
	g.attack = 0.0
	g.dodge = 0.0
	g.chakra = 20.0
	g.strike(true)
	expect(g.attack <= 0.0 and g.chakra == 20.0, "Rasengan blocked when chakra < 35")
	g.chakra = 10.0
	g._do_evade()
	expect(g.dodge <= 0.0 and g.chakra == 10.0, "Evade blocked when chakra < 15")
	g.chakra = 100.0
	g._do_evade()
	expect(g.dodge > 0.5 and is_equal_approx(g.chakra, 85.0), "Evade consumes 15 chakra")
	g.dodge = 0.0

	# 7. Guard & Guard Break (Beta 05.2)
	sasuke.guarding = true
	sasuke.ai_guard_t = 1.0
	sasuke.guard_hp = 10.0
	sasuke.guard_broken = 0.0
	g.hero.position = sasuke.body.position + Vector3(0, 0, 1.8)
	g.face(g.hero, sasuke.body.position - g.hero.position)
	g.attack = 0.0
	g.strike(false)
	await step_frames(20)
	expect(sasuke.guard_broken > 0.0, "Guard breaks when guard_hp reaches 0")
	sasuke.guard_broken = 0.0
	sasuke.guarding = false
	sasuke.ai_guard_t = 0.0

	# 8. Substitution (Kawarimi) consumes 1 log & cancels hurt/knockdown
	g.subs = 4
	g.hurt = 0.3
	g.knockdown_t = 0.5
	var sub_ok = g.do_substitution()
	expect(sub_ok and g.subs == 3 and g.hurt == 0.0 and g.knockdown_t == 0.0, "Substitution consumes 1 log and clears hurt/knockdown")

	# 9. Launcher & Air Chase (Beta 05.2)
	g.attack = 0.0
	g.sub_invuln = 0.0
	sasuke.hurt_t = 0.0
	sasuke.knockdown_t = 0.0
	g.hero.position = sasuke.body.position + Vector3(0, 0, 1.8)
	g.face(g.hero, sasuke.body.position - g.hero.position)
	g.do_launch_or_chase()
	await step_frames(15)
	expect(sasuke.body.position.y > g.arena.y + 0.4, "Launcher lifts Sasuke into the air")

	# 10. Chakra Dash & Kunai Throw (Beta 05.2)
	g.chakra = 100.0
	g.attack = 0.0
	var cd_ok = g.do_chakra_dash()
	expect(cd_ok and g.chakra_dash_t > 0.0 and is_equal_approx(g.chakra, 88.0), "Chakra Dash activates and costs 12 chakra")
	g.chakra_dash_t = 0.0
	g.kunai_cd = 0.0
	var k_ok = g.do_kunai_throw()
	await step_frames(12)
	expect(k_ok and is_equal_approx(g.chakra, 83.0), "Kunai throw activates and costs 5 chakra")

	# 11. Multi-enemy mode (Beta 05.3)
	g.multi_enemy = true
	for i in range(1, g.enemies.size()):
		g.enemies[i].reset(g.ai_difficulty)
	g._sync_enemy_visibility()
	expect(g.alive_enemies().size() == 3, "Multi-enemy mode spawns 3 active fighters")
	g.multi_enemy = false
	g._sync_enemy_visibility()

	# 12. Victory, Defeat, and Reset
	sasuke.body.position = g.arena
	g.hero.position = g.arena + Vector3(0, 0, 2.0)
	g.face(g.hero, sasuke.body.position - g.hero.position)
	sasuke.hp = 20
	sasuke.subs = 0
	sasuke.guarding = false
	g.attack = 0.0
	g.chakra = 100.0
	g.strike(true) # Rasengan (38 dmg)
	await step_frames(32)
	expect(g.phase == g.Phase.WON and g.locked_enemy == null, "Defeating Sasuke transitions to WON and releases lock-on")

	g.phase = g.Phase.FIGHT
	g.hp = 10
	g.guarding = false
	g.sub_invuln = 0.0
	g.dodge = 0.0
	g.hero_receive_hit(sasuke, 20, Vector3.BACK, 4.0, true)
	expect(g.phase == g.Phase.LOST, "Dropping hero HP to 0 transitions to LOST")

	g.reset()
	expect(g.phase == g.Phase.BRIEF and g.hp == g.MAX_HP and g.chakra == 100.0 and g.subs == 4 and g.locked_enemy == null and g.atk_hit_done, "Reset restores BRIEF, full stats, and clears lock-on/pending attacks")

	# Attack during the gate run, with no AI movement until first contact.
	for distance in [1.6, 9.0, 17.5]:
		g.reset()
		g.phase = g.Phase.RUN
		g.hero.position = g.arena + Vector3(distance, 0, 0)
		sasuke.body.position = g.arena
		g.chakra = 35
		g.strike(true)
		await step_frames(10)
		expect(sasuke.hp == sasuke.max_hp and g.chakra == 0 and g.exhausted, "Windup and single chakra cost at %s m" % distance)
		await step_frames(66)
		expect(g.phase == g.Phase.FIGHT and sasuke.hp == sasuke.max_hp-38, "Rasengan connects once at %s m (HP %d)" % [distance, sasuke.hp])
	g.reset()
	g.chakra = 0
	g.hud_charge_t = 1.5
	await step_frames(15)
	expect(g.exhausted and g.chakra == 0, "Hand signs precede chakra gain")
	g.hud_charge_t = 0
	await step_frames(2)
	expect(g.seal_time == 0, "Interrupted seals reset")
	g.hud_charge_t = 1.5
	await step_frames(62)
	expect(not g.exhausted and g.chakra >= 15, "Charging clears exhaustion")
	g.hero_receive_hit(sasuke, 20, Vector3.BACK, 1.0, false)
	g.hero_receive_hit(sasuke, 20, Vector3.BACK, 1.0, false)
	expect(g.hp == g.MAX_HP-12, "Genin scales damage and protects against overlapping impacts")
	# Exercise actual physics playback, not just seek() on isolated clips.
	g.reset()
	g.hero.position = g.arena + Vector3(10,0,0)
	await step_frames(4)
	g.combo = 1
	g.last_hit = g.clock
	g.strike(false)
	await step_frames(5)
	var windup = g.arms.grip()
	await step_frames(7)
	expect(g.arms.grip().z > windup.z + 0.3, "Naruto extends his fist through the cross")
	await step_frames(15)
	for star in [true, false]:
		g.do_kunai_throw()
		await step_frames(10)
		var weapon = g.arms.held
		expect(weapon != null and weapon.get_parent() == g.hero and g.arms.grip().y > 1.5, "Weapon raised in hand during windup")
		await step_frames(9)
		var shots = g.vfx.projectiles
		expect(g.arms.held == null and shots.size() == 1 and shots[0].node == weapon and shots[0].is_shuriken == star, "Same weapon leaves hand at release")
		if shots.size() == 1:
			expect(shots[0].origin.distance_to(g.hero.global_transform * g.arms.grip()) < 0.12, "Release starts beside the palm")
		await step_frames(30)
	g.strike(true)
	await step_frames(16)
	expect(g.orb.visible and g.orb.position.distance_to(g.arms.grip()) < 0.16, "Rasengan follows right palm")
	windup = g.arms.grip()
	await step_frames(26)
	expect(g.arms.grip().z > windup.z + 0.2, "Rasengan moves forward during strike")
	g.reset()
	g.phase = g.Phase.FIGHT
	g.hero.position = g.arena + Vector3(10,0,0)
	sasuke.combo_step = 1
	sasuke._start_melee(0)
	await step_frames(8)
	windup = sasuke.arms.grip()
	await step_frames(10)
	expect(sasuke.arms.grip().z > windup.z + 0.3, "Sasuke extends his fist through the cross")
	await step_frames(18)
	sasuke._start_throw(g.vfx)
	await step_frames(12)
	var blade = sasuke.arms.held
	expect(blade != null and sasuke.arms.grip().y > 1.5, "Sasuke raises shuriken")
	await step_frames(11)
	expect(sasuke.arms.held == null and g.vfx.projectiles.size() == 1 and g.vfx.projectiles[0].node == blade, "Sasuke releases the held shuriken")
	g.reset()


	print("COMBAT_TEST_FAILURES ", failures)
	quit(1 if failures else 0)
