extends SceneTree

const Room = preload("res://game/main.tscn")
const Profiles = preload("res://game/crew_profiles.gd")
const Shift = preload("res://game/shift.gd")
const Ingredients = preload("res://game/ingredients.gd")
const Weapons = preload("res://game/weapons.gd")
const HOST := 1
const GUEST := 2
const LATE_COOK := 3
const BITE_READY_STEP := 1.2

var kitchen: Shift
var viewer: Shift
var players := {}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var room = Room.instantiate()
	room.profile_store = Profiles.new("res://tests/nonexistent_presets.cfg")
	root.add_child(room)
	room.set_physics_process(false)
	room._spawn(HOST, Vector3(-3, 0.02, 3))
	room._spawn(GUEST, Vector3(0, 0.02, 3))
	kitchen = room.shift
	players = room.players
	viewer = Shift.new()
	root.add_child(viewer)
	await physics_frame
	await physics_frame
	var passed := _rack_reserves_patty_cash(room)
	if passed:
		passed = _remind_host_about_stowed_meal(room)
	if passed:
		passed = await _escape(room)
	if passed:
		passed = _time_out(room)
	if passed:
		passed = _recover_breakout_meal(room)
	if passed:
		passed = _refund_departing_tool(room)
	if passed:
		passed = _retry_keeps_held_meal(room)
	if passed:
		passed = await _interrupt_teammates_bite()
	if passed:
		passed = _counter_missed_bite()
	if passed:
		passed = _chase_visible_cook()
	if passed:
		passed = _keep_pursuit_through_near_tie()
	if passed:
		passed = _chase_around_counter(-1.0) and _chase_around_counter(1.0)
	if passed:
		passed = _chase_around_counter(-1.0, true) and _chase_around_counter(1.0, true)
	if passed:
		passed = _load_meal_at_breakout_tray(room, false)
	if passed:
		passed = _load_meal_at_breakout_tray(room, true)
	if passed:
		passed = _load_meal_at_breakout_tray(room, false, false)
	if passed:
		passed = _load_meal_at_breakout_tray(room, true, false)
	if passed:
		passed = _knockout_runs_out_clock()
	if passed:
		passed = _large_rally(room)
	if passed:
		print("PASS: two offline cooks carried weapons and one Brine King into a breakout, defeated three mutants, rallied to escape, and retried after timeout.")
	quit(0 if passed else 1)


func _rack_reserves_patty_cash(room) -> bool:
	_act(HOST, Shift.Action.START)
	var tool := Weapons.Kind.FLAMETHROWER
	var choice := Weapons.STOCK.find(tool)
	var price: int = Weapons.CATALOG[tool].price
	var rack_point: Vector3 = Shift.STATIONS[Shift.Station.RACK] + Vector3(0.74, 0.02, 0)
	players[HOST].position = rack_point
	players[GUEST].position = Shift.STATIONS[Shift.Station.WINDOW] + Vector3(0, 0.02, 0.91)
	kitchen.hands[GUEST] = Shift.Item.CLASSIC_BURGER
	var payout := kitchen.order_offer(GUEST)
	kitchen.cash = price + Shift.MYSTERY_COST - payout
	_replay_snapshot()
	var rack_hint := viewer.briefing(HOST, rack_point, choice)
	room.mode = room.Mode.HOST
	room._queue_action(GUEST, Shift.Action.SERVE_ORDER, Vector3.ZERO, payout,
		kitchen.held_item(GUEST), kitchen.active_slots[GUEST])
	room.request_action(Shift.Action.USE, Vector3.ZERO, choice)
	room.network_tick = 0
	room._physics_process(0.0)
	if not _expect(kitchen.cash == price + Shift.MYSTERY_COST
			and kitchen.phase == Shift.Phase.OPEN and kitchen.held_item(GUEST) == Vector2i.ZERO
			and kitchen.weapon_for(HOST) == Weapons.Kind.SPATULA
			and "$%d short" % payout in rack_hint
			and "patty reserve" in rack_hint and "E equip" not in rack_hint,
			"a cooking-shift rack press during a shortfall did not spend the guest's pending sale"):
		return false
	_replay_snapshot()
	if not _expect("E equip Flamethrower" in viewer.briefing(HOST, rack_point, choice),
			"the sale made the flamethrower available at the rack"):
		return false
	var window_point: Vector3 = players[GUEST].position
	players[GUEST].position = rack_point
	room.request_action(Shift.Action.USE, Vector3.ZERO, choice)
	room._queue_action(GUEST, Shift.Action.USE_RACK, Vector3.ZERO, choice)
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	_replay_snapshot()
	var buyer_hint := viewer.briefing(HOST, rack_point, choice)
	var teammate_hint := viewer.briefing(GUEST, rack_point, choice)
	var guest_away_hint := viewer.briefing(GUEST, window_point, choice)
	var denial := "can't cover Flamethrower"
	var equipped := viewer.weapon_for(HOST) == tool and viewer.weapon_for(GUEST) == Weapons.Kind.SPATULA
	var reserve := viewer.cash == Shift.MYSTERY_COST
	kitchen.reset()
	return _expect(equipped and reserve and "Flamethrower equipped. Left-click" in buyer_hint
			and "Flamethrower equipped. Left-click" in teammate_hint
			and "Flamethrower already equipped" in buyer_hint and "short" not in buyer_hint
			and "$%d short" % price in teammate_hint and "E equip" not in teammate_hint
			and denial in teammate_hint and denial not in buyer_hint and denial not in guest_away_hint,
			"competing cooking-shift purchases kept the equip confirmation and showed the denial only to the guest at the rack")


func _remind_host_about_stowed_meal(room) -> bool:
	_act(HOST, Shift.Action.START)
	_win_shift()
	var meal := Vector2i(Shift.Item.CLASSIC_BURGER, Shift.BRINE_KING_RECIPE)
	kitchen._set_held(HOST, meal)
	_act(HOST, Shift.Action.NEXT_SLOT)
	var window_point := Shift.STATIONS[Shift.Station.WINDOW] + Vector3(0, 0.02, 0.91)
	var stowed_hint := "Tab to select your stowed Brine King"
	if not _expect(stowed_hint in kitchen.briefing(HOST, window_point)
			and stowed_hint not in kitchen.briefing(GUEST, window_point),
			"gear-up reminded only the host about their stowed Brine King"):
		return false
	for step in range(Shift.SLOT_COUNT - 1):
		_act(HOST, Shift.Action.NEXT_SLOT)
	if not _expect("load your Brine King and start" in kitchen.briefing(HOST, window_point)
			and stowed_hint not in kitchen.briefing(HOST, window_point),
			"selecting the stowed meal updated the host's start prompt"):
		return false
	players[HOST].position = window_point
	room.mode = room.Mode.HOST
	room.request_action(Shift.Action.USE)
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	_replay_snapshot()
	var loaded := _expect(viewer.phase == Shift.Phase.BREAKOUT_COUNTDOWN and viewer.tray_item == meal
			and viewer.held_item(HOST) == Vector2i.ZERO,
			"starting the breakout loaded the selected meal for the crew")
	kitchen.reset()
	return loaded


