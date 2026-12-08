extends Node3D

const Mutant = preload("res://game/mutant.gd")
const Props = preload("res://game/props.gd")
const Ingredients = preload("res://game/ingredients.gd")
const Weapons = preload("res://game/weapons.gd")
const Scavenge = preload("res://game/scavenge.gd")
const DURATION := 180.0
const COOK_TIME := 3.0
const BURN_TIME := 12.0
const INTERACT_RANGE := 1.45
const COOK_FEEDBACK_TIME := 2.5
const MYSTERY_COST := Ingredients.CATALOG[Ingredients.Kind.MYSTERY_MEAT]["cost"]
const CLASSIC_COST := Ingredients.CATALOG[Ingredients.Kind.BEEF]["cost"]
const CLASSIC_PAY := 19
const MYSTERY_PAY := 32
const PICKLEBACK_RECIPE := (1 << Ingredients.Kind.PICKLES) | (1 << Ingredients.Kind.LETTUCE)
const BRINE_HEART := 1 << Ingredients.Kind.BRINE_HEART
const BRINE_KING_RECIPE := BRINE_HEART | (1 << Ingredients.Kind.PICKLES)
const BRINE_KING := "Brine King"
const BRINE_KING_HEAL := 2
const BRINE_KING_BONUS := 10
const MAX_HEALTH := 3
const SLOT_COUNT := 3
const BITE_RANGE := 0.85
const MYSTERY_MUTATION_CHANCE := 1.0 / 3.0
const MUTANT_CHASE_MAX_Z := 10.29
const BREAKOUT_PURSUIT_MARGIN := 0.35
const BREAKOUT_TIME := 60.0
const BREAKOUT_MIN_RALLY_TIME := 12.0
const RALLY_WARNING_TIME := 5.0
const BREAKOUT_COUNTDOWN := 3.0
const BREAKOUT_BITE_PENALTY := 8.0
const BREAKOUT_BITE_WINDUP := 0.6
const BREAKOUT_RESCUE_BONUS := 2.0
const BREAKOUT_INTERRUPT_STAGGER := 0.4
const BREAKOUT_COUNTER_WINDOW := 0.45
const BITE_DODGE_HINT := "Bite incoming! Back away or slide clear."
const COUNTER_OPEN_HINT := "Counter open! First hit deals +1 damage."
const BREAKOUT_MUTANTS := [Mutant.Kind.SKITTER, Mutant.Kind.BUNSHEE, Mutant.Kind.JAWBREAKER]
const BREAKOUT_SPAWNS := [Vector3(-3.8, 0, 2.7), Vector3(4.35, 0, 2.7), Vector3(0, 0, 3.6)]
const BREAKOUT_SPAWN_AREAS := ["the Break Room", "the Stockroom", "the Pass Tray"]
const EXIT_POINT := Vector3(4.65, 0, 8)
const EXIT_RADIUS := 1.7

enum Phase { READY, OPEN, WON, LOST, BREAKOUT, ESCAPED, BREAKOUT_LOST, BREAKOUT_COUNTDOWN }
enum Action {
	USE, DISCARD, SWING, START, NEXT_SLOT, JUMP, SLIDE, USE_TRAY, USE_PANTRY,
	FINISH_WITH_PICKLES, PICK_UP_BRINE_HEART, SERVE_ORDER, USE_BREAKOUT_WINDOW, SHARE_BREAKOUT_MEAL,
	USE_RACK, RETRY_BREAKOUT, USE_RECIPE_STATION, SERVE_ORDER_ACCEPT_HEART_LOSS, PICK_UP_FIND, USE_GRILL, BUN_MYSTERY,
	BUY_PATTY,
}
enum Item { EMPTY, CLASSIC_RAW, MYSTERY_RAW, CLASSIC_COOKED, MYSTERY_COOKED, CLASSIC_BURGER, MYSTERY_BURGER }
enum GrillOffer { NOTHING, COLLECT, SCRAPE }
enum MysteryRisk { BLOCKED, POSSIBLE, GUARANTEED }
enum Station { NONE = -1, STOCK, MYSTERY, GRILL, BUNS, WINDOW, CHEESE, VODKA, PICKLES, LETTUCE, HANDOFF, PANTRY, RACK }

const NAMES := ["empty hands", "Raw Ground Beef", "Raw Omar's Mystery Meat", "Grilled Ground Beef", "Grilled Omar's Mystery Meat", "Classic Burger", "Mystery Burger"]
const STATIONS := [Vector3(-4.9, 0, -3.65), Vector3(-4.9, 0, -2.0), Vector3(0, 0, -4.4),
	Vector3(4.8, 0, -3.65), Vector3(0, 0, -1.0), Vector3(5.43, 0, -1.35), Vector3(5.43, 0, 0.45),
	Vector3(5.43, 0, 2.25), Vector3(5.43, 0, 4.05), Vector3(0, 0, 5.12), Vector3(-1.36, 0, 8.66), Vector3(-5.72, 0, 8.48)]
const STATION_NAMES := ["Ground Beef  $5", "Omar's Mystery Meat  $2", "Grill", "Buns", "Order Window"]
const MUTANT_SPAWN := Vector3(4.23, 0, -2.4)
const LAB_SPAWN := Vector3(0, 0, 1.25)

var sandbox := false
var rehearsal := false
var exit_drill := false
var phase := Phase.READY
var remaining := DURATION
var cash := 0
var target_cash := 0
var served := 0
var mutants := 0
var special_index := 0
var mutation_rng := RandomNumberGenerator.new()
var message := "Press R to open the kitchen when your crew is ready."
var hands: Dictionary = {}
var toppings: Dictionary = {}
var pockets: Dictionary = {}
var active_slots: Dictionary = {}
var arms: Dictionary = {}
var pantry := PackedByteArray()
var scavenging := Scavenge.new()
var mutation_loot := Scavenge.new()
var tray_item := Vector2i.ZERO
var tray_revision := 0
var cook_feedback: Dictionary = {}
var recovered_burgers: Array[Vector2i] = []
var received_recovery_count := -1
var tray_model: Node3D
var shown_tray := Vector2i.ZERO
var tray_sign: Label3D
var health: Dictionary = {}
var swings: Dictionary = {}
var last_hit_msec: Dictionary = {}
var grill: Array[Dictionary] = []
var enemy: Mutant
var enemy_drops_heart := false
var enemy_health := 0
var enemy_hit_wait := 0.0
var enemy_stagger_left := 0.0
var enemy_counter_open := false
var counter_cue_left := 0.0
var enemy_rescue_bonus_awarded := false
var enemy_pursuit_target := 0
var bite_target := 0
var bite_windup := 0.0
var grill_sign: Label3D
var grill_models: Array[Node3D] = [null, null]
var grill_looks: Array[int] = [-1, -1]
var breakout_left := 0
var breakout_knockouts := 0
var breakout_counter_hits := 0
var breakout_rescue_time := 0.0
var breakout_fight_time := 0.0
var breakout_best_clear_time := INF
var breakout_meal_heal := 0
var breakout_start_health: Dictionary = {}
var breakout_start_tray := Vector2i.ZERO
var breakout_heart_warning := false
var next_mutant_wait := 0.0
var exit_ready := PackedInt32Array()
var exit_crew := PackedInt32Array()
var exit_sign: Label3D
var exit_marker: MeshInstance3D
var spawn_warning: Label3D


func _ready() -> void:
	mutation_rng.randomize()
	pantry.resize(Ingredients.CATALOG.size())
	add_child(scavenging)
	add_child(mutation_loot)
	if not sandbox:
		exit_sign = Label3D.new()
		exit_sign.position = EXIT_POINT + Vector3.UP * 2.1
		exit_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		exit_sign.font_size = 48
		exit_sign.pixel_size = 0.005
		exit_sign.hide()
		add_child(exit_sign)
		var ring := TorusMesh.new()
		ring.outer_radius = EXIT_RADIUS
		ring.inner_radius = EXIT_RADIUS - 0.07
		var marker_material := Props._paint(Color("b6ef54"))
		marker_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		exit_marker = MeshInstance3D.new()
		exit_marker.mesh = ring
		exit_marker.material_override = marker_material
		exit_marker.position = EXIT_POINT + Vector3.UP * 0.04
		exit_marker.hide()
		add_child(exit_marker)
		spawn_warning = Label3D.new()
		spawn_warning.name = "BreakoutSpawnWarning"
		spawn_warning.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		spawn_warning.font_size = 48
		spawn_warning.pixel_size = 0.004
		spawn_warning.modulate = Color("ffc46c")
		spawn_warning.hide()
		add_child(spawn_warning)
	for station in range(STATIONS.size()):
		var point: Vector3 = STATIONS[station]
		var sign_board := Label3D.new()
		sign_board.text = station_name(station).to_upper()
		sign_board.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sign_board.font_size = 44
		sign_board.pixel_size = 0.004 if station >= Station.CHEESE or station == Station.MYSTERY else 0.005
		sign_board.modulate = Color("fff0b9")
		sign_board.position = point + Vector3.UP * (1.83 if station == Station.GRILL else 1.49)
		if station >= Station.CHEESE and station <= Station.LETTUCE:
			_ingredient_sign(sign_board, point, Ingredients.TOPPINGS[station - Station.CHEESE])
		if station == Station.WINDOW:
			sign_board.position.x -= 0.32
		add_child(sign_board)
		if station == Station.GRILL:
			grill_sign = sign_board
		if station == Station.HANDOFF:
			tray_sign = sign_board
		match station:
			Station.STOCK:
				_place_crate(point, Color("aa583e"))
				_show_ingredient(point, Ingredients.Kind.BEEF)
			Station.MYSTERY:
				_place_crate(point, Color("81925b"))
				_show_ingredient(point, Ingredients.Kind.MYSTERY_MEAT)
			Station.BUNS:
				_place_crate(point, Color("bc8448"))
				_show_display(point, Props.bun())
			Station.CHEESE, Station.VODKA, Station.PICKLES, Station.LETTUCE:
				_place_crate(point, Color("68615b"))
				_show_ingredient(point, Ingredients.TOPPINGS[station - Station.CHEESE])
			Station.HANDOFF:
				_place_crate(point, Color("6d484b"))
			Station.PANTRY:
				_place_crate(point, Color("435765"))
				_show_ingredient(point, Ingredients.Kind.BASEMENT_EGG)
			Station.RACK:
				_weapon_rack(point)


func reset() -> void:
	phase = Phase.READY
	rehearsal = false
	exit_drill = false
	remaining = DURATION
	cash = 0
	target_cash = 0
	served = 0
	mutants = 0
	special_index = 0
	grill.clear()
	hands.clear()
	toppings.clear()
	pockets.clear()
	active_slots.clear()
	arms.clear()
	pantry.fill(0)
	scavenging.reset()
	mutation_loot.reset()
	breakout_left = 0
	breakout_knockouts = 0
	breakout_counter_hits = 0
	breakout_rescue_time = 0.0
	breakout_fight_time = 0.0
	breakout_best_clear_time = INF
	breakout_meal_heal = 0
	breakout_start_health.clear()
	breakout_start_tray = Vector2i.ZERO
	breakout_heart_warning = false
	next_mutant_wait = 0.0
	exit_ready.clear()
	exit_crew.clear()
	_set_tray(Vector2i.ZERO)
	cook_feedback.clear()
	recovered_burgers.clear()
	received_recovery_count = -1
	health.clear()
	swings.clear()
	last_hit_msec.clear()
	_clear_enemy()
	message = "Press R to open the kitchen when your crew is ready."


