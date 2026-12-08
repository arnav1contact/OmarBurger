extends SceneTree

const Room = preload("res://game/main.tscn")
const Profiles = preload("res://game/crew_profiles.gd")
const Shift = preload("res://game/shift.gd")
const Ingredients = preload("res://game/ingredients.gd")
const Mutant = preload("res://game/mutant.gd")
const Pest = preload("res://game/pest.gd")
const Scavenge = preload("res://game/scavenge.gd")
const HEART := Ingredients.Kind.BRINE_HEART
const HOST := 1
const GUEST := 2

var kitchen: Shift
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
	var client_view := Shift.new()
	root.add_child(client_view)
	await physics_frame
	await physics_frame
	var passed := _play_recipe(client_view)
	if passed:
		passed = _keep_patty_purchase_at_selected_crate(room, client_view)
	if passed:
		passed = _keep_grill_press_on_selected_slot(room, client_view)
	if passed:
		passed = _collect_ready_patty_before_burnt(room, client_view)
	if passed:
		passed = _keep_buns_on_selected_patty(room, client_view)
	if passed:
		passed = _keep_risky_topping_on_selected_burger(room, client_view, Shift.Station.CHEESE)
	if passed:
		passed = _keep_risky_topping_on_selected_burger(room, client_view, Shift.Station.VODKA)
	if passed:
		passed = _browse_stocked_pantry(room, client_view)
	if passed:
		passed = _finish_brine_king_during_gear_up(room, client_view)
	if passed:
		passed = _prep_pickles_while_guest_collects_heart(room, client_view)
	if passed:
		passed = _contest_pickups_at_window(room, client_view)
	if passed:
		passed = _keep_order_presses_in_the_shift(room, client_view)
	if passed:
		passed = _keep_a_closing_order_when_pickleback_appears(room, client_view)
	if passed:
		passed = _keep_burger_when_the_offer_changes(room, client_view)
	if passed:
		passed = _keep_same_price_burgers_separate(room, client_view, true)
	if passed:
		passed = _keep_same_price_burgers_separate(room, client_view, false)
	if passed:
		passed = _swap_at_tray(room, client_view)
	if passed:
		passed = _recover_burgers(room, client_view)
	if passed:
		passed = _recover_after_knockout(room, client_view)
	if passed:
		passed = _keep_topping_on_selected_burger(room, client_view, Ingredients.flag(Ingredients.Kind.LETTUCE))
	if passed:
		passed = _keep_topping_on_selected_burger(room, client_view, 0)
	if passed:
		passed = _keep_heart_on_selected_burger(room, client_view, true)
	if passed:
		passed = _keep_heart_on_selected_burger(room, client_view, false)
	if passed:
		print("PASS: two offline cooks crafted, swapped, and served burgers and checked recovery after departure and knockout.")
	quit(0 if passed else 1)


func _play_recipe(client_view: Shift) -> bool:
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	var heart_choice := Ingredients.FINDS.find(HEART)
	_cook_classic(HOST)
	_cook_classic(GUEST)
	_use(GUEST, Shift.Station.PANTRY, heart_choice)
	if not _expect(kitchen.pantry[HEART] == 0 and not kitchen.toppings.has(GUEST), "empty pantry refused a heart"):
		return false
	_use(HOST, Shift.Station.PICKLES)
	_use(GUEST, Shift.Station.LETTUCE)
	if not _expect("Summons Pickleback" in kitchen.briefing(HOST, _station_point(Shift.Station.LETTUCE)),
			"finishing the mutation recipe warned the cook"):
		return false
	_use(HOST, Shift.Station.LETTUCE)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(client_view.enemy != null and client_view.enemy.kind == Mutant.Kind.PICKLEBACK
			and kitchen.hands[HOST] == Shift.Item.EMPTY and not kitchen.toppings.has(HOST), "the completed recipe became Pickleback"):
		return false
	var pickles_point := _station_point(Shift.Station.PICKLES)
	var blocked_prompt := client_view.briefing(GUEST, pickles_point)
	if not _expect("Defeat Pickleback before the next Pickleback summon." in blocked_prompt
			and "Summons Pickleback for a Brine Heart" not in blocked_prompt,
			"the guest saw why the topping station could not summon a second mutant"):
		return false
	var cash_before := kitchen.cash
	_use(GUEST, Shift.Station.PICKLES)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var saved_recipe := "Your burger is saved. Press E again when the recipe is ready."
	if not _expect(kitchen.cash == cash_before and kitchen.mutants == 1
			and kitchen.toppings[GUEST] == Ingredients.flag(Ingredients.Kind.LETTUCE)
			and saved_recipe in client_view.briefing(GUEST, pickles_point)
			and saved_recipe not in client_view.briefing(HOST, pickles_point)
			and "Pickleback is loose!" in client_view.message,
			"a blocked press saved the recipe and left the shared mutant warning visible"):
		return false
	var window := _station_point(Shift.Station.WINDOW)
	var spawn_point := kitchen.enemy.position
	kitchen.enemy.position = Vector3(-4.6, 0, 8.2)
	_use(HOST, Shift.Station.WINDOW)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	client_view.update_visuals(0.1, true)
	var pursuit_hint := "Pickleback is in the Break Room. Defeat it for a Brine Heart."
	if not _expect("Pickleback is loose!" not in client_view.message
			and pursuit_hint in kitchen.briefing(HOST, window)
			and pursuit_hint in client_view.briefing(GUEST, window),
			"both cooks saw Pickleback's current room after the summon message was replaced"):
		return false
	kitchen.enemy.position = spawn_point
	var heart_warning := "Closing now forfeits Pickleback's Brine Heart."
	if not _expect(heart_warning not in client_view.briefing(GUEST, window),
			"an order below the target did not warn about forfeiting the heart"):
		return false
	kitchen.cash = kitchen.target_cash - kitchen.order_offer(GUEST)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(heart_warning in kitchen.briefing(GUEST, window)
			and heart_warning in client_view.briefing(GUEST, window),
			"the host and guest both warned that a shift-clearing sale would forfeit the living Pickleback's heart"):
		return false
	kitchen.cash = cash_before

	# Leave an unrelated find on the floor while defeating Pickleback.
	kitchen.scavenging.sample(Pest.NAMES.size())
	_use(HOST, Shift.Station.RACK, 4)
	var drop_at := kitchen.enemy.position
	for id in [HOST, GUEST]:
		players[id].position = drop_at + Vector3(0, 0.02, 1.35)
		kitchen.act(id, Shift.Action.SWING, Vector3.FORWARD, players)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(client_view.enemy == null and client_view.mutation_loot.drop_kind == HEART
			and pursuit_hint not in client_view.briefing(GUEST, window)
			and client_view.mutation_loot.drop_position.is_equal_approx(drop_at)
			and client_view.scavenging.drop_kind == Ingredients.Kind.BASEMENT_EGG
			and "Collect the Brine Heart in the Kitchen" in client_view.briefing(GUEST, pickles_point),
			"the loose heart showed where to go before another summon"):
		return false
	_use(HOST, Shift.Station.WINDOW)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var loose_heart := "Brine Heart still on the floor in the Kitchen."
	var pickup_point := drop_at + Vector3(0, 0.02, 0.9)
	if not _expect("Pick up its Brine Heart" not in client_view.message
			and loose_heart in client_view.briefing(GUEST, window)
			and "E  Pick up Brine Heart" in client_view.briefing(GUEST, pickup_point)
			and loose_heart not in client_view.briefing(GUEST, pickup_point),
			"a later station message kept the heart location visible until the cook reached pickup range"):
		return false
	var cash_after_defeat := kitchen.cash
	kitchen.cash = kitchen.target_cash - kitchen.order_offer(GUEST)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var clear_offer := client_view.briefing(GUEST, window)
	if not _expect("Clears the shift" in clear_offer and heart_warning not in clear_offer,
			"the warning cleared once the heart had dropped and could be collected during gear-up"):
		return false
	kitchen.cash = cash_after_defeat
	cash_before = kitchen.cash
	_use(GUEST, Shift.Station.PICKLES)
	if not _expect(kitchen.cash == cash_before and kitchen.enemy == null, "an unclaimed heart blocked a second summon without a charge"):
		return false
	players[GUEST].position = Vector3(-3, 0.02, 3)
	kitchen.act(GUEST, Shift.Action.USE, Vector3.ZERO, players)
	if not _expect(kitchen.pantry[HEART] == 0, "the guest could not collect the heart from out of range"):
		return false
	for id in [GUEST, HOST]:
		players[id].position = drop_at + Vector3(0, 0.02, 0.9)
		kitchen.act(id, Shift.Action.USE, Vector3.ZERO, players)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(client_view.pantry[HEART] == 1 and client_view.mutation_loot.drop_kind == Scavenge.NO_DROP
			and loose_heart not in client_view.briefing(GUEST, window)
			and "Summons Pickleback for a Brine Heart" in client_view.briefing(GUEST, pickles_point),
			"competing pickups gave the pantry one heart and made the mutation available again"):
		return false

	_use(GUEST, Shift.Station.PANTRY, heart_choice)
	_use(GUEST, Shift.Station.PANTRY, heart_choice)
	_use(GUEST, Shift.Station.PICKLES)
	var mask := Shift.BRINE_KING_RECIPE | Ingredients.flag(Ingredients.Kind.LETTUCE)
	if not _expect(kitchen.pantry[HEART] == 0 and kitchen.toppings[GUEST] == mask and kitchen.enemy == null
			and "Legendary Brine King crafted" in kitchen.message, "the heart was spent once and the legendary recipe stayed cooked"):
		return false
	kitchen.act(GUEST, Shift.Action.NEXT_SLOT, Vector3.ZERO, players)
	if not _expect("Brine King" in kitchen.inventory_text(GUEST), "inventory named the stowed legendary"):
		return false
	for step in range(2):
		kitchen.act(GUEST, Shift.Action.NEXT_SLOT, Vector3.ZERO, players)
	_use(GUEST, Shift.Station.HANDOFF)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(client_view.tray_item == Vector2i(Shift.Item.CLASSIC_BURGER, mask)
			and "Brine King" in client_view.station_name(Shift.Station.HANDOFF), "the tray snapshot retained the legendary recipe"):
		return false
	_use(HOST, Shift.Station.HANDOFF)
	cash_before = kitchen.cash
	var order_hint := kitchen.briefing(HOST, window)
	if not _expect("Serve Brine King (+$55)" in order_hint and "Clears the shift" not in order_hint,
			"the tooltip offered the recipe, topping, and special payout without promising a shift clear"):
		return false
	_use(HOST, Shift.Station.WINDOW)
	_use(HOST, Shift.Station.WINDOW)
	if not _expect(kitchen.served == 1 and kitchen.cash == cash_before + 55
			and kitchen.special_index == 1 and kitchen.tray_item == Vector2i.ZERO, "the order paid recipe, toppings, and special once"):
		return false
	_cook_classic(HOST)
	_use(HOST, Shift.Station.WINDOW)
	if not _expect(kitchen.served == 2 and kitchen.cash == cash_before + 55 - Shift.CLASSIC_COST + Shift.CLASSIC_PAY,
			"a plain Classic kept its ordinary cost and payout"):
		return false
	_cook_classic(HOST)
	_use(HOST, Shift.Station.WINDOW)
	kitchen.tick(0.0, players, func(_id): pass)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(client_view.phase == Shift.Phase.WON and client_view.served == 3, "plain Classics closed out the shift"):
		return false
	kitchen.reset()
	return _expect(kitchen.pantry[HEART] == 0 and kitchen.mutation_loot.drop_kind == Scavenge.NO_DROP, "reset cleared recipe loot")