func _escape(room) -> bool:
	_act(HOST, Shift.Action.START)
	_use(HOST, Shift.Station.WINDOW)
	if not _expect(kitchen.phase == Shift.Phase.OPEN, "an unfinished shift could not start the breakout"):
		return false
	var starting_cash := kitchen.cash
	kitchen.cash = Weapons.CATALOG[Weapons.Kind.SPIKED_BAT].price
	var bat_choice := Weapons.STOCK.find(Weapons.Kind.SPIKED_BAT)
	_use(HOST, Shift.Station.RACK, bat_choice)
	var blocked_offer := kitchen.briefing(HOST, players[HOST].position, bat_choice)
	if not _expect(kitchen.weapon_for(HOST) == Weapons.Kind.SPATULA
			and "can't cover Spiked Bat" in blocked_offer and "patty reserve" in blocked_offer,
			"the open shift reserved enough cash for another patty"):
		return false
	kitchen.cash = starting_cash
	_use(GUEST, Shift.Station.STOCK)
	_use(GUEST, Shift.Station.GRILL)
	kitchen.tick(Shift.COOK_TIME, players, _respawn)
	_use(GUEST, Shift.Station.GRILL)
	_use(GUEST, Shift.Station.BUNS)
	kitchen.pantry[Ingredients.Kind.BRINE_HEART] = 1
	_use(GUEST, Shift.Station.PANTRY, Ingredients.FINDS.find(Ingredients.Kind.BRINE_HEART))
	_use(GUEST, Shift.Station.PICKLES)
	_use(GUEST, Shift.Station.LETTUCE)
	_act(GUEST, Shift.Action.NEXT_SLOT)
	_win_shift()
	_use(GUEST, Shift.Station.WINDOW)
	players[HOST].position = Vector3(-5, 0.02, 3)
	_act(HOST, Shift.Action.USE)
	if not _expect(kitchen.phase == Shift.Phase.WON, "a guest and a distant host could not start the breakout"):
		return false
	for step in range(2):
		_act(GUEST, Shift.Action.NEXT_SLOT)
	var meal := Vector2i(Shift.Item.CLASSIC_BURGER, Shift.BRINE_KING_RECIPE | Ingredients.flag(Ingredients.Kind.LETTUCE))
	var extra_topping := "Tray extras: Shredded Lettuce"
	_replay_snapshot()
	if not _expect("E at the Order Window to load your Brine King" in viewer.briefing(GUEST, players[GUEST].position),
			"the guest saw how to deliver their selected burger during gear-up"):
		return false
	players[GUEST].position = Vector3(-5, 0.02, 3)
	_act(GUEST, Shift.Action.USE)
	if not _expect(kitchen.tray_item == Vector2i.ZERO and kitchen.toppings[GUEST] == meal.y,
			"a guest outside the window's range kept their burger"):
		return false
	_use(GUEST, Shift.Station.WINDOW)
	_use(GUEST, Shift.Station.WINDOW)
	_replay_snapshot()
	if not _expect(viewer.phase == Shift.Phase.WON and viewer.tray_item == meal
			and viewer.hands[GUEST] == Shift.Item.EMPTY and not viewer.toppings.has(GUEST)
			and "Brine King ready on the Pass Tray" in kitchen.briefing(HOST, players[HOST].position)
			and "Brine King ready on the Pass Tray" in viewer.briefing(GUEST, players[GUEST].position)
			and extra_topping in kitchen.briefing(HOST, players[HOST].position)
			and extra_topping in viewer.briefing(GUEST, players[GUEST].position),
			"the guest loaded one burger and both cooks saw it while gear-up stayed open"):
		return false
	_use(GUEST, Shift.Station.HANDOFF)
	kitchen.hands[HOST] = Shift.Item.MYSTERY_BURGER
	kitchen.toppings[HOST] = Ingredients.flag(Ingredients.Kind.PICKLES)
	var spare := kitchen.held_item(HOST)
	_use(HOST, Shift.Station.HANDOFF)
	players[HOST].position = Shift.STATIONS[Shift.Station.WINDOW] + Vector3(0, 0.02, 0.91)
	_replay_snapshot()
	var obstruction := "Pass Tray holds Mystery Burger. Swap in a Brine King for a crew heal."
	if not _expect(obstruction in kitchen.briefing(HOST, players[HOST].position)
			and obstruction in viewer.briefing(GUEST, players[GUEST].position)
			and "E swap for Mystery Burger" in viewer.briefing(GUEST, players[GUEST].position),
			"both cooks could see the tray obstruction during gear-up and the carrier saw how to swap"):
		return false
	_use(GUEST, Shift.Station.HANDOFF)
	_replay_snapshot()
	if not _expect(viewer.tray_item == meal and viewer.held_item(GUEST) == spare
			and "Brine King ready on the Pass Tray" in viewer.briefing(GUEST, players[GUEST].position)
			and obstruction not in kitchen.briefing(HOST, players[HOST].position),
			"swapping in the meal kept the spare burger and cleared the obstruction for both cooks"):
		return false
	_act(GUEST, Shift.Action.NEXT_SLOT)
	if not _gear_up(room):
		return false
	_use(GUEST, Shift.Station.HANDOFF)
	_act(GUEST, Shift.Action.NEXT_SLOT)
	var prepared_cash := kitchen.cash
	_use(HOST, Shift.Station.WINDOW)
	if not _expect("Tab to select your stowed Brine King, then E to load it onto the Pass Tray" in kitchen.briefing(GUEST, players[GUEST].position),
			"the countdown pointed the carrier to their stowed burger"):
		return false
	for step in range(2):
		_act(GUEST, Shift.Action.NEXT_SLOT)
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN - 1.0, players, _respawn)
	_act(HOST, Shift.Action.START)
	_use(HOST, Shift.Station.WINDOW)
	_act(GUEST, Shift.Action.SWING, Vector3.FORWARD)
	_act(GUEST, Shift.Action.USE)
	_replay_snapshot()
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT_COUNTDOWN and viewer.enemy == null and viewer.remaining == 1.0
			and "BREAKOUT IN 1s" in viewer.briefing(GUEST, players[GUEST].position)
			and "Load Brine King onto the Pass Tray" in viewer.briefing(GUEST, players[GUEST].position)
			and "Spiked Bat equipped" in viewer.briefing(HOST, players[HOST].position)
			and viewer.tray_item == Vector2i.ZERO and not kitchen.swings.has(GUEST),
			"the countdown prompted the carrier and rejected a distant load and repeated start"):
		return false
	var host_warning := kitchen.get_node_or_null("BreakoutSpawnWarning") as Label3D
	var guest_warning := viewer.get_node_or_null("BreakoutSpawnWarning") as Label3D
	kitchen.update_visuals(0.0, false)
	var first_callout := "Incoming: McSkitter near the Break Room"
	if not _expect(host_warning != null and guest_warning != null and host_warning.visible and guest_warning.visible
			and host_warning.position == guest_warning.position and guest_warning.position.x == Shift.BREAKOUT_SPAWNS[0].x
			and "1s" in host_warning.text and guest_warning.text == host_warning.text
			and first_callout in kitchen.briefing(HOST, players[HOST].position)
			and first_callout in viewer.briefing(GUEST, players[GUEST].position),
			"the host and guest saw the same first mutant and landmark during the countdown"):
		return false
	var window_point := Shift.STATIONS[Shift.Station.WINDOW] + Vector3(0, 0.02, 0.91)
	players[GUEST].position = window_point
	var carrier_slot: int = kitchen.active_slots[GUEST]
	kitchen.act(GUEST, Shift.Action.USE_BREAKOUT_WINDOW, Vector3.ZERO, players, 0, Vector2i.ZERO, carrier_slot)
	_replay_snapshot()
	if not _expect(viewer.tray_item == Vector2i.ZERO
			and "Selected burger changed" in viewer.briefing(GUEST, window_point)
			and "Selected burger changed" not in viewer.briefing(HOST, window_point),
			"a stale delivery during the countdown prompted only the carrier to retry"):
		return false
	kitchen.act(GUEST, Shift.Action.USE_BREAKOUT_WINDOW, Vector3.ZERO, players, 0, viewer.held_item(GUEST), carrier_slot)
	_use(GUEST, Shift.Station.WINDOW)
	_replay_snapshot()
	if not _expect(viewer.remaining == 1.0 and viewer.tray_item == meal and kitchen.breakout_start_tray == meal
			and viewer.hands[GUEST] == Shift.Item.EMPTY and not viewer.toppings.has(GUEST)
			and "Brine King ready" in viewer.briefing(HOST, players[HOST].position)
			and "Brine King ready" in viewer.briefing(GUEST, players[GUEST].position)
			and extra_topping in viewer.briefing(GUEST, players[GUEST].position),
			"the guest got the meal in before combat and both cooks saw the same confirmation"):
		return false
	kitchen.tick(1.0, players, _respawn)
	_replay_snapshot()
	_update_room_view(room)
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT and viewer.enemy != null
			and not guest_warning.visible
			and viewer.weapon_for(HOST) == Weapons.Kind.SPIKED_BAT and viewer.weapon_for(GUEST) == Weapons.Kind.SPATULA
			and viewer.tray_item == meal and extra_topping in viewer.briefing(HOST, players[HOST].position)
			and viewer.remaining == Shift.BREAKOUT_TIME and not viewer.exit_marker.visible,
			"the breakout snapshot kept the weapons and meal, started the timer, and locked the exit"):
		return false
	if not _expect(room.stockroom_sign.text == "STOCKROOM"
			and not room.exit_route_signs.any(func(sign): return sign.visible), "route signs stayed quiet during combat"):
		return false

	_use(HOST, Shift.Station.HANDOFF)
	var tray_point: Vector3 = players[HOST].position
	_replay_snapshot()
	var host_meal_hint := kitchen.briefing(HOST, tray_point)
	var guest_meal_hint := viewer.briefing(GUEST, players[GUEST].position)
	if not _expect(viewer.tray_item == meal
			and "Crew at full health" in host_meal_hint and "Crew at full health" in guest_meal_hint
			and "E  Share Brine King" not in host_meal_hint,
			"a healthy crew saw that the meal was saved for later"):
		return false
	if not await _dodge_bite(room):
		return false
	players[HOST].position = tray_point
	room.mode = room.Mode.HOST
	room.request_action(Shift.Action.USE)
	_bait_bites(GUEST, 2)
	players[GUEST].position = Shift.EXIT_POINT
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	_replay_snapshot()
	if not _expect(viewer.tray_item == meal and viewer.health[GUEST] == 1,
			"a tray press at full crew health kept the meal when a bite landed before the host handled input"):
		return false
	_act(GUEST, Shift.Action.USE)
	if not _expect(kitchen.health[GUEST] == 1 and kitchen.tray_item != Vector2i.ZERO,
			"a bitten cook could not use the tray from across the room"):
		return false
	_replay_snapshot()
	host_meal_hint = kitchen.briefing(HOST, tray_point)
	guest_meal_hint = viewer.briefing(GUEST, players[GUEST].position)
	if not _expect("E  Share Brine King" in host_meal_hint and "1 injured cook" in host_meal_hint
			and "Brine King ready at the Pass Tray" in guest_meal_hint and "1 injured cook" in guest_meal_hint
			and "+2 health total" in host_meal_hint and "+2 health total" in guest_meal_hint,
			"both cooks saw the available heal while only the cook in range got the share prompt"):
		return false
	_bait_bites(HOST, 1)
	_replay_snapshot()
	host_meal_hint = kitchen.briefing(HOST, tray_point)
	guest_meal_hint = viewer.briefing(GUEST, players[GUEST].position)
	if not _expect("2 injured cooks" in host_meal_hint and "2 injured cooks" in guest_meal_hint
			and "+3 health total" in host_meal_hint and "+3 health total" in guest_meal_hint,
			"the additional bite raised the preview by the exact amount the second cook could recover"):
		return false
	var meal_revision := kitchen.tray_revision
	players[HOST].position = tray_point
	players[GUEST].position = tray_point
	room.mode = room.Mode.HOST
	room.request_action(Shift.Action.USE)
	room._queue_action(GUEST, Shift.Action.SHARE_BREAKOUT_MEAL, Vector3.ZERO, meal_revision)
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	_replay_snapshot()
	if not _expect(viewer.health[GUEST] == 3 and viewer.health[HOST] == 3 and viewer.tray_item == Vector2i.ZERO
			and "injured cook" not in viewer.briefing(GUEST, tray_point)
			and "health total" not in viewer.briefing(GUEST, tray_point)
			and extra_topping not in viewer.briefing(GUEST, tray_point)
			and "Crew at full health" not in viewer.briefing(GUEST, tray_point),
			"competing meal requests healed the crew and consumed the saved burger once"):
		return false
	_bait_bites(GUEST, 1)
	_use(GUEST, Shift.Station.HANDOFF)
	_replay_snapshot()
	var host_heal := "Brine King restored 1 health."
	var guest_heal := "Brine King restored 2 health."
	host_meal_hint = viewer.briefing(HOST, tray_point)
	guest_meal_hint = viewer.briefing(GUEST, Shift.EXIT_POINT)
	if not _expect(viewer.health[GUEST] == 2 and "CHOMP!" in viewer.message
			and host_heal in host_meal_hint and guest_heal not in host_meal_hint
			and guest_heal in guest_meal_hint and host_heal not in guest_meal_hint,
			"exact heal confirmations survived the next bite and duplicate presses, even away from the tray"):
		return false

	_begin_bite(GUEST)
	_replay_snapshot()
	var shared_meal_hint := "Brine King already shared this attempt."
	if not _expect(host_heal not in viewer.briefing(HOST, tray_point)
			and guest_heal not in viewer.briefing(GUEST, Shift.EXIT_POINT)
			and shared_meal_hint in viewer.briefing(HOST, tray_point)
			and shared_meal_hint in viewer.briefing(GUEST, Shift.EXIT_POINT),
			"both cooks still saw that the meal was shared after the heal confirmations expired"):
		return false
	var wave_callouts := ["Incoming: The Bunshee near the Stockroom", "Incoming: The Jawbreaker near the Pass Tray"]
	for index in range(Shift.BREAKOUT_MUTANTS.size()):
		if not _expect(kitchen.enemy != null and kitchen.enemy.kind == Shift.BREAKOUT_MUTANTS[index], "the next mutant spawned in order"):
			return false
		var kind: int = kitchen.enemy.kind
		var max_health: int = Shift.Mutant.HITS[kind]
		var specimen: String = Shift.Mutant.NAMES[kind]
		if kitchen.breakout_left == 1:
			kitchen.remaining = 2.0
		for swing in range(2):
			if kitchen.enemy == null:
				break
			var point := kitchen.enemy.position
			if kitchen.enemy_health > int(Weapons.CATALOG[Weapons.Kind.SPIKED_BAT].damage):
				players[GUEST].position = point + Vector3(0, 0.02, 1.35)
				_act(GUEST, Shift.Action.SWING, Vector3.FORWARD)
				_replay_snapshot()
				var health_hint := "%s %d/%d HP" % [specimen, kitchen.enemy_health, max_health]
				if not _expect(health_hint in kitchen.briefing(HOST, players[HOST].position)
						and health_hint in viewer.briefing(GUEST, players[GUEST].position),
						"both cooks saw the active mutant's updated health after a nonlethal hit"):
					return false
			players[HOST].position = point + Vector3(0, 0.02, 1.35)
			_act(HOST, Shift.Action.SWING, Vector3.FORWARD)
			await create_timer(0.85).timeout
		if not _expect(kitchen.enemy == null and kitchen.bite_target == 0,
				"equipped weapons could defeat the mutant and cancel any pending bite"):
			return false
		if kitchen.breakout_left > 0:
			_replay_snapshot()
			kitchen.update_visuals(0.0, false)
			if not _expect("2s" in guest_warning.text and guest_warning.text == host_warning.text
					and " HP" not in viewer.briefing(GUEST, players[GUEST].position),
					"both views showed the full warning when the next mutant was queued"):
				return false
			viewer.update_visuals(0.7, true)
			if not _expect("1s" in guest_warning.text and "2s" in host_warning.text and viewer.enemy == null,
					"the guest warning counted down locally while waiting for the host to spawn the mutant"):
				return false
			viewer.update_visuals(0.9, true)
			if not _expect("NOW" in guest_warning.text and viewer.enemy == null,
					"an expired guest warning did not spawn the mutant"):
				return false
			kitchen.tick(0.7, players, _respawn)
			_replay_snapshot()
			var next_spawn: Vector3 = Shift.BREAKOUT_SPAWNS[index + 1]
			if not _expect(kitchen.enemy == null and guest_warning.visible
					and guest_warning.position.x == next_spawn.x and guest_warning.position.z == next_spawn.z
					and wave_callouts[index] in kitchen.briefing(HOST, players[HOST].position)
					and wave_callouts[index] in viewer.briefing(GUEST, Vector3(-4.65, 0.02, 8.15)),
					"the breather named the next mutant and landmark even for a guest in the Break Room"):
				return false
			kitchen.tick(0.85, players, _respawn)
			_replay_snapshot()
			if not _expect(not guest_warning.visible and "Incoming:" not in viewer.briefing(GUEST, players[GUEST].position),
					"the spawn marker and callout cleared when the next mutant arrived"):
				return false

	players[HOST].position = Shift.EXIT_POINT + Vector3(-0.5, 0.02, 0)
	players[GUEST].position = Vector3(4.65, 0.02, 5.5)
	kitchen.tick(0.0, players, _respawn)
	_replay_snapshot()
	_update_room_view(room)
	if not _expect(viewer.remaining == 12.0
			and "12s" in kitchen.briefing(HOST, players[HOST].position)
			and "12s" in viewer.briefing(GUEST, players[GUEST].position),
			"beating the final mutant with two seconds left gave both cooks twelve seconds to rally"):
		return false
	if not _expect(room.stockroom_sign.text == "STOCKROOM EXIT" and not guest_warning.visible
			and room.exit_route_signs.size() == 3 and room.exit_route_signs.all(func(sign): return sign.visible),
			"the rally illuminated the Stockroom doorway and signs back from other rooms"):
		return false
	var sign_views := [Vector3(-4.65, 1.6, 8.15), Vector3(0, 1.6, 8.15), Vector3(4.65, 0.0, 16.95)]
	for index in range(sign_views.size()):
		var sign: Label3D = room.exit_route_signs[index]
		var ray := PhysicsRayQueryParameters3D.create(sign_views[index], sign.global_position, 1)
		if not _expect(room.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(),
				"room collision left a clear view of the exit direction from the room interior"):
			return false
	var host_briefing := viewer.briefing(HOST, players[HOST].position)
	var guest_briefing := viewer.briefing(GUEST, players[GUEST].position)
	kitchen.update_visuals(0.0, false)
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT and viewer.exit_ready == PackedInt32Array([HOST])
			and viewer.exit_marker.visible
			and "1 / 2 IN RING" in viewer.exit_sign.text and viewer.exit_sign.text == kitchen.exit_sign.text
			and "You're at the Stockroom exit (1 / 2 crew)" in host_briefing
			and "Rally at the Stockroom exit (1 / 2 crew)" in guest_briefing
			and room._rally_waiting() == "\nStill outside the exit\n%s in Dining" % players[GUEST].profile.name,
			"the exit sign and both HUDs agreed one cook was inside, and the waiting roster named the other"):
		return false
	room.mode = room.Mode.CLIENT
	players[GUEST].target = Vector3(0, 0.02, 8.15)
	var guest_waiting: String = room._rally_waiting()
	room.mode = room.Mode.MENU
	if not _expect(guest_waiting == "\nStill outside the exit\n%s in Cold Storage" % players[GUEST].profile.name,
			"the guest HUD used the last received position while the visible cook still trailed in Dining"):
		return false
	room._spawn(LATE_COOK, Shift.EXIT_POINT + Vector3(0.5, 0.02, 0))
	kitchen.tick(0.0, players, _respawn)
	_replay_snapshot()
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT and viewer.exit_crew == PackedInt32Array([HOST, GUEST])
			and viewer.exit_ready == PackedInt32Array([HOST])
			and "1 / 2 IN RING" in viewer.exit_sign.text
			and "Joined after the exit opened" in viewer.briefing(LATE_COOK, players[LATE_COOK].position),
			"a late arrival inside the zone neither replaced the missing cook nor joined the required roster"):
		return false
	players[LATE_COOK].position = Vector3(-4.65, 0.02, 8.25)
	var rally_point: Vector3 = players[HOST].position
	players[HOST].position = Vector3(4.1, 0.02, 5.5)
	kitchen.tick(0.0, players, _respawn)
	_replay_snapshot()
	if not _expect(viewer.exit_ready.is_empty() and players[HOST].profile.name in room._rally_waiting()
			and "0 / 2 IN RING" in viewer.exit_sign.text
			and "Go through Dining to reach the Stockroom." in viewer.briefing(LATE_COOK, players[LATE_COOK].position)
			and "Go through Dining" not in viewer.briefing(HOST, players[HOST].position),
			"the rally snapshot kept the waiting roster and directed only the side-room cook through Dining"):
		return false
	players[HOST].position = rally_point
	var step := 1.0 / 60.0
	for frame in range(35):
		await physics_frame
		players[GUEST].move_on_host(Vector2.DOWN, step)
		# Put the host clock on its final tick as the guest crosses the front of the ring.
		if players[GUEST].position.z > Shift.EXIT_POINT.z - Shift.EXIT_RADIUS:
			kitchen.remaining = step
		kitchen.tick(step, players, _respawn)
		if kitchen.phase != Shift.Phase.BREAKOUT:
			break
	_replay_snapshot()
	_update_room_view(room)
	if not _expect(viewer.phase == Shift.Phase.ESCAPED and viewer.enemy == null and viewer.remaining == 0.0
			and viewer.cash == prepared_cash and "3 / 3 mutants defeated  ·  Knockouts 0" in viewer.message
			and "Stockroom rally 2 / 2 crew  ·  0.0s left" in viewer.message
			and "Brine King restored 3 health across the crew." in viewer.message
			and not viewer.exit_sign.visible
			and room.stockroom_sign.text == "STOCKROOM" and not room.exit_route_signs.any(func(sign): return sign.visible),
			"the escape recap included the shared heal and the final rally for both required cooks"):
		return false
	room._remove_player(LATE_COOK)
	players[GUEST].position = window_point
	_act(GUEST, Shift.Action.RETRY_BREAKOUT)
	if not _expect(kitchen.phase == Shift.Phase.ESCAPED
			and "E at the Order Window to replay the breakout" in kitchen.briefing(HOST, rally_point)
			and "The host can replay the breakout" in viewer.briefing(GUEST, window_point),
			"after a crew clear only the host could replay and both views explained how"):
		return false
	var starting_health := kitchen.breakout_start_health.duplicate()
	players[HOST].position = window_point
	room.mode = room.Mode.HOST
	room.request_action(Shift.Action.USE)
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	_replay_snapshot()
	var replayed := _expect(viewer.phase == Shift.Phase.BREAKOUT_COUNTDOWN and viewer.tray_item == meal
			and viewer.health == starting_health and viewer.cash == prepared_cash
			and viewer.weapon_for(HOST) == Weapons.Kind.SPIKED_BAT and viewer.exit_ready.is_empty(),
			"replay kept the gear and balance and restored the starting meal and health")
	kitchen.reset()
	return replayed


