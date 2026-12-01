extends Node3D

const Mutant = preload("res://game/mutant.gd")
const Props = preload("res://game/props.gd")
const Ingredients = preload("res://game/ingredients.gd")
const DURATION := 180.0
const COOK_TIME := 3.0
const BURN_TIME := 12.0
const INTERACT_RANGE := 1.45
const MYSTERY_COST := Ingredients.CATALOG[Ingredients.Kind.MYSTERY_MEAT]["cost"]
const CLASSIC_COST := Ingredients.CATALOG[Ingredients.Kind.BEEF]["cost"]
const CLASSIC_PAY := 19
const MYSTERY_PAY := 32
const MAX_HEALTH := 3
const SLOT_COUNT := 3

enum Phase { READY, OPEN, WON, LOST }
enum Action { USE, DISCARD, SWING, START, NEXT_SLOT, JUMP }
enum Item { EMPTY, CLASSIC_RAW, MYSTERY_RAW, CLASSIC_COOKED, MYSTERY_COOKED, CLASSIC_BURGER, MYSTERY_BURGER }
enum Station { NONE = -1, STOCK, MYSTERY, GRILL, BUNS, WINDOW, CHEESE, VODKA, PICKLES, LETTUCE, HANDOFF }

const NAMES := ["empty hands", "Raw Ground Beef", "Raw Omar's Mystery Meat", "Grilled Ground Beef", "Grilled Omar's Mystery Meat", "Classic Burger", "Mystery Burger"]
const STATIONS := [Vector3(-4.9, 0, -3.65), Vector3(-4.9, 0, -2.0), Vector3(0, 0, -4.4),
	Vector3(4.8, 0, -3.65), Vector3(0, 0, -1.0), Vector3(5.43, 0, -1.35), Vector3(5.43, 0, 0.45),
	Vector3(5.43, 0, 2.25), Vector3(5.43, 0, 4.05), Vector3(0, 0, 5.12)]
const STATION_NAMES := ["Ground Beef  $5", "Omar's Mystery Meat  $2", "Grill", "Buns", "Order Window"]
const MUTANT_SPAWN := Vector3(4.23, 0, -2.4)
const LAB_SPAWN := Vector3(0, 0, 1.25)

var sandbox := false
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
var tray_item := Vector2i.ZERO
var tray_model: Node3D
var shown_tray := Vector2i.ZERO
var tray_sign: Label3D
var health: Dictionary = {}
var swings: Dictionary = {}
var grill: Array[Dictionary] = []
var enemy: Mutant
var enemy_health := 0
var enemy_hit_wait := 0.0
var grill_sign: Label3D
var grill_models: Array[Node3D] = [null, null]
var grill_looks: Array[int] = [-1, -1]


func _ready() -> void:
	mutation_rng.randomize()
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


func reset() -> void:
	phase = Phase.READY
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
	tray_item = Vector2i.ZERO
	health.clear()
	swings.clear()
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
	health.erase(id)
	swings.erase(id)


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


func act(id: int, action: int, aim: Vector3, players: Dictionary) -> void:
	if not players.has(id):
		return
	if action == Action.START and id == 1 and (sandbox or phase != Phase.OPEN):
		_start(players)
	if phase != Phase.OPEN:
		return
	var player: CharacterBody3D = players[id]
	match action:
		Action.USE:
			_interact(id, nearby_station(player.position))
		Action.DISCARD:
			if hands[id] != Item.EMPTY:
				_empty_hands(id)
				message = "Ingredient tossed."
		Action.SWING:
			_swing(id, player.position, aim)
		Action.NEXT_SLOT:
			_cycle_inventory(id)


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


func station_name(station: int) -> String:
	if station == Station.HANDOFF:
		return "Pass Tray (%s)" % ("empty" if tray_item.x == Item.EMPTY else NAMES[tray_item.x])
	if station < Station.CHEESE:
		return STATION_NAMES[station]
	var ingredient: Dictionary = Ingredients.CATALOG[Ingredients.TOPPINGS[station - Station.CHEESE]]
	return "%s  $%d%s" % [ingredient.name, ingredient.cost, "  ·  RISKY" if ingredient.risk > 0.0 else ""]


