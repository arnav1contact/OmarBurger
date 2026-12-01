extends SceneTree

const Room = preload("res://game/main.tscn")
const Shift = preload("res://game/shift.gd")
const Ingredients = preload("res://game/ingredients.gd")
const PICKLES := 1 << Ingredients.Kind.PICKLES


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or args[0] not in ["host", "join"]:
		quit(1)
		return
	var room = Room.instantiate()
	root.add_child(room)
	var passed := false
	if args[0] == "host":
		room.host_game()
		passed = await _host(room)
	else:
		room.join_game("127.0.0.1")
		passed = await _client(room)
	if passed:
		print("PASS: %s completed the shift smoke test." % args[0])
	quit(0 if passed else 1)


func _host(room) -> bool:
	if not await _wait(func(): return room.players.size() == 2, "client joined"):
		return false
	var client_id: int = room.players.keys().filter(func(id): return id != 1)[0]
	room.request_action(Shift.Action.START)
	_warp(room, client_id, Shift.Station.MYSTERY)
	if not await _wait(func(): return room.shift.hands[client_id] == Shift.Item.MYSTERY_RAW, "client bought mystery meat"):
		return false
	_warp(room, client_id, Shift.Station.GRILL)
	if not await _wait(func(): return room.shift.grill.size() == 1, "client placed meat on shared grill"):
		return false
	if not await _wait(func(): return room.shift.hands[client_id] == Shift.Item.MYSTERY_COOKED, "client reclaimed cooked patty"):
		return false
	_warp(room, client_id, Shift.Station.BUNS)
	if not await _wait(func(): return room.shift.enemy != null, "client spawned the mutant"):
		return false
	room.players[client_id].position = Vector3(-5.5, 0.02, 4.5)
	for expected in [2, 1, 0]:
		var enemy: Vector3 = room.shift.enemy.position
		room.players[1].position = enemy + Vector3(0, 0.02, 1.35)
		room.request_action(Shift.Action.SWING, Vector3.FORWARD)
		if not await _wait(func(): return room.shift.enemy_health == expected, "host landed hit"):
			return false
		await create_timer(0.48).timeout
	if not _expect(room.shift.cash == 29, "mystery cost and kill reward applied once"):
		return false
	for count in range(4):
		await _use(room, Shift.Station.STOCK)
		await _use(room, Shift.Station.GRILL)
		if not await _wait(func(): return not room.shift.grill.is_empty() and room.shift.grill[0].time >= Shift.COOK_TIME, "classic cooked"):
			return false
		await _use(room, Shift.Station.GRILL)
		await _use(room, Shift.Station.BUNS)
		if count == 0:
			var cash_before: int = room.shift.cash
			await _use(room, Shift.Station.PICKLES)
			await _use(room, Shift.Station.PICKLES)
			if not _expect(room.shift.toppings.get(1, 0) == PICKLES and room.shift.cash == cash_before - 2,
					"pickles were added and charged once"):
				return false
			room.request_action(Shift.Action.NEXT_SLOT)
			await _settle()
			if not _expect(room.shift.hands[1] == Shift.Item.EMPTY and room.shift.active_slots[1] == 1
					and room.shift.pockets[1][0] == Vector2i(Shift.Item.CLASSIC_BURGER, PICKLES), "inventory kept burger and topping together"):
				return false
			room.request_action(Shift.Action.NEXT_SLOT)
			room.request_action(Shift.Action.NEXT_SLOT)
			await _settle()
			await create_timer(0.20).timeout
			_warp(room, client_id, Shift.Station.HANDOFF)
			await _use(room, Shift.Station.HANDOFF)
			if not await _wait(func(): return (room.shift.hands[client_id] == Shift.Item.CLASSIC_BURGER
					and room.shift.toppings.get(client_id, 0) == PICKLES and room.shift.tray_item == Vector2i.ZERO), "guest collected the topped burger"):
				return false
			_warp(room, client_id, Shift.Station.WINDOW)
			if not await _wait(func(): return room.shift.served == 1 and room.shift.special_index == 1, "guest served the shared special"):
				return false
			continue
		await _use(room, Shift.Station.WINDOW)
	if not _expect(room.shift.served == 4 and room.shift.cash == 91 and room.shift.phase == Shift.Phase.WON
			and room.shift.toppings.is_empty() and room.shift.special_index == 1, "four orders and one special won the shift"):
		return false
	await create_timer(0.35).timeout
	room.request_action(Shift.Action.START)
	await _settle()
	if not _expect(room.shift.phase == Shift.Phase.OPEN and room.shift.served == 0, "host restarted the shift"):
		return false
	room.shift.remaining = 0.02
	if not await _wait(func(): return room.shift.phase == Shift.Phase.LOST, "elapsed shift lost"):
		return false
	return await _wait(func(): return room.players.size() == 1, "client got result and left")