func _update_room_view(room) -> void:
	room.mode = room.Mode.CLIENT
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU


func _gear_up(room) -> bool:
	var choice := Weapons.STOCK.find(Weapons.Kind.SPIKED_BAT)
	var price: int = Weapons.CATALOG[Weapons.Kind.SPIKED_BAT].price
	# Model a crew with only one purchase left in the budget after gearing up.
	kitchen.cash = price
	_use(HOST, Shift.Station.RACK, -1)
	if not _expect(kitchen.cash == price and kitchen.weapon_for(HOST) == Weapons.Kind.SPATULA,
			"an invalid rack selection did not spend the shared budget"):
		return false
	_replay_snapshot()
	var briefing := viewer.briefing(HOST, players[HOST].position, choice)
	var flame_choice := Weapons.STOCK.find(Weapons.Kind.FLAMETHROWER)
	var flame_briefing := viewer.briefing(HOST, players[HOST].position, flame_choice)
	if not _expect("Till $%d" % price in briefing and "E equip Spiked Bat ($%d)" % price in briefing
			and "Equipped: Spatula" in briefing and "3 damage" in briefing
			and "2.35 m reach" in briefing and "820 ms cooldown" in briefing
			and "1 damage" in flame_briefing and "4.20 m reach" in flame_briefing
			and "285 ms cooldown" in flame_briefing and "3 damage" not in flame_briefing,
			"the rack compared the bat and flamethrower while showing the equipped spatula and shared till"):
		return false
	var rack_point: Vector3 = players[HOST].position
	room.mode = room.Mode.HOST
	room.request_action(Shift.Action.USE, Vector3.ZERO, choice)
	players[HOST].position = Shift.STATIONS[Shift.Station.WINDOW] + Vector3(0, 0.02, 0.91)
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	_replay_snapshot()
	if not _expect(viewer.phase == Shift.Phase.WON and viewer.cash == price
			and viewer.weapon_for(HOST) == Weapons.Kind.SPATULA,
			"a delayed rack press left gear-up open and the till intact at the Order Window"):
		return false
	players[HOST].position = rack_point
	players[GUEST].position = rack_point
	room.mode = room.Mode.HOST
	room.request_action(Shift.Action.USE, Vector3.ZERO, choice)
	room._queue_action(GUEST, Shift.Action.USE_RACK, Vector3.ZERO, choice)
	var heart := Ingredients.Kind.BRINE_HEART
	kitchen.mutation_loot.drop_loot(heart, rack_point)
	room.network_tick = 0
	room._physics_process(0.0)
	_replay_snapshot()
	if not _expect(viewer.weapon_for(HOST) == Weapons.Kind.SPIKED_BAT and viewer.cash == 0
			and viewer.mutation_loot.drop_kind == heart and viewer.pantry[heart] == 0
			and "Spiked Bat equipped" in viewer.message,
			"the competing rack press kept the winning equip confirmation and left the heart on the floor"):
		return false
	room.request_action(Shift.Action.USE)
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	if not _expect(kitchen.pantry[heart] == 1 and kitchen.cash == 0 and kitchen.weapon_for(HOST) == Weapons.Kind.SPIKED_BAT,
			"a fresh pickup banked the heart without changing the equipped weapon or cash"):
		return false
	_use(HOST, Shift.Station.RACK, choice)
	if not _expect("already equipped" in kitchen.message, "a repeated equip did not charge the cook again"):
		return false
	_replay_snapshot()
	var host_rack := viewer.briefing(HOST, rack_point, choice)
	var guest_rack := viewer.briefing(GUEST, players[GUEST].position, choice)
	var window_point := Shift.STATIONS[Shift.Station.WINDOW] + Vector3(0, 0.02, 0.91)
	if not _expect("Spiked Bat already equipped" in host_rack and "E equip" not in host_rack
			and "$%d short" % price in guest_rack and "E equip" not in guest_rack
			and "can't cover Spiked Bat" in guest_rack and "can't cover" not in host_rack
			and "3 damage" in host_rack and "3 damage" in guest_rack
			and "Equipped: Spiked Bat" in viewer.briefing(HOST, window_point)
			and "cooldown" not in viewer.briefing(HOST, window_point)
			and "Equipped: Spatula" in viewer.briefing(GUEST, window_point)
			and "can't cover" not in viewer.briefing(GUEST, window_point),
			"only the cook who missed out saw the denial, and only by the rack"):
		return false
	return _expect(viewer.phase == Shift.Phase.WON and viewer.cash == 0
			and viewer.weapon_for(HOST) == Weapons.Kind.SPIKED_BAT
			and viewer.weapon_for(GUEST) == Weapons.Kind.SPATULA,
			"only the first request could spend the final shared dollars after the shift win")


