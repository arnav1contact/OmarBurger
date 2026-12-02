extends SceneTree

const Room = preload("res://game/main.tscn")
const Lab = preload("res://game/lab.tscn")
const Shift = preload("res://game/shift.gd")
const Scavenge = preload("res://game/scavenge.gd")
const Pest = preload("res://game/pest.gd")
const Weapons = preload("res://game/weapons.gd")
const Ingredients = preload("res://game/ingredients.gd")
const EGG := Ingredients.Kind.BASEMENT_EGG


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() == 2 and args[0] == "visual":
		quit(0 if await _visual(args[1]) else 1)
		return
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
		passed = await _guest(room)
	if passed:
		print("PASS: %s verified a weapon, basement pest, shared loot, and a pantry order." % args[0])
	quit(0 if passed else 1)


func _host(room) -> bool:
	if not await _wait(func(): return room.players.size() == 2, "guest arrived"):
		return false
	var guest: int = room.players.keys().filter(func(id): return id != 1)[0]
	room.request_action(Shift.Action.START)
	room.players[guest].position = Shift.STATIONS[Shift.Station.RACK] + Vector3(0.65, 0.02, 0)
	if not await _wait(func(): return room.shift.weapon_for(guest) == Weapons.Kind.SPIKED_BAT, "guest bought bat"):
		return false
	if not _expect(room.shift.cash == 12 and room.shift.scavenging.pest == null and room.shift.scavenging.event_wait > 28.0,
			"weapon charged once and nothing spawned early"):
		return false
	var scavenger = room.shift.scavenging
	scavenger.rng.seed = _basement_chicken_seed()
	scavenger.event_wait = 0.03
	if not await _wait(func(): return scavenger.pest != null, "scheduled pest spawned"):
		return false
	if not _expect(scavenger.site == 3 and scavenger.pest.kind == Pest.Kind.CHICKEN and scavenger.drop_kind < 0,
			"basement event selected one chicken and no loose drop"):
		return false
	scavenger.rng.seed = _egg_seed()
	room.players[guest].position = Vector3(4.65, 0.02, 9.23)
	if not await _wait(func(): return room.shift.pantry[EGG] == 1, "guest killed the basement pest and picked up its egg", 960):
		return false
	if not _expect(scavenger.pest == null and scavenger.drop_kind < 0 and scavenger.event_wait > 37.0,
			"one drop went to the pantry and restarted the cooldown"):
		return false
	if not await _wait(func(): return room.players.has(guest) and room.players[guest].position.z < 10.21, "guest walked back upstairs"):
		return false
	room.shift.hands[guest] = Shift.Item.CLASSIC_BURGER
	room.shift.mutation_rng.seed = 31
	room.players[guest].position = Shift.STATIONS[Shift.Station.PANTRY] + Vector3(0.74, 0.02, 0)
	if not await _wait(func(): return room.shift.toppings.get(guest, 0) == Ingredients.flag(EGG), "guest used the found egg"):
		return false
	room.players[guest].position = Shift.STATIONS[Shift.Station.WINDOW] + Vector3(0, 0.02, 0.92)
	if not await _wait(func(): return room.shift.served == 1, "guest served the loot-topped burger"):
		return false
	if not _expect(room.shift.cash == 44 and room.shift.pantry[EGG] == 0, "pantry consumed one egg and paid its topping value"):
		return false
	return await _wait(func(): return room.players.size() == 1, "guest received the final order and left")