func _interact(id: int, station: int) -> void:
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
				var payout := (CLASSIC_PAY if held == Item.CLASSIC_BURGER else MYSTERY_PAY) + Ingredients.topping_value(mask)
				var matched := bool(mask & Ingredients.flag(Ingredients.SPECIALS[special_index]))
				if matched:
					payout += Ingredients.SPECIAL_BONUS
					special_index = (special_index + 1) % Ingredients.SPECIALS.size()
				_empty_hands(id)
				if not sandbox:
					cash += payout
				served += 1
				message = ("Special served!" if matched else "Order served.") + (" Practice payout: $%d." if sandbox else " The till gains $%d.") % payout
			else:
				message = "The customer is waiting for a finished burger."
		Station.CHEESE, Station.VODKA, Station.PICKLES, Station.LETTUCE:
			_add_topping(id, held, Ingredients.TOPPINGS[station - Station.CHEESE])
		Station.HANDOFF:
			_use_tray(id, held)


func _use_tray(id: int, held: int) -> void:
	if tray_item.x == Item.EMPTY and held != Item.EMPTY:
		tray_item = Vector2i(held, toppings.get(id, 0))
		_empty_hands(id)
		message = "%s left on the pass tray." % NAMES[held]
	elif held == Item.EMPTY and tray_item.x != Item.EMPTY:
		_set_held(id, tray_item)
		message = "%s collected from the pass tray." % NAMES[tray_item.x]
		tray_item = Vector2i.ZERO
	else:
		message = "The pass tray is empty." if held == Item.EMPTY else "Switch to an empty slot before collecting from the tray."


func _add_topping(id: int, held: int, kind: int) -> void:
	var ingredient: Dictionary = Ingredients.CATALOG[kind]
	var mask: int = toppings.get(id, 0)
	var bit := Ingredients.flag(kind)
	if held not in [Item.CLASSIC_BURGER, Item.MYSTERY_BURGER]:
		message = "Bring a burger with a bun to add %s." % ingredient.name
		return
	if mask & bit:
		message = "This burger already has %s." % ingredient.name
		return
	if not sandbox and cash < ingredient.cost:
		message = "The till can't cover %s." % ingredient.name
		return
	if not sandbox:
		cash -= ingredient.cost
	if enemy == null and ingredient.risk > 0.0 and mutation_rng.randf() < ingredient.risk:
		_empty_hands(id)
		mutants += 1
		_release_mutant(MUTANT_SPAWN, ingredient.mutant)
		message = "%s made a %s!" % [ingredient.name, Mutant.NAMES[ingredient.mutant]]
		return
	toppings[id] = mask | bit
	message = "%s added. Stack another topping or serve it." % ingredient.name


func _empty_hands(id: int) -> void:
	hands[id] = Item.EMPTY
	toppings.erase(id)


func _use_grill(id: int, held: int) -> void:
	if held in [Item.CLASSIC_RAW, Item.MYSTERY_RAW] and grill.size() < 2:
		grill.append({"item": held, "time": 0.0})
		_empty_hands(id)
		message = "Patty on the grill. Come back when it says READY."
	elif held == Item.EMPTY:
		for index in range(grill.size()):
			var slot := grill[index]
			if slot.time >= COOK_TIME:
				grill.remove_at(index)
				if slot.time >= BURN_TIME:
					message = "Scraped off a burnt patty."
				else:
					hands[id] = Item.CLASSIC_COOKED if slot.item == Item.CLASSIC_RAW else Item.MYSTERY_COOKED
					message = "Cooked patty picked up. Find the bun station."
				return
		message = "Nothing ready yet."
	else:
		message = "The grill needs a free slot, or empty hands to collect a patty."


func _assemble_mystery(id: int) -> void:
	# Make the first experiment show the hook. Later experiments risk a 1-in-3 mutation.
	if enemy == null and (mutants == 0 or mutation_rng.randf() < 1.0 / 3.0):
		_empty_hands(id)
		var kind := Mutant.Kind.SKITTER if mutants == 0 else mutation_rng.randi_range(0, Mutant.NAMES.size() - 1)
		mutants += 1
		_release_mutant(MUTANT_SPAWN, kind)
		message = "%s is loose! Aim and left-click to swing your spatula." % Mutant.NAMES[kind]
	else:
		hands[id] = Item.MYSTERY_BURGER
		message = "Mystery burger ready. It's probably fine."