func _dodge_bite(room) -> bool:
	_begin_bite(GUEST)
	kitchen.tick(0.2, players, _respawn)
	# Skip the opening snapshots and receive the first warning mid-windup.
	_replay_snapshot()
	var guest_briefing := viewer.briefing(GUEST, players[GUEST].position)
	var host_briefing := viewer.briefing(HOST, players[HOST].position)
	var rescue_hint := "Cover %s! Hit the mutant to interrupt its bite and earn +2s." % players[GUEST].profile.name
	_update_room_view(room)
	if not _expect(viewer.bite_target == GUEST and viewer.health[GUEST] == Shift.MAX_HEALTH
			and viewer.enemy.bite_warning != null and viewer.enemy.bite_warning.visible
			and viewer.enemy.jaw.position.y < 0.0 and "Bite incoming" in guest_briefing
			and "is after you" not in guest_briefing
			and "earn +2s" not in guest_briefing and "Bite incoming" not in host_briefing
			and rescue_hint in room.hud.text,
			"the targeted cook got the dodge cue and the live teammate HUD named who needed help and the reward"):
		return false
	viewer.update_visuals(0.3, true)
	if not _expect(viewer.enemy.bite_warning.visible, "the marker stayed visible for the remaining windup between snapshots"):
		return false
	viewer.update_visuals(0.15, true)
	if not _expect(not viewer.enemy.bite_warning.visible and "Bite incoming" not in viewer.briefing(GUEST, players[GUEST].position)
			and "earn +2s" not in viewer.briefing(HOST, players[HOST].position)
			and kitchen.bite_target == GUEST and kitchen.health[GUEST] == Shift.MAX_HEALTH,
			"without a resolution snapshot the client cue expired locally while the host still owned damage"):
		return false
	for frame in range(8):
		await physics_frame
		players[GUEST].move_on_host(Vector2.DOWN, 1.0 / 60.0)
		kitchen.tick(1.0 / 60.0, players, _respawn)
	players[HOST].position = kitchen.enemy.position + Vector3(0, 0.02, 0.65)
	kitchen.tick(0.3, players, _respawn)
	_replay_snapshot()
	_update_room_view(room)
	if not _expect(viewer.bite_target == 0 and viewer.enemy.bite_pose > 0.0 and "empty air" in viewer.message
			and rescue_hint not in room.hud.text
			and viewer.health[HOST] == Shift.MAX_HEALTH and viewer.health[GUEST] == Shift.MAX_HEALTH,
			"backing out of reach dodged the bite without redirecting damage to a teammate"):
		return false
	var missed_at := kitchen.enemy.position
	players[HOST].position = missed_at + Vector3(0, 0.02, 1.45)
	players[GUEST].position = missed_at + Vector3(0, 0.02, 2.0)
	kitchen.tick(0.15, players, _respawn)
	_replay_snapshot()
	if not _expect(viewer.enemy.snapshot_position.is_equal_approx(missed_at)
			and "is after you" not in viewer.briefing(HOST, players[HOST].position),
			"the missed bite left a brief opening before pursuit resumed"):
		return false
	kitchen.tick(0.31, players, _respawn)
	_replay_snapshot()
	return _expect(viewer.enemy.snapshot_position.distance_to(missed_at) > 0.0
			and "is after you" in viewer.briefing(HOST, players[HOST].position),
			"pursuit resumed after the missed-bite recovery")


func _knockout_runs_out_clock() -> bool:
	_act(HOST, Shift.Action.START)
	_win_shift()
	var meal := Vector2i(Shift.Item.CLASSIC_BURGER, Shift.BRINE_KING_RECIPE)
	kitchen._set_held(HOST, meal)
	kitchen.health[HOST] = Shift.MAX_HEALTH - 1
	_use(HOST, Shift.Station.WINDOW)
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, players, _respawn)
	_use(HOST, Shift.Station.HANDOFF)
	var heal_notice := "Brine King restored 1 health."
	if not _expect(heal_notice in kitchen.briefing(HOST, players[HOST].position),
			"the host received a heal confirmation before the knockout"):
		return false
	kitchen.health[GUEST] = 1
	_begin_bite(GUEST)
	if not _expect(kitchen.bite_target == GUEST, "the guest was targeted before the last bite"):
		return false
	kitchen.remaining = Shift.BREAKOUT_BITE_WINDUP + 2.0
	kitchen.tick(Shift.BREAKOUT_BITE_WINDUP, players, _respawn)
	_replay_snapshot()
	var recap := "A knockout used up the crew's remaining time."
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT_LOST and viewer.remaining == 0.0
			and viewer.health[GUEST] == Shift.MAX_HEALTH and viewer.enemy == null
			and "Knockouts 1" in viewer.message and recap in viewer.briefing(GUEST, players[GUEST].position)
			and recap in kitchen.briefing(HOST, players[HOST].position),
			"both cooks saw that a knockout spent the remaining clock"):
		return false
	_use(HOST, Shift.Station.WINDOW)
	_replay_snapshot()
	var passed := _expect(viewer.phase == Shift.Phase.BREAKOUT_COUNTDOWN and viewer.tray_item == meal
			and viewer.health[HOST] == Shift.MAX_HEALTH - 1
			and heal_notice not in kitchen.briefing(HOST, players[HOST].position)
			and heal_notice not in viewer.briefing(HOST, players[HOST].position),
			"retry restored the starting health and meal and cleared the old heal confirmation")
	kitchen.reset()
	return passed