func _guest(room) -> bool:
	if not await _wait(func(): return (room.shift.phase == Shift.Phase.OPEN and room.players.has(room.multiplayer.get_unique_id())
			and room.shift.nearby_station(room.players[room.multiplayer.get_unique_id()].position) == Shift.Station.RACK), "rack is in range"):
		return false
	var id: int = room.multiplayer.get_unique_id()
	room.request_action(Shift.Action.USE, Vector3.ZERO, 1)
	room.request_action(Shift.Action.USE, Vector3.ZERO, 1)
	if not await _wait(func(): return (room.shift.weapon_for(id) == Weapons.Kind.SPIKED_BAT and room.shift.scavenging.pest != null
			and room.players[id].position.z > 9.0), "weapon and basement pest replicated"):
		return false
	Input.action_press("back")
	var reached := await _wait(func(): return room.players[id].position.z > 15.65, "walked down the basement ramp", 330)
	Input.action_release("back")
	if not reached or not _expect(room.players[id].position.y < -1.47, "basement actually sits below the kitchen"):
		return false
	for hit in range(2):
		if not await _wait(func(): return (room.shift.scavenging.pest != null
				and room.shift.scavenging.pest.position.distance_to(room.players[id].position) < 1.85), "pest in striking distance"):
			return false
		var aim: Vector3 = room.shift.scavenging.pest.position - room.players[id].position
		room.request_action(Shift.Action.SWING, Vector3(aim.x, 0, aim.z))
		if hit == 0:
			if not await _wait(func(): return (room.shift.scavenging.pest != null and room.shift.scavenging.pest.health == 1), "bat hit for three"):
				return false
			await create_timer(0.90).timeout
	if not await _wait(func(): return room.shift.scavenging.drop_kind == EGG, "chicken dropped its weighted egg"):
		return false
	room.request_action(Shift.Action.USE)
	if not await _wait(func(): return room.shift.pantry[EGG] == 1, "picked up the egg"):
		return false
	Input.action_press("forward")
	var returned := await _wait(func(): return room.players[id].position.z < 10.20 or room.shift.nearby_station(room.players[id].position) == Shift.Station.PANTRY,
			"walked back up the basement ramp", 330)
	Input.action_release("forward")
	if not returned:
		printerr("Ramp exit stopped at %s" % room.players[id].position)
		return false
	if not await _wait(func(): return (room.shift.pantry[EGG] == 1
			and room.shift.nearby_station(room.players[id].position) == Shift.Station.PANTRY), "shared loot appeared in the pantry"):
		return false
	room.request_action(Shift.Action.USE, Vector3.ZERO, Ingredients.FINDS.find(EGG))
	if not await _wait(func(): return (room.shift.toppings.get(id, 0) == Ingredients.flag(EGG)
			and room.shift.nearby_station(room.players[id].position) == Shift.Station.WINDOW), "egg and burger arrived at the order window"):
		return false
	room.request_action(Shift.Action.USE)
	if not await _wait(func(): return room.shift.served == 1 and room.shift.cash == 44, "order payout replicated"):
		return false
	room._reset("Playtest complete.")
	await create_timer(0.25).timeout
	return true


func _visual(folder: String) -> bool:
	var room = Lab.instantiate()
	root.add_child(room)
	await physics_frame
	room.hud.hide()
	var camera := Camera3D.new()
	room.add_child(camera)
	room.shift.scavenging._spawn_pest(Pest.Kind.CHICKEN, Scavenge.SITES[3].point)
	camera.position = Vector3(4.65, -0.31, 14.15)
	camera.look_at(Vector3(4.65, -0.76, 17.4))
	camera.make_current()
	if not await _capture(folder.path_join("basement.png")):
		return false
	room.shift.scavenging.reset()
	room.players[1].position = Shift.STATIONS[Shift.Station.RACK] + Vector3(0.58, 0.02, 0)
	for index in range(Weapons.STOCK.size()):
		room.request_action(Shift.Action.USE, Vector3.ZERO, index)
		await physics_frame
		await physics_frame
		if not _expect(room.shift.weapon_for(1) == Weapons.STOCK[index] and room.shift.cash == 999, "rack equips each tool in free practice"):
			return false
	camera.position = Shift.STATIONS[Shift.Station.RACK] + Vector3(0.40, 1.65, -1.58)
	camera.look_at(Shift.STATIONS[Shift.Station.RACK] + Vector3.UP * 0.95)
	if not await _capture(folder.path_join("weapon-rack.png")):
		return false
	for kind in range(Pest.NAMES.size()):
		room._lab_key(KEY_F5 + kind)
		camera.position = Scavenge.LAB_POINT + Vector3(0, 1.23, 1.80)
		camera.look_at(Scavenge.LAB_POINT + Vector3.UP * 0.42)
		if not await _capture(folder.path_join("pest-%d.png" % kind)):
			return false
	print("PASS: graphical basement, weapon rack, and three textured pest previews.")
	return true


func _capture(path: String) -> bool:
	await process_frame
	await RenderingServer.frame_post_draw
	return _expect(root.get_texture().get_image().save_png(path) == OK, "saved render")


func _basement_chicken_seed() -> int:
	var rng := RandomNumberGenerator.new()
	for seed in range(100):
		rng.seed = seed
		if rng.randi_range(1, 100) > 60 and rng.randf() >= 0.30 and rng.randi_range(1, 100) > 40:
			return seed
	return -1


func _egg_seed() -> int:
	var rng := RandomNumberGenerator.new()
	for seed in range(100):
		rng.seed = seed
		var roll := rng.randi_range(1, 100)
		if roll >= 58 and roll <= 92:
			return seed
	return -1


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
