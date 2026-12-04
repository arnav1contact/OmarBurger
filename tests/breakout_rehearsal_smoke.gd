extends SceneTree

const Room = preload("res://game/main.tscn")
const Profiles = preload("res://game/crew_profiles.gd")
const Shift = preload("res://game/shift.gd")
const Weapons = preload("res://game/weapons.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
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
	kitchen.tick(Shift.BREAKOUT_TIME, room.players, room._respawn)
	_press(room, KEY_R)
	if not _expect(kitchen.phase == Shift.Phase.WON and kitchen.rehearsal and kitchen.cash == balance
			and kitchen.tray_item == meal and kitchen.weapon_for(1) == Weapons.Kind.SPATULA,
			"reset returned to rehearsal prep with a fresh budget and meal"):
		return false
	if not await _check_exit_drill(room):
		return false
	_press(room, KEY_ESCAPE)
	if not _expect(room.leave.text == "Back to title", "the pause menu offered to return to the title"):
		return false
	room.leave.pressed.emit()
	return _expect(room.mode == room.Mode.MENU and room.players.is_empty() and kitchen.phase == Shift.Phase.READY
			and not kitchen.rehearsal and not kitchen.exit_drill and kitchen.cash == 0 and kitchen.tray_item == Vector2i.ZERO
			and not room.exit_drill_button.visible and room.multiplayer.multiplayer_peer is OfflineMultiplayerPeer,
			"returning cleared rehearsal state and hid the drill option at the title")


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
	room._physics_process(1.0 / 60.0)
	if not _expect(kitchen.phase == Shift.Phase.BREAKOUT and kitchen.enemy == null and room.stockroom_sign.text == "STOCKROOM EXIT"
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


func _use(room, station: int, offset: Vector3) -> void:
	room.players[1].position = Shift.STATIONS[station] + offset
	room.players[1].velocity = Vector3.ZERO
	_press(room, KEY_E)


func _press(room, key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	room._input(event)
	room._physics_process(1.0 / 60.0)


func _expect(ok: bool, description: String) -> bool:
	if not ok:
		printerr("FAIL: " + description)
	return ok