func _browse_stocked_pantry(room, client_view: Shift) -> bool:
	room.mode = room.Mode.HOST
	room._set_menu(false)
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	players[HOST].position = _station_point(Shift.Station.PANTRY)
	var heart_choice := Ingredients.FINDS.find(HEART)
	var egg := Ingredients.Kind.BASEMENT_EGG
	room.pantry_choice = 0
	_press_room_key(room, KEY_RIGHT)
	if not _expect(room.pantry_choice == 1, "an empty pantry still let cooks browse the ingredients"):
		return false
	kitchen.pantry[HEART] = 1
	_press_room_key(room, KEY_RIGHT)
	if not _expect(room.pantry_choice == heart_choice, "one press skipped empty slots to select the only stocked ingredient"):
		return false
	kitchen.pantry[egg] = 1
	_press_room_key(room, KEY_RIGHT)
	if not _expect(room.pantry_choice == Ingredients.FINDS.find(egg), "browsing right wrapped to the next stocked find"):
		return false
	_press_room_key(room, KEY_LEFT)
	if not _expect(room.pantry_choice == heart_choice, "browsing left wrapped back to the Brine Heart"):
		return false
	kitchen.hands[HOST] = Shift.Item.CLASSIC_BURGER
	kitchen.toppings[HOST] = Ingredients.flag(Ingredients.Kind.PICKLES)
	var before := kitchen.cash
	_press_room_key(room, KEY_E)
	players[HOST].position = _station_point(Shift.Station.LETTUCE)
	room.network_tick = 0
	room._physics_process(0.0)
	if not _expect(kitchen.cash == before and kitchen.enemy == null and kitchen.pantry[HEART] == 1
			and kitchen.toppings[HOST] == Ingredients.flag(Ingredients.Kind.PICKLES),
			"a queued pantry press failed out of range without turning into a lettuce press"):
		return false
	players[HOST].position = _station_point(Shift.Station.PANTRY)
	players[GUEST].position = _station_point(Shift.Station.PANTRY)
	kitchen.hands[GUEST] = Shift.Item.CLASSIC_BURGER
	kitchen.toppings[GUEST] = Ingredients.flag(Ingredients.Kind.PICKLES)
	_press_room_key(room, KEY_E)
	room._queue_action(GUEST, Shift.Action.USE_PANTRY, Vector3.ZERO, heart_choice, kitchen.held_item(GUEST), 0)
	kitchen.scavenging.drop_loot(egg, players[GUEST].position)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var pantry_point := _station_point(Shift.Station.PANTRY)
	var out_of_stock := "No Brine Heart in stock"
	if not _expect(client_view.toppings[HOST] == Shift.BRINE_KING_RECIPE
			and client_view.toppings[GUEST] == Ingredients.flag(Ingredients.Kind.PICKLES)
			and client_view.pantry[HEART] == 0 and client_view.pantry[egg] == 1
			and client_view.scavenging.drop_kind == egg
			and room.pantry_choice == heart_choice and "Legendary Brine King crafted" in client_view.message
			and out_of_stock in client_view.briefing(GUEST, pantry_point, 0, heart_choice)
			and out_of_stock not in client_view.briefing(HOST, pantry_point, 0, heart_choice),
			"the last heart made one burger and the late egg stayed on the floor"):
		return false
	_use(HOST, Shift.Station.STOCK)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect("hands are full" in client_view.message
			and out_of_stock in client_view.briefing(GUEST, pantry_point, 0, heart_choice)
			and out_of_stock not in client_view.briefing(GUEST, _station_point(Shift.Station.STOCK)),
			"an unrelated station update kept the pantry notice visible only near the pantry"):
		return false
	kitchen.tick(Shift.COOK_FEEDBACK_TIME, players, func(_id): pass)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(out_of_stock not in client_view.briefing(GUEST, pantry_point, 0, heart_choice),
			"the out-of-stock notice expired"):
		return false
	room._set_menu(true)
	kitchen.reset()
	return true


