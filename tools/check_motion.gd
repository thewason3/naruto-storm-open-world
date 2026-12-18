extends SceneTree

func _initialize():
	call_deferred("check")

func check():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for i in 15: await physics_frame
	var skeleton = game.hero.find_children("*","Skeleton3D",true,false)[0]
	var foot = skeleton.find_bone("DEF-foot.L_0499")
	var hand = skeleton.find_bone("DEF-hand.L_0573")
	var failures = 0
	for clip in ["idle","walk","run","climb"]:
		game.animator.play("ninja/"+clip,0)
		var planted = {"idle":48,"walk":10,"run":3,"climb":4}[clip]
		var stride = {"idle":0.0,"walk":5.5,"run":10.8,"climb":8.5}[clip]
		var first = Vector3.ZERO
		var slip = 0.0
		for frame in range(planted+1):
			game.animator.seek(frame/24.0,true)
			skeleton.force_update_all_bone_transforms()
			var ankle = skeleton.global_transform*skeleton.get_bone_global_pose(foot).origin
			if frame == 0: first = ankle
			var delta_z = stride*0.31*frame/game.CLIPS[clip]
			slip = maxf(slip,absf(ankle.z-first.z-delta_z))
			if clip == "idle":
				var wrist = skeleton.global_transform*skeleton.get_bone_global_pose(hand).origin
				if wrist.y-game.hero.position.y > 1.05: failures += 1
		print(clip," · desviación máxima en apoyo (m) ",slip)
		if slip > 0.015: failures += 1
	quit(1 if failures else 0)
