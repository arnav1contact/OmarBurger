extends SceneTree

const Room = preload("res://game/main.tscn")
const Profiles = preload("res://game/crew_profiles.gd")
const Shift = preload("res://game/shift.gd")
const Weapons = preload("res://game/weapons.gd")

var capture_folder := ""


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() == 1 and DisplayServer.get_name() != "headless":
		capture_folder = args[0]
	var room = Room.instantiate()
	room.profile_store = Profiles.new("res://tests/nonexistent_presets.cfg")
	root.add_child(room)
	room.set_physics_process(false)
	await physics_frame
	var passed := await _check_rehearsal(room)
	if passed:
		print("PASS: solo rehearsal used the regular fight and retry, and the exit drill reached the rally from the basement without combat.")
	quit(0 if passed else 1)


func _check_rehearsal(room) -> bool:
	var button: Button
	for option in room.connect_options.get_children():
		if option is Button and option.text == "Breakout · solo rehearsal":
			button = option
	if not _expect(button != null, "the title offered a rehearsal button"):
		return false
	button.pressed.emit()
	var kitchen: Shift = room.shift
	var meal := Vector2i(Shift.Item.CLASSIC_BURGER, Shift.BRINE_KING_RECIPE)
	if not _expect(room.multiplayer.multiplayer_peer is OfflineMultiplayerPeer and room.players.size() == 1
			and kitchen.rehearsal and not kitchen.sandbox and kitchen.phase == Shift.Phase.WON
			and kitchen.cash == kitchen.target_cash and kitchen.tray_item == meal,
			"the button opened an offline gear-up stage with a shared meal and regular combat rules"):
		return false
	var balance := kitchen.cash
	room.rack_choice = Weapons.STOCK.find(Weapons.Kind.SPIKED_BAT)
	_use(room, Shift.Station.RACK, Vector3(0.74, 0.02, 0))
	if not _expect(kitchen.weapon_for(1) == Weapons.Kind.SPIKED_BAT
			and kitchen.cash == balance - Weapons.CATALOG[Weapons.Kind.SPIKED_BAT].price,
			"spending the rehearsal budget equipped a weapon through the live rack input"):
		return false
	_use(room, Shift.Station.WINDOW, Vector3(0, 0.02, 0.91))
	if not _expect(kitchen.phase == Shift.Phase.BREAKOUT_COUNTDOWN and "SOLO BREAKOUT REHEARSAL" in room.hud.text,
			"the order window started the usual countdown and labeled the solo rehearsal"):
		return false
	var countdown := kitchen.remaining
	_press(room, KEY_ESCAPE)
	room._physics_process(1.0)
	if not _expect(room.menu.visible and kitchen.remaining == countdown,
			"opening the solo menu froze the rehearsal countdown"):
		return false
	_press(room, KEY_ESCAPE)
	if not _expect(not room.menu.visible and kitchen.remaining < countdown,
			"closing the menu resumed the rehearsal countdown"):
		return false
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, room.players, room._respawn)
	if not _expect(kitchen.phase == Shift.Phase.BREAKOUT and kitchen.remaining == Shift.BREAKOUT_TIME
			and kitchen.enemy != null and kitchen.enemy.kind == Shift.BREAKOUT_MUTANTS[0],
			"the rehearsal started the regular breakout clock and first mutant"):
		return false
	kitchen.tick(Shift.BREAKOUT_TIME, room.players, room._respawn)
	_use(room, Shift.Station.WINDOW, Vector3(0, 0.02, 0.91))
	if not _expect(kitchen.phase == Shift.Phase.BREAKOUT_COUNTDOWN and kitchen.weapon_for(1) == Weapons.Kind.SPIKED_BAT,
			"the retry preserved the selected weapon"):
		return false
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, room.players, room._respawn)
	if not _check_replay_clear(room, meal):
		return false
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, room.players, room._respawn)
	if not _check_replay_clear(room, meal, 0.5, "Previous best 3.0s"):
		return false
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, room.players, room._respawn)
	if not _check_replay_clear(room, meal, 0.25, "Previous best 3.0s"):
		return false
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, room.players, room._respawn)
	kitchen.tick(Shift.BREAKOUT_TIME, room.players, room._respawn)
	_press(room, KEY_R)
	if not _expect(kitchen.phase == Shift.Phase.WON and kitchen.rehearsal and kitchen.cash == balance
			and kitchen.tray_item == meal and kitchen.weapon_for(1) == Weapons.Kind.SPATULA,
			"reset returned to rehearsal prep with a fresh budget and meal"):
		return false
	if not await _check_exit_drill(room):
		return false
	for start in [Vector3(-4.65, 0.02, 8.25), Vector3(0, 0.02, 8.25)]:
		if not await _check_side_room_repeat(room, start):
			return false
	_press(room, KEY_ESCAPE)
	if not _expect(room.leave.text == "Back to title", "the pause menu offered to return to the title"):
		return false
	room.leave.pressed.emit()
	return _expect(room.mode == room.Mode.MENU and room.players.is_empty() and kitchen.phase == Shift.Phase.READY
			and not kitchen.rehearsal and not kitchen.exit_drill and kitchen.cash == 0 and kitchen.tray_item == Vector2i.ZERO
			and not room.exit_drill_button.visible and room.multiplayer.multiplayer_peer is OfflineMultiplayerPeer,
			"returning cleared rehearsal state and hid the drill option at the title")