func _finish_brine_king_during_gear_up(room, client_view: Shift) -> bool:
	room.mode = room.Mode.HOST
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	var heart_choice := Ingredients.FINDS.find(HEART)
	var egg_choice := Ingredients.FINDS.find(Ingredients.Kind.BASEMENT_EGG)
	_cook_classic(HOST)
	_use(HOST, Shift.Station.PICKLES)
	_use(HOST, Shift.Station.LETTUCE)
	_use(HOST, Shift.Station.RACK, 4)
	var heart_position := kitchen.enemy.position
	var pickup_point := heart_position + Vector3(0, 0.02, 0.9)
	for id in [HOST, GUEST]:
		players[id].position = heart_position + Vector3(0, 0.02, 1.35)
		kitchen.act(id, Shift.Action.SWING, Vector3.FORWARD, players)
	kitchen.pantry[Ingredients.Kind.BASEMENT_EGG] = 1
	kitchen.hands[GUEST] = Shift.Item.CLASSIC_BURGER
	kitchen.cash = kitchen.target_cash - Shift.CLASSIC_PAY
	kitchen.hands[HOST] = Shift.Item.CLASSIC_BURGER
	_use(HOST, Shift.Station.WINDOW)
	kitchen.tick(0.0, players, func(_id): pass)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var loose_heart_hint := "Brine Heart still on the floor in the Kitchen."
	if not _expect(client_view.phase == Shift.Phase.WON and client_view.mutation_loot.drop_kind == HEART
			and client_view.mutation_loot.drop_position.is_equal_approx(heart_position)
			and "E  Pick up Brine Heart" in client_view.briefing(GUEST, pickup_point)
			and loose_heart_hint in client_view.briefing(GUEST, _station_point(Shift.Station.RACK))
			and loose_heart_hint in kitchen.briefing(HOST, players[HOST].position),
			"gear-up showed the heart's location to both cooks and a pickup prompt in range"):
		return false
	room._set_menu(false)
	_press_room_key(room, KEY_E)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	var skip_hint := "Press E again at the Order Window to start without the Brine Heart."
	if not _expect(kitchen.phase == Shift.Phase.WON and kitchen.mutation_loot.drop_kind == HEART
			and skip_hint in kitchen.briefing(HOST, players[HOST].position),
			"queued start presses kept the loose heart and asked the host to confirm"):
		return false
	kitchen.act(GUEST, Shift.Action.USE, Vector3.ZERO, players)
	if not _expect(kitchen.pantry[HEART] == 0, "gear-up still rejected a heart pickup out of range"):
		return false
	players[GUEST].position = pickup_point
	room._queue_action(GUEST, Shift.Action.PICK_UP_BRINE_HEART, Vector3.ZERO, 0)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var changed_offer := "Brine King prep changed. Check the pantry and Pass Tray, then press E again."
	if not _expect(client_view.phase == Shift.Phase.WON
			and client_view.mutation_loot.drop_kind == Scavenge.NO_DROP and client_view.pantry[HEART] == 1
			and loose_heart_hint not in client_view.briefing(GUEST, _station_point(Shift.Station.RACK))
			and changed_offer in kitchen.briefing(HOST, _station_point(Shift.Station.WINDOW))
			and changed_offer not in client_view.briefing(GUEST, _station_point(Shift.Station.WINDOW)),
			"the guest's pickup stocked one heart and kept the stale start from closing gear-up"):
		return false
	players[GUEST].position = _station_point(Shift.Station.PANTRY)
	kitchen.act(GUEST, Shift.Action.USE_PANTRY, Vector3.ZERO, players, egg_choice, kitchen.held_item(GUEST), 0)
	if not _expect(kitchen.pantry[HEART] == 1 and not kitchen.toppings.has(GUEST),
			"the gear-up pantry only offered the Brine Heart"):
		return false
	kitchen.toppings[GUEST] = Ingredients.flag(Ingredients.Kind.PICKLES)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var window_point := _station_point(Shift.Station.WINDOW)
	var heart_route := "Brine Heart at the Loot Pantry in Cold Storage"
	if not _expect("E  Finish Brine King [1 stocked]" in client_view.briefing(GUEST, players[GUEST].position, 0, heart_choice)
			and heart_route in client_view.briefing(GUEST, window_point)
			and heart_route not in client_view.briefing(HOST, window_point),
			"the guest with a pickled Classic saw where to use the stocked heart"):
		return false
	kitchen.act(GUEST, Shift.Action.USE_PANTRY, Vector3.ZERO, players, egg_choice, kitchen.held_item(GUEST), 0)
	kitchen.act(GUEST, Shift.Action.USE_PANTRY, Vector3.ZERO, players, heart_choice, kitchen.held_item(GUEST), 0)
	if not _expect(kitchen.toppings[GUEST] == Shift.BRINE_KING_RECIPE and kitchen.pantry[HEART] == 0
			and kitchen.pantry[Ingredients.Kind.BASEMENT_EGG] == 1 and kitchen.cash == kitchen.target_cash
			and kitchen.phase == Shift.Phase.WON and kitchen.enemy == null,
			"gear-up spent exactly one heart to finish the meal without using the other find"):
		return false
	kitchen._set_held(HOST, Vector2i(Shift.Item.CLASSIC_BURGER, Ingredients.flag(Ingredients.Kind.PICKLES)))
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var empty_pantry := client_view.briefing(HOST, players[GUEST].position, 0, heart_choice)
	if not _expect("No Brine Heart in stock." in empty_pantry and "E  Finish Brine King" not in empty_pantry
			and heart_route not in client_view.briefing(HOST, window_point)
			and heart_route not in client_view.briefing(GUEST, window_point),
			"an empty pantry stopped advertising a topping and a finished meal stopped giving ingredient directions"):
		return false
	room._set_menu(false)
	var pickles_point := _station_point(Shift.Station.PICKLES)
	players[HOST].position = pickles_point
	kitchen._set_held(HOST, Vector2i(Shift.Item.CLASSIC_BURGER, 0))
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	if not _expect(not kitchen.toppings.has(HOST) and kitchen.cash == kitchen.target_cash,
			"gear-up pickles were reserved for a Classic that already had the Brine Heart"):
		return false
	kitchen.pantry[HEART] = 1
	players[HOST].position = _station_point(Shift.Station.PANTRY)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var start_offer := "E  Add Brine Heart [1 stocked]"
	if not _expect(start_offer in client_view.briefing(HOST, players[HOST].position, 0, heart_choice)
			and start_offer not in client_view.briefing(GUEST, players[HOST].position, 0, heart_choice),
			"a plain Classic could start a Brine King in gear-up while a finished one had no offer"):
		return false
	room.pantry_choice = heart_choice
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	if not _expect(kitchen.toppings.get(HOST, 0) == Shift.BRINE_HEART
			and kitchen.pantry[HEART] == 0 and kitchen.cash == kitchen.target_cash,
			"the gear-up press put one stocked heart on the host's plain Classic"):
		return false
	players[HOST].position = pickles_point
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var pickle_route := "Dill Pickles at the kitchen topping bench"
	var rack_hint := client_view.briefing(HOST, _station_point(Shift.Station.RACK))
	if not _expect("E  Finish Brine King with Dill Pickles" in client_view.briefing(HOST, pickles_point)
			and pickle_route in client_view.briefing(HOST, window_point)
			and pickle_route not in client_view.briefing(GUEST, window_point)
			and "browse" in rack_hint and pickle_route not in rack_hint,
			"the cook with a Brine Heart Classic saw where to get pickles and still saw the rack prompt in range"):
		return false
	var pickle_cost: int = Ingredients.CATALOG[Ingredients.Kind.PICKLES].cost
	kitchen.cash = pickle_cost - 1
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var short_offer := client_view.briefing(HOST, pickles_point)
	_press_room_key(room, KEY_E)
	kitchen.cash = kitchen.target_cash
	room.network_tick = 0
	room._physics_process(0.0)
	if not _expect("$1 short for Dill Pickles" in short_offer and "E  Finish Brine King" not in short_offer
			and kitchen.toppings[HOST] == Shift.BRINE_HEART and kitchen.cash == kitchen.target_cash,
			"a shortfall press kept the heart and did not spend cash that became available later"):
		return false
	var bat := Shift.Weapons.Kind.SPIKED_BAT
	var bat_choice := Shift.Weapons.STOCK.find(bat)
	players[GUEST].position = _station_point(Shift.Station.RACK)
	kitchen.cash = Shift.Weapons.CATALOG[bat].price
	room._queue_action(GUEST, Shift.Action.USE_RACK, Vector3.ZERO, bat_choice)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var pickle_denial := "The till can't cover Dill Pickles."
	if not _expect(client_view.cash == 0 and client_view.weapon_for(GUEST) == bat
			and client_view.held_item(HOST) == Vector2i(Shift.Item.CLASSIC_BURGER, Shift.BRINE_HEART)
			and "Spiked Bat equipped" in client_view.message
			and pickle_denial in client_view.briefing(HOST, pickles_point)
			and pickle_denial not in client_view.briefing(GUEST, pickles_point)
			and pickle_denial not in client_view.briefing(HOST, window_point),
			"a competing purchase kept the equip confirmation and gave only the cook at the pickle bench a denial"):
		return false
	kitchen.cash = kitchen.target_cash
	_press_room_key(room, KEY_E)
	players[HOST].position = _station_point(Shift.Station.WINDOW)
	room.network_tick = 0
	room._physics_process(0.0)
	if not _expect(kitchen.phase == Shift.Phase.WON and kitchen.toppings[HOST] == Shift.BRINE_HEART,
			"a delayed pickles press could not start the breakout at the window"):
		return false
	players[HOST].position = pickles_point
	var heart_classic := kitchen.held_item(HOST)
	kitchen.pockets[HOST][1] = heart_classic
	room.request_action(Shift.Action.NEXT_SLOT)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var retry_hint := "Selected burger changed. Check your hands and press E again."
	if not _expect(client_view.cash == kitchen.target_cash and kitchen.active_slots[HOST] == 1
			and client_view.held_item(HOST) == heart_classic and kitchen.pockets[HOST][0] == heart_classic
			and retry_hint in client_view.briefing(HOST, pickles_point)
			and retry_hint not in client_view.briefing(GUEST, pickles_point),
			"a gear-up slot switch kept both Brine Heart Classics and the till intact"):
		return false
	_press_room_key(room, KEY_E)
	_press_room_key(room, KEY_E)
	kitchen.mutation_loot.drop_loot(HEART, pickles_point)
	room.network_tick = 0
	room._physics_process(0.0)
	room._set_menu(true)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(kitchen.toppings[HOST] == Shift.BRINE_KING_RECIPE and kitchen.cash == kitchen.target_cash - pickle_cost
			and kitchen.pockets[HOST][0] == heart_classic and retry_hint not in client_view.briefing(HOST, pickles_point)
			and client_view.mutation_loot.drop_kind == HEART and client_view.pantry[HEART] == 0
			and kitchen.enemy == null, "gear-up finished the burger once and left the late heart on the floor"):
		return false
	kitchen.health[HOST] = 1
	_use(HOST, Shift.Station.WINDOW)
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, players, func(_id): pass)
	_use(GUEST, Shift.Station.HANDOFF)
	var healed := _expect(kitchen.health[HOST] == Shift.MAX_HEALTH and kitchen.tray_item == Vector2i.ZERO
			and kitchen.hands[HOST] == Shift.Item.EMPTY and kitchen.toppings[GUEST] == Shift.BRINE_KING_RECIPE,
			"the burger finished at Dill Pickles healed the crew while the second burger stayed with the guest")
	kitchen.reset()
	if not healed:
		return false
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	kitchen.cash = kitchen.target_cash
	kitchen.tick(0.0, players, room._respawn)
	kitchen.mutation_loot.drop_loot(HEART, pickles_point)
	players[HOST].position = window_point
	room._set_menu(false)
	for _press in range(2):
		_press_room_key(room, KEY_E)
		room.network_tick = 0
		room._physics_process(0.0)
	var skipped := _expect(kitchen.phase == Shift.Phase.BREAKOUT_COUNTDOWN and kitchen.mutation_loot.drop_kind == Scavenge.NO_DROP,
			"a fresh press after the warning could deliberately leave the heart behind")
	room._set_menu(true)
	kitchen.reset()
	return skipped