func add_player(id: int) -> void:
	hands[id] = Item.EMPTY
	pockets[id] = [Vector2i.ZERO, Vector2i.ZERO, Vector2i.ZERO]
	active_slots[id] = 0
	health[id] = MAX_HEALTH


func remove_player(id: int) -> void:
	hands.erase(id)
	toppings.erase(id)
	pockets.erase(id)
	active_slots.erase(id)
	arms.erase(id)
	health.erase(id)
	breakout_start_health.erase(id)
	swings.erase(id)
	last_hit_msec.erase(id)
	cook_feedback.erase(id)
	if bite_target == id:
		bite_target = 0
		bite_windup = 0.0
	var rally_index := exit_crew.find(id)
	if rally_index >= 0:
		exit_crew.remove_at(rally_index)


func recover_departing_supplies(id: int) -> void:
	var refund_note := _refund_departing_weapon(id)
	var meal_note := _recover_departing_burgers(id)
	var notes := PackedStringArray()
	for note in [refund_note, meal_note]:
		if not note.is_empty():
			notes.append(note)
	if not notes.is_empty():
		message = " ".join(notes)


func _refund_departing_weapon(id: int) -> String:
	if phase != Phase.WON or sandbox:
		return ""
	var weapon: Dictionary = Weapons.CATALOG[weapon_for(id)]
	if weapon.price > 0:
		cash += weapon.price
		return "A departing cook's %s returned $%d to the till." % [weapon.name, weapon.price]
	return ""


func _recover_departing_burgers(id: int) -> String:
	var rescue_meal := phase in [Phase.BREAKOUT_COUNTDOWN, Phase.BREAKOUT] and _breakout_meal_slot_open()
	if not hands.has(id) or (phase not in [Phase.OPEN, Phase.WON] and not rescue_meal):
		return ""
	var items: Array = pockets[id].duplicate()
	items.push_front(Vector2i(hands[id], toppings.get(id, 0)))
	var queued := recovered_burgers.size()
	var tray_note := "A departing cook's Brine King is ready on the Pass Tray."
	for item: Vector2i in items:
		if not _is_brine_king(item.x, item.y):
			continue
		if rescue_meal:
			_set_tray(item)
			breakout_start_tray = item
			return tray_note
		recovered_burgers.append(item)
	if recovered_burgers.size() == queued:
		return ""
	if _refill_recovered_tray():
		return tray_note
	return "A departing cook's Brine King is saved. Clear the Pass Tray to collect it."


func _start(players: Dictionary) -> void:
	reset()
	phase = Phase.OPEN
	cash = 12 + 6 * players.size()
	target_cash = 54 + 12 * players.size()
	for id in players:
		add_player(id)
	message = "Grill a patty, add a bun, then add toppings or serve at the window."
	if sandbox:
		cash = 999
		message = "Choose a specimen or practice at any kitchen station."


func prepare_rehearsal(players: Dictionary) -> void:
	_start(players)
	rehearsal = true
	phase = Phase.WON
	cash = target_cash
	_set_tray(Vector2i(Item.CLASSIC_BURGER, BRINE_KING_RECIPE))
	message = "Breakout rehearsal. Choose a weapon or head straight to the Order Window."


func prepare_exit_drill() -> bool:
	if not rehearsal or (phase != Phase.WON and not can_repeat_exit_drill()):
		return false
	exit_drill = true
	_queue_breakout()
	return true


func can_repeat_exit_drill() -> bool:
	return rehearsal and exit_drill and phase in [Phase.ESCAPED, Phase.BREAKOUT_LOST]


func can_retry_breakout() -> bool:
	return not exit_drill and phase in [Phase.BREAKOUT_LOST, Phase.ESCAPED]


func act(id: int, action: int, aim: Vector3, players: Dictionary, choice := 0, expected_item := Vector2i.ZERO, expected_slot := -1) -> void:
	if not players.has(id):
		return
	if action == Action.START and id == 1 and (sandbox or phase not in [Phase.OPEN, Phase.BREAKOUT_COUNTDOWN, Phase.BREAKOUT]):
		if rehearsal:
			prepare_rehearsal(players)
		else:
			_start(players)
	var player: CharacterBody3D = players[id]
	if action == Action.PICK_UP_BRINE_HEART:
		_take_brine_heart(player.position)
		return
	if action == Action.PICK_UP_FIND:
		if phase == Phase.OPEN and choice == scavenging.drop_kind:
			_take_scavenged_find(player.position)
		return
	if action in [Action.SERVE_ORDER, Action.SERVE_ORDER_ACCEPT_HEART_LOSS]:
		if (phase == Phase.OPEN and nearby_station(player.position) == Station.WINDOW
				and _check_window_item(id, expected_item, expected_slot)):
			var payout := order_offer(id)
			if payout > 0 and payout != choice:
				_note_cook_action(id, "Order payout changed. Check the new offer and press E again.", Station.WINDOW)
			elif action == Action.SERVE_ORDER and order_risks_brine_heart(payout):
				_note_cook_action(id, "Pickleback is still carrying its Brine Heart. Check the offer and press E again.", Station.WINDOW)
			else:
				_interact(id, Station.WINDOW, 0)
		return
	if action == Action.USE_BREAKOUT_WINDOW:
		if (phase in [Phase.WON, Phase.BREAKOUT_COUNTDOWN, Phase.BREAKOUT]
				and nearby_station(player.position) == Station.WINDOW and _check_window_item(id, expected_item, expected_slot)):
			_use_breakout_window(id, choice == 1)
		return
	if action == Action.RETRY_BREAKOUT:
		if can_retry_breakout() and id == 1 and nearby_station(player.position) == Station.WINDOW:
			_queue_breakout()
		return
	if action == Action.BUY_PATTY:
		if (phase != Phase.OPEN or choice not in [Station.STOCK, Station.MYSTERY]
				or nearby_station(player.position) != choice):
			return
		if expected_slot != active_slots[id] or expected_item != held_item(id):
			_note_cook_action(id, "Your hands or slot changed. Check the crate and press E again.", choice)
			return
		if cook_feedback.get(id, {}).get("station") == choice:
			cook_feedback.erase(id)
		_interact(id, choice, 0)
		return
	if action == Action.USE_GRILL:
		if phase != Phase.OPEN or nearby_station(player.position) != Station.GRILL:
			return
		if expected_slot != active_slots[id] or expected_item != held_item(id):
			_note_cook_action(id, "Selected item changed. Check your hands and press E again.", Station.GRILL)
			return
		if expected_item.x == Item.EMPTY and choice != grill_offer():
			_note_cook_action(id, "Grill changed. Check it and press E again.", Station.GRILL)
			return
		if cook_feedback.get(id, {}).get("station") == Station.GRILL:
			cook_feedback.erase(id)
		_use_grill(id, expected_item.x)
		return
	if action in [Action.USE_RECIPE_STATION, Action.BUN_MYSTERY]:
		var station := Station.BUNS if action == Action.BUN_MYSTERY else choice
		if (phase != Phase.OPEN or station not in [Station.BUNS, Station.CHEESE, Station.VODKA, Station.PICKLES, Station.LETTUCE]
				or nearby_station(player.position) != station):
			return
		if expected_slot != active_slots[id] or expected_item != held_item(id):
			var food := "patty" if station == Station.BUNS else "burger"
			_note_cook_action(id, "Selected %s changed. Check your hands and press E again." % food, station)
			return
		if station == Station.BUNS:
			if expected_item.x == Item.MYSTERY_COOKED and (action != Action.BUN_MYSTERY or choice != mystery_bun_risk()):
				_note_cook_action(id, "Mutation risk changed. Check the Buns prompt and press E again.", station)
				return
			if cook_feedback.get(id, {}).get("station") == station:
				cook_feedback.erase(id)
		_interact(id, station, 0)
		return
	if action in [Action.USE_TRAY, Action.SHARE_BREAKOUT_MEAL] and nearby_station(player.position) != Station.HANDOFF:
		return
	if action == Action.USE_TRAY:
		if phase in [Phase.OPEN, Phase.WON]:
			_use_tray(id, choice, expected_item, expected_slot)
		elif (phase in [Phase.BREAKOUT_COUNTDOWN, Phase.BREAKOUT] and not exit_drill
				and _is_brine_king(expected_item.x, expected_item.y)):
			if tray_holds_ordinary_item() or _breakout_meal_slot_open():
				_use_tray(id, choice, expected_item, expected_slot)
				if _is_brine_king(tray_item.x, tray_item.y):
					breakout_start_tray = tray_item
			elif choice != tray_revision and _is_brine_king(tray_item.x, tray_item.y) and held_item(id) == expected_item:
				_note_cook_action(id, "The Pass Tray already has a Brine King. Yours is still in your hands.", Station.HANDOFF)
		return
	if action == Action.USE_PANTRY:
		if phase not in [Phase.OPEN, Phase.WON] or nearby_station(player.position) != Station.PANTRY:
			return
		if expected_slot != active_slots[id] or expected_item != held_item(id):
			_note_cook_action(id, "Selected burger changed. Check your hands and press E again.", Station.PANTRY)
			return
		if (phase == Phase.OPEN or (choice == Ingredients.FINDS.find(Ingredients.Kind.BRINE_HEART)
				and _can_add_brine_heart(id))):
			_interact(id, Station.PANTRY, choice)
		return
	if action == Action.FINISH_WITH_PICKLES:
		var item := held_item(id)
		if (phase == Phase.WON and nearby_station(player.position) == Station.PICKLES
				and item.x == Item.CLASSIC_BURGER and (item.y & Ingredients.flag(Ingredients.Kind.PICKLES)) == 0):
			if expected_slot != active_slots[id] or expected_item != item:
				_note_cook_action(id, "Selected burger changed. Check your hands and press E again.", Station.PICKLES)
			elif not _can_add_gear_up_pickles(id):
				_note_cook_action(id, "No Brine Heart available. Your Classic is still in hand.", Station.PICKLES)
			elif gear_up_pickle_shortfall() > 0:
				_note_cook_action(id, "The till can't cover Dill Pickles.", Station.PICKLES)
			else:
				_interact(id, Station.PICKLES, 0)
		return
	if action == Action.USE_RACK:
		if phase in [Phase.OPEN, Phase.WON] and nearby_station(player.position) == Station.RACK:
			_buy_weapon(id, choice)
		return
	if action == Action.USE and _take_brine_heart(player.position):
		return
	if phase == Phase.WON:
		if action == Action.NEXT_SLOT:
			_cycle_inventory(id)
		elif action == Action.USE:
			match nearby_station(player.position):
				Station.RACK:
					_buy_weapon(id, choice)
				Station.WINDOW:
					_use_breakout_window(id)
		return
	if phase in [Phase.BREAKOUT_COUNTDOWN, Phase.BREAKOUT] and action == Action.USE:
		if nearby_station(player.position) == Station.WINDOW:
			_use_breakout_window(id)
		return
	if phase in [Phase.BREAKOUT_COUNTDOWN, Phase.BREAKOUT] and action == Action.NEXT_SLOT and not exit_drill:
		_cycle_inventory(id)
		return
	if phase == Phase.BREAKOUT:
		if action == Action.SWING:
			_swing(id, player.position, aim)
		elif action == Action.SHARE_BREAKOUT_MEAL:
			_share_breakout_meal(id, choice)
		return
	if phase != Phase.OPEN:
		return
	match action:
		Action.USE:
			if not _take_scavenged_find(player.position):
				_interact(id, nearby_station(player.position), choice)
		Action.DISCARD:
			if hands[id] != Item.EMPTY:
				_empty_hands(id)
				message = "Ingredient tossed."
		Action.SWING:
			_swing(id, player.position, aim)
		Action.NEXT_SLOT:
			_cycle_inventory(id)