func _client(room) -> bool:
	if not await _wait(func(): return room.players.size() == 2 and room.shift.phase == Shift.Phase.OPEN, "received open shift"):
		return false
	var id: int = room.multiplayer.get_unique_id()
	for step in [[Shift.Station.MYSTERY, Shift.Item.EMPTY], [Shift.Station.GRILL, Shift.Item.MYSTERY_RAW],
		[Shift.Station.GRILL, Shift.Item.EMPTY], [Shift.Station.BUNS, Shift.Item.MYSTERY_COOKED]]:
		if not await _wait(func():
			return room.shift.hands.get(id) == step[1] and room.shift.nearby_station(room.players[id].position) == step[0] and \
				(step != [Shift.Station.GRILL, Shift.Item.EMPTY] or (not room.shift.grill.is_empty() and room.shift.grill[0].time >= Shift.COOK_TIME)),
			"received station and item state"):
			return false
		room.request_action(Shift.Action.USE)
	if not await _wait(func(): return room.shift.enemy != null, "mutant replicated"):
		return false
	if not await _wait(func(): return room.shift.toppings.get(1, 0) == PICKLES, "topping replicated on the host's burger", 1500):
		return false
	if not await _wait(func(): return (room.shift.tray_item == Vector2i(Shift.Item.CLASSIC_BURGER, PICKLES)
			and room.shift.nearby_station(room.players[id].position) == Shift.Station.HANDOFF), "tray replicated the topped burger"):
		return false
	room.request_action(Shift.Action.USE)
	if not await _wait(func(): return (room.shift.toppings.get(id, 0) == PICKLES
			and room.shift.nearby_station(room.players[id].position) == Shift.Station.WINDOW), "guest received the burger and its toppings"):
		return false
	room.request_action(Shift.Action.NEXT_SLOT)
	if not await _wait(func(): return (room.shift.active_slots.get(id, 0) == 1 and room.shift.hands[id] == Shift.Item.EMPTY
			and room.shift.pockets[id][0] == Vector2i(Shift.Item.CLASSIC_BURGER, PICKLES)), "guest received their stowed inventory"):
		return false
	room.request_action(Shift.Action.NEXT_SLOT)
	room.request_action(Shift.Action.NEXT_SLOT)
	if not await _wait(func(): return room.shift.active_slots.get(id, -1) == 0 and room.shift.toppings.get(id, 0) == PICKLES,
			"guest equipped the original topped burger again"):
		return false
	room.request_action(Shift.Action.USE)
	if not await _wait(func(): return room.shift.phase == Shift.Phase.WON, "win replicated", 1500):
		return false
	if not _expect(room.shift.served == 4 and room.shift.cash == 91 and room.shift.enemy == null and room.shift.special_index == 1,
			"orders, special, cash and enemy cleanup replicated"):
		return false
	if not await _wait(func(): return room.shift.phase == Shift.Phase.LOST, "loss replicated"):
		return false
	room._reset("Playtest complete.")
	await create_timer(0.25).timeout
	return true


func _use(room, station: int) -> void:
	_warp(room, 1, station)
	room.request_action(Shift.Action.USE)
	await _settle()


func _warp(room, id: int, station: int) -> void:
	var point: Vector3 = Shift.STATIONS[station]
	var offset := Vector3(0, 0.02, 0.91)
	if station in [Shift.Station.STOCK, Shift.Station.MYSTERY]:
		offset = Vector3(0.88, 0.02, 0)
	elif station >= Shift.Station.CHEESE:
		offset = Vector3(-0.88, 0.02, 0)
	room.players[id].position = point + offset
	room.players[id].velocity = Vector3.ZERO


func _settle() -> void:
	for frame in range(4):
		await physics_frame


func _wait(check: Callable, description: String, frames := 420) -> bool:
	for frame in range(frames):
		if check.call():
			return true
		await physics_frame
	return _expect(false, description)


func _expect(ok: bool, description: String) -> bool:
	if not ok:
		printerr("FAIL: " + description)
	return ok