func _prep_pickles_while_guest_collects_heart(room, client_view: Shift) -> bool:
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	kitchen.cash = kitchen.target_cash
	kitchen.tick(0.0, players, room._respawn)
	var pickles_point := _station_point(Shift.Station.PICKLES)
	var pickup_point := _station_point(Shift.Station.WINDOW)
	kitchen.mutation_loot.drop_loot(HEART, pickup_point)
	var lettuce := Ingredients.flag(Ingredients.Kind.LETTUCE)
	var pickles := Ingredients.flag(Ingredients.Kind.PICKLES)
	kitchen._set_held(HOST, Vector2i(Shift.Item.CLASSIC_BURGER, lettuce))
	players[HOST].position = pickles_point
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	room.mode = room.Mode.HOST
	room._set_menu(false)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	if not _expect("E  Add Dill Pickles" in client_view.briefing(HOST, pickles_point)
			and kitchen.held_item(HOST).y == (lettuce | pickles) and kitchen.enemy == null
			and kitchen.cash == kitchen.target_cash - int(Ingredients.CATALOG[Ingredients.Kind.PICKLES].cost),
			"the cook could add pickles before recovery without summoning Pickleback in gear-up"):
		return false
	players[GUEST].position = pickup_point
	kitchen.act(GUEST, Shift.Action.PICK_UP_BRINE_HEART, Vector3.ZERO, players)
	var heart_choice := Ingredients.FINDS.find(HEART)
	players[HOST].position = _station_point(Shift.Station.PANTRY)
	players[GUEST].position = pickles_point
	var classic := Vector2i(Shift.Item.CLASSIC_BURGER, 0)
	kitchen._set_held(GUEST, classic)
	var cash_before := kitchen.cash
	room._queue_action(HOST, Shift.Action.USE_PANTRY, Vector3.ZERO, heart_choice, kitchen.held_item(HOST), 0)
	room._queue_action(GUEST, Shift.Action.FINISH_WITH_PICKLES, Vector3.ZERO, 0, classic, 0)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var unavailable := "No Brine Heart available. Your Classic is still in hand."
	var passed := _expect(client_view.held_item(HOST).y == (Shift.BRINE_KING_RECIPE | lettuce)
			and client_view.held_item(GUEST) == classic and client_view.cash == cash_before
			and client_view.pantry[HEART] == 0 and client_view.phase == Shift.Phase.WON
			and unavailable in client_view.briefing(GUEST, pickles_point)
			and unavailable not in client_view.briefing(HOST, pickles_point),
			"using the last heart finished one meal and explained privately why the other purchase was canceled")
	room._set_menu(true)
	kitchen.reset()
	return passed


func _contest_pickups_at_window(room, client_view: Shift) -> bool:
	room.mode = room.Mode.HOST
	room._set_menu(false)
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	var window := _station_point(Shift.Station.WINDOW)
	var egg := Ingredients.Kind.BASEMENT_EGG
	var closing_burger := Vector2i(Shift.Item.CLASSIC_BURGER, 0)
	var till_before := kitchen.target_cash - Shift.CLASSIC_PAY
	kitchen.cash = till_before
	kitchen._set_held(HOST, closing_burger)
	kitchen.scavenging.drop_loot(egg, window)
	players[HOST].position = window
	players[GUEST].position = window
	room._queue_action(GUEST, Shift.Action.PICK_UP_FIND, Vector3.ZERO, egg)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(client_view.phase == Shift.Phase.OPEN and client_view.cash == till_before
			and client_view.pantry[egg] == 1 and client_view.scavenging.drop_kind == Scavenge.NO_DROP
			and client_view.held_item(HOST) == closing_burger and client_view.served == 0,
			"when a teammate picked up the egg first, the pending pickup did not sell the closing burger"):
		return false
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	if not _expect(kitchen.phase == Shift.Phase.WON and kitchen.served == 1 and kitchen.cash == kitchen.target_cash,
			"a fresh window press served the order and cleared the shift"):
		return false
	var distant_drop := Vector3(-3, 0.02, 3)
	kitchen.mutation_loot.drop_loot(HEART, distant_drop)
	players[HOST].position = distant_drop
	_press_room_key(room, KEY_E)
	players[HOST].position = window
	room.network_tick = 0
	room._physics_process(0.0)
	if not _expect(kitchen.phase == Shift.Phase.WON and kitchen.pantry[HEART] == 0
			and kitchen.mutation_loot.drop_kind == HEART,
			"moving away after a pickup press left the heart on the floor and the breakout on hold"):
		return false
	kitchen.mutation_loot.drop_loot(HEART, window)
	players[HOST].position = window
	players[GUEST].position = window
	room._queue_action(GUEST, Shift.Action.PICK_UP_BRINE_HEART, Vector3.ZERO, 0)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(client_view.phase == Shift.Phase.WON and client_view.pantry[HEART] == 1
			and client_view.mutation_loot.drop_kind == Scavenge.NO_DROP,
			"competing Brine Heart pickups beside the window banked one heart and did not start the breakout"):
		return false
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	var started := _expect(kitchen.phase == Shift.Phase.BREAKOUT_COUNTDOWN, "a fresh Order Window press still started the breakout")
	room._set_menu(true)
	kitchen.reset()
	return started


func _keep_order_presses_in_the_shift(room, client_view: Shift) -> bool:
	room.mode = room.Mode.HOST
	room._set_menu(false)
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	kitchen.cash = kitchen.target_cash - Shift.CLASSIC_PAY
	var window := _station_point(Shift.Station.WINDOW)
	for id in [HOST, GUEST]:
		players[id].position = window
		kitchen.hands[id] = Shift.Item.CLASSIC_BURGER
	_press_room_key(room, KEY_E)
	players[HOST].position = _station_point(Shift.Station.LETTUCE)
	room.network_tick = 0
	room._physics_process(0.0)
	if not _expect(kitchen.served == 0 and not kitchen.toppings.has(HOST),
			"a queued serve did not add lettuce after the cook moved"):
		return false
	players[HOST].position = window
	var meal_mask := Shift.BRINE_KING_RECIPE | Ingredients.flag(Ingredients.Kind.LETTUCE)
	kitchen.toppings[HOST] = meal_mask
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var host_offer := kitchen.briefing(HOST, window)
	var guest_offer := client_view.briefing(GUEST, window)
	if not _expect("Serve Brine King (+$55)" in host_offer and "Clears the shift" in host_offer
			and "Serve Classic Burger (+$19)" in guest_offer and "Clears the shift" in guest_offer,
			"each cook saw their own payout and could tell either burger would fill the till"):
		return false
	room._queue_action(GUEST, Shift.Action.SERVE_ORDER, Vector3.ZERO, Shift.CLASSIC_PAY, kitchen.held_item(GUEST), 0)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(client_view.phase == Shift.Phase.WON and client_view.served == 1
			and client_view.cash == kitchen.target_cash and client_view.hands[GUEST] == Shift.Item.EMPTY
			and client_view.hands[HOST] == Shift.Item.CLASSIC_BURGER and client_view.toppings[HOST] == meal_mask
			and "load your Brine King and start" in client_view.briefing(HOST, window),
			"two serves in the same host update sold one burger and kept the Brine King for gear-up"):
		return false
	var alternate := Vector2i(Shift.Item.CLASSIC_BURGER, meal_mask)
	kitchen.pockets[HOST][1] = alternate
	_press_room_key(room, KEY_TAB)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(client_view.phase == Shift.Phase.WON and client_view.tray_item == Vector2i.ZERO
			and client_view.held_item(HOST) == alternate and kitchen.pockets[HOST][0].y == meal_mask
			and "Selected burger changed" in client_view.briefing(HOST, window)
			and "Selected burger changed" not in client_view.briefing(GUEST, window),
			"an unseen slot change kept both Brine Kings and left the start up to the host"):
		return false
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	var started := _expect(kitchen.phase == Shift.Phase.BREAKOUT_COUNTDOWN
			and kitchen.tray_item == alternate and "Selected burger changed" not in kitchen.briefing(HOST, window),
			"a fresh press started the breakout with the newly selected burger")
	room._set_menu(true)
	kitchen.reset()
	return started


func _keep_a_closing_order_when_pickleback_appears(room, client_view: Shift) -> bool:
	room.mode = room.Mode.HOST
	room._set_menu(false)
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	var window := _station_point(Shift.Station.WINDOW)
	players[HOST].position = window
	var burger := Vector2i(Shift.Item.CLASSIC_BURGER, 0)
	kitchen._set_held(HOST, burger)
	kitchen._set_held(GUEST, Vector2i(burger.x, Ingredients.flag(Ingredients.Kind.LETTUCE)))
	var till_before_sale := kitchen.target_cash - Shift.CLASSIC_PAY
	kitchen.cash = till_before_sale + int(Ingredients.CATALOG[Ingredients.Kind.PICKLES].cost)
	_press_room_key(room, KEY_E)
	_use(GUEST, Shift.Station.PICKLES)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var retry := "Pickleback is still carrying its Brine Heart. Check the offer and press E again."
	if not _expect(client_view.phase == Shift.Phase.OPEN and client_view.cash == till_before_sale
			and client_view.served == 0 and client_view.held_item(HOST) == burger
			and client_view.enemy != null and client_view.enemy.kind == Mutant.Kind.PICKLEBACK
			and retry in client_view.briefing(HOST, window) and retry not in client_view.briefing(GUEST, window),
			"the closing press saved the burger and only prompted the cook when Pickleback appeared"):
		return false
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	var closed := _expect(kitchen.phase == Shift.Phase.WON and kitchen.cash == kitchen.target_cash
			and kitchen.served == 1 and kitchen.held_item(HOST) == Vector2i.ZERO
			and kitchen.enemy == null and kitchen.mutation_loot.drop_kind == Scavenge.NO_DROP
			and retry not in kitchen.briefing(HOST, window),
			"a fresh closing press accepted the visible risk and cleared the shift once")
	room._set_menu(true)
	kitchen.reset()
	return closed