func can_pick_up_brine_heart(point: Vector3) -> bool:
	return phase in [Phase.OPEN, Phase.WON] and mutation_loot.can_take(point)


func can_pick_up_find(point: Vector3) -> bool:
	return phase == Phase.OPEN and scavenging.can_take(point)


func _take_scavenged_find(point: Vector3) -> bool:
	var found := scavenging.take(point)
	if found == Scavenge.NO_DROP:
		return false
	pantry[found] = mini(255, int(pantry[found]) + 1)
	var ingredient: Dictionary = Ingredients.CATALOG[found]
	message = "%s (%s) sent to the crew pantry." % [ingredient.name, Ingredients.TIERS[ingredient.tier]]
	return true


func _take_brine_heart(point: Vector3) -> bool:
	if not can_pick_up_brine_heart(point):
		return false
	mutation_loot.take(point)
	breakout_heart_warning = false
	var heart := Ingredients.Kind.BRINE_HEART
	pantry[heart] = mini(255, int(pantry[heart]) + 1)
	message = "Brine Heart sent to the pantry. Add it and Dill Pickles to a Classic for the legendary Brine King."
	return true


func _cycle_inventory(id: int) -> void:
	var slots: Array = pockets[id]
	var selected: int = active_slots[id]
	slots[selected] = Vector2i(hands[id], toppings.get(id, 0))
	selected = (selected + 1) % SLOT_COUNT
	active_slots[id] = selected
	_set_held(id, slots[selected])
	slots[selected] = Vector2i.ZERO


func _set_held(id: int, item: Vector2i) -> void:
	hands[id] = item.x
	if item.y == 0:
		toppings.erase(id)
	else:
		toppings[id] = item.y


func nearby_station(point: Vector3) -> int:
	var nearest := Station.NONE
	var distance := INTERACT_RANGE
	for station in range(STATIONS.size()):
		var gap := point.distance_to(STATIONS[station])
		if gap < distance:
			distance = gap
			nearest = station
	return nearest


func browse_pantry(choice: int, step: int) -> int:
	var slot_count := Ingredients.FINDS.size()
	var next := posmod(choice + step, slot_count)
	if not sandbox:
		for offset in range(slot_count):
			var candidate := posmod(next + offset * step, slot_count)
			if pantry[Ingredients.FINDS[candidate]] > 0:
				return candidate
	return next


func station_name(station: int, show_risk := true) -> String:
	if station == Station.PANTRY:
		return "Loot Pantry"
	if station == Station.RACK:
		return "Weapon Rack"
	if station == Station.HANDOFF:
		return "Pass Tray (%s)" % ("empty" if tray_item.x == Item.EMPTY else _item_name(tray_item.x, tray_item.y))
	if station < Station.CHEESE:
		return STATION_NAMES[station]
	var ingredient: Dictionary = Ingredients.CATALOG[Ingredients.TOPPINGS[station - Station.CHEESE]]
	var source := "$%d" % ingredient.cost if ingredient.tier == Ingredients.Tier.COMMON else "Loot stock: %d" % pantry[Ingredients.TOPPINGS[station - Station.CHEESE]]
	return "%s  %s%s" % [ingredient.name, source, "  ·  RISKY" if show_risk and ingredient.risk > 0.0 else ""]


func _interact(id: int, station: int, choice: int) -> void:
	var held: int = hands[id]
	match station:
		Station.STOCK, Station.MYSTERY:
			var cost := CLASSIC_COST if station == Station.STOCK else MYSTERY_COST
			if held != Item.EMPTY:
				message = "Your hands are full. Q tosses what you're carrying."
			elif cash < cost:
				message = "The till can't cover that patty."
			else:
				if not sandbox:
					cash -= cost
				hands[id] = Item.CLASSIC_RAW if station == Station.STOCK else Item.MYSTERY_RAW
				message = "Patty picked up. Take it to the grill."
		Station.GRILL:
			_use_grill(id, held)
		Station.BUNS:
			if held == Item.CLASSIC_COOKED:
				hands[id] = Item.CLASSIC_BURGER
				message = "Classic burger ready. Serve it at the order window."
			elif held == Item.MYSTERY_COOKED:
				_assemble_mystery(id)
			else:
				message = "Bring a cooked patty here to add a bun."
		Station.WINDOW:
			if held in [Item.CLASSIC_BURGER, Item.MYSTERY_BURGER]:
				var mask: int = toppings.get(id, 0)
				var payout := _order_payout(held, mask)
				var legendary := _is_brine_king(held, mask)
				var matched := _matches_special(mask)
				if matched:
					special_index = (special_index + 1) % Ingredients.SPECIALS.size()
				_empty_hands(id)
				if not sandbox:
					cash += payout
				served += 1
				var order := "Special served!" if matched else "Order served."
				if legendary:
					order = "Legendary Brine King special served!" if matched else "Legendary Brine King served!"
				message = order + (" Practice payout: $%d." if sandbox else " The till gains $%d.") % payout
				if not sandbox and cash >= target_cash:
					_finish_shift_win()
			else:
				message = "The customer is waiting for a finished burger."
		Station.CHEESE, Station.VODKA, Station.PICKLES, Station.LETTUCE:
			_add_topping(id, held, Ingredients.TOPPINGS[station - Station.CHEESE], station)
		Station.PANTRY:
			if choice >= 0 and choice < Ingredients.FINDS.size():
				if cook_feedback.get(id, {}).get("station") == Station.PANTRY:
					cook_feedback.erase(id)
				_add_topping(id, held, Ingredients.FINDS[choice], station)
		Station.RACK:
			_buy_weapon(id, choice)


func weapon_for(id: int) -> int:
	return arms.get(id, Weapons.Kind.SPATULA)


func rack_shortfall(choice: int) -> int:
	if sandbox:
		return 0
	var price: int = Weapons.CATALOG[Weapons.STOCK[choice]].price
	var reserve := MYSTERY_COST if phase == Phase.OPEN else 0
	return maxi(0, price + reserve - cash)


func _buy_weapon(id: int, choice: int) -> void:
	if choice < 0 or choice >= Weapons.STOCK.size():
		return
	var kind: int = Weapons.STOCK[choice]
	var weapon: Dictionary = Weapons.CATALOG[kind]
	if cook_feedback.get(id, {}).get("station") == Station.RACK:
		cook_feedback.erase(id)
	if weapon_for(id) == kind:
		message = "%s is already equipped." % weapon.name
	elif rack_shortfall(choice) > 0:
		var denial := "The till can't cover %s ($%d)" % [weapon.name, weapon.price]
		if phase == Phase.OPEN:
			denial += " and the $%d patty reserve" % MYSTERY_COST
		_note_cook_action(id, denial + ".", Station.RACK)
	else:
		arms[id] = kind
		if not sandbox:
			cash -= weapon.price
		message = "%s equipped. Left-click to attack." % weapon.name


func _set_tray(item: Vector2i) -> void:
	tray_item = item
	tray_revision += 1


func _use_tray(id: int, expected_revision: int, expected_item: Vector2i, expected_slot: int) -> void:
	if not _check_tray_revision(id, expected_revision):
		return
	var held := held_item(id)
	if expected_slot != active_slots[id] or held != expected_item:
		_note_cook_action(id, "Selected item changed. Check your hands and press E again.", Station.HANDOFF)
		return
	var incoming := tray_item
	if incoming.x == Item.EMPTY and held.x == Item.EMPTY:
		_note_cook_action(id, "The pass tray is empty.", Station.HANDOFF)
		return
	_set_tray(held)
	_set_held(id, incoming)
	var note: String
	if incoming.x == Item.EMPTY:
		note = "%s left on the pass tray." % _item_name(tray_item.x, tray_item.y)
	elif held.x == Item.EMPTY:
		note = "%s collected from the pass tray." % _item_name(incoming.x, incoming.y)
		if _refill_recovered_tray():
			note += " A recovered Brine King is ready on the tray."
	else:
		note = "Swapped %s for %s at the Pass Tray." % [_item_name(tray_item.x, tray_item.y), _item_name(incoming.x, incoming.y)]
	_note_cook_action(id, note)


func _check_tray_revision(id: int, expected_revision: int) -> bool:
	if expected_revision == tray_revision:
		return true
	_note_cook_action(id, "The Pass Tray changed. Check it and press E again.", Station.HANDOFF)
	return false


func _note_cook_action(id: int, text: String, station := Station.NONE) -> void:
	cook_feedback[id] = {"text": text, "time": COOK_FEEDBACK_TIME, "station": station}


func _refill_recovered_tray() -> bool:
	if tray_item != Vector2i.ZERO or recovered_burgers.is_empty():
		return false
	_set_tray(recovered_burgers.pop_front())
	return true


func _add_topping(id: int, held: int, kind: int, station: int) -> void:
	var ingredient: Dictionary = Ingredients.CATALOG[kind]
	var mask: int = toppings.get(id, 0)
	var bit := Ingredients.flag(kind)
	if held not in [Item.CLASSIC_BURGER, Item.MYSTERY_BURGER]:
		message = "Bring a burger with a bun to add %s." % ingredient.name
		return
	if mask & bit:
		message = "This burger already has %s." % ingredient.name
		return
	if kind == Ingredients.Kind.BRINE_HEART and held != Item.CLASSIC_BURGER:
		message = "Save the Brine Heart for a Classic Burger."
		return
	var next_mask := mask | bit
	var intentional := (phase == Phase.OPEN and held == Item.CLASSIC_BURGER
		and (bit & PICKLEBACK_RECIPE) != 0 and _is_pickleback_recipe(next_mask))
	if intentional and not _pickleback_blocker().is_empty():
		_note_cook_action(id, "Your burger is saved. Press E again when the recipe is ready.", station)
		return
	if not sandbox or kind == Ingredients.Kind.BRINE_HEART:
		if pantry[kind] > 0:
			pantry[kind] -= 1
		elif ingredient.tier != Ingredients.Tier.COMMON:
			if kind == Ingredients.Kind.BRINE_HEART:
				_note_cook_action(id, "No Brine Heart in stock. Add Dill Pickles and Shredded Lettuce to a Classic to summon Pickleback.", Station.PANTRY)
			else:
				message = "No %s in stock. Find it around the shack or fight pests." % ingredient.name
			return
		elif cash < ingredient.cost:
			message = "The till can't cover %s." % ingredient.name
			return
		else:
			cash -= ingredient.cost
	if cook_feedback.get(id, {}).get("station") == station:
		cook_feedback.erase(id)
	if intentional or (enemy == null and ingredient.risk > 0.0 and mutation_rng.randf() < ingredient.risk):
		var mutant: int = Mutant.Kind.PICKLEBACK if intentional else ingredient.mutant
		_empty_hands(id)
		mutants += 1
		_release_mutant(MUTANT_SPAWN, mutant)
		enemy_drops_heart = intentional
		message = "Pickleback is loose! Flatten it for a Brine Heart." if intentional else "%s made a %s!" % [ingredient.name, Mutant.NAMES[mutant]]
		return
	toppings[id] = next_mask
	message = "%s added. Stack another topping or serve it." % ingredient.name
	if _is_brine_king(held, next_mask) and not _is_brine_king(held, mask):
		message = "Legendary Brine King crafted! Save it on the Pass Tray for the breakout"
		message += " or serve it for a $%d bonus." % BRINE_KING_BONUS if phase == Phase.OPEN else "."