func _time_out(room) -> bool:
	var shared_meal_hint := "Brine King already shared this attempt."
	_act(HOST, Shift.Action.START)
	_win_shift()
	var saved_burger := Vector2i(Shift.Item.CLASSIC_BURGER, Shift.BRINE_KING_RECIPE)
	kitchen.hands[GUEST] = saved_burger.x
	kitchen.toppings[GUEST] = saved_burger.y
	_act(GUEST, Shift.Action.NEXT_SLOT)
	kitchen.health[GUEST] = 2
	_use(HOST, Shift.Station.RACK, Weapons.STOCK.find(Weapons.Kind.MACHETE))
	_use(HOST, Shift.Station.WINDOW)
	var cash_before_purchase := kitchen.cash
	_use(GUEST, Shift.Station.RACK, Weapons.STOCK.find(Weapons.Kind.SPIKED_BAT))
	if not _expect(kitchen.cash == cash_before_purchase and kitchen.weapon_for(GUEST) == Weapons.Kind.SPATULA,
			"the rack closed once the breakout countdown started"):
		return false
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN - 0.25, players, _respawn)
	_act(GUEST, Shift.Action.NEXT_SLOT)
	kitchen.tick(0.25, players, _respawn)
	kitchen.tick(0.25, players, _respawn)
	if not _expect("Tab to select your stowed Brine King" in kitchen.briefing(GUEST, players[GUEST].position)
			and kitchen.pockets[GUEST][0] == saved_burger,
			"the fight still showed how to select the stowed burger"):
		return false
	_act(GUEST, Shift.Action.NEXT_SLOT)
	_replay_snapshot()
	if not _expect(viewer.enemy != null and viewer.tray_item == Vector2i.ZERO
			and "Order Window to load your Brine King" in viewer.briefing(GUEST, players[GUEST].position)
			and shared_meal_hint not in viewer.briefing(GUEST, players[GUEST].position),
			"the carrier could still load the first meal after the mutant arrived"):
		return false
	var empty_tray_revision := viewer.tray_revision
	var time_before_load := kitchen.remaining
	players[GUEST].position = Shift.STATIONS[Shift.Station.WINDOW] + Vector3(0, 0.02, 0.91)
	kitchen.act(GUEST, Shift.Action.USE_BREAKOUT_WINDOW, Vector3.ZERO, players, 0, viewer.held_item(GUEST), 0)
	_replay_snapshot()
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT and viewer.remaining == time_before_load
			and viewer.tray_item == saved_burger and viewer.hands[GUEST] == Shift.Item.EMPTY
			and "Brine King ready at the Pass Tray" in kitchen.briefing(HOST, players[HOST].position)
			and "Brine King ready at the Pass Tray" in viewer.briefing(GUEST, players[GUEST].position)
			and "Tray extras:" not in viewer.briefing(GUEST, players[GUEST].position),
			"cycling across the countdown loaded one shared meal without changing the fight clock"):
		return false
	var tray_point: Vector3 = Shift.STATIONS[Shift.Station.HANDOFF] + Vector3(0, 0.02, 0.91)
	players[HOST].position = tray_point
	kitchen.act(HOST, Shift.Action.SHARE_BREAKOUT_MEAL, Vector3.ZERO, players, empty_tray_revision)
	_replay_snapshot()
	var retry_hint := "The Pass Tray changed. Check it and press E again."
	if not _expect(viewer.tray_item == saved_burger and viewer.health[GUEST] == 2
			and retry_hint in viewer.briefing(HOST, tray_point)
			and retry_hint not in viewer.briefing(GUEST, tray_point),
			"a press against the empty tray kept the new meal and prompted only that cook to retry"):
		return false
	_use(HOST, Shift.Station.HANDOFF)
	_replay_snapshot()
	if not _expect(viewer.tray_item == Vector2i.ZERO and viewer.health[GUEST] == Shift.MAX_HEALTH
			and retry_hint not in viewer.briefing(HOST, tray_point),
			"using the updated tray shared the meal and cleared the retry prompt"):
		return false
	# Represent a spare Brine King still in the crew's inventory after the first meal.
	kitchen.hands[HOST] = saved_burger.x
	kitchen.toppings[HOST] = saved_burger.y | Ingredients.flag(Ingredients.Kind.LETTUCE)
	_use(HOST, Shift.Station.WINDOW)
	_replay_snapshot()
	if not _expect(viewer.tray_item == Vector2i.ZERO and viewer.breakout_start_tray == saved_burger
			and viewer.hands[HOST] == Shift.Item.CLASSIC_BURGER
			and "Order Window to load" not in viewer.briefing(HOST, players[HOST].position)
			and shared_meal_hint in viewer.briefing(HOST, players[HOST].position),
			"the cook carrying a spare could see why a second meal could not be loaded"):
		return false
	var before := kitchen.remaining
	_bait_bites(GUEST, 3)
	if not _expect(kitchen.phase == Shift.Phase.BREAKOUT and kitchen.health[GUEST] == Shift.MAX_HEALTH
			and is_equal_approx(kitchen.remaining, before - 3 * (BITE_READY_STEP + Shift.BREAKOUT_BITE_WINDUP) - Shift.BREAKOUT_BITE_PENALTY)
			and kitchen.weapon_for(HOST) == Weapons.Kind.MACHETE, "a knockout cost time without removing the weapon"):
		return false
	var swing_point := kitchen.enemy.position + Vector3(0, 0.02, 1.35)
	for id in [HOST, GUEST]:
		players[id].position = swing_point
		_act(id, Shift.Action.SWING, Vector3.FORWARD)
	if not _expect(kitchen.breakout_left == 2 and kitchen.enemy == null, "the first attempt made progress before running out of time"):
		return false
	players[HOST].position = Shift.EXIT_POINT
	players[GUEST].position = Shift.EXIT_POINT
	kitchen.tick(0.0, players, _respawn)
	if not _expect(kitchen.phase == Shift.Phase.BREAKOUT, "the exit stayed locked while mutants remained"):
		return false
	kitchen.tick(Shift.BREAKOUT_TIME, players, _respawn)
	_replay_snapshot()
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT_LOST and viewer.enemy == null
			and "Time ran out during the fight" in viewer.message and "1 / 3 mutants defeated  ·  Knockouts 1" in viewer.message
			and "Brine King restored 1 health across the crew." in viewer.message
			and "retry the breakout" in viewer.briefing(HOST, players[HOST].position),
			"timeout reported the fight progress, knockout, and shared heal before offering a retry"):
		return false
	_use(GUEST, Shift.Station.WINDOW)
	_act(HOST, Shift.Action.RETRY_BREAKOUT)
	if not _expect(kitchen.phase == Shift.Phase.BREAKOUT_LOST, "the guest and the distant host could not retry"):
		return false
	_use(HOST, Shift.Station.WINDOW)
	_replay_snapshot()
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT_COUNTDOWN and viewer.breakout_left == 3 and viewer.exit_ready.is_empty()
			and viewer.exit_crew.is_empty()
			and viewer.remaining == Shift.BREAKOUT_COUNTDOWN and viewer.tray_item == saved_burger and viewer.health[GUEST] == 2
			and viewer.weapon_for(HOST) == Weapons.Kind.MACHETE and viewer.cash == cash_before_purchase,
			"retry restored the starting health and tray while keeping equipment and the till"):
		return false
	room.mode = room.Mode.HOST
	players[HOST].position = tray_point
	players[GUEST].position = tray_point
	var wait_hint := "Press E to share once combat starts."
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN - 0.1, players, _respawn)
	_replay_snapshot()
	var host_countdown := kitchen.briefing(HOST, tray_point)
	var guest_countdown := viewer.briefing(GUEST, tray_point)
	if not _expect("BREAKOUT IN 1s" in guest_countdown and "Health 2/3" in guest_countdown
			and "Health 3/3" in host_countdown
			and wait_hint in host_countdown and wait_hint in guest_countdown
			and wait_hint not in viewer.briefing(GUEST, Shift.EXIT_POINT)
			and "E  Share Brine King" not in guest_countdown,
			"the countdown showed personal health and told both cooks at the tray when they could share"):
		return false
	room.request_action(Shift.Action.USE)
	kitchen.tick(0.11, players, _respawn)
	if not _expect(kitchen.enemy != null and kitchen.enemy.kind == Shift.BREAKOUT_MUTANTS[0]
			and kitchen.remaining == Shift.BREAKOUT_TIME, "the retry restarted from the first mutant and full clock"):
		return false
	room.network_tick = 0
	room._physics_process(0.0)
	_replay_snapshot()
	var guest_combat := viewer.briefing(GUEST, tray_point)
	if not _expect(viewer.tray_item == saved_burger and viewer.health[GUEST] == 2
			and "E  Share Brine King" in guest_combat and wait_hint not in guest_combat
			and shared_meal_hint not in guest_combat,
			"a countdown press kept the meal and health intact and combat offered a fresh share"):
		return false
	room.request_action(Shift.Action.USE)
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	if not _expect(kitchen.tray_item == Vector2i.ZERO and kitchen.health[GUEST] == Shift.MAX_HEALTH,
			"the restored meal could be used in the retry"):
		return false
	kitchen.tick(Shift.BREAKOUT_TIME, players, _respawn)
	_replay_snapshot()
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT_LOST and "0 / 3 mutants defeated  ·  Knockouts 0" in viewer.message
			and "Brine King restored 1 health across the crew." in viewer.message,
			"the retry recap counted only the current attempt's kills, knockouts, and heal"):
		return false
	_act(HOST, Shift.Action.START)
	return _expect(kitchen.phase == Shift.Phase.OPEN and kitchen.breakout_left == 0
			and kitchen.exit_ready.is_empty() and kitchen.tray_item == Vector2i.ZERO, "a new shift started with no breakout state")


func _retry_keeps_held_meal(room) -> bool:
	_act(HOST, Shift.Action.START)
	_win_shift()
	_use(HOST, Shift.Station.WINDOW)
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, players, _respawn)
	kitchen.tick(Shift.BREAKOUT_TIME, players, _respawn)
	var meal := Vector2i(Shift.Item.CLASSIC_BURGER, Shift.BRINE_KING_RECIPE)
	kitchen._set_held(HOST, meal)
	room.mode = room.Mode.HOST
	room.request_action(Shift.Action.USE)
	room.request_action(Shift.Action.USE)
	room.network_tick = 0
	room._physics_process(0.0)
	_replay_snapshot()
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT_COUNTDOWN and viewer.remaining == Shift.BREAKOUT_COUNTDOWN
			and viewer.tray_item == Vector2i.ZERO and viewer.held_item(HOST) == meal,
			"two queued retry presses restarted once and left the held Brine King with the host"):
		return false
	room.request_action(Shift.Action.USE)
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	_replay_snapshot()
	if not _expect(viewer.tray_item == meal and viewer.held_item(HOST) == Vector2i.ZERO,
			"a fresh window press during the countdown loaded the meal"):
		return false
	kitchen.reset()
	return true


func _refund_departing_tool(room) -> bool:
	_act(HOST, Shift.Action.START)
	_win_shift()
	var bat := Weapons.Kind.SPIKED_BAT
	var choice := Weapons.STOCK.find(bat)
	var price: int = Weapons.CATALOG[bat].price
	kitchen.cash = price
	_use(GUEST, Shift.Station.RACK, choice)
	_use(HOST, Shift.Station.RACK, choice)
	if not _expect(kitchen.weapon_for(GUEST) == bat and kitchen.cash == 0
			and kitchen.weapon_for(HOST) == Weapons.Kind.SPATULA,
			"the guest bought the only bat the till could cover"):
		return false
	var meal := Vector2i(Shift.Item.CLASSIC_BURGER, Shift.BRINE_KING_RECIPE)
	kitchen._set_held(GUEST, meal)
	room.mode = room.Mode.HOST
	room.request_action(Shift.Action.USE, Vector3.ZERO, choice)
	room._peer_left(GUEST)
	room._peer_left(GUEST)
	room._physics_process(0.0)
	_replay_snapshot()
	var rack_hint := viewer.briefing(HOST, players[HOST].position, choice)
	if not _expect(viewer.phase == Shift.Phase.WON and viewer.cash == price
			and not viewer.arms.has(GUEST) and viewer.tray_item == meal
			and viewer.weapon_for(HOST) == Weapons.Kind.SPATULA
			and "returned $%d" % price in rack_hint
			and "departing cook's Brine King is ready" in rack_hint
			and "E equip Spiked Bat" in rack_hint,
			"a press before the refund left the recovered cash, tool offer, and meal available"):
		return false
	room.request_action(Shift.Action.USE, Vector3.ZERO, choice)
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	_replay_snapshot()
	if not _expect(viewer.weapon_for(HOST) == bat and viewer.cash == 0
			and "can't cover" not in viewer.briefing(HOST, players[HOST].position, choice),
			"spending the refund at the rack cleared the earlier denial"):
		return false
	_use(HOST, Shift.Station.WINDOW)
	_replay_snapshot()
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT_COUNTDOWN
			and viewer.weapon_for(HOST) == bat and viewer.breakout_start_tray == meal,
			"the remaining cook started the breakout with the re-equipped bat and recovered meal"):
		return false
	room._spawn(GUEST, Vector3(0, 0.02, 3))
	kitchen.reset()
	return true