func _check_replay_clear(room, meal: Vector2i, extra_fight_time := 0.0, previous_best := "") -> bool:
	var kitchen: Shift = room.shift
	var cook: CharacterBody3D = room.players[1]
	var cash_before := kitchen.cash
	kitchen.health[1] = Shift.MAX_HEALTH - 1
	_use(room, Shift.Station.HANDOFF, Vector3(0, 0.02, 0.91))
	for _wave in Shift.BREAKOUT_MUTANTS:
		for _swing in range(2):
			if kitchen.enemy == null:
				break
			cook.position = kitchen.enemy.position + Vector3(0, 0.02, 1.35)
			kitchen.swings.clear()
			kitchen.act(1, Shift.Action.SWING, Vector3.FORWARD, room.players)
		if not _expect(kitchen.enemy == null, "the bat cleared the wave"):
			return false
		if kitchen.breakout_left > 0:
			kitchen.tick(1.5 + extra_fight_time, room.players, room._respawn)
	cook.position = Shift.EXIT_POINT
	room._physics_process(1.0)
	if not _expect(kitchen.phase == Shift.Phase.ESCAPED and kitchen.tray_item == Vector2i.ZERO
			and "Counter hits 0" in room.hud.text
			and "Mutants cleared in %.1fs" % (3.0 + 2.0 * extra_fight_time) in room.hud.text
			and "E at the Order Window to replay the breakout" in room.hud.text,
			"the clear showed combat time without the countdown or the extra rally second and offered replay"):
		return false
	if not _expect(("Previous best" not in room.hud.text) if previous_best.is_empty() else (previous_best in room.hud.text),
			"the clear compared against the fastest previous escape when one existed"):
		return false
	_use(room, Shift.Station.WINDOW, Vector3(0, 0.02, 0.91))
	return _expect(kitchen.phase == Shift.Phase.BREAKOUT_COUNTDOWN and kitchen.tray_item == meal
			and kitchen.breakout_left == Shift.BREAKOUT_MUTANTS.size()
			and kitchen.weapon_for(1) == Weapons.Kind.SPIKED_BAT and kitchen.cash == cash_before,
			"replay started from the first wave with the original meal, weapon, and balance")


func _check_exit_drill(room) -> bool:
	var kitchen: Shift = room.shift
	var start := Vector3(Shift.EXIT_POINT.x, -1.58, 16.2)
	room.players[1].position = start
	room.players[1].reset_movement()
	_press(room, KEY_ESCAPE)
	if not _expect(room.exit_drill_button.visible, "the rehearsal prep menu offered the exit drill"):
		return false
	room.exit_drill_button.pressed.emit()
	if not _expect(not room.menu.visible and kitchen.phase == Shift.Phase.BREAKOUT_COUNTDOWN
			and kitchen.enemy == null and kitchen.breakout_left == 0 and room.players[1].position.z == start.z,
			"the drill began where the cook was standing and skipped the mutant wave"):
		return false
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, room.players, room._respawn)
	if not _expect(kitchen.remaining == Shift.BREAKOUT_MIN_RALLY_TIME,
			"the basement drill started with the close-fight rally clock"):
		return false
	room._physics_process(1.0 / 60.0)
	if not _expect(kitchen.phase == Shift.Phase.BREAKOUT and kitchen.enemy == null and room.stockroom_sign.text == "STOCKROOM EXIT"
			and not kitchen.spawn_warning.visible and "Incoming:" not in room.hud.text
			and "Take the ramp up to the Stockroom." in room.hud.text
			and room.exit_route_signs.all(func(sign): return sign.visible), "the drill opened the regular signed rally route"):
		return false
	Input.action_press("forward")
	for frame in range(180):
		await physics_frame
		room._physics_process(1.0 / 60.0)
		if kitchen.phase != Shift.Phase.BREAKOUT:
			break
	Input.action_release("forward")
	if not _expect(kitchen.phase == Shift.Phase.ESCAPED and "EXIT DRILL COMPLETE" in kitchen.message
			and "mutants defeated" not in kitchen.message and "1 / 1 crew" in kitchen.message,
			"walking up the basement ramp reached the exit and showed a route-only result"):
		return false
	_press(room, KEY_R)
	return _expect(kitchen.phase == Shift.Phase.WON and not kitchen.exit_drill, "reset restored regular rehearsal prep")