func _can_add_brine_heart(id: int) -> bool:
	var item := held_item(id)
	return item.x == Item.CLASSIC_BURGER and (item.y & BRINE_HEART) == 0


func _needs_brine_topping(id: int, topping: int) -> bool:
	var held: int = hands.get(id, Item.EMPTY)
	var mask: int = toppings.get(id, 0)
	return not _is_brine_king(held, mask) and _is_brine_king(held, mask | Ingredients.flag(topping))


func gear_up_pickle_shortfall() -> int:
	if sandbox or pantry[Ingredients.Kind.PICKLES] > 0:
		return 0
	return maxi(0, int(Ingredients.CATALOG[Ingredients.Kind.PICKLES].cost) - cash)


func _can_add_gear_up_pickles(id: int) -> bool:
	var item := held_item(id)
	return (item.x == Item.CLASSIC_BURGER and (item.y & Ingredients.flag(Ingredients.Kind.PICKLES)) == 0
		and ((item.y & BRINE_HEART) != 0 or pantry[Ingredients.Kind.BRINE_HEART] > 0
			or mutation_loot.drop_kind == Ingredients.Kind.BRINE_HEART))


func _is_pickleback_recipe(mask: int) -> bool:
	return (mask & PICKLEBACK_RECIPE) == PICKLEBACK_RECIPE and (mask & BRINE_HEART) == 0


func _topping_risk_hint(kind: int, held: int, mask: int) -> String:
	var ingredient: Dictionary = Ingredients.CATALOG[kind]
	if ingredient.risk <= 0.0 or held not in [Item.CLASSIC_BURGER, Item.MYSTERY_BURGER] or mask & Ingredients.flag(kind):
		return ""
	if not sandbox and pantry[kind] == 0 and (ingredient.tier != Ingredients.Tier.COMMON or cash < ingredient.cost):
		return ""
	if enemy != null:
		return "\nMutation blocked while a mutant is loose"
	return "\n%d%% chance to summon %s" % [roundi(ingredient.risk * 100.0), Mutant.NAMES[ingredient.mutant]]


func _pickleback_blocker() -> String:
	if enemy != null:
		return "Defeat %s before the next Pickleback summon." % Mutant.NAMES[enemy.kind]
	if mutation_loot.drop_kind != Scavenge.NO_DROP:
		return "Collect the Brine Heart in %s before summoning another Pickleback." % room_location(mutation_loot.drop_position)
	return ""


func _is_brine_king(item: int, mask: int) -> bool:
	return item == Item.CLASSIC_BURGER and (mask & BRINE_KING_RECIPE) == BRINE_KING_RECIPE


func _item_name(item: int, mask: int) -> String:
	return BRINE_KING if _is_brine_king(item, mask) else NAMES[item]


func _matches_special(mask: int) -> bool:
	return bool(mask & Ingredients.flag(Ingredients.SPECIALS[special_index]))


func held_item(id: int) -> Vector2i:
	return Vector2i(hands.get(id, Item.EMPTY), toppings.get(id, 0))


func order_offer(id: int) -> int:
	var item := held_item(id)
	return _order_payout(item.x, item.y) if item.x in [Item.CLASSIC_BURGER, Item.MYSTERY_BURGER] else 0


func order_clears_shift(payout: int) -> bool:
	return not sandbox and payout > 0 and cash + payout >= target_cash


func order_risks_brine_heart(payout: int) -> bool:
	return enemy_drops_heart and order_clears_shift(payout)


func _order_payout(item: int, mask: int) -> int:
	var payout := (CLASSIC_PAY if item == Item.CLASSIC_BURGER else MYSTERY_PAY) + Ingredients.topping_value(mask)
	if _is_brine_king(item, mask):
		payout += BRINE_KING_BONUS
	if _matches_special(mask):
		payout += Ingredients.SPECIAL_BONUS
	return payout


func _empty_hands(id: int) -> void:
	hands[id] = Item.EMPTY
	toppings.erase(id)


func _use_grill(id: int, held: int) -> void:
	if held in [Item.CLASSIC_RAW, Item.MYSTERY_RAW] and grill.size() < 2:
		grill.append({"item": held, "time": 0.0})
		_empty_hands(id)
		message = "Patty on the grill. Come back when it says READY."
	elif held == Item.EMPTY:
		var index := _grill_pickup_index()
		if index < 0:
			message = "Nothing ready yet."
			return
		var slot := grill[index]
		grill.remove_at(index)
		if slot.time >= BURN_TIME:
			message = "Scraped off a burnt patty."
		else:
			hands[id] = Item.CLASSIC_COOKED if slot.item == Item.CLASSIC_RAW else Item.MYSTERY_COOKED
			message = "Cooked patty picked up. Find the bun station."
	else:
		message = "The grill needs a free slot, or empty hands to collect a patty."


func _grill_pickup_index() -> int:
	var burnt_index := -1
	for index in range(grill.size()):
		var cook_time: float = grill[index].time
		if cook_time >= BURN_TIME:
			if burnt_index < 0:
				burnt_index = index
		elif cook_time >= COOK_TIME:
			return index
	return burnt_index


func grill_offer() -> int:
	var index := _grill_pickup_index()
	if index < 0:
		return GrillOffer.NOTHING
	return GrillOffer.SCRAPE if grill[index].time >= BURN_TIME else GrillOffer.COLLECT


func _grill_prompt(held: int) -> String:
	if held in [Item.CLASSIC_RAW, Item.MYSTERY_RAW]:
		return "E  Place patty on the grill" if grill.size() < 2 else "Grill is full."
	if held != Item.EMPTY:
		return "Select an empty slot to collect a patty."
	match grill_offer():
		GrillOffer.COLLECT:
			return "E  Collect ready patty"
		GrillOffer.SCRAPE:
			return "E  Scrape burnt patty"
	return "Grill is empty." if grill.is_empty() else "Wait for a patty to finish."


func mystery_bun_risk() -> int:
	if enemy != null:
		return MysteryRisk.BLOCKED
	return MysteryRisk.GUARANTEED if mutants == 0 else MysteryRisk.POSSIBLE


func _assemble_mystery(id: int) -> void:
	# Make the first experiment show the hook. Later experiments risk a 1-in-3 mutation.
	var risk := mystery_bun_risk()
	if risk == MysteryRisk.GUARANTEED or (risk == MysteryRisk.POSSIBLE and mutation_rng.randf() < MYSTERY_MUTATION_CHANCE):
		_empty_hands(id)
		var kind := Mutant.Kind.SKITTER if mutants == 0 else mutation_rng.randi_range(0, Mutant.NAMES.size() - 1)
		mutants += 1
		_release_mutant(MUTANT_SPAWN, kind)
		message = "%s is loose! Aim and left-click to swing your spatula." % Mutant.NAMES[kind]
	else:
		hands[id] = Item.MYSTERY_BURGER
		message = "Mystery burger ready. It's probably fine."


func can_swing() -> bool:
	return phase in [Phase.OPEN, Phase.BREAKOUT]


func swing_recovering(id: int) -> bool:
	return Time.get_ticks_msec() < int(swings.get(id, 0))


func _swing(id: int, point: Vector3, aim: Vector3) -> void:
	var now := Time.get_ticks_msec()
	if not aim.is_finite() or now < int(swings.get(id, 0)):
		return
	var weapon: Dictionary = Weapons.CATALOG[weapon_for(id)]
	swings[id] = now + int(weapon.cooldown)
	var pest := scavenging.pest
	var burger_reachable := enemy != null and _in_reach(point, enemy.position, aim, weapon.reach)
	var pest_reachable := pest != null and _in_reach(point, pest.position, aim, weapon.reach)
	if pest_reachable and (not burger_reachable or pest.position.distance_squared_to(point) < enemy.position.distance_squared_to(point)):
		message = scavenging.hit(weapon.damage)
		last_hit_msec[id] = now + 1
		return
	if not burger_reachable:
		return
	last_hit_msec[id] = now + 1
	var damage := int(weapon.damage)
	if enemy_counter_open:
		enemy_counter_open = false
		damage += 1
		if phase == Phase.BREAKOUT:
			breakout_counter_hits += 1
		_note_cook_action(id, "Counter hit! +1 damage.")
	enemy_health = maxi(0, enemy_health - damage)
	var interrupted_bite := phase == Phase.BREAKOUT and bite_target != 0 and bite_target != id
	var rescue_bonus := 0.0
	if interrupted_bite:
		var bonus_note := ""
		if not enemy_rescue_bonus_awarded:
			enemy_rescue_bonus_awarded = true
			rescue_bonus = BREAKOUT_RESCUE_BONUS
			remaining += rescue_bonus
			breakout_rescue_time += rescue_bonus
			bonus_note = " +%ds for the crew." % int(rescue_bonus)
		_note_cook_action(bite_target, "A teammate stopped the bite aimed at you." + bonus_note)
		_note_cook_action(id, "You stopped a bite on a teammate." + bonus_note)
	if enemy_health <= 0:
		var specimen: String = Mutant.NAMES[enemy.kind]
		if phase == Phase.BREAKOUT:
			_clear_enemy()
			breakout_left -= 1
			if breakout_left == 0:
				remaining = maxf(remaining, BREAKOUT_MIN_RALLY_TIME + rescue_bonus)
				message = "Run to the Stockroom exit together!"
			else:
				next_mutant_wait = 1.5
				message = "%s flattened! Another is coming." % specimen
			return
		var dropped := enemy_drops_heart
		if dropped:
			mutation_loot.drop_loot(Ingredients.Kind.BRINE_HEART, enemy.position)
		_clear_enemy()
		if not sandbox:
			cash += 7
		message = "%s flattened." % specimen if sandbox else "%s flattened. $7 cleanup bonus!" % specimen
		if dropped:
			message += " Pick up its Brine Heart with E."
	else:
		enemy.hurt_pose = maxf(enemy.hurt_pose, 0.22)
		if interrupted_bite:
			bite_target = 0
			bite_windup = 0.0
			enemy_stagger_left = BREAKOUT_INTERRUPT_STAGGER
			enemy.hurt_pose = BREAKOUT_INTERRUPT_STAGGER
			enemy_hit_wait = Mutant.BITE_DELAYS[enemy.kind]
			message = "Bite interrupted!"
		elif phase == Phase.BREAKOUT:
			message = "WHACK!"
		else:
			message = "WHACK! %s has %d HP left." % [Mutant.NAMES[enemy.kind], enemy_health]


func _in_reach(from: Vector3, to: Vector3, aim: Vector3, reach: float) -> bool:
	var offset := to - from
	var horizontal := Vector3(offset.x, 0, offset.z)
	return offset.length() <= reach and aim.normalized().dot(horizontal.normalized()) >= 0.5 and _clear_path(from, to)