func _keep_burger_when_the_offer_changes(room, client_view: Shift) -> bool:
	room.mode = room.Mode.HOST
	room._set_menu(false)
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	var window := _station_point(Shift.Station.WINDOW)
	for id in [HOST, GUEST]:
		players[id].position = window
		kitchen.hands[id] = Shift.Item.CLASSIC_BURGER
	kitchen.toppings[HOST] = Shift.BRINE_KING_RECIPE
	kitchen.toppings[GUEST] = Ingredients.flag(Ingredients.Kind.PICKLES)
	var till_before := kitchen.cash
	room._queue_action(GUEST, Shift.Action.SERVE_ORDER, Vector3.ZERO, 27, kitchen.held_item(GUEST), 0)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var changed := "Order payout changed"
	var host_hint := client_view.briefing(HOST, window)
	if not _expect(client_view.phase == Shift.Phase.OPEN and client_view.served == 1 and client_view.cash == till_before + 27
			and client_view.toppings[HOST] == Shift.BRINE_KING_RECIPE and client_view.hands[GUEST] == Shift.Item.EMPTY
			and "Serve Brine King (+$48)" in host_hint and changed in host_hint
			and changed not in client_view.briefing(GUEST, window),
			"a teammate's special updated the offer but kept the Brine King in the cook's hand"):
		return false
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	var sold := _expect(kitchen.phase == Shift.Phase.WON and kitchen.served == 2 and kitchen.cash == till_before + 27 + 48
			and kitchen.hands[HOST] == Shift.Item.EMPTY and changed not in kitchen.briefing(HOST, window),
			"a fresh press accepted the updated offer and cleared the cook's retry prompt")
	room._set_menu(true)
	kitchen.reset()
	return sold


func _keep_same_price_burgers_separate(room, client_view: Shift, identical: bool) -> bool:
	room.mode = room.Mode.HOST
	room._set_menu(false)
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	var window := _station_point(Shift.Station.WINDOW)
	var mystery_mask := Ingredients.flag(Ingredients.Kind.PICKLES) | Ingredients.flag(Ingredients.Kind.BASEMENT_EGG)
	var brine_king := Vector2i(Shift.Item.CLASSIC_BURGER, Shift.BRINE_KING_RECIPE)
	var next_burger := brine_king if identical else Vector2i(Shift.Item.MYSTERY_BURGER, mystery_mask)
	var next_name := "Brine King" if identical else "Mystery Burger"
	var till_before := kitchen.cash
	players[HOST].position = window
	kitchen._set_held(HOST, brine_king)
	kitchen.pockets[HOST][1] = next_burger
	_press_room_key(room, KEY_TAB)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var changed := "Selected burger changed"
	var host_hint := client_view.briefing(HOST, window)
	if not _expect(client_view.cash == till_before and client_view.served == 0
			and client_view.held_item(HOST) == next_burger and kitchen.pockets[HOST][0] == brine_king
			and "Serve %s (+$53)" % next_name in host_hint and changed in host_hint,
			"cycling to an equally priced %s left both burgers unsold" % next_name):
		return false
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	var sold := _expect(kitchen.served == 1 and kitchen.cash == till_before + 53
			and kitchen.hands[HOST] == Shift.Item.EMPTY and kitchen.pockets[HOST][0] == brine_king
			and changed not in kitchen.briefing(HOST, window),
			"a fresh press sold the selected burger and cleared the retry prompt")
	room._set_menu(true)
	kitchen.reset()
	return sold