func _recover_breakout_meal(room) -> bool:
	_win_shift()
	_use(GUEST, Shift.Station.RACK, Weapons.STOCK.find(Weapons.Kind.SPIKED_BAT))
	if not _expect(kitchen.weapon_for(GUEST) == Weapons.Kind.SPIKED_BAT,
			"the guest carried a paid weapon into the breakout"):
		return false
	var cash_before_departure := kitchen.cash
	var topped := Vector2i(Shift.Item.CLASSIC_BURGER, Shift.BRINE_KING_RECIPE | Ingredients.flag(Ingredients.Kind.LETTUCE))
	kitchen.hands[GUEST] = topped.x
	kitchen.toppings[GUEST] = topped.y
	_act(GUEST, Shift.Action.NEXT_SLOT)
	kitchen.health[HOST] = 1
	_use(HOST, Shift.Station.WINDOW)
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, players, _respawn)
	_begin_bite(GUEST)
	if not _expect(kitchen.bite_target == GUEST, "the mutant targeted the guest before departure"):
		return false
	var last_guest_position: Vector3 = players[GUEST].position
	var time_before_departure := kitchen.remaining
	room.mode = room.Mode.HOST
	room._peer_left(GUEST)
	room._peer_left(GUEST)
	_replay_snapshot()
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT and viewer.remaining == time_before_departure
			and viewer.cash == cash_before_departure and not viewer.arms.has(GUEST)
			and not viewer.hands.has(GUEST) and viewer.tray_item == topped and viewer.breakout_start_tray == topped
			and "departing cook's Brine King" in viewer.message and kitchen.recovered_burgers.is_empty(),
			"a combat departure saved one stowed Brine King and kept the till and clock unchanged"):
		return false
	if not _expect(viewer.bite_target == 0 and viewer.bite_windup == 0.0,
			"the departure snapshot cleared the disconnected cook's pending bite"):
		return false
	players[HOST].position = last_guest_position
	kitchen.tick(1.0 / 60.0, players, _respawn)
	_replay_snapshot()
	if not _expect(viewer.bite_target == HOST and viewer.bite_windup == Shift.BREAKOUT_BITE_WINDUP
			and viewer.health[HOST] == 1 and "Bite incoming!" in viewer.briefing(HOST, players[HOST].position),
			"the mutant gave the remaining cook a full warning before a new bite"):
		return false
	_use(HOST, Shift.Station.HANDOFF)
	room._spawn(GUEST, Vector3(0, 0.02, 3))
	kitchen.hands[GUEST] = topped.x
	kitchen.toppings[GUEST] = Shift.BRINE_KING_RECIPE
	room._peer_left(GUEST)
	if not _expect(kitchen.health[HOST] == Shift.MAX_HEALTH and kitchen.tray_item == Vector2i.ZERO
			and kitchen.breakout_start_tray == topped,
			"the saved meal healed the host and a later departure could not replace it"):
		return false
	kitchen.tick(Shift.BREAKOUT_TIME, players, _respawn)
	_use(HOST, Shift.Station.WINDOW)
	_replay_snapshot()
	room.mode = room.Mode.MENU
	room._spawn(GUEST, Vector3(0, 0.02, 3))
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT_COUNTDOWN and viewer.tray_item == topped
			and viewer.health[HOST] == 1, "retry restored the exact rescued meal and starting health"):
		return false
	kitchen.reset()
	return true


func _win_shift() -> void:
	kitchen.cash = kitchen.target_cash
	kitchen.tick(0.0, players, _respawn)


func _interrupt_teammates_bite() -> bool:
	_act(HOST, Shift.Action.START)
	_win_shift()
	_use(GUEST, Shift.Station.RACK, Weapons.STOCK.find(Weapons.Kind.FLAMETHROWER))
	_use(HOST, Shift.Station.WINDOW)
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, players, _respawn)
	_begin_bite(HOST)
	var initial_health := kitchen.enemy_health
	var time_before_rescue := kitchen.remaining
	_act(HOST, Shift.Action.SWING, Vector3.FORWARD)
	_replay_snapshot()
	var rescue_point := kitchen.enemy.position + Vector3(0, 0.02, 3.0)
	var beyond_reach := kitchen.enemy.position + Vector3(0, 0.02, 4.3)
	var behind_wall := Vector3(-2.7, 0.02, 6.4)
	var step_closer := "Move closer to reach it."
	var clear_path := "Get a clear path to the mutant."
	if not _expect(viewer.bite_target == HOST and viewer.enemy_health == initial_health - 1
			and viewer.remaining == time_before_rescue
			and viewer.weapon_for(GUEST) == Weapons.Kind.FLAMETHROWER
			and "interrupt its bite and earn +2s" in viewer.briefing(GUEST, rescue_point)
			and step_closer not in viewer.briefing(GUEST, rescue_point)
			and step_closer in viewer.briefing(GUEST, beyond_reach)
			and step_closer not in viewer.briefing(HOST, players[HOST].position),
			"only the out-of-range rescuer was told to move closer while the targeted cook still had to dodge"):
		return false
	var blocked_hint := viewer.briefing(GUEST, behind_wall)
	if not _expect(clear_path in blocked_hint and step_closer not in blocked_hint
			and clear_path not in viewer.briefing(GUEST, beyond_reach)
			and clear_path not in viewer.briefing(GUEST, rescue_point),
			"the guest view distinguished a wall within reach from a clear approach and an out-of-range position"):
		return false
	players[GUEST].position = behind_wall
	_act(GUEST, Shift.Action.SWING, (kitchen.enemy.position - behind_wall).normalized())
	if not _expect(kitchen.bite_target == HOST and kitchen.enemy_health == initial_health - 1,
			"the wall blocked the rescue and the bite windup stayed on the targeted cook"):
		return false
	players[GUEST].position = rescue_point
	_replay_snapshot()
	var recovering := "Your tool is recovering."
	if not _expect(recovering in viewer.briefing(GUEST, rescue_point)
			and recovering not in viewer.briefing(HOST, players[HOST].position),
			"the guest saw the missed swing's cooldown while the targeted cook still saw the dodge cue"):
		return false
	var recovery_deadline := Time.get_ticks_msec() + int(Weapons.CATALOG[Weapons.Kind.FLAMETHROWER].cooldown)
	while Time.get_ticks_msec() < recovery_deadline:
		await physics_frame
	if not _expect(recovering not in viewer.briefing(GUEST, rescue_point) and viewer.bite_target == HOST,
			"the cooldown cue cleared locally before another snapshot"):
		return false
	_act(GUEST, Shift.Action.SWING, Vector3.FORWARD)
	_replay_snapshot()
	var saved := "A teammate stopped the bite aimed at you."
	var saved_teammate := "You stopped a bite on a teammate."
	var host_hint := viewer.briefing(HOST, players[HOST].position)
	var guest_hint := viewer.briefing(GUEST, players[GUEST].position)
	var health_hint := "%s %d/%d HP" % [Shift.Mutant.NAMES[viewer.enemy.kind], initial_health - 2, initial_health]
	if not _expect(viewer.enemy != null and viewer.enemy_health == initial_health - 2
			and viewer.bite_target == 0 and viewer.bite_windup == 0.0
			and "Bite interrupted!" in viewer.message and not viewer.enemy.bite_warning.visible
			and saved in host_hint and saved not in guest_hint
			and saved_teammate in guest_hint and saved_teammate not in host_hint
			and health_hint in host_hint and health_hint in guest_hint
			and "+2s for the crew" in host_hint and "+2s for the crew" in guest_hint
			and is_equal_approx(viewer.remaining, time_before_rescue + 2.0),
			"the flamethrower rescued a teammate from three metres and added two seconds"):
		return false
	var interrupted_at := kitchen.enemy.position
	players[HOST].position = interrupted_at + Vector3(0, 0.02, 1.65)
	kitchen.tick(0.2, players, _respawn)
	_replay_snapshot()
	if not _expect(kitchen.enemy.position.is_equal_approx(interrupted_at)
			and viewer.enemy.snapshot_position.is_equal_approx(interrupted_at),
			"the rescued cook could back away while the mutant staggered in place"):
		return false
	kitchen.tick(0.4, players, _respawn)
	_replay_snapshot()
	if not _expect(kitchen.health[HOST] == Shift.MAX_HEALTH and kitchen.bite_target == 0
			and viewer.enemy.snapshot_position.distance_to(interrupted_at) > 0.0,
			"the interrupted bite dealt no damage and pursuit resumed after the stagger"):
		return false
	kitchen.tick(Shift.COOK_FEEDBACK_TIME, players, _respawn)
	_replay_snapshot()
	if not _expect(saved not in viewer.briefing(HOST, players[HOST].position)
			and saved_teammate not in viewer.briefing(GUEST, players[GUEST].position),
			"the rescue confirmations expired after the feedback window"):
		return false
	_begin_bite(HOST)
	_replay_snapshot()
	if not _expect(viewer.bite_target == HOST
			and "Hit the mutant to interrupt its bite." in viewer.briefing(GUEST, players[GUEST].position)
			and "earn +2s" not in viewer.briefing(GUEST, players[GUEST].position),
			"the same mutant still offered a rescue but no longer offered the bonus"):
		return false
	kitchen.enemy_health = 1
	kitchen.swings.erase(GUEST)
	players[GUEST].position = kitchen.enemy.position + Vector3(0, 0.02, 1.35)
	time_before_rescue = kitchen.remaining
	_act(GUEST, Shift.Action.SWING, Vector3.FORWARD)
	kitchen.tick(1.6, players, _respawn)
	_replay_snapshot()
	if not _expect(viewer.enemy != null and viewer.enemy.kind == Shift.BREAKOUT_MUTANTS[1]
			and saved in viewer.briefing(HOST, players[HOST].position)
			and saved_teammate in viewer.briefing(GUEST, players[GUEST].position)
			and "+2s for the crew" not in viewer.briefing(GUEST, players[GUEST].position)
			and is_equal_approx(viewer.remaining, time_before_rescue - 1.6),
			"a second rescue against the same mutant kept both confirmations through the next spawn without adding time"):
		return false
	_begin_bite(HOST)
	_replay_snapshot()
	if not _expect("interrupt its bite and earn +2s" in viewer.briefing(GUEST, players[GUEST].position),
			"the next mutant's windup offered a fresh bonus"):
		return false
	kitchen.swings.erase(GUEST)
	players[GUEST].position = kitchen.enemy.position + Vector3(0, 0.02, 1.35)
	time_before_rescue = kitchen.remaining
	_act(GUEST, Shift.Action.SWING, Vector3.FORWARD)
	_replay_snapshot()
	if not _expect(viewer.bite_target == 0 and is_equal_approx(viewer.remaining, time_before_rescue + 2.0),
			"the next mutant offered its own rescue bonus"):
		return false
	kitchen.breakout_left = 1
	kitchen._spawn_breakout_mutant()
	_begin_bite(HOST)
	kitchen.remaining = 1.0
	kitchen.enemy_health = 1
	kitchen.swings.erase(GUEST)
	players[GUEST].position = kitchen.enemy.position + Vector3(0, 0.02, 1.35)
	_act(GUEST, Shift.Action.SWING, Vector3.FORWARD)
	_replay_snapshot()
	if not _expect(viewer.breakout_left == 0 and viewer.remaining == Shift.BREAKOUT_MIN_RALLY_TIME + 2.0,
			"the final mutant's first rescue added time on top of the minimum rally clock"):
		return false
	kitchen.tick(Shift.BREAKOUT_TIME, players, _respawn)
	_replay_snapshot()
	var recap := "Teammate rescues added 6s."
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT_LOST
			and "Mutants cleared in " in viewer.message
			and recap in kitchen.briefing(HOST, players[HOST].position)
			and recap in viewer.briefing(GUEST, players[GUEST].position),
			"both cooks saw the three clock bonuses without counting the repeat rescue"):
		return false
	_use(HOST, Shift.Station.WINDOW)
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, players, _respawn)
	kitchen.tick(Shift.BREAKOUT_TIME, players, _respawn)
	_replay_snapshot()
	var passed := _expect(viewer.phase == Shift.Phase.BREAKOUT_LOST and "Teammate rescues added" not in viewer.message
			and "Mutants cleared in " not in viewer.message,
			"a retry with no rescue bonus omitted the previous attempt's total")
	kitchen.reset()
	return passed