func tick(delta: float, players: Dictionary, respawn: Callable) -> void:
	for id in cook_feedback.keys():
		var note: Dictionary = cook_feedback[id]
		note.time -= delta
		if note.time <= 0.0:
			cook_feedback.erase(id)
	if phase == Phase.BREAKOUT_COUNTDOWN:
		remaining = maxf(0.0, remaining - delta)
		if remaining == 0.0:
			_start_breakout()
		return
	if phase == Phase.BREAKOUT:
		_tick_breakout(delta, players, respawn)
		return
	if phase != Phase.OPEN:
		return
	if not sandbox:
		remaining = maxf(0.0, remaining - delta)
	for slot in grill:
		slot.time = minf(slot.time + delta, BURN_TIME)
	if enemy != null:
		_tick_enemy(delta, players, respawn)
	var bitten := scavenging.tick(delta, players, not sandbox)
	if bitten != 0:
		_bite(bitten, respawn)
	if sandbox:
		return
	if cash >= target_cash:
		_finish_shift_win()
	elif remaining <= 0.0:
		_finish(Phase.LOST, "SHIFT FAILED. You closed $%d short." % (target_cash - cash))
	elif cash < MYSTERY_COST and grill.is_empty() and enemy == null and tray_item.x == Item.EMPTY and _all_inventory_empty():
		_finish(Phase.LOST, "SHIFT FAILED. The till is too low to buy a patty.")


func _check_window_item(id: int, expected_item: Vector2i, expected_slot: int) -> bool:
	if expected_slot != active_slots[id] or expected_item != held_item(id):
		_note_cook_action(id, "Selected burger changed. Check your hands and press E again.", Station.WINDOW)
		return false
	if cook_feedback.get(id, {}).get("station") == Station.WINDOW:
		cook_feedback.erase(id)
	return true


func _use_breakout_window(id: int, accept_heart_loss := false) -> void:
	if phase == Phase.WON:
		if sandbox:
			return
		if id == 1:
			if accept_heart_loss and not can_confirm_breakout_without_heart():
				_note_cook_action(id, "Brine King prep changed. Check the pantry and Pass Tray, then press E again.", Station.WINDOW)
				return
			if not accept_heart_loss and _breakout_would_leave_heart():
				breakout_heart_warning = true
				return
		if _can_load_breakout_meal(id):
			_load_breakout_meal(id)
		if id == 1:
			_queue_breakout()
	elif can_load_first_breakout_meal(id):
		_load_breakout_meal(id)
		breakout_start_tray = tray_item


func _breakout_would_leave_heart() -> bool:
	return (mutation_loot.drop_kind == Ingredients.Kind.BRINE_HEART
		and not _is_brine_king(tray_item.x, tray_item.y) and not _can_load_breakout_meal(1))


func can_confirm_breakout_without_heart() -> bool:
	return phase == Phase.WON and breakout_heart_warning and _breakout_would_leave_heart()


func _can_load_breakout_meal(id: int) -> bool:
	return tray_item == Vector2i.ZERO and _is_brine_king(hands.get(id, Item.EMPTY), toppings.get(id, 0))


func can_load_first_breakout_meal(id: int) -> bool:
	return _breakout_meal_slot_open() and _is_brine_king(hands.get(id, Item.EMPTY), toppings.get(id, 0))


func _breakout_meal_slot_open() -> bool:
	return not exit_drill and breakout_start_tray == Vector2i.ZERO and tray_item == Vector2i.ZERO


func tray_holds_ordinary_item() -> bool:
	return tray_item.x != Item.EMPTY and not _is_brine_king(tray_item.x, tray_item.y)


func _breakout_tray_swap_hint() -> String:
	return "Pass Tray holds %s. Swap in a Brine King for a crew heal." % _item_name(tray_item.x, tray_item.y)


func _breakout_load_hint(id: int, station := Station.NONE) -> String:
	var occupied := tray_holds_ordinary_item() and not exit_drill
	var hint := "\n" + _breakout_tray_swap_hint() if occupied else ""
	if occupied:
		var held := held_item(id)
		if _is_brine_king(held.x, held.y):
			if station == Station.HANDOFF:
				hint += "\n" + _tray_prompt(held.x)
			return hint
	if can_load_first_breakout_meal(id):
		if station == Station.HANDOFF:
			return "\nE  Load Brine King onto the Pass Tray."
		return "\nE at the Order Window to load your Brine King."
	if not occupied and not _breakout_meal_slot_open():
		return ""
	for slot: Vector2i in pockets.get(id, []):
		if _is_brine_king(slot.x, slot.y):
			if occupied:
				return hint + "\nTab to select your stowed Brine King, then E at the Pass Tray to swap."
			if station == Station.HANDOFF:
				return "\nTab to select your stowed Brine King, then E to load it onto the Pass Tray."
			return "\nTab to select your stowed Brine King, then E at the Order Window."
	return hint


func _load_breakout_meal(id: int) -> void:
	_set_tray(Vector2i(hands[id], toppings.get(id, 0)))
	_empty_hands(id)


func _queue_breakout() -> void:
	if phase == Phase.WON:
		breakout_start_health = health.duplicate()
		breakout_start_tray = tray_item
		mutation_loot.reset()
	else:
		for id in health:
			health[id] = breakout_start_health.get(id, MAX_HEALTH)
		_set_tray(breakout_start_tray)
		cook_feedback.clear()
	breakout_left = 0 if exit_drill else BREAKOUT_MUTANTS.size()
	breakout_knockouts = 0
	breakout_counter_hits = 0
	breakout_rescue_time = 0.0
	breakout_fight_time = 0.0
	breakout_meal_heal = 0
	exit_ready.clear()
	exit_crew.clear()
	next_mutant_wait = 0.0
	phase = Phase.BREAKOUT_COUNTDOWN
	remaining = BREAKOUT_COUNTDOWN


func _start_breakout() -> void:
	phase = Phase.BREAKOUT
	remaining = BREAKOUT_MIN_RALLY_TIME if exit_drill else BREAKOUT_TIME
	swings.clear()
	if exit_drill:
		message = "Follow the signs to the Stockroom exit."
	else:
		_spawn_breakout_mutant()


func _breakout_spawn_index() -> int:
	return BREAKOUT_MUTANTS.size() - breakout_left


func _incoming_mutant_hint() -> String:
	var index := _breakout_spawn_index()
	return "Incoming: %s near %s" % [Mutant.NAMES[BREAKOUT_MUTANTS[index]], BREAKOUT_SPAWN_AREAS[index]]


func _spawn_breakout_mutant() -> void:
	var index := _breakout_spawn_index()
	var kind: int = BREAKOUT_MUTANTS[index]
	_release_mutant(BREAKOUT_SPAWNS[index], kind)
	message = "%s is loose in the dining room!" % Mutant.NAMES[kind]


func _tick_breakout(delta: float, players: Dictionary, respawn: Callable) -> void:
	if breakout_left > 0:
		breakout_fight_time += minf(delta, remaining)
	remaining = maxf(0.0, remaining - delta)
	if enemy != null and remaining > 0.0:
		_tick_enemy(delta, players, respawn)
		if remaining <= 0.0:
			_finish_breakout(Phase.BREAKOUT_LOST, true)
			return
	if breakout_left == 0:
		if exit_crew.is_empty():
			exit_crew = PackedInt32Array(players.keys())
		exit_ready.clear()
		for id in exit_crew:
			var offset: Vector3 = players[id].position - EXIT_POINT
			if Vector2(offset.x, offset.z).length_squared() < EXIT_RADIUS * EXIT_RADIUS:
				exit_ready.append(id)
		if not exit_ready.is_empty() and exit_ready.size() == exit_crew.size():
			_finish_breakout(Phase.ESCAPED)
			return
	if remaining <= 0.0:
		_finish_breakout(Phase.BREAKOUT_LOST)
	elif breakout_left > 0 and enemy == null:
		next_mutant_wait -= delta
		if next_mutant_wait <= 0.0:
			_spawn_breakout_mutant()


func _finish_breakout(outcome: int, knockout_timeout := false) -> void:
	var headline := "BREAKOUT CLEARED! The whole crew got out."
	if knockout_timeout:
		headline = "BREAKOUT FAILED. A knockout used up the crew's remaining time."
	elif outcome == Phase.BREAKOUT_LOST:
		headline = "BREAKOUT FAILED. Time ran out during the fight." if breakout_left > 0 else "BREAKOUT FAILED. Time ran out during the rally."
	var total := BREAKOUT_MUTANTS.size()
	var recap := "%s\n%d / %d mutants defeated  ·  Knockouts %d  ·  Counter hits %d" % [
		headline, total - breakout_left, total, breakout_knockouts, breakout_counter_hits]
	if exit_drill:
		recap = "EXIT DRILL COMPLETE." if outcome == Phase.ESCAPED else "EXIT DRILL FAILED. Time ran out."
	elif breakout_left == 0:
		recap += "\nMutants cleared in %.1fs" % breakout_fight_time
		if outcome == Phase.ESCAPED:
			if breakout_best_clear_time < INF:
				recap += "  ·  Previous best %.1fs" % breakout_best_clear_time
			breakout_best_clear_time = minf(breakout_best_clear_time, breakout_fight_time)
	if breakout_left == 0:
		recap += "\nStockroom rally %d / %d crew" % [exit_ready.size(), exit_crew.size()]
	if outcome == Phase.ESCAPED:
		recap += "  ·  %.1fs left" % remaining
	if breakout_rescue_time > 0.0:
		recap += "\nTeammate rescues added %ds." % int(breakout_rescue_time)
	if not exit_drill and breakout_meal_heal > 0:
		recap += "\nBrine King restored %d health across the crew." % breakout_meal_heal
	_finish(outcome, recap)


func breakout_meal_waiting_for_injury() -> bool:
	return (phase == Phase.BREAKOUT and _is_brine_king(tray_item.x, tray_item.y)
		and _injured_cook_count() == 0)


func _injured_cook_count() -> int:
	var injured := 0
	for id in health:
		if health[id] < MAX_HEALTH:
			injured += 1
	return injured


func _brine_king_heal_for(id: int) -> int:
	return mini(BRINE_KING_HEAL, MAX_HEALTH - int(health[id]))


func _share_breakout_meal(id: int, expected_revision: int) -> void:
	if not _is_brine_king(tray_item.x, tray_item.y) or not _check_tray_revision(id, expected_revision):
		return
	cook_feedback.erase(id)
	if _injured_cook_count() == 0:
		message = "Save the Brine King for when someone gets bitten."
		return
	_set_tray(Vector2i.ZERO)
	for cook_id in health:
		var restored := _brine_king_heal_for(cook_id)
		if restored > 0:
			health[cook_id] += restored
			breakout_meal_heal += restored
			_note_cook_action(cook_id, "Brine King restored %d health." % restored)
	message = "The crew shared the Brine King."