func _swing(id: int, point: Vector3, aim: Vector3) -> void:
	var now := Time.get_ticks_msec()
	if not aim.is_finite() or now < int(swings.get(id, 0)):
		return
	swings[id] = now + 420
	if enemy == null:
		return
	var offset := enemy.position - point
	if offset.length() > 2.0 or aim.normalized().dot(offset.normalized()) < 0.5:
		return
	if not _clear_path(point, enemy.position):
		return
	enemy_health -= 1
	if enemy_health == 0:
		var specimen: String = Mutant.NAMES[enemy.kind]
		_clear_enemy()
		if not sandbox:
			cash += 7
		message = "%s flattened." % specimen if sandbox else "%s flattened. $7 cleanup bonus!" % specimen
	else:
		enemy.hurt_pose = 0.22
		message = "WHACK! %s has %d hits left." % [Mutant.NAMES[enemy.kind], enemy_health]


func tick(delta: float, players: Dictionary, respawn: Callable) -> void:
	if phase != Phase.OPEN:
		return
	if not sandbox:
		remaining = maxf(0.0, remaining - delta)
	for slot in grill:
		slot.time = minf(slot.time + delta, BURN_TIME)
	if enemy != null:
		_tick_enemy(delta, players, respawn)
	if sandbox:
		return
	if cash >= target_cash:
		_finish(Phase.WON, "SHIFT CLEARED! You served %d orders." % served)
	elif remaining <= 0.0:
		_finish(Phase.LOST, "SHIFT FAILED. You closed $%d short." % (target_cash - cash))
	elif cash < MYSTERY_COST and grill.is_empty() and enemy == null and tray_item.x == Item.EMPTY and _all_inventory_empty():
		_finish(Phase.LOST, "SHIFT FAILED. The till is too low to buy a patty.")


func _tick_enemy(delta: float, players: Dictionary, respawn: Callable) -> void:
	var closest := 0
	var distance := INF
	for id in players:
		var gap: float = enemy.position.distance_to(players[id].position)
		if gap < distance:
			distance = gap
			closest = id
	if closest == 0:
		return
	enemy_hit_wait -= delta
	var target: Vector3 = players[closest].position
	if distance > 0.85 or not _clear_path(enemy.position, target):
		enemy.chase(target, Mutant.SPEEDS[enemy.kind])
	elif enemy_hit_wait <= 0.0:
		enemy_hit_wait = Mutant.BITE_DELAYS[enemy.kind]
		enemy.bite_pose = 0.28
		if sandbox:
			message = "CHOMP! Practice mode keeps you invincible."
			return
		health[closest] -= 1
		if health[closest] <= 0:
			_empty_hands(closest)
			health[closest] = MAX_HEALTH
			cash = maxi(0, cash - 8)
			respawn.call(closest)
			message = "A cook got chomped and clocked back in. The till lost $8."
		else:
			message = "CHOMP! Someone just fed the burger."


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


func _finish(outcome: int, text: String) -> void:
	phase = outcome
	message = text
	_clear_enemy()


func snapshot() -> Dictionary:
	return {"phase": phase, "remaining": remaining, "cash": cash, "target": target_cash, "served": served,
		"message": message, "hands": hands, "health": health, "grill": grill, "toppings": toppings, "special": special_index,
		"tray": tray_item,
		"enemy": enemy.position if enemy != null else null, "facing": enemy.rotation.y if enemy != null else 0.0,
		"enemy_health": enemy_health, "kind": enemy.kind if enemy != null else 0,
		"bite": enemy.bite_pose if enemy != null else 0.0, "hurt": enemy.hurt_pose if enemy != null else 0.0}