func _counter_missed_bite() -> bool:
	_act(HOST, Shift.Action.START)
	_win_shift()
	_use(HOST, Shift.Station.WINDOW)
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, players, _respawn)
	kitchen.breakout_left = 1
	kitchen._spawn_breakout_mutant()
	players[GUEST].position = Shift.EXIT_POINT
	_begin_bite(HOST)
	var strike_point := kitchen.enemy.position + Vector3(0, 0.02, 1.25)
	players[HOST].position = strike_point
	kitchen.tick(Shift.BREAKOUT_BITE_WINDUP, players, _respawn)
	players[GUEST].position = strike_point
	_replay_snapshot()
	kitchen.update_visuals(0.0, false)
	var open_hint := "Counter open! First hit deals +1 damage."
	if not _expect(kitchen.enemy.bite_warning != null and viewer.enemy.bite_warning != null
			and kitchen.enemy.bite_warning.visible and viewer.enemy.bite_warning.visible
			and kitchen.enemy.bite_warning.text == "COUNTER" and viewer.enemy.bite_warning.text == "COUNTER"
			and open_hint in kitchen.briefing(HOST, strike_point) and open_hint in viewer.briefing(GUEST, strike_point),
			"the open counter appeared above the mutant and explained the bonus to both cooks"):
		return false
	var missed_at := kitchen.enemy.position
	viewer.update_visuals(0.34, true)
	kitchen.tick(0.34, players, _respawn)
	if not _expect(viewer.enemy.bite_warning.visible and is_zero_approx(viewer.enemy.bite_pose)
			and kitchen.enemy.position.is_equal_approx(missed_at),
			"the counter stayed open and the mutant held still after the bite animation finished"):
		return false
	var initial_health := kitchen.enemy_health
	_act(GUEST, Shift.Action.SWING, Vector3.FORWARD)
	_replay_snapshot()
	var counter_note := "Counter hit! +1 damage."
	if not _expect(viewer.enemy_health == initial_health - 2
			and not viewer.enemy.bite_warning.visible
			and open_hint not in kitchen.briefing(HOST, strike_point) and open_hint not in viewer.briefing(GUEST, strike_point)
			and counter_note in viewer.briefing(GUEST, strike_point),
			"the first hit added one damage and cleared the counter cue immediately"):
		return false
	_act(HOST, Shift.Action.SWING, Vector3.FORWARD)
	_replay_snapshot()
	if not _expect(viewer.enemy_health == initial_health - 3
			and counter_note not in viewer.briefing(HOST, strike_point),
			"another cook's hit in the same opening used normal damage"):
		return false
	kitchen.tick(2.0, players, _respawn)
	_begin_bite(HOST)
	strike_point = kitchen.enemy.position + Vector3(0, 0.02, 1.25)
	players[HOST].position = strike_point
	kitchen.tick(Shift.BREAKOUT_BITE_WINDUP, players, _respawn)
	_replay_snapshot()
	viewer.update_visuals(0.46, true)
	if not _expect(not viewer.enemy.bite_warning.visible
			and open_hint not in viewer.briefing(GUEST, strike_point) and open_hint in kitchen.briefing(HOST, strike_point),
			"the guest marker and prompt expired locally without a new snapshot"):
		return false
	kitchen.tick(0.46, players, _respawn)
	kitchen.swings.erase(HOST)
	_act(HOST, Shift.Action.SWING, Vector3.FORWARD)
	_replay_snapshot()
	if not _expect(viewer.enemy_health == initial_health - 4
			and counter_note not in viewer.briefing(HOST, strike_point),
			"letting the next missed-bite opening expire left the late swing at normal damage"):
		return false
	kitchen.tick(Shift.BREAKOUT_TIME, players, _respawn)
	_replay_snapshot()
	if not _expect(viewer.phase == Shift.Phase.BREAKOUT_LOST
			and "Counter hits 1" in kitchen.briefing(HOST, strike_point)
			and "Counter hits 1" in viewer.briefing(GUEST, strike_point),
			"both cooks saw only the claimed counter in the attempt recap"):
		return false
	_use(HOST, Shift.Station.WINDOW)
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, players, _respawn)
	kitchen.tick(Shift.BREAKOUT_TIME, players, _respawn)
	_replay_snapshot()
	var passed := _expect(viewer.phase == Shift.Phase.BREAKOUT_LOST and "Counter hits 0" in viewer.message,
			"the next attempt counted its own counter hits")
	kitchen.reset()
	return passed


func _chase_visible_cook() -> bool:
	_act(HOST, Shift.Action.START)
	_win_shift()
	_use(HOST, Shift.Station.WINDOW)
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, players, _respawn)
	# Put the closer cook behind the wall beside Cold Storage's doorway.
	var dining := Vector3(1.8, 0, 5.4)
	kitchen.enemy.position = dining
	players[HOST].position = Vector3(1.8, 0.02, 6.55)
	players[GUEST].position = Vector3(1.8, 0.02, 3.7)
	if not _expect(not kitchen._clear_path(dining, players[HOST].position)
			and kitchen._clear_path(dining, players[GUEST].position),
			"the Cold Storage wall hid the closer cook from the mutant"):
		return false
	kitchen.tick(1.0 / 60.0, players, _respawn)
	_replay_snapshot()
	if not _expect(viewer.enemy.snapshot_position.z < dining.z,
			"the mutant chased the visible cook in Dining before circling toward Cold Storage"):
		return false
	kitchen.enemy.position = dining
	players[GUEST].position = Vector3(1.8, 0.02, 8.1)
	kitchen.tick(1.0 / 60.0, players, _respawn)
	_replay_snapshot()
	var passed := _expect(viewer.enemy.snapshot_position.x < dining.x,
			"without a visible cook the mutant headed for the Cold Storage doorway")
	kitchen.reset()
	return passed


func _keep_pursuit_through_near_tie() -> bool:
	_act(HOST, Shift.Action.START)
	_win_shift()
	_use(HOST, Shift.Station.WINDOW)
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, players, _respawn)
	var start := Vector3(0, 0, 3.8)
	var chase_hint := "McSkitter is after you."
	kitchen.enemy.position = start
	players[HOST].position = start + Vector3(-1.5, 0.02, 0)
	players[GUEST].position = start + Vector3(1.8, 0.02, 0)
	kitchen.tick(1.0 / 60.0, players, _respawn)
	_replay_snapshot()
	if not _expect(viewer.enemy.snapshot_position.x < start.x
			and chase_hint in viewer.briefing(HOST, players[HOST].position)
			and chase_hint not in viewer.briefing(GUEST, players[GUEST].position),
			"the nearer cook alone saw that the mutant was after them"):
		return false
	kitchen.enemy.position = start
	players[GUEST].position.x = 1.25
	kitchen.tick(1.0 / 60.0, players, _respawn)
	_replay_snapshot()
	if not _expect(viewer.enemy.snapshot_position.x < start.x
			and chase_hint in viewer.briefing(HOST, players[HOST].position),
			"a slightly closer teammate did not make the mutant reverse its chase"):
		return false
	kitchen.enemy.position = start
	players[GUEST].position.x = 1.0
	kitchen.tick(1.0 / 60.0, players, _respawn)
	_replay_snapshot()
	if not _expect(viewer.enemy.snapshot_position.x > start.x
			and chase_hint not in viewer.briefing(HOST, players[HOST].position)
			and chase_hint in viewer.briefing(GUEST, players[GUEST].position),
			"the chase notice moved to the teammate who drew the mutant away"):
		return false
	players[HOST].position = Vector3(4.65, 0.02, 12.3)
	players[GUEST].position = Vector3(5.2, 0.02, 12.3)
	kitchen.tick(1.0 / 60.0, players, _respawn)
	_replay_snapshot()
	var passed := _expect(chase_hint not in viewer.briefing(GUEST, players[GUEST].position),
			"the old chase notice cleared when neither cook could be pursued")
	kitchen.reset()
	return passed


func _chase_around_counter(side: float, same_end := false) -> bool:
	_act(HOST, Shift.Action.START)
	_win_shift()
	_use(HOST, Shift.Station.WINDOW)
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, players, _respawn)
	var dining := Vector3((4.0 if same_end else -0.2) * side, 0, 0.5)
	kitchen.enemy.position = dining
	players[HOST].position = Vector3((4.0 if same_end else 3.0) * side, 0.02, -2.8)
	players[GUEST].position = Vector3(4.65, 0.02, 12.3)
	if not _expect(kitchen._clear_path(dining, players[HOST].position) == same_end,
			"the counter blocked the crossing route and left an open lane at its end"):
		return false
	kitchen.tick(1.0 / 60.0, players, _respawn)
	_replay_snapshot()
	var first_step: Vector3 = viewer.enemy.snapshot_position - dining
	# The direct route only moves toward the kitchen.
	var correct_route := is_zero_approx(first_step.x) and first_step.z < 0.0 if same_end else first_step.x * side > 0.0
	if not _expect(correct_route, "the mutant took the shorter route to the cook on the kitchen side"):
		return false
	for step in range(220):
		kitchen.tick(1.0 / 60.0, players, _respawn)
		if kitchen.bite_target != 0:
			break
	_replay_snapshot()
	var passed := _expect(viewer.enemy.snapshot_position.z < -1.95 and viewer.bite_target == HOST,
			"the mutant rounded the counter and reached bite range on the kitchen side")
	kitchen.reset()
	return passed