func _press_room_key(room, key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	room._input(event)


func _keep_patty_purchase_at_selected_crate(room, client_view: Shift) -> bool:
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	room.mode = room.Mode.HOST
	room._set_menu(false)
	var beef_point := _station_point(Shift.Station.STOCK)
	var mystery_point := _station_point(Shift.Station.MYSTERY)
	var cash_before := kitchen.cash
	players[HOST].position = beef_point
	_press_room_key(room, KEY_E)
	players[HOST].position = mystery_point
	room.network_tick = 0
	room._physics_process(0.0)
	if not _expect(kitchen.held_item(HOST) == Vector2i.ZERO and kitchen.cash == cash_before,
			"a queued Ground Beef press did not buy Mystery Meat after the cook changed crates"):
		return false
	_press_room_key(room, KEY_TAB)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var retry := "Your hands or slot changed. Check the crate and press E again."
	if not _expect(client_view.held_item(HOST) == Vector2i.ZERO and client_view.cash == cash_before
			and kitchen.active_slots[HOST] == 1 and retry in client_view.briefing(HOST, mystery_point)
			and retry not in client_view.briefing(GUEST, mystery_point),
			"switching empty slots kept the till intact and prompted only the requesting cook"):
		return false
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	var bought := _expect(kitchen.held_item(HOST) == Vector2i(Shift.Item.MYSTERY_RAW, 0)
			and kitchen.cash == cash_before - Shift.MYSTERY_COST and kitchen.pockets[HOST][0] == Vector2i.ZERO
			and retry not in kitchen.briefing(HOST, mystery_point),
			"a fresh press bought exactly one Mystery Meat patty into the new slot")
	room._set_menu(true)
	kitchen.reset()
	return bought


func _keep_grill_press_on_selected_slot(room, client_view: Shift) -> bool:
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	room.mode = room.Mode.HOST
	room._set_menu(false)
	var grill_point := _station_point(Shift.Station.GRILL)
	var raw := Vector2i(Shift.Item.CLASSIC_RAW, 0)
	kitchen._set_held(HOST, raw)
	kitchen.pockets[HOST][1] = raw
	players[HOST].position = grill_point
	_press_room_key(room, KEY_TAB)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var retry := "Selected item changed. Check your hands and press E again."
	if not _expect(client_view.grill.is_empty() and kitchen.active_slots[HOST] == 1
			and client_view.held_item(HOST) == raw and kitchen.pockets[HOST][0] == raw
			and retry in client_view.briefing(HOST, grill_point) and retry not in client_view.briefing(GUEST, grill_point),
			"switching between identical raw patties kept both in inventory and prompted only the cook"):
		return false
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	kitchen.tick(Shift.COOK_TIME, players, room._respawn)
	if not _expect(kitchen.grill.size() == 1 and kitchen.held_item(HOST) == Vector2i.ZERO
			and kitchen.pockets[HOST][0] == raw and retry not in kitchen.briefing(HOST, grill_point),
			"a fresh press grilled the selected patty"):
		return false
	var cash_before := kitchen.cash
	_press_room_key(room, KEY_E)
	players[HOST].position = _station_point(Shift.Station.STOCK)
	room.network_tick = 0
	room._physics_process(0.0)
	if not _expect(kitchen.cash == cash_before and kitchen.grill.size() == 1
			and kitchen.held_item(HOST) == Vector2i.ZERO,
			"a delayed collect press did not buy beef after the cook moved away"):
		return false
	players[HOST].position = grill_point
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	var collected := _expect(kitchen.grill.is_empty() and kitchen.held_item(HOST) == Vector2i(Shift.Item.CLASSIC_COOKED, 0)
			and kitchen.pockets[HOST][0] == raw and kitchen.cash == cash_before,
			"a fresh collect press picked up the cooked patty")
	room._set_menu(true)
	kitchen.reset()
	return collected


func _collect_ready_patty_before_burnt(room, client_view: Shift) -> bool:
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	kitchen._set_held(HOST, Vector2i(Shift.Item.CLASSIC_RAW, 0))
	_use(HOST, Shift.Station.GRILL)
	kitchen.tick(Shift.BURN_TIME, players, room._respawn)
	kitchen._set_held(GUEST, Vector2i(Shift.Item.MYSTERY_RAW, 0))
	_use(GUEST, Shift.Station.GRILL)
	var grill_point := _station_point(Shift.Station.GRILL)
	room.mode = room.Mode.HOST
	room._set_menu(false)
	_press_room_key(room, KEY_E)
	kitchen.tick(Shift.COOK_TIME, players, room._respawn)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var retry := "Grill changed. Check it and press E again."
	var host_hint := client_view.briefing(HOST, grill_point)
	var guest_hint := client_view.briefing(GUEST, grill_point)
	if not _expect(client_view.held_item(HOST) == Vector2i.ZERO and client_view.grill.size() == 2
			and "E  Collect ready patty" in host_hint and "E  Collect ready patty" in guest_hint
			and retry in host_hint and retry not in guest_hint,
			"the queued scrape left both patties in place when the next patty became ready"):
		return false
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(client_view.held_item(HOST) == Vector2i(Shift.Item.MYSTERY_COOKED, 0)
			and client_view.grill.size() == 1 and client_view.grill[0].item == Shift.Item.CLASSIC_RAW
			and client_view.grill[0].time >= Shift.BURN_TIME
			and retry not in client_view.briefing(HOST, grill_point)
			and "E  Scrape burnt patty" in client_view.briefing(GUEST, grill_point),
			"the first collect press took the ready Mystery Meat and left the burnt beef"):
		return false
	room._queue_action(GUEST, Shift.Action.USE_GRILL, Vector3.ZERO, client_view.grill_offer(), Vector2i.ZERO, 0)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var cleared := _expect(client_view.grill.is_empty() and client_view.held_item(GUEST) == Vector2i.ZERO
			and "Grill is empty" in client_view.briefing(GUEST, grill_point)
			and "Scraped off a burnt patty." in client_view.message,
			"the other cook scraped the remaining burnt patty without receiving an item")
	room._set_menu(true)
	kitchen.reset()
	return cleared


func _keep_buns_on_selected_patty(room, client_view: Shift) -> bool:
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	room.mode = room.Mode.HOST
	room._set_menu(false)
	var buns_point := _station_point(Shift.Station.BUNS)
	var classic := Vector2i(Shift.Item.CLASSIC_COOKED, 0)
	var mystery := Vector2i(Shift.Item.MYSTERY_COOKED, 0)
	players[HOST].position = buns_point
	kitchen._set_held(HOST, classic)
	kitchen.pockets[HOST][1] = mystery
	kitchen._set_held(GUEST, mystery)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var first_warning := "Summons McSkitter"
	if not _expect(first_warning in client_view.briefing(GUEST, buns_point)
			and first_warning not in client_view.briefing(HOST, buns_point),
			"the guest saw the guaranteed first Mystery Meat summon while the beef offer stayed ordinary"):
		return false
	_press_room_key(room, KEY_TAB)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var retry := "Selected patty changed."
	if not _expect(client_view.enemy == null and client_view.held_item(HOST) == mystery
			and kitchen.pockets[HOST][0] == classic and kitchen.mutants == 0
			and retry in client_view.briefing(HOST, buns_point) and retry not in client_view.briefing(GUEST, buns_point),
			"switching to Mystery Meat before assembly kept both patties and prompted only the cook"):
		return false
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var summoned := _expect(client_view.enemy != null and client_view.enemy.kind == Mutant.Kind.SKITTER
			and client_view.held_item(HOST) == Vector2i.ZERO and kitchen.pockets[HOST][0] == classic
			and kitchen.mutants == 1 and retry not in client_view.briefing(HOST, buns_point),
			"a fresh Buns press used the Mystery Meat and summoned one McSkitter")
	if summoned:
		var active_hint := client_view.briefing(GUEST, buns_point)
		summoned = _expect("Mutation blocked while a mutant is loose" in active_hint and first_warning not in active_hint,
				"the guest saw why the next Mystery Meat would not mutate during the fight")
	if summoned:
		kitchen._set_held(HOST, mystery)
		_press_room_key(room, KEY_E)
		kitchen.enemy_health = 1
		players[GUEST].position = kitchen.enemy.position + Vector3(0, 0.02, 1.35)
		kitchen.act(GUEST, Shift.Action.SWING, Vector3.FORWARD, players)
		room.network_tick = 0
		room._physics_process(0.0)
		client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
		var risk_retry := "Mutation risk changed. Check the Buns prompt and press E again."
		summoned = _expect(client_view.enemy == null and client_view.held_item(HOST) == mystery
				and "33% mutation chance" in client_view.briefing(GUEST, buns_point)
				and risk_retry in client_view.briefing(HOST, buns_point)
				and risk_retry not in client_view.briefing(GUEST, buns_point),
				"a press made during the fight saved the Mystery Meat when a teammate opened the mutation chance")
		if summoned:
			_press_room_key(room, KEY_E)
			room.network_tick = 0
			room._physics_process(0.0)
			summoned = _expect(kitchen.held_item(HOST) != mystery and risk_retry not in kitchen.briefing(HOST, buns_point),
					"a fresh press used the patty after the cook could see the updated risk")
	room._set_menu(true)
	kitchen.reset()
	return summoned


func _keep_risky_topping_on_selected_burger(room, client_view: Shift, station: int) -> bool:
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	room.mode = room.Mode.HOST
	room._set_menu(false)
	var point := _station_point(station)
	var kind: int = Ingredients.TOPPINGS[station - Shift.Station.CHEESE]
	var burger := Vector2i(Shift.Item.CLASSIC_BURGER, 0)
	kitchen.pantry[kind] = 1
	players[HOST].position = point
	kitchen._set_held(HOST, burger)
	kitchen.pockets[HOST][1] = burger
	var ingredient: Dictionary = Ingredients.CATALOG[kind]
	var risk_hint := "%d%% chance to summon %s" % [roundi(ingredient.risk * 100.0), Mutant.NAMES[ingredient.mutant]]
	var pantry_point := _station_point(Shift.Station.PANTRY)
	var pantry_choice := Ingredients.FINDS.find(kind)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(risk_hint in client_view.briefing(HOST, point)
			and risk_hint in client_view.briefing(HOST, pantry_point, 0, pantry_choice)
			and risk_hint not in client_view.briefing(GUEST, point),
			"the stocked topping showed its odds and mutant only to the cook holding a burger"):
		return false
	kitchen._set_held(GUEST, Vector2i(Shift.Item.MYSTERY_COOKED, 0))
	_use(GUEST, Shift.Station.BUNS)
	_press_room_key(room, KEY_TAB)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var retry := "Selected burger changed."
	if not _expect(client_view.pantry[kind] == 1 and client_view.held_item(HOST) == burger
			and kitchen.pockets[HOST][0] == burger and kitchen.active_slots[HOST] == 1
			and "Mutation blocked while a mutant is loose" in client_view.briefing(HOST, point)
			and risk_hint not in client_view.briefing(HOST, point)
			and retry in client_view.briefing(HOST, point) and retry not in client_view.briefing(GUEST, point),
			"a slot switch preserved both burgers and the shared topping at %s" % Ingredients.CATALOG[kind].name):
		return false
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var topped := _expect(client_view.pantry[kind] == 0
			and client_view.held_item(HOST) == Vector2i(burger.x, Ingredients.flag(kind))
			and kitchen.pockets[HOST][0] == burger and kitchen.mutants == 1
			and "Mutation blocked while a mutant is loose" not in client_view.briefing(HOST, point)
			and retry not in client_view.briefing(HOST, point),
			"a fresh press applied one topping during the fight and cleared the cook's retry prompt")
	room._set_menu(true)
	kitchen.reset()
	return topped


func _cook_classic(id: int) -> void:
	_use(id, Shift.Station.STOCK)
	_use(id, Shift.Station.GRILL)
	kitchen.tick(Shift.COOK_TIME, players, func(_id): pass)
	_use(id, Shift.Station.GRILL)
	_use(id, Shift.Station.BUNS)


func _swap_at_tray(room, client_view: Shift) -> bool:
	room.mode = room.Mode.HOST
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	var before := kitchen.cash
	_deliver_delayed_tray_request(room, Shift.Station.STOCK)
	if not _expect(kitchen.hands[HOST] == Shift.Item.EMPTY and kitchen.cash == before,
			"a queued tray press could not buy a patty after the cook moved to stock"):
		return false
	var pickles := Ingredients.flag(Ingredients.Kind.PICKLES)
	var lettuce := Ingredients.flag(Ingredients.Kind.LETTUCE)
	kitchen.hands[HOST] = Shift.Item.CLASSIC_BURGER
	kitchen.toppings[HOST] = pickles
	_use(HOST, Shift.Station.HANDOFF)
	kitchen.hands[HOST] = Shift.Item.CLASSIC_BURGER
	kitchen.toppings[HOST] = Shift.BRINE_KING_RECIPE
	kitchen.hands[GUEST] = Shift.Item.CLASSIC_BURGER
	kitchen.toppings[GUEST] = lettuce
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect("E swap for Classic Burger" in client_view.briefing(HOST, _station_point(Shift.Station.HANDOFF)),
			"an occupied tray offered to swap the held burger"):
		return false
	players[GUEST].position = Vector3(-5, 0.02, 3)
	kitchen.act(GUEST, Shift.Action.USE_TRAY, Vector3.ZERO, players, client_view.tray_revision, client_view.held_item(GUEST), 0)
	if not _expect(kitchen.toppings[GUEST] == lettuce and kitchen.tray_item.y == pickles,
			"a distant request could not swap the burgers"):
		return false
	var observed_revision := client_view.tray_revision
	var tray_point := _station_point(Shift.Station.HANDOFF)
	players[GUEST].position = tray_point
	room.request_action(Shift.Action.USE)
	# Deliver the guest's action against the same snapshot before either cook sees an update.
	room._queue_action(GUEST, Shift.Action.USE_TRAY, Vector3.ZERO, observed_revision, client_view.held_item(GUEST), 0)
	var egg := Ingredients.Kind.BASEMENT_EGG
	kitchen.scavenging.drop_loot(egg, tray_point)
	kitchen.mutation_loot.drop_loot(HEART, tray_point)
	room.network_tick = 0
	room._physics_process(0.0)
	# Another station can update shared feedback before the receiver sees the swaps.
	_use(GUEST, Shift.Station.STOCK)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var winner := client_view.briefing(HOST, tray_point)
	var other_cook := client_view.briefing(GUEST, tray_point)
	if not _expect(client_view.toppings[HOST] == pickles and client_view.toppings[GUEST] == lettuce
			and client_view.tray_item.y == Shift.BRINE_KING_RECIPE and "Swapped Brine King" in winner
			and client_view.mutation_loot.drop_kind == HEART and client_view.scavenging.drop_kind == egg
			and client_view.pantry[HEART] == 0 and client_view.pantry[egg] == 0
			and "Pass Tray changed" not in winner and "Pass Tray changed" in other_cook
			and "Swapped Brine King" not in other_cook and "hands are full" in client_view.message
			and "Swapped Brine King" in client_view.briefing(HOST, players[GUEST].position)
			and "Pass Tray changed" not in client_view.briefing(GUEST, players[GUEST].position),
			"late drops stayed on the floor while one handoff won and the other cook saw the tray retry prompt"):
		return false
	for kind in [HEART, egg]:
		room.request_action(Shift.Action.USE)
		room.network_tick = 0
		room._physics_process(0.0)
		if not _expect(kitchen.pantry[kind] == 1 and kitchen.tray_item.y == Shift.BRINE_KING_RECIPE,
				"a fresh pickup stocked the ingredient without changing the tray"):
			return false
	players[GUEST].position = tray_point
	_use(HOST, Shift.Station.HANDOFF)
	kitchen.act(GUEST, Shift.Action.USE_TRAY, Vector3.ZERO, players, observed_revision, client_view.held_item(GUEST), 0)
	if not _expect(kitchen.tray_item.y == pickles and kitchen.toppings[GUEST] == lettuce,
			"the stale request stayed invalid after the original burger returned"):
		return false
	kitchen.tick(Shift.COOK_FEEDBACK_TIME, players, func(_id): pass)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect("Pass Tray changed" not in client_view.briefing(GUEST, tray_point),
			"an unused retry prompt expired"):
		return false
	kitchen.cash = kitchen.target_cash
	kitchen.tick(0.0, players, func(_id): pass)
	_deliver_delayed_tray_request(room, Shift.Station.WINDOW)
	if not _expect(kitchen.phase == Shift.Phase.WON, "a delayed tray press could not start the breakout at the window"):
		return false
	_use(HOST, Shift.Station.HANDOFF)
	kitchen.act(GUEST, Shift.Action.USE_TRAY, Vector3.ZERO, players, observed_revision, client_view.held_item(GUEST), 0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect("Pass Tray changed" in client_view.briefing(GUEST, tray_point)
			and "Pass Tray changed" not in client_view.briefing(HOST, tray_point),
			"gear-up also showed the prompt only to the rejected cook"):
		return false
	kitchen.act(GUEST, Shift.Action.USE_TRAY, Vector3.ZERO, players, client_view.tray_revision, client_view.held_item(GUEST), 0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var passed := _expect(client_view.toppings[HOST] == pickles and client_view.toppings[GUEST] == Shift.BRINE_KING_RECIPE
			and client_view.tray_item == Vector2i(Shift.Item.CLASSIC_BURGER, lettuce)
			and "Pass Tray changed" not in client_view.briefing(GUEST, tray_point),
			"retry exchanged the complete burger and cleared the prompt")
	if passed:
		passed = _keep_tray_swaps_on_the_selected_item(room, client_view, tray_point)
	kitchen.reset()
	return passed


func _keep_tray_swaps_on_the_selected_item(room, client_view: Shift, tray_point: Vector3) -> bool:
	_use(GUEST, Shift.Station.HANDOFF)
	var tray_burger := Vector2i(Shift.Item.CLASSIC_BURGER, Shift.BRINE_KING_RECIPE)
	var selected := Vector2i(tray_burger.x, tray_burger.y | Ingredients.flag(Ingredients.Kind.MOLDY_CHEESE))
	players[HOST].position = tray_point
	kitchen._set_held(HOST, selected)
	kitchen.pockets[HOST][1] = selected
	room._set_menu(false)
	var original_revision := kitchen.tray_revision
	_press_room_key(room, KEY_TAB)
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var retry := "Selected item changed"
	if not _expect(client_view.tray_item == tray_burger and client_view.tray_revision == original_revision
			and kitchen.active_slots[HOST] == 1
			and client_view.held_item(HOST) == selected and kitchen.pockets[HOST][0] == selected
			and retry in client_view.briefing(HOST, tray_point) and retry not in client_view.briefing(GUEST, tray_point),
			"switching between identical Brine Kings kept all three burgers and prompted only the cook who tried to swap"):
		return false
	_press_room_key(room, KEY_E)
	room.network_tick = 0
	room._physics_process(0.0)
	room._set_menu(true)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	return _expect(client_view.tray_item == selected and client_view.held_item(HOST) == tray_burger
			and kitchen.pockets[HOST][0] == selected
			and "Tray extras: Moldy Cheese" in kitchen.briefing(HOST, tray_point)
			and "Tray extras: Moldy Cheese" in client_view.briefing(GUEST, tray_point)
			and retry not in client_view.briefing(HOST, tray_point),
			"a fresh press swapped the selected burger and both cooks saw the new tray item")


func _deliver_delayed_tray_request(room, station: int) -> void:
	players[HOST].position = _station_point(Shift.Station.HANDOFF)
	room.request_action(Shift.Action.USE)
	players[HOST].position = _station_point(station)
	room.network_tick = 0
	room._physics_process(0.0)


func _recover_burgers(room, client_view: Shift) -> bool:
	room.mode = room.Mode.HOST
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	_use(HOST, Shift.Station.STOCK)
	_use(HOST, Shift.Station.HANDOFF)
	var brine := Vector2i(Shift.Item.CLASSIC_BURGER, Shift.BRINE_KING_RECIPE)
	var topped := Vector2i(brine.x, brine.y | Ingredients.flag(Ingredients.Kind.LETTUCE))
	kitchen.hands[GUEST] = topped.x
	kitchen.toppings[GUEST] = topped.y
	kitchen.act(GUEST, Shift.Action.NEXT_SLOT, Vector3.ZERO, players)
	kitchen.hands[GUEST] = brine.x
	kitchen.toppings[GUEST] = brine.y
	kitchen.cash = kitchen.target_cash
	kitchen.tick(0.0, players, func(_id): pass)
	room._peer_left(GUEST)
	room._peer_left(GUEST)
	_use(HOST, Shift.Station.RACK)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	client_view.update_visuals(0.0, true)
	if not _expect(client_view.phase == Shift.Phase.WON and not client_view.hands.has(GUEST)
			and client_view.tray_item == Vector2i(Shift.Item.CLASSIC_RAW, 0)
			and kitchen.recovered_burgers.size() == 2 and "equipped" in client_view.message
			and "RECOVERED BURGERS WAITING" in client_view.tray_sign.text
			and "2 recovered Brine Kings waiting" in client_view.briefing(HOST, _station_point(Shift.Station.WINDOW)),
			"both queued burgers stayed visible in gear-up after another station replaced the recovery message"):
		return false
	_use(HOST, Shift.Station.HANDOFF)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(kitchen.hands[HOST] == Shift.Item.CLASSIC_RAW and kitchen.tray_item == brine
			and "1 recovered Brine King waiting" in client_view.briefing(HOST, _station_point(Shift.Station.HANDOFF)),
			"collecting the original item brought out the first burger and reduced the waiting count"):
		return false
	kitchen.act(HOST, Shift.Action.NEXT_SLOT, Vector3.ZERO, players)
	_use(HOST, Shift.Station.HANDOFF)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	client_view.update_visuals(0.0, true)
	if not _expect(client_view.toppings[HOST] == brine.y and client_view.tray_item == topped
			and kitchen.recovered_burgers.is_empty() and "waiting" not in client_view.briefing(HOST, _station_point(Shift.Station.HANDOFF))
			and "RECOVERED BURGERS WAITING" not in client_view.tray_sign.text,
			"the stowed burger came out with its toppings and the waiting notice cleared"):
		return false
	_use(HOST, Shift.Station.HANDOFF)
	if not _expect(kitchen.toppings[HOST] == topped.y and kitchen.tray_item == brine,
			"the gear-up swap chose which recovered Brine King went into the breakout"):
		return false
	kitchen.act(HOST, Shift.Action.NEXT_SLOT, Vector3.ZERO, players)
	_use(HOST, Shift.Station.HANDOFF)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(client_view.tray_item == Vector2i.ZERO
			and "load your Brine King and start" in client_view.briefing(HOST, _station_point(Shift.Station.WINDOW)),
			"the window offered to load the recovered burger from the host's hand"):
		return false
	kitchen.health[HOST] = 1
	_use(HOST, Shift.Station.WINDOW)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(client_view.phase == Shift.Phase.BREAKOUT_COUNTDOWN and client_view.tray_item == brine
			and client_view.hands[HOST] == Shift.Item.EMPTY and not client_view.toppings.has(HOST)
			and kitchen.pockets[HOST][1] == topped and kitchen.breakout_start_tray == brine
			and "Brine King ready" in client_view.briefing(HOST, _station_point(Shift.Station.WINDOW)),
			"starting moved one recovered burger into the meal slot and kept the other stowed"):
		return false
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, players, func(_id): pass)
	_use(HOST, Shift.Station.HANDOFF)
	if not _expect(kitchen.phase == Shift.Phase.BREAKOUT and kitchen.tray_item == Vector2i.ZERO and kitchen.health[HOST] == Shift.MAX_HEALTH,
			"the recovered burger could still heal the crew in the breakout"):
		return false

	kitchen.reset()
	room._spawn(GUEST, Vector3(0, 0.02, 3))
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	kitchen.hands[GUEST] = brine.x
	kitchen.toppings[GUEST] = brine.y
	room._peer_left(GUEST)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(client_view.tray_item == brine and kitchen.recovered_burgers.is_empty(),
			"an empty tray received a departing cook's burger immediately during cooking"):
		return false
	kitchen.hands[HOST] = topped.x
	kitchen.toppings[HOST] = topped.y
	kitchen.cash = kitchen.target_cash
	kitchen.tick(0.0, players, func(_id): pass)
	_use(HOST, Shift.Station.WINDOW)
	return _expect(kitchen.phase == Shift.Phase.BREAKOUT_COUNTDOWN and kitchen.tray_item == brine
			and kitchen.toppings[HOST] == topped.y,
			"starting with an occupied tray kept the reserved meal and the held burger")


func _recover_after_knockout(room, client_view: Shift) -> bool:
	room._spawn(GUEST, Vector3(0, 0.02, 3))
	kitchen.reset()
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	_use(HOST, Shift.Station.STOCK)
	_use(HOST, Shift.Station.HANDOFF)
	var brine := Vector2i(Shift.Item.CLASSIC_BURGER, Shift.BRINE_KING_RECIPE)
	var topped := Vector2i(brine.x, brine.y | Ingredients.flag(Ingredients.Kind.LETTUCE))
	kitchen.hands[GUEST] = brine.x
	kitchen.toppings[GUEST] = brine.y
	kitchen.act(GUEST, Shift.Action.NEXT_SLOT, Vector3.ZERO, players)
	kitchen.hands[GUEST] = topped.x
	kitchen.toppings[GUEST] = topped.y
	var meetup := Vector3(-3.8, 0, 2.7)
	kitchen._release_mutant(meetup, Mutant.Kind.SKITTER)
	players[GUEST].position = meetup + Vector3(0, 0.02, 0.65)
	var before := kitchen.cash
	kitchen.tick(1.2, players, room._respawn)
	if not _expect(kitchen.health[GUEST] == 2 and kitchen.toppings[GUEST] == topped.y and kitchen.recovered_burgers.is_empty(),
			"a regular bite left the burger in the cook's hand"):
		return false
	kitchen.tick(1.2, players, room._respawn)
	kitchen.tick(1.2, players, room._respawn)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	if not _expect(client_view.cash == before - 8 and client_view.health[GUEST] == Shift.MAX_HEALTH
			and client_view.hands[GUEST] == Shift.Item.EMPTY and not client_view.toppings.has(GUEST)
			and players[GUEST].position.distance_to(meetup) > 1.0
			and kitchen.pockets[GUEST][0] == brine and kitchen.recovered_burgers == [topped]
			and client_view.tray_item == Vector2i(Shift.Item.CLASSIC_RAW, 0)
			and "1 recovered Brine King waiting" in client_view.briefing(HOST, _station_point(Shift.Station.HANDOFF)),
			"knockout kept the penalty and stowed burger while saving only the held Brine King"):
		return false
	_use(HOST, Shift.Station.HANDOFF)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	return _expect(client_view.tray_item == topped and kitchen.recovered_burgers.is_empty(),
			"clearing the occupied tray exposed the recovered burger with all toppings")


func _keep_topping_on_selected_burger(room, client_view: Shift, first_mask: int) -> bool:
	kitchen.reset()
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	var first_burger := Vector2i(Shift.Item.CLASSIC_BURGER, first_mask)
	var lettuce := Vector2i(first_burger.x, Ingredients.flag(Ingredients.Kind.LETTUCE))
	kitchen._set_held(HOST, first_burger)
	kitchen.pockets[HOST][1] = lettuce
	var pickles_point := _station_point(Shift.Station.PICKLES)
	var cash_before := kitchen.cash
	players[HOST].position = pickles_point
	room.mode = room.Mode.HOST
	room.request_action(Shift.Action.USE)
	players[HOST].position = _station_point(Shift.Station.LETTUCE)
	room.network_tick = 0
	room._physics_process(0.0)
	if not _expect(kitchen.cash == cash_before and kitchen.held_item(HOST) == first_burger and kitchen.pockets[HOST][1] == lettuce,
			"a Pickles press from outside its range did not apply Lettuce"):
		return false
	players[HOST].position = pickles_point
	room.request_action(Shift.Action.NEXT_SLOT)
	room.request_action(Shift.Action.USE)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var retry_hint := "Selected burger changed. Check your hands and press E again."
	if not _expect(client_view.enemy == null and client_view.cash == cash_before
			and kitchen.active_slots[HOST] == 1
			and client_view.held_item(HOST) == lettuce and kitchen.pockets[HOST][0] == first_burger
			and retry_hint in client_view.briefing(HOST, pickles_point)
			and retry_hint not in client_view.briefing(GUEST, pickles_point),
			"a queued slot change kept both burgers and prompted only the cook to try again (matching toppings: %s)" % (first_burger == lettuce)):
		return false
	room.request_action(Shift.Action.USE)
	var late_find := Ingredients.Kind.BASEMENT_EGG
	kitchen.scavenging.drop_loot(late_find, pickles_point)
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	return _expect(client_view.enemy != null and client_view.enemy.kind == Mutant.Kind.PICKLEBACK
			and client_view.held_item(HOST) == Vector2i.ZERO and kitchen.pockets[HOST][0] == first_burger
			and client_view.scavenging.drop_kind == late_find and client_view.pantry[late_find] == 0
			and client_view.cash == cash_before - Ingredients.CATALOG[Ingredients.Kind.PICKLES].cost
			and retry_hint not in client_view.briefing(HOST, pickles_point),
			"a fresh Pickles press summoned Pickleback once and left the late ingredient on the floor")


func _keep_heart_on_selected_burger(room, client_view: Shift, matching_toppings: bool) -> bool:
	kitchen.reset()
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, players)
	kitchen.cash = kitchen.target_cash
	kitchen.tick(0.0, players, room._respawn)
	kitchen.pantry[HEART] = 1
	var pickled := Vector2i(Shift.Item.CLASSIC_BURGER, Ingredients.flag(Ingredients.Kind.PICKLES))
	var next_burger := pickled if matching_toppings else Vector2i(pickled.x, pickled.y | Ingredients.flag(Ingredients.Kind.LETTUCE))
	kitchen._set_held(HOST, pickled)
	kitchen.pockets[HOST][1] = next_burger
	var pantry_point := _station_point(Shift.Station.PANTRY)
	var heart_choice := Ingredients.FINDS.find(HEART)
	players[HOST].position = pantry_point
	room.mode = room.Mode.HOST
	room.request_action(Shift.Action.NEXT_SLOT)
	room.request_action(Shift.Action.USE, Vector3.ZERO, heart_choice)
	room.network_tick = 0
	room._physics_process(0.0)
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	var retry_hint := "Selected burger changed. Check your hands and press E again."
	if not _expect(client_view.phase == Shift.Phase.WON and client_view.pantry[HEART] == 1
			and kitchen.active_slots[HOST] == 1
			and client_view.held_item(HOST) == next_burger and kitchen.pockets[HOST][0] == pickled
			and retry_hint in client_view.briefing(HOST, pantry_point, 0, heart_choice)
			and retry_hint not in client_view.briefing(GUEST, pantry_point, 0, heart_choice),
			"a queued slot switch kept both burgers and the shared heart in gear-up (matching toppings: %s)" % matching_toppings):
		return false
	room.request_action(Shift.Action.USE, Vector3.ZERO, heart_choice)
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	client_view.receive(bytes_to_var(var_to_bytes(kitchen.snapshot())))
	return _expect(client_view.pantry[HEART] == 0
			and client_view.held_item(HOST) == Vector2i(next_burger.x, next_burger.y | Ingredients.flag(HEART))
			and kitchen.pockets[HOST][0] == pickled
			and retry_hint not in client_view.briefing(HOST, pantry_point, 0, heart_choice),
			"a fresh pantry press finished the selected Brine King and cleared the retry prompt")


func _station_point(station: int) -> Vector3:
	var offset := Vector3(0, 0.02, 0.91)
	if station in [Shift.Station.STOCK, Shift.Station.PANTRY, Shift.Station.RACK]:
		offset = Vector3(0.74, 0.02, 0)
	elif station in [Shift.Station.CHEESE, Shift.Station.VODKA, Shift.Station.PICKLES, Shift.Station.LETTUCE]:
		offset = Vector3(-0.88, 0.02, 0)
	return Shift.STATIONS[station] + offset


func _use(id: int, station: int, choice := 0) -> void:
	players[id].position = _station_point(station)
	if station == Shift.Station.HANDOFF:
		var action := Shift.Action.SHARE_BREAKOUT_MEAL if kitchen.phase == Shift.Phase.BREAKOUT else Shift.Action.USE_TRAY
		kitchen.act(id, action, Vector3.ZERO, players, kitchen.tray_revision, kitchen.held_item(id), kitchen.active_slots[id])
	else:
		kitchen.act(id, Shift.Action.USE, Vector3.ZERO, players, choice)


func _expect(ok: bool, description: String) -> bool:
	if not ok:
		printerr("FAIL: " + description)
	return ok
