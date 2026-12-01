extends SceneTree

const Shift = preload("res://game/shift.gd")
const Mutant = preload("res://game/mutant.gd")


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
	await _load_room("res://game/main.tscn")
	if not _expect(not current_scene.lab_scene and current_scene.players.is_empty()
			and current_scene.shift.phase == Shift.Phase.READY, "leaving the lab returned to a clean title screen"):
		return
	print("PASS: offline lab, all four specimens attacked without damage, free practice, and return to title.")
	quit()


func _load_room(path: String) -> void:
	change_scene_to_file(path)
	await scene_changed
	await physics_frame


func _capture(path: String) -> void:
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