func receive(state: Dictionary) -> void:
	phase = state.phase
	remaining = state.remaining
	cash = state.cash
	target_cash = state.target
	served = state.served
	message = state.message
	hands = state.hands
	toppings = state.toppings
	tray_item = state.tray
	special_index = state.special
	health = state.health
	grill.assign(state.grill)
	if state.enemy == null:
		_clear_enemy()
	else:
		if enemy == null or enemy.kind != state.kind:
			_clear_enemy()
			_spawn_enemy(state.enemy, state.kind)
		enemy.snapshot_position = state.enemy
		enemy.rotation.y = state.facing
		enemy.bite_pose = state.bite
		enemy.hurt_pose = state.hurt
		enemy_health = state.enemy_health


func update_visuals(delta: float, remote: bool) -> void:
	if shown_tray != tray_item:
		shown_tray = tray_item
		if tray_model:
			tray_model.queue_free()
			tray_model = null
		if tray_item.x != Item.EMPTY:
			tray_model = held_model(tray_item.x, tray_item.y)
			_show_display(STATIONS[Station.HANDOFF], tray_model)
		tray_sign.text = "PASS TRAY · EMPTY" if tray_item.x == Item.EMPTY else "PASS TRAY · READY"
	if enemy != null:
		if remote:
			enemy.position = enemy.position.lerp(enemy.snapshot_position, minf(delta * 18.0, 1.0))
		enemy.animate(delta)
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


func held_model(item: int, mask: int) -> Node3D:
	if item == Item.EMPTY:
		return Props.spatula()
	return Props.food(item in [Item.CLASSIC_RAW, Item.MYSTERY_RAW],
		item in [Item.MYSTERY_RAW, Item.MYSTERY_COOKED, Item.MYSTERY_BURGER],
		item in [Item.CLASSIC_BURGER, Item.MYSTERY_BURGER], false, mask)


func briefing(id: int, point: Vector3) -> String:
	if phase != Phase.OPEN:
		var hint := "R  Open a new shift" if id == 1 else "Waiting for the host to open a shift"
		return "%s\n%s\nWASD + mouse   ·   Space jump   ·   C camera   ·   Esc menu" % [message, hint]
	var seconds := ceili(remaining)
	var station := nearby_station(point)
	var prompt := "E interact" if station == Station.NONE else "E  %s" % station_name(station)
	var holding: String = NAMES[hands.get(id, Item.EMPTY)]
	var extras := Ingredients.topping_names(toppings.get(id, 0))
	if not extras.is_empty():
		holding += "\nToppings: " + extras
	if sandbox:
		return "1 McSkitter  2 Jawbreaker  3 Slopwich  4 Bunshee\n5 Stack Attack  6 Sear-Scream  7 Pickleback  8 Cheddar Wrecker  ·  0 Clear\nHealth ∞   ·   Holding: %s   ·   %s\n%s\nLMB Swing   ·   Space Jump   ·   C Camera   ·   R Reset\n%s" % [
			holding, prompt, inventory_text(id), message]
	var special: String = Ingredients.CATALOG[Ingredients.SPECIALS[special_index]].name
	return "%02d:%02d   ·   Till $%d / $%d   ·   Orders %d   ·   Health %d/%d\nClassic $%d  /  Mystery $%d   ·   Special: %s (+$%d)\nHolding: %s\n%s   ·   Q toss   ·   LMB spatula\n%s\n%s" % [
		floori(seconds / 60.0), seconds % 60, cash, target_cash, served, health.get(id, MAX_HEALTH), MAX_HEALTH, CLASSIC_PAY, MYSTERY_PAY,
		special, Ingredients.SPECIAL_BONUS, holding, prompt, inventory_text(id), message]


func inventory_text(id: int) -> String:
	var selected: int = active_slots.get(id, 0)
	var slots: Array = pockets.get(id, [Vector2i.ZERO, Vector2i.ZERO, Vector2i.ZERO])
	var labels := PackedStringArray()
	for index in range(SLOT_COUNT):
		var item: int = hands.get(id, Item.EMPTY) if index == selected else slots[index].x
		var name: String = "—" if item == Item.EMPTY else NAMES[item]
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
	label.text = "%s\n$%d%s" % [ingredient.name, ingredient.cost, "  /  RISKY" if ingredient.risk > 0.0 else ""]