func _tick_enemy(delta: float, players: Dictionary, respawn: Callable) -> void:
	if bite_target != 0:
		_resolve_bite(delta, players, respawn)
		return
	if enemy_stagger_left > 0.0:
		enemy_stagger_left = maxf(0.0, enemy_stagger_left - delta)
		if enemy_stagger_left > 0.0:
			enemy_hit_wait -= delta
			return
		enemy_counter_open = false
	var closest := _closest_mutant_target(players)
	if closest == 0:
		enemy_pursuit_target = 0
		return
	enemy_hit_wait -= delta
	var target: Vector3 = players[closest].position
	var distance := enemy.position.distance_to(target)
	var in_breakout := phase == Phase.BREAKOUT
	var visible := (in_breakout or distance <= BITE_RANGE) and _clear_path(enemy.position, target)
	if in_breakout and not visible and players.size() > 1:
		var visible_cook := _closest_mutant_target(players, true)
		if visible_cook != 0:
			closest = visible_cook
			target = players[closest].position
			distance = enemy.position.distance_to(target)
			visible = true
	if in_breakout:
		if visible and distance > BITE_RANGE and closest != enemy_pursuit_target:
			var pursued: CharacterBody3D = players.get(enemy_pursuit_target)
			if pursued != null and pursued.position.z <= MUTANT_CHASE_MAX_Z:
				var pursued_distance := enemy.position.distance_to(pursued.position)
				if pursued_distance <= distance + BREAKOUT_PURSUIT_MARGIN and _clear_path(enemy.position, pursued.position):
					closest = enemy_pursuit_target
					target = pursued.position
					distance = pursued_distance
		enemy_pursuit_target = closest if visible else 0
	if distance > BITE_RANGE or not visible:
		enemy.chase(target, Mutant.SPEEDS[enemy.kind])
	elif enemy_hit_wait <= 0.0:
		if in_breakout or sandbox:
			bite_target = closest
			bite_windup = BREAKOUT_BITE_WINDUP
			var offset := target - enemy.position
			enemy.rotation.y = atan2(offset.x, offset.z)
			return
		enemy_hit_wait = Mutant.BITE_DELAYS[enemy.kind]
		enemy.bite_pose = 0.28
		_bite(closest, respawn)


func _closest_mutant_target(players: Dictionary, visible_only := false) -> int:
	var closest := 0
	var distance := INF
	for id in players:
		var point: Vector3 = players[id].position
		if point.z > MUTANT_CHASE_MAX_Z:
			continue
		var gap := enemy.position.distance_squared_to(point)
		if gap < distance and (not visible_only or _clear_path(enemy.position, point)):
			distance = gap
			closest = id
	return closest


func _visible_pursuit_target() -> int:
	return enemy_pursuit_target if bite_target == 0 and enemy_stagger_left <= 0.0 else 0


func _resolve_bite(delta: float, players: Dictionary, respawn: Callable) -> void:
	bite_windup = maxf(0.0, bite_windup - delta)
	if bite_windup > 0.0:
		return
	var id := bite_target
	bite_target = 0
	enemy_hit_wait = Mutant.BITE_DELAYS[enemy.kind]
	enemy.bite_pose = 0.28
	var target: CharacterBody3D = players.get(id)
	var facing := Vector3.BACK.rotated(Vector3.UP, enemy.rotation.y)
	if target != null and _in_reach(enemy.position, target.position, facing, BITE_RANGE):
		_bite(id, respawn)
	else:
		enemy_stagger_left = BREAKOUT_COUNTER_WINDOW
		enemy_counter_open = true
		message = "%s snapped at empty air!" % Mutant.NAMES[enemy.kind]


func _bite(id: int, respawn: Callable) -> void:
	if sandbox:
		message = "CHOMP! Practice mode keeps you invincible."
		return
	health[id] -= 1
	if health[id] <= 0:
		if phase == Phase.BREAKOUT:
			health[id] = MAX_HEALTH
			breakout_knockouts += 1
			remaining = maxf(0.0, remaining - BREAKOUT_BITE_PENALTY)
			respawn.call(id)
			message = "A cook clocked back in. The crew lost %d seconds." % int(BREAKOUT_BITE_PENALTY)
			return
		var held := Vector2i(hands[id], toppings.get(id, 0))
		_empty_hands(id)
		health[id] = MAX_HEALTH
		cash = maxi(0, cash - 8)
		respawn.call(id)
		message = "A cook got chomped and clocked back in. The till lost $8."
		if _is_brine_king(held.x, held.y):
			recovered_burgers.append(held)
			if _refill_recovered_tray():
				message += " Their Brine King is ready on the Pass Tray."
			else:
				message += " Clear the Pass Tray to collect their Brine King."
	else:
		message = "CHOMP! Something just took a bite."