func _load_meal_at_breakout_tray(room, combat_started: bool, occupied := true) -> bool:
	_act(HOST, Shift.Action.START)
	_win_shift()
	var spare := Vector2i(Shift.Item.MYSTERY_BURGER, Ingredients.flag(Ingredients.Kind.PICKLES)) if occupied else Vector2i.ZERO
	var meal := Vector2i(Shift.Item.CLASSIC_BURGER, Shift.BRINE_KING_RECIPE | Ingredients.flag(Ingredients.Kind.LETTUCE))
	var guest_meal := Vector2i(meal.x, Shift.BRINE_KING_RECIPE)
	var stowed_hint := "Tab to select your stowed Brine King, then E at the Pass Tray to swap."
	var tray_point := Shift.STATIONS[Shift.Station.HANDOFF] + Vector3(0, 0.02, 0.91)
	if occupied:
		kitchen._set_held(HOST, spare)
		_use(HOST, Shift.Station.HANDOFF)
		kitchen._set_held(HOST, meal)
		_act(HOST, Shift.Action.NEXT_SLOT)
		if not _expect(stowed_hint in kitchen.briefing(HOST, tray_point)
				and stowed_hint not in kitchen.briefing(GUEST, tray_point),
				"gear-up told only the stowed meal carrier how to swap at the occupied tray"):
			return false
	kitchen._set_held(GUEST, guest_meal)
	kitchen.health[GUEST] = 2
	_use(HOST, Shift.Station.WINDOW)
	if combat_started:
		kitchen.tick(Shift.BREAKOUT_COUNTDOWN, players, _respawn)
	if occupied:
		if not _expect(stowed_hint in kitchen.briefing(HOST, tray_point)
				and stowed_hint not in kitchen.briefing(GUEST, tray_point),
				"the occupied tray told the carrier how to select and swap in their stowed meal"):
			return false
		for step in range(Shift.SLOT_COUNT - 1):
			_act(HOST, Shift.Action.NEXT_SLOT)
	else:
		kitchen._set_held(HOST, meal)
	var phase_before := kitchen.phase
	var time_before := kitchen.remaining
	players[HOST].position = tray_point
	players[GUEST].position = tray_point
	_replay_snapshot()
	var tray_prompt := "E swap for Mystery Burger" if occupied else "E  Load Brine King onto the Pass Tray"
	if not _expect(viewer.tray_item == spare and tray_prompt in viewer.briefing(GUEST, tray_point)
			and tray_prompt in viewer.briefing(HOST, tray_point) and stowed_hint not in kitchen.briefing(HOST, tray_point),
			"the breakout offered to load the first Brine King directly at the tray"):
		return false
	room.mode = room.Mode.HOST
	if combat_started and occupied:
		kitchen.pockets[HOST][1] = meal
		var original_revision := kitchen.tray_revision
		room.request_action(Shift.Action.NEXT_SLOT)
		room.request_action(Shift.Action.USE)
		room.network_tick = 0
		room._physics_process(0.0)
		_replay_snapshot()
		if not _expect(viewer.tray_item == spare and viewer.tray_revision == original_revision
				and viewer.held_item(HOST) == meal and kitchen.pockets[HOST][0] == meal
				and "Selected item changed" in viewer.briefing(HOST, tray_point),
				"switching between identical meals during combat kept the ordinary tray burger in place"):
			return false
	room.request_action(Shift.Action.USE)
	room._queue_action(GUEST, Shift.Action.USE_TRAY, Vector3.ZERO, viewer.tray_revision, guest_meal, 0)
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	_replay_snapshot()
	if not _expect(viewer.phase == phase_before and viewer.remaining == time_before and viewer.tray_item == meal
			and viewer.held_item(HOST) == spare and viewer.held_item(GUEST) == guest_meal
			and viewer.health[GUEST] == 2 and viewer.breakout_start_tray == meal,
			"competing tray requests reserved one meal and kept both cooks' inventory and health consistent"):
		return false
	var kept_hint := "The Pass Tray already has a Brine King. Yours is still in your hands."
	if not _expect(kept_hint in viewer.briefing(GUEST, tray_point)
			and kept_hint not in viewer.briefing(HOST, tray_point),
			"only the cook whose meal stayed in hand saw why the handoff did not go through"):
		return false
	if not combat_started:
		kitchen.tick(Shift.BREAKOUT_COUNTDOWN, players, _respawn)
	room.mode = room.Mode.HOST
	room.request_action(Shift.Action.USE)
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	if not _expect(kitchen.health[GUEST] == Shift.MAX_HEALTH and kitchen.tray_item == Vector2i.ZERO,
			"a fresh combat press shared the meal reserved at the tray"):
		return false
	kitchen.act(GUEST, Shift.Action.USE_TRAY, Vector3.ZERO, players, kitchen.tray_revision, guest_meal, 0)
	_replay_snapshot()
	if not _expect(viewer.tray_item == Vector2i.ZERO and viewer.held_item(GUEST) == guest_meal
			and "Load Brine King onto the Pass Tray" not in viewer.briefing(GUEST, tray_point),
			"an empty tray stayed spent after the first meal was shared"):
		return false
	kitchen.tick(Shift.BREAKOUT_TIME, players, _respawn)
	_use(HOST, Shift.Station.WINDOW)
	_replay_snapshot()
	var passed := _expect(viewer.phase == Shift.Phase.BREAKOUT_COUNTDOWN and viewer.tray_item == meal
			and viewer.held_item(HOST) == spare,
			"a retry restored the reserved meal while the ordinary burger stayed with the cook")
	kitchen.reset()
	return passed


func _large_rally(room) -> bool:
	for id in range(3, 9):
		room._spawn(id, Vector3(0, 0.02, 4.0))
	kitchen.phase = Shift.Phase.BREAKOUT
	kitchen.remaining = 30.0
	kitchen.breakout_left = 1
	kitchen._spawn_breakout_mutant()
	kitchen.enemy_health = 1
	players[HOST].position = kitchen.enemy.position + Vector3(0, 0.02, 1.35)
	_act(HOST, Shift.Action.SWING, Vector3.FORWARD)
	if not _expect(kitchen.breakout_left == 0 and kitchen.remaining == 30.0,
			"finishing the fight early kept the crew's longer rally time"):
		return false
	players[HOST].position = Shift.EXIT_POINT + Vector3(Shift.EXIT_RADIUS - 0.1, 0.85, 0)
	players[GUEST].position = Vector3(4.65, 0.02, 5.5)
	kitchen.tick(0.0, players, _respawn)
	_replay_snapshot()
	var roster: PackedStringArray = room._rally_waiting().split("\n", false)
	if not _expect(viewer.exit_ready.size() == 1 and "1 / 8 crew" in viewer.briefing(HOST, players[HOST].position)
			and roster.size() == 5 and ", ".join(roster.slice(1)).split(", ").size() == 7
			and " in Dining" in roster[1],
			"a jumping cook above the ring counted and the other seven appeared on the waiting list"):
		return false
	players[HOST].position.x += 0.2
	kitchen.tick(0.0, players, _respawn)
	_replay_snapshot()
	if not _expect(viewer.exit_ready.is_empty(), "the same jump just outside the floor ring did not count"):
		return false
	players[HOST].position = Shift.EXIT_POINT
	room._remove_player(GUEST)
	kitchen.tick(0.0, players, _respawn)
	_replay_snapshot()
	if not _expect(viewer.exit_crew.size() == 7 and not viewer.exit_crew.has(GUEST)
			and "1 / 7 crew" in viewer.briefing(HOST, players[HOST].position)
			and "1 / 7 IN RING" in viewer.exit_sign.text, "departure reduced the required headcount on the HUD and exit sign"):
		return false
	kitchen.tick(24.9, players, _respawn)
	_replay_snapshot()
	if not _expect("LEFT" not in viewer.exit_sign.text, "the exit sign kept its normal count above five seconds"):
		return false
	kitchen.tick(0.2, players, _respawn)
	_replay_snapshot()
	kitchen.update_visuals(0.0, false)
	if not _expect("1 / 7 IN RING" in viewer.exit_sign.text and "5s LEFT" in viewer.exit_sign.text
			and viewer.exit_sign.text == kitchen.exit_sign.text,
			"both views showed the five-second warning alongside the crew count"):
		return false
	kitchen.tick(4.0, players, _respawn)
	_replay_snapshot()
	if not _expect("1s LEFT" in viewer.exit_sign.text, "the warning followed the clock down to the final second"):
		return false
	kitchen.tick(Shift.BREAKOUT_TIME, players, _respawn)
	_replay_snapshot()
	return _expect(viewer.phase == Shift.Phase.BREAKOUT_LOST and "Time ran out during the rally" in viewer.message
			and "Stockroom rally 1 / 7 crew" in viewer.message and "Brine King restored" not in viewer.message,
			"the rally timeout kept the updated headcount and showed no heal for a run without one")


func _bait_bites(id: int, count: int) -> void:
	for bite in range(count):
		_begin_bite(id)
		kitchen.tick(Shift.BREAKOUT_BITE_WINDUP, players, _respawn)


func _begin_bite(id: int) -> void:
	players[id].position = kitchen.enemy.position + Vector3(0, 0.02, 0.65)
	kitchen.tick(BITE_READY_STEP, players, _respawn)


func _respawn(id: int) -> void:
	players[id].position = Vector3(0, 0.02, 2)


func _use(id: int, station: int, choice := 0) -> void:
	var offset := Vector3(0, 0.02, 0.91)
	if station in [Shift.Station.RACK, Shift.Station.STOCK, Shift.Station.PANTRY]:
		offset = Vector3(0.74, 0.02, 0)
	elif station == Shift.Station.PICKLES:
		offset = Vector3(-0.88, 0.02, 0)
	players[id].position = Shift.STATIONS[station] + offset
	if station == Shift.Station.HANDOFF:
		var action := Shift.Action.SHARE_BREAKOUT_MEAL if kitchen.phase == Shift.Phase.BREAKOUT else Shift.Action.USE_TRAY
		kitchen.act(id, action, Vector3.ZERO, players, kitchen.tray_revision, kitchen.held_item(id), kitchen.active_slots[id])
	elif station == Shift.Station.WINDOW and kitchen.phase == Shift.Phase.BREAKOUT_LOST:
		_act(id, Shift.Action.RETRY_BREAKOUT)
	else:
		kitchen.act(id, Shift.Action.USE, Vector3.ZERO, players, choice)


func _act(id: int, action: int, aim := Vector3.ZERO) -> void:
	kitchen.act(id, action, aim, players)


func _replay_snapshot() -> void:
	viewer.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	viewer.update_visuals(0.0, true)


func _expect(ok: bool, description: String) -> bool:
	if not ok:
		printerr("FAIL: " + description)
	return ok