func _check_side_room_repeat(room, start: Vector3) -> bool:
	var kitchen: Shift = room.shift
	var cook = room.players[1]
	cook.position = start
	cook.reset_movement()
	cook.set_look(0.0, 0.2)
	_press(room, KEY_ESCAPE)
	var saved: Vector3 = cook.position
	room.exit_drill_button.pressed.emit()
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, room.players, room._respawn)
	var source := "break-room" if start.x < 0.0 else "cold-storage"
	if not _expect(kitchen.remaining == Shift.BREAKOUT_MIN_RALLY_TIME,
			"the side-room drill started with the close-fight rally clock"):
		return false
	room._physics_process(0.0)
	var side_room_hint := "Go through Dining to reach the Stockroom."
	if not _expect(side_room_hint in room.hud.text, "the rally HUD directed the cook out of the side room through Dining"):
		return false
	if not await _walk_until(room, "forward", func(): return cook.position.z <= 4.3, source + "-door"):
		return _expect(false, "the cook could reach the dining room from the side room")
	if not _expect(side_room_hint not in room.hud.text, "the side-room hint cleared once the cook reached Dining"):
		return false
	cook.set_look(-PI * 0.5, -0.27)
	var floor_route: Node3D = room.exit_floor_route
	if not _expect(floor_route.visible and _chevron_in_view(cook.view, floor_route.get_child(5), Vector3.RIGHT),
			"an eastbound floor arrow was in view from the side room doorway"):
		return false
	if not await _walk_until(room, "forward", func(): return cook.position.x >= 4.55, source + "-crossing"):
		return _expect(false, "the cook could reach the Stockroom doorway")
	cook.set_look(PI, -0.45)
	if not _expect(_chevron_in_view(cook.view, floor_route.get_child(-1), Vector3.BACK),
			"the next arrow pointed through the Stockroom doorway"):
		return false
	if not await _walk_until(room, "forward", func(): return kitchen.phase == Shift.Phase.ESCAPED, source + "-turn"):
		return _expect(false, "the cook could rally at the exit from the side room")
	if not _expect(not floor_route.visible, "the floor route disappeared after escape"):
		return false
	cook.set_look(1.3, -0.1)
	_press(room, KEY_ESCAPE)
	if not _expect(room.exit_drill_button.visible and room.exit_drill_button.text == "Repeat exit route",
			"the completed drill offered a repeat in the pause menu (phase %d, open %s, drill %s, button %s)" %
			[kitchen.phase, room.menu.visible, kitchen.exit_drill, room.exit_drill_button.text]):
		return false
	room.exit_drill_button.pressed.emit()
	if not _expect(kitchen.phase == Shift.Phase.BREAKOUT_COUNTDOWN and kitchen.remaining == Shift.BREAKOUT_COUNTDOWN
			and not room.menu.visible and cook.position.is_equal_approx(saved)
			and is_zero_approx(cook.look_yaw) and is_equal_approx(cook.look_pitch, 0.2)
			and cook.velocity.is_zero_approx(),
			"repeat restored the starting position and view with a fresh countdown"):
		return false
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, room.players, room._respawn)
	kitchen.tick(Shift.BREAKOUT_MIN_RALLY_TIME - 1.0, room.players, room._respawn)
	if not _expect(kitchen.phase == Shift.Phase.BREAKOUT and kitchen.remaining == 1.0,
			"the repeated route got a fresh twelve seconds and still ran with one second left"):
		return false
	kitchen.tick(1.0, room.players, room._respawn)
	_press(room, KEY_ESCAPE)
	if not _expect(kitchen.phase == Shift.Phase.BREAKOUT_LOST and room.exit_drill_button.visible
			and room.exit_drill_button.text == "Repeat exit route", "a timed-out drill also offered a repeat"):
		return false
	_press(room, KEY_ESCAPE)
	_press(room, KEY_R)
	return _expect(kitchen.phase == Shift.Phase.WON and not kitchen.exit_drill, "reset returned to regular prep")


func _walk_until(room, action: StringName, reached: Callable, capture_name := "") -> bool:
	Input.action_press(action)
	for frame in range(180):
		await physics_frame
		room._physics_process(1.0 / 60.0)
		if frame == 4 and not capture_folder.is_empty() and not capture_name.is_empty():
			await RenderingServer.frame_post_draw
			var output := capture_folder.path_join(capture_name + ".png")
			if root.get_texture().get_image().save_png(output) != OK:
				Input.action_release(action)
				return _expect(false, "could not save a route capture")
		if reached.call():
			break
	Input.action_release(action)
	return reached.call()


func _chevron_in_view(camera: Camera3D, arrow: Node3D, direction: Vector3) -> bool:
	var sight := PhysicsRayQueryParameters3D.create(camera.global_position, arrow.global_position, 1)
	return arrow.global_basis.z.is_equal_approx(direction) and camera.is_position_in_frustum(arrow.global_position) \
		and camera.get_world_3d().direct_space_state.intersect_ray(sight).is_empty()


func _use(room, station: int, offset: Vector3) -> void:
	room.players[1].position = Shift.STATIONS[station] + offset
	room.players[1].velocity = Vector3.ZERO
	_press(room, KEY_E)


func _press(room, key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.pressed = true
	room._input(event)
	room._physics_process(1.0 / 60.0)


func _expect(ok: bool, description: String) -> bool:
	if not ok:
		printerr("FAIL: " + description)
	return ok