func _clear_path(from: Vector3, to: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(from + Vector3.UP * 0.6, to + Vector3.UP * 0.6, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _all_inventory_empty() -> bool:
	for item in hands.values():
		if item != Item.EMPTY:
			return false
	for slots in pockets.values():
		for item in slots:
			if item.x != Item.EMPTY:
				return false
	return true


func _finish_shift_win() -> void:
	_finish(Phase.WON, "SHIFT CLEARED! You served %d orders." % served)


func _finish(outcome: int, text: String) -> void:
	phase = outcome
	message = text
	_clear_enemy()
	scavenging.reset()
	if outcome != Phase.WON:
		mutation_loot.reset()


func snapshot() -> Dictionary:
	var loadout := PackedInt32Array()
	for id in arms:
		loadout.append(id)
		loadout.append(arms[id])
	var swing_recovery := {}
	var now := Time.get_ticks_msec()
	for id in swings:
		var left := int(swings[id]) - now
		if left > 0:
			swing_recovery[id] = left
	return {"phase": phase, "remaining": remaining, "cash": cash, "target": target_cash, "served": served, "mutants": mutants,
		"breakout_left": breakout_left, "exit_ready": exit_ready, "exit_crew": exit_crew,
		"breakout_start_tray": breakout_start_tray, "next_mutant_wait": next_mutant_wait,
		"message": message, "hands": hands, "health": health, "last_hits": last_hit_msec, "swing_recovery": swing_recovery,
		"grill": grill, "toppings": toppings, "special": special_index,
		"tray": tray_item, "tray_revision": tray_revision, "cook_feedback": cook_feedback,
		"tray_recovery_count": recovered_burgers.size(),
		"loot": scavenging.pack(), "heart_loot": mutation_loot.pack(), "pantry": pantry, "arms": loadout,
		"enemy": enemy.position if enemy != null else null, "facing": enemy.rotation.y if enemy != null else 0.0,
		"enemy_health": enemy_health, "kind": enemy.kind if enemy != null else 0, "enemy_drops_heart": enemy_drops_heart,
		"bite": enemy.bite_pose if enemy != null else 0.0, "bite_target": bite_target,
		"bite_windup": bite_windup, "rescue_bonus_awarded": enemy_rescue_bonus_awarded,
		"counter_left": enemy_stagger_left if enemy_counter_open else 0.0,
		"pursuit_target": _visible_pursuit_target(),
		"hurt": enemy.hurt_pose if enemy != null else 0.0}


func receive(state: Dictionary) -> void:
	phase = state.phase
	remaining = state.remaining
	cash = state.cash
	target_cash = state.target
	served = state.served
	mutants = state.get("mutants", 0)
	breakout_left = state.breakout_left
	next_mutant_wait = state.get("next_mutant_wait", 0.0)
	exit_ready = state.exit_ready
	exit_crew = state.exit_crew
	breakout_start_tray = state.breakout_start_tray
	message = state.message
	hands = state.hands
	toppings = state.toppings
	tray_item = state.tray
	tray_revision = state.tray_revision
	cook_feedback = state.cook_feedback
	received_recovery_count = state.tray_recovery_count
	pantry = state.pantry
	var loadout: PackedInt32Array = state.arms
	arms.clear()
	for index in range(0, loadout.size(), 2):
		arms[loadout[index]] = loadout[index + 1]
	scavenging.receive(state.loot)
	mutation_loot.receive(state.heart_loot)
	special_index = state.special
	health = state.health
	last_hit_msec = state.last_hits
	var swing_recovery: Dictionary = state.get("swing_recovery", {})
	var now := Time.get_ticks_msec()
	swings.clear()
	for id in swing_recovery:
		swings[id] = now + int(swing_recovery[id])
	grill.assign(state.grill)
	if state.enemy == null:
		_clear_enemy()
	else:
		if enemy == null or enemy.kind != state.kind:
			_clear_enemy()
			_spawn_enemy(state.enemy, state.kind)
		enemy_drops_heart = state.get("enemy_drops_heart", false)
		enemy.snapshot_position = state.enemy
		enemy.rotation.y = state.facing
		enemy.bite_pose = state.bite
		bite_target = state.bite_target
		bite_windup = state.bite_windup
		counter_cue_left = state.get("counter_left", 0.0)
		enemy_pursuit_target = state.get("pursuit_target", 0)
		enemy_rescue_bonus_awarded = state.get("rescue_bonus_awarded", true)
		enemy.hurt_pose = state.hurt
		enemy_health = state.enemy_health


func update_visuals(delta: float, remote: bool) -> void:
	if spawn_warning != null:
		spawn_warning.visible = (phase in [Phase.BREAKOUT_COUNTDOWN, Phase.BREAKOUT]
				and breakout_left > 0 and enemy == null)
		if spawn_warning.visible:
			spawn_warning.position = BREAKOUT_SPAWNS[_breakout_spawn_index()] + Vector3.UP * 1.55
			if remote and phase == Phase.BREAKOUT:
				next_mutant_wait = maxf(0.0, next_mutant_wait - delta)
			var seconds := ceili(remaining if phase == Phase.BREAKOUT_COUNTDOWN else next_mutant_wait)
			spawn_warning.text = "MUTANT INCOMING\n" + ("%ds" % seconds if seconds > 0 else "NOW")
	if exit_sign != null:
		exit_sign.visible = phase == Phase.BREAKOUT
		var rally_open := breakout_left == 0
		var status := "RALLY HERE" if rally_open else "LOCKED"
		if rally_open and not exit_crew.is_empty():
			status = "%d / %d IN RING" % [exit_ready.size(), exit_crew.size()]
			if exit_sign.visible and remaining <= RALLY_WARNING_TIME:
				status += "\n%ds LEFT" % ceili(remaining)
		exit_sign.text = "STOCKROOM EXIT\n" + status
		exit_sign.modulate = Color("b6ef54") if rally_open else Color("ff9d7c")
		exit_marker.visible = exit_sign.visible and rally_open
	scavenging.update_visuals(delta, remote)
	mutation_loot.update_visuals(delta, remote)
	if shown_tray != tray_item:
		shown_tray = tray_item
		if tray_model:
			tray_model.queue_free()
			tray_model = null
		if tray_item.x != Item.EMPTY:
			tray_model = held_model(tray_item.x, tray_item.y)
			_show_display(STATIONS[Station.HANDOFF], tray_model)
	tray_sign.text = "PASS TRAY · EMPTY" if tray_item.x == Item.EMPTY else "PASS TRAY · READY"
	if phase in [Phase.OPEN, Phase.WON] and _tray_recovery_count() > 0:
		tray_sign.text += "\nRECOVERED BURGERS WAITING"
	if enemy != null:
		if remote:
			enemy.position = enemy.position.lerp(enemy.snapshot_position, minf(delta * 18.0, 1.0))
			bite_windup = maxf(0.0, bite_windup - delta)
			counter_cue_left = maxf(0.0, counter_cue_left - delta)
		var counter_open := counter_cue_left > 0.0 if remote else enemy_counter_open
		enemy.animate(delta, bite_windup > 0.0, counter_open)
	var slots: Array[String] = []
	for index in range(grill_models.size()):
		var label := "free"
		var look := -1
		if index < grill.size():
			var slot := grill[index]
			var burnt: bool = slot.time >= BURN_TIME
			var cooked: bool = slot.time >= COOK_TIME
			label = "BURNT" if burnt else ("READY" if cooked else "%ds" % ceili(COOK_TIME - slot.time))
			look = slot.item if not cooked else slot.item + 2
			if burnt:
				look = 99
		slots.append(label)
		if look != grill_looks[index]:
			grill_looks[index] = look
			if grill_models[index]:
				grill_models[index].queue_free()
				grill_models[index] = null
			if look >= 0:
				var prop := Props.food(look in [Item.CLASSIC_RAW, Item.MYSTERY_RAW], look in [Item.MYSTERY_RAW, Item.MYSTERY_COOKED], false, look == 99)
				prop.position = Vector3(-0.52 if index == 0 else 0.52, 1.09, -4.4)
				add_child(prop)
				grill_models[index] = prop
	grill_sign.text = "GRILL   %s / %s" % [slots[0], slots[1]]


func held_model(item: int, mask: int, weapon := Weapons.Kind.SPATULA) -> Node3D:
	if item == Item.EMPTY:
		return Props.weapon(weapon)
	return Props.food(item in [Item.CLASSIC_RAW, Item.MYSTERY_RAW],
		item in [Item.MYSTERY_RAW, Item.MYSTERY_COOKED, Item.MYSTERY_BURGER],
		item in [Item.CLASSIC_BURGER, Item.MYSTERY_BURGER], false, mask)


func briefing(id: int, point: Vector3, rack_choice := 0, pantry_choice := 0, bite_cook_name := "") -> String:
	var restart := "R  Reset rehearsal" if rehearsal else "R  Open a new shift"
	if can_repeat_exit_drill():
		return "%s\nEsc  Repeat exit route  ·  %s" % [message, restart]
	if can_retry_breakout():
		var action := "replay" if phase == Phase.ESCAPED else "retry"
		if id == 1:
			return "%s\nE at the Order Window to %s the breakout\n%s" % [message, action, restart]
		return "%s\nThe host can %s the breakout at the Order Window." % [message, action]
	if phase == Phase.BREAKOUT_COUNTDOWN:
		if exit_drill:
			return "EXIT DRILL IN %ds\nYou'll have %ds to follow the signs to the Stockroom." % [ceili(remaining), int(BREAKOUT_MIN_RALLY_TIME)]
		var weapon: String = Weapons.CATALOG[weapon_for(id)].name
		var station := nearby_station(point)
		var meal_hint := _breakout_load_hint(id, station)
		if _is_brine_king(tray_item.x, tray_item.y):
			meal_hint = "\nBrine King ready on the Pass Tray." + _brine_king_tray_extras()
			if station == Station.HANDOFF and _injured_cook_count() > 0:
				meal_hint += "\nPress E to share once combat starts."
		if station in [Station.WINDOW, Station.HANDOFF]:
			meal_hint += _cook_feedback_for(id, station)
		return "BREAKOUT IN %ds  ·  Health %d/%d\n%s equipped\n%s%s" % [
			ceili(remaining), health.get(id, MAX_HEALTH), MAX_HEALTH, weapon, _incoming_mutant_hint(), meal_hint]
	if phase == Phase.BREAKOUT:
		var goal: String
		var route := ""
		if breakout_left == 0:
			var rally := "You're at the Stockroom exit" if exit_ready.has(id) else "Rally at the Stockroom exit"
			if not exit_crew.is_empty() and not exit_crew.has(id):
				rally = "Joined after the exit opened. Follow the crew to the Stockroom"
			goal = "%s (%d / %d crew)" % [rally, exit_ready.size(), exit_crew.size()]
			route = _rally_route_hint(point)
		elif enemy == null:
			goal = _incoming_mutant_hint()
		else:
			goal = "%s %d/%d HP  ·  %d mutants left" % [Mutant.NAMES[enemy.kind], enemy_health, Mutant.HITS[enemy.kind], breakout_left]
		var station := nearby_station(point)
		var meal := _breakout_load_hint(id, station)
		if _is_brine_king(tray_item.x, tray_item.y):
			var injured := _injured_cook_count()
			meal = "\nBrine King ready at the Pass Tray"
			if injured == 0:
				meal += "  ·  Crew at full health"
			else:
				if station == Station.HANDOFF:
					meal = "\nE  Share Brine King"
				var total_heal := 0
				for cook_id in health:
					total_heal += _brine_king_heal_for(cook_id)
				meal += "  ·  +%d health total for %d injured cook%s" % [total_heal, injured, "" if injured == 1 else "s"]
			meal += _brine_king_tray_extras()
		elif tray_item == Vector2i.ZERO and _is_brine_king(breakout_start_tray.x, breakout_start_tray.y):
			meal = "\nBrine King already shared this attempt."
		var weapon: Dictionary = Weapons.CATALOG[weapon_for(id)]
		var feedback := message
		if bite_target != 0 and bite_windup > 0.0:
			if bite_target == id:
				feedback = BITE_DODGE_HINT
			else:
				feedback = "Hit the mutant to interrupt its bite"
				if not enemy_rescue_bonus_awarded:
					feedback += " and earn +%ds" % int(BREAKOUT_RESCUE_BONUS)
				feedback += "."
				if not bite_cook_name.is_empty():
					feedback = "Cover %s! %s" % [bite_cook_name, feedback]
				if point.distance_to(enemy.position) > weapon.reach:
					feedback += "\nMove closer to reach it."
				elif not _clear_path(point, enemy.position):
					feedback += "\nGet a clear path to the mutant."
				elif swing_recovering(id):
					feedback += "\nYour tool is recovering."
		elif enemy_counter_open or counter_cue_left > 0.0:
			feedback = COUNTER_OPEN_HINT
		elif enemy != null and _visible_pursuit_target() == id:
			feedback += "\n%s is after you." % Mutant.NAMES[enemy.kind]
		if exit_drill:
			return "EXIT DRILL  ·  %ds\n%s%s\n%s" % [ceili(remaining), goal, route, feedback]
		feedback += _cook_feedback_for(id, station)
		return "BREAKOUT  ·  %ds  ·  Health %d/%d\n%s  ·  LMB %s%s%s\n%s" % [ceili(remaining), health.get(id, MAX_HEALTH), MAX_HEALTH, goal, weapon.name, route, meal, feedback]
	if phase == Phase.WON:
		var start_hint := "Host: E at the Order Window to start the breakout" if id == 1 else "The host can start the breakout at the Order Window."
		var has_breakout_meal := _is_brine_king(tray_item.x, tray_item.y)
		var tray_hint := "Brine King ready on the Pass Tray." if has_breakout_meal else "Optional: save a Brine King on the Pass Tray to heal the crew."
		if id == 1 and _can_load_breakout_meal(id):
			start_hint = "E at the Order Window to load your Brine King and start"
			tray_hint = "Your Brine King will go on the empty Pass Tray."
		elif not has_breakout_meal:
			var delivery_hint := _breakout_load_hint(id)
			if not delivery_hint.is_empty():
				tray_hint = delivery_hint.strip_edges()
		var prep_station := nearby_station(point)
		var needs_heart := _needs_brine_topping(id, Ingredients.Kind.BRINE_HEART)
		var can_add_heart := _can_add_brine_heart(id)
		var needs_pickles := _needs_brine_topping(id, Ingredients.Kind.PICKLES)
		var heart_stock: int = pantry[Ingredients.Kind.BRINE_HEART]
		var prep_hint := "Gear up at the Weapon Rack in the Break Room"
		if mutation_loot.can_take(point):
			prep_hint = mutation_loot.hint(point)
		elif prep_station == Station.RACK:
			prep_hint = _rack_prompt(id, rack_choice)
		elif prep_station == Station.PANTRY and can_add_heart:
			if heart_stock == 0:
				prep_hint = "No Brine Heart in stock."
			elif pantry_choice == Ingredients.FINDS.find(Ingredients.Kind.BRINE_HEART):
				var action := "Finish Brine King" if needs_heart else "Add Brine Heart"
				prep_hint = "E  %s [%d stocked]" % [action, heart_stock]
			else:
				prep_hint = "← / → Select Brine Heart for your Classic."
		elif prep_station == Station.PICKLES and _can_add_gear_up_pickles(id):
			var shortfall := gear_up_pickle_shortfall()
			if shortfall > 0:
				prep_hint = "$%d short for Dill Pickles to finish your Brine King." % shortfall
			else:
				var action := "Finish Brine King with Dill Pickles" if needs_pickles else "Add Dill Pickles"
				prep_hint = "E  %s ($%d)" % [action, Ingredients.CATALOG[Ingredients.Kind.PICKLES].cost]
		elif needs_pickles:
			prep_hint = "Finish your Brine King with Dill Pickles at the kitchen topping bench."
		elif needs_heart and heart_stock > 0:
			prep_hint = "Finish your Brine King with a Brine Heart at the Loot Pantry in Cold Storage."
		elif can_add_heart and heart_stock > 0:
			prep_hint = "Start your Brine King with a Brine Heart at the Loot Pantry in Cold Storage."
		elif prep_station == Station.PANTRY:
			prep_hint = "Brine King: Classic + Dill Pickles + Brine Heart"
		if id == 1 and can_confirm_breakout_without_heart():
			start_hint = "Press E again at the Order Window to start without the Brine Heart."
		start_hint += _loose_brine_heart_hint(point)
		if prep_station == Station.HANDOFF:
			tray_hint += "  ·  Tab switch slots\n%s" % _tray_prompt(hands.get(id, Item.EMPTY))
		if has_breakout_meal:
			tray_hint += _brine_king_tray_extras()
		tray_hint += _tray_recovery_hint()
		var restart_hint := "\n" + restart if id == 1 else ""
		if rehearsal:
			restart_hint += "  ·  Esc for exit drill"
		var equipped: String = Weapons.CATALOG[weapon_for(id)].name
		return "%s\nTill $%d  ·  Equipped: %s\n%s\n%s\n%s%s%s" % [
			message, cash, equipped, prep_hint, start_hint, tray_hint, restart_hint, _cook_feedback_for(id, prep_station)]
	if phase != Phase.OPEN:
		var hint := restart if id == 1 else "Waiting for the host to open a shift"
		return "%s\n%s\nWASD + mouse   ·   Space jump   ·   C camera   ·   Esc menu" % [message, hint]
	var seconds := ceili(remaining)
	var station := nearby_station(point)
	var item: int = hands.get(id, Item.EMPTY)
	var mask: int = toppings.get(id, 0)
	var prompt := "E interact" if station == Station.NONE else "E  %s" % station_name(station, false)
	if station == Station.GRILL:
		prompt = _grill_prompt(item)
	elif station == Station.BUNS and item == Item.MYSTERY_COOKED:
		prompt = "E  Bun Mystery Meat"
		match mystery_bun_risk():
			MysteryRisk.GUARANTEED:
				prompt += "  ·  Summons %s" % Mutant.NAMES[Mutant.Kind.SKITTER]
			MysteryRisk.POSSIBLE:
				prompt += "  ·  %d%% mutation chance" % roundi(MYSTERY_MUTATION_CHANCE * 100.0)
			MysteryRisk.BLOCKED:
				prompt += "  ·  Mutation blocked while a mutant is loose"
	elif station == Station.PANTRY:
		var find: int = Ingredients.FINDS[pantry_choice]
		var data: Dictionary = Ingredients.CATALOG[find]
		prompt = "← / → browse   ·   E add %s [%s, %s]" % [data.name, Ingredients.TIERS[data.tier], "free practice" if sandbox else "%d stocked" % pantry[find]]
		prompt += _topping_risk_hint(find, item, mask)
		if find == Ingredients.Kind.BRINE_HEART:
			prompt = "← / → browse   ·   E add Brine Heart [%d stocked]\nBrine King: Classic + Dill Pickles + Brine Heart" % pantry[find]
	elif station == Station.RACK:
		prompt = _rack_prompt(id, rack_choice)
	elif station == Station.HANDOFF:
		prompt = _tray_prompt(item) + _tray_recovery_hint()
	elif station in [Station.CHEESE, Station.VODKA]:
		prompt += _topping_risk_hint(Ingredients.TOPPINGS[station - Station.CHEESE], item, mask)
	elif station == Station.WINDOW and item in [Item.CLASSIC_BURGER, Item.MYSTERY_BURGER]:
		var payout := order_offer(id)
		prompt = "E  Serve %s (+$%d)" % [_item_name(item, mask), payout]
		if order_clears_shift(payout):
			prompt += "  ·  Clears the shift"
			if enemy_drops_heart:
				prompt += "\nClosing now forfeits Pickleback's Brine Heart."
	elif item == Item.CLASSIC_BURGER and station in [Station.PICKLES, Station.LETTUCE]:
		var kind: int = Ingredients.TOPPINGS[station - Station.CHEESE]
		if (mask & Ingredients.flag(kind)) == 0 and _is_pickleback_recipe(mask | Ingredients.flag(kind)):
			var blocker := _pickleback_blocker()
			prompt = (prompt + "   ·   Summons Pickleback for a Brine Heart") if blocker.is_empty() else blocker
		elif (mask & BRINE_HEART) == 0:
			prompt += "   ·   Dill Pickles + Shredded Lettuce summons Pickleback"
	var event_hint := scavenging.hint(point)
	if mutation_loot.can_take(point):
		prompt = mutation_loot.hint(point)
	elif scavenging.can_take(point):
		prompt = event_hint
		event_hint = ""
	var equipped: String = Weapons.CATALOG[weapon_for(id)].name
	var feedback := message
	if sandbox:
		if bite_target == id and bite_windup > 0.0:
			feedback = BITE_DODGE_HINT
		elif enemy_counter_open:
			feedback = COUNTER_OPEN_HINT
	if not event_hint.is_empty():
		feedback = event_hint + "\n" + feedback
	if enemy_drops_heart and enemy != null:
		feedback += "\nPickleback is in %s. Defeat it for a Brine Heart." % room_location(enemy.position)
	feedback += _loose_brine_heart_hint(point) + _cook_feedback_for(id, station)
	var holding := _item_name(item, mask)
	var extras := Ingredients.topping_names(toppings.get(id, 0))
	if not extras.is_empty():
		holding += "\nToppings: " + extras
	if sandbox:
		return "1–8 Burger Mutants   ·   F5 Rat / F6 Roach / F7 Chicken / F8 Find\nHealth ∞   ·   Holding: %s   ·   %s\n%s\nLMB %s   ·   Space Jump   ·   C Camera   ·   R Reset\n%s" % [
			holding, prompt, inventory_text(id), equipped, feedback]
	var special: String = Ingredients.CATALOG[Ingredients.SPECIALS[special_index]].name
	return "%02d:%02d   ·   Till $%d / $%d   ·   Orders %d   ·   Health %d/%d\nClassic $%d  /  Mystery $%d   ·   Special: %s (+$%d)\nHolding: %s\n%s   ·   Q toss   ·   LMB %s\n%s\n%s" % [
		floori(seconds / 60.0), seconds % 60, cash, target_cash, served, health.get(id, MAX_HEALTH), MAX_HEALTH, CLASSIC_PAY, MYSTERY_PAY,
		special, Ingredients.SPECIAL_BONUS, holding, prompt, equipped, inventory_text(id), feedback]


func _loose_brine_heart_hint(point: Vector3) -> String:
	if mutation_loot.drop_kind == Ingredients.Kind.BRINE_HEART and not mutation_loot.can_take(point):
		return "\nBrine Heart still on the floor in %s." % room_location(mutation_loot.drop_position)
	return ""


static func room_location(point: Vector3) -> String:
	if point.z > 10.4:
		return "the basement"
	if point.z > 6.0:
		if point.x < -2.325:
			return "the Break Room"
		return "the Stockroom" if point.x > 2.325 else "Cold Storage"
	return "the Kitchen" if point.z < -1.0 else "Dining"


func _rally_route_hint(point: Vector3) -> String:
	# The basement ramp starts beyond the back of the Stockroom.
	if point.z > 10.4:
		return "\nTake the ramp up to the Stockroom."
	# The Break Room and Cold Storage only connect to the Stockroom via Dining.
	if point.z > 6.0 and point.x < 2.325:
		return "\nGo through Dining to reach the Stockroom."
	return ""


func _tray_prompt(held: int) -> String:
	if tray_item.x != Item.EMPTY:
		var action := "collect" if held == Item.EMPTY else "swap for"
		return "E %s %s at the Pass Tray" % [action, _item_name(tray_item.x, tray_item.y)]
	return "Pass Tray empty" if held == Item.EMPTY else "E leave held item on the Pass Tray"


func _brine_king_tray_extras() -> String:
	var extras := Ingredients.topping_names(tray_item.y & ~BRINE_KING_RECIPE)
	return "\nTray extras: " + extras if not extras.is_empty() else ""


func _tray_recovery_count() -> int:
	return recovered_burgers.size() if received_recovery_count < 0 else received_recovery_count


func _tray_recovery_hint() -> String:
	var waiting := _tray_recovery_count()
	if waiting == 0:
		return ""
	var burgers := "Brine King" if waiting == 1 else "Brine Kings"
	return "\n%d recovered %s waiting. Collect the tray item with an empty slot." % [waiting, burgers]


func _cook_feedback_for(id: int, station: int) -> String:
	var note: Dictionary = cook_feedback.get(id, {})
	if note.is_empty() or (note.station != Station.NONE and note.station != station):
		return ""
	return "\n" + note.text


func _rack_prompt(id: int, choice: int) -> String:
	var kind: int = Weapons.STOCK[choice]
	var weapon: Dictionary = Weapons.CATALOG[kind]
	var browse := "← / → browse   ·   "
	var offer := "E equip %s (%s)" % [weapon.name, "free practice" if sandbox else "$%d" % weapon.price]
	var shortfall := rack_shortfall(choice)
	if weapon_for(id) == kind:
		offer = "%s already equipped" % weapon.name
	elif shortfall > 0:
		offer = "%s ($%d)  ·  $%d short" % [weapon.name, weapon.price, shortfall]
		if phase == Phase.OPEN:
			offer += " with $%d patty reserve" % MYSTERY_COST
	var stats := "%d damage  ·  %.2f m reach  ·  %d ms cooldown" % [weapon.damage, weapon.reach, weapon.cooldown]
	return browse + offer + "\n" + stats


func inventory_text(id: int) -> String:
	var selected: int = active_slots.get(id, 0)
	var slots: Array = pockets.get(id, [Vector2i.ZERO, Vector2i.ZERO, Vector2i.ZERO])
	var labels := PackedStringArray()
	for index in range(SLOT_COUNT):
		var slot: Vector2i = Vector2i(hands.get(id, Item.EMPTY), toppings.get(id, 0)) if index == selected else slots[index]
		var name: String = "—" if slot.x == Item.EMPTY else _item_name(slot.x, slot.y)
		labels.append("[%d %s]" % [index + 1, name] if index == selected else "%d %s" % [index + 1, name])
	return "Tab  " + "  /  ".join(labels)


func lab_spawn(kind: int) -> void:
	if not sandbox or kind < 0 or kind >= Mutant.NAMES.size():
		return
	_release_mutant(LAB_SPAWN, kind)
	message = "%s released. Aim and left-click when it gets close." % Mutant.NAMES[kind]


func lab_clear() -> void:
	if sandbox:
		_clear_enemy()
		scavenging.reset()
		mutation_loot.reset()
		message = "Specimen cleared. Choose another or practice cooking."


func _release_mutant(point: Vector3, kind: int) -> void:
	_clear_enemy()
	_spawn_enemy(point, kind)
	enemy_health = Mutant.HITS[kind]
	enemy_hit_wait = 1.0


func _spawn_enemy(point: Vector3, kind: int) -> void:
	enemy = Mutant.new()
	enemy.setup(point, kind)
	add_child(enemy)


func _clear_enemy() -> void:
	if enemy != null:
		enemy.queue_free()
		enemy = null
	enemy_health = 0
	enemy_drops_heart = false
	enemy_stagger_left = 0.0
	enemy_counter_open = false
	counter_cue_left = 0.0
	enemy_rescue_bonus_awarded = false
	enemy_pursuit_target = 0
	bite_target = 0
	bite_windup = 0.0


func _place_crate(point: Vector3, tint: Color) -> void:
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.78, 0.8, 0.65)
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	visual.mesh = mesh
	visual.material_override = material
	visual.position = point + Vector3.UP * 0.42
	add_child(visual)


func _show_ingredient(point: Vector3, kind: int) -> void:
	var model := Props.ingredient(kind)
	if kind == Ingredients.Kind.VODKA:
		model.rotation.y = -PI * 0.5
	_show_display(point, model)


func _show_display(point: Vector3, model: Node3D) -> void:
	model.position = point + Vector3.UP * 0.83
	model.scale *= 1.34
	add_child(model)


func _ingredient_sign(label: Label3D, point: Vector3, kind: int) -> void:
	var ingredient: Dictionary = Ingredients.CATALOG[kind]
	var marker := MeshInstance3D.new()
	var board := BoxMesh.new()
	board.size = Vector3(0.04, 0.27, 0.88)
	marker.mesh = board
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("30252e")
	marker.material_override = material
	marker.position = point + Vector3(-0.392, 0.62, 0)
	add_child(marker)
	label.position = point + Vector3(-0.415, 0.62, 0)
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	label.rotation.y = -PI * 0.5
	label.pixel_size = 0.00225
	label.outline_size = 3
	var tag := "$%d  /  COMMON" % ingredient.cost if ingredient.tier == Ingredients.Tier.COMMON else "%s  /  LOOT" % Ingredients.TIERS[ingredient.tier].to_upper()
	label.text = "%s\n%s" % [ingredient.name, tag]


func _weapon_rack(point: Vector3) -> void:
	var backing := BoxMesh.new()
	backing.size = Vector3(1.68, 0.25, 0.58)
	Props._piece(self, backing, point + Vector3.UP * 0.68, Props._paint(Color("765047")))
	for index in range(Weapons.STOCK.size()):
		var preview := Props.weapon(Weapons.STOCK[index])
		preview.position = point + Vector3((index - 2) * 0.305, 0.98, 0)
		preview.rotation.x = -PI * 0.36
		preview.scale *= 0.66
		add_child(preview)
