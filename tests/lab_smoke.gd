extends SceneTree

const Shift = preload("res://game/shift.gd")
const Mutant = preload("res://game/mutant.gd")
const Ingredients = preload("res://game/ingredients.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var capture_dir := args[0] if args.size() == 1 and DisplayServer.get_name() != "headless" else ""
	if not capture_dir.is_empty():
		await _load_room("res://game/main.tscn")
		var shack = current_scene
		shack.menu.hide()
		shack.lobby_camera.position = Vector3(0, 1.94, 5)
		shack.lobby_camera.look_at(Vector3(0, 1.43, -5.85))
		await _capture(capture_dir.path_join("shack.png"))
	await _load_room("res://game/lab.tscn")
	var lab = current_scene
	if not _expect(lab.lab_scene and lab.shift.phase == Shift.Phase.OPEN and lab.players.size() == 1
			and not lab.multiplayer.multiplayer_peer is ENetMultiplayerPeer, "lab hosted offline and opened a practice shift"):
		return
	var start: Vector3 = lab.players[1].position
	var local = lab.players[1]
	_press(KEY_C)
	await physics_frame
	await physics_frame
	if not _expect(local.front_facing and local.front_view.current and local.avatar.visible
			and local.front_view.position.z < -1.0, "C shows the local avatar from the front"):
		return
	if not capture_dir.is_empty():
		await _capture(capture_dir.path_join("front-view.png"))
	_press(KEY_C)
	await physics_frame
	if not _expect(local.view.current and not local.avatar.visible, "C returns to first person"):
		return
	for x in [-4.65, 0.0, 4.65]:
		local.position = Vector3(x, 0.02, 4.40)
		local.look_yaw = 0.0
		Input.action_press("back")
		for frame in range(75):
			if local.position.z > 7.7:
				break
			await physics_frame
		Input.action_release("back")
		if not _expect(local.position.z > 7.7 and local.position.y > -0.05, "walked through the new doorway onto a solid room floor"):
			return
	for kind in range(Mutant.NAMES.size()):
		_press(KEY_R)
		await physics_frame
		await physics_frame
		lab.players[1].position = start
		_press(KEY_1 + kind)
		await physics_frame
		if not _expect(lab.shift.enemy != null and lab.shift.enemy.kind == kind
				and lab.shift.enemy_health == Mutant.HITS[kind], "number key released specimen %d" % (kind + 1)):
			return
		var spawn: Vector3 = lab.shift.enemy.position
		lab.shift.hands[1] = Shift.Item.CLASSIC_RAW
		if not capture_dir.is_empty():
			lab.players[1].position = Vector3(0, 0.02, 3.55)
			lab.players[1].view.look_at(Vector3(0, 0.78, spawn.z))
			await _capture(capture_dir.path_join("specimen-%d.png" % (kind + 1)))
		var before_bite: Vector3 = lab.players[1].position
		for frame in range(200):
			if lab.shift.message.begins_with("CHOMP!"):
				break
			await physics_frame
		if not _expect(lab.shift.enemy.position.distance_to(spawn) > 0.35 and lab.shift.message.begins_with("CHOMP!")
				and lab.shift.health[1] == Shift.MAX_HEALTH and lab.shift.hands[1] == Shift.Item.CLASSIC_RAW
				and lab.players[1].position.distance_to(before_bite) < 0.15,
				"specimen %d attacked without taking health, food, or respawning the player" % (kind + 1)):
			return
		_press(KEY_0)
		await physics_frame
		if not _expect(lab.shift.enemy == null, "clear removed the specimen"):
			return
	if not _practice_counter(lab):
		return
	local.position = Vector3(4.65, 0.02, 8.00)
	_press(KEY_1)
	for frame in range(330):
		if lab.shift.message.begins_with("CHOMP!"):
			break
		await physics_frame
	if not _expect(lab.shift.enemy.position.z > 6.50 and lab.shift.message.begins_with("CHOMP!"),
			"McSkitter used the doorway to chase into the stockroom"):
		return
	_press(KEY_R)
	await physics_frame
	await physics_frame
	lab.players[1].position = Shift.STATIONS[Shift.Station.STOCK] + Vector3(0.8, 0.02, 0)
	_press(KEY_E)
	await physics_frame
	await physics_frame
	if not _expect(lab.shift.hands[1] == Shift.Item.CLASSIC_RAW and lab.shift.cash == 999
			and lab.shift.remaining == Shift.DURATION, "stations worked without a cost or timer"):
		return
	var vodka: Vector3 = Shift.STATIONS[Shift.Station.VODKA]
	var cook = lab.players[1]
	cook.position = vodka + Vector3(-0.74, 0.02, 0)
	if not capture_dir.is_empty():
		lab.hud.hide()
		lab.reticle.hide()
		cook.hand_prop.hide()
		var camera := Camera3D.new()
		lab.add_child(camera)
		camera.position = vodka + Vector3(-0.74, 1.55, 0)
		camera.look_at(vodka + Vector3.UP * 1.10)
		camera.make_current()
		await _capture(capture_dir.path_join("arch-vodka.png"))
		camera.position = Vector3(2.40, 1.55, 1.35)
		camera.look_at(Vector3(5.43, 0.86, 1.35))
		await _capture(capture_dir.path_join("ingredient-bench.png"))
		camera.queue_free()
	lab.shift.hands[1] = Shift.Item.CLASSIC_BURGER
	lab.shift.mutation_rng.seed = _seed_for(Ingredients.Kind.VODKA, false)
	_press(KEY_E)
	await physics_frame
	await physics_frame
	if not _expect(lab.shift.toppings.get(1, 0) == Ingredients.flag(Ingredients.Kind.VODKA) and lab.shift.cash == 999,
			"Arch's Vodka worked as a free practice topping"):
		return
	cook.position = Shift.STATIONS[Shift.Station.CHEESE] + Vector3(-0.85, 0.02, 0)
	lab.shift.mutation_rng.seed = _seed_for(Ingredients.Kind.MOLDY_CHEESE, true)
	_press(KEY_E)
	await physics_frame
	await physics_frame
	if not _expect(lab.shift.enemy != null and lab.shift.enemy.kind == Mutant.Kind.SLOPWICH
			and lab.shift.hands[1] == Shift.Item.EMPTY and not lab.shift.toppings.has(1), "Moldy Cheese produced Slopwich and consumed the whole burger"):
		return
	await _load_room("res://game/main.tscn")
	if not _expect(not current_scene.lab_scene and current_scene.players.is_empty()
			and current_scene.shift.phase == Shift.Phase.READY, "leaving the lab returned to a clean title screen"):
		return
	print("PASS: lab camera, three walkable rooms, eight harmless specimens, dodge and counter practice, toppings, and return to title.")
	quit()


func _practice_counter(lab) -> bool:
	var kitchen: Shift = lab.shift
	kitchen.lab_spawn(Mutant.Kind.JAWBREAKER)
	var specimen_point := kitchen.enemy.position
	var cook: CharacterBody3D = lab.players[1]
	cook.position = specimen_point + Vector3(0, 0.02, 0.65)
	kitchen.tick(1.0, lab.players, lab._respawn)
	if not _expect(kitchen.bite_target == 1 and "Bite incoming!" in kitchen.briefing(1, cook.position),
			"the lab warned the cook before the specimen bit"):
		return false
	var windup := kitchen.bite_windup
	_press(KEY_ESCAPE)
	lab._physics_process(1.0)
	if not _expect(lab.menu.visible and kitchen.bite_target == 1 and kitchen.bite_windup == windup,
			"the lab menu froze a bite mid-windup"):
		return false
	_press(KEY_ESCAPE)
	if not _expect(not lab.menu.visible, "closing the lab menu resumed practice"):
		return false
	cook.position = specimen_point + Vector3(0, 0.02, 1.25)
	kitchen.tick(Shift.BREAKOUT_BITE_WINDUP, lab.players, lab._respawn)
	if not _expect(kitchen.enemy_counter_open and "Counter open!" in kitchen.briefing(1, cook.position),
			"dodging the lab bite opened a practice counter"):
		return false
	kitchen.act(1, Shift.Action.SWING, Vector3.FORWARD, lab.players)
	var passed := _expect(kitchen.enemy_health == Mutant.HITS[Mutant.Kind.JAWBREAKER] - 2
			and kitchen.health[1] == Shift.MAX_HEALTH and not kitchen.enemy_counter_open
			and "Counter hit! +1 damage." in kitchen.briefing(1, cook.position),
			"a practice spatula swing claimed one bonus damage and left the cook unharmed")
	kitchen.lab_clear()
	return passed


func _load_room(path: String) -> void:
	change_scene_to_file(path)
	await scene_changed
	await physics_frame


func _seed_for(kind: int, mutates: bool) -> int:
	var sample := RandomNumberGenerator.new()
	for seed in range(100):
		sample.seed = seed
		if (sample.randf() < Ingredients.CATALOG[kind].risk) == mutates:
			return seed
	return -1


func _capture(path: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image.save_png(path) != OK:
		push_error("Could not save visual check image.")


func _press(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _expect(ok: bool, description: String) -> bool:
	if not ok:
		printerr("FAIL: " + description)
		quit(1)
	return ok
