extends Node3D

const Player = preload("res://game/player.gd")
const Shift = preload("res://game/shift.gd")
const ShackDecor = preload("res://game/shack_decor.gd")
const Profiles = preload("res://game/crew_profiles.gd")
const CrewCreator = preload("res://game/crew_creator.gd")
const Props = preload("res://game/props.gd")
const PORT := 26042
const CAPACITY := 8
const HIT_MARKER_TIME := 0.18
const EXIT_SIGN_COLOR := Color("b6ef54")
const STOCKROOM_SIGN_COLOR := Color("d9d49e")
const COLORS := [Color("ed5954"), Color("4dc9c1"), Color("ebba4d"), Color("8898ed"),
	Color("ec83bb"), Color("80b46d"), Color("e18c57"), Color("a78aca")]

enum Mode { MENU, HOST, CLIENT }
@export var lab_scene := false
var mode := Mode.MENU
var players: Dictionary = {}
var intents: Dictionary = {}
var intent_times: Dictionary = {}
var pending_actions: Dictionary = {}
var local_swing_ready_msec := 0
var shown_items: Dictionary = {}
var network_tick := 0
var menu: PanelContainer
var connect_options: VBoxContainer
var address: LineEdit
var status: Label
var hud: Label
var reticle: Label
var seen_hit_msec := 0
var hit_marker_time := 0.0
var leave: Button
var camera_button: Button
var exit_drill_button: Button
var exit_drill_origin := Vector3.ZERO
var exit_drill_look := Vector2.ZERO
var lean_hint: Label
var lobby_camera: Camera3D
var shift: Shift
var stockroom_sign: Label3D
var exit_route_signs: Array[Label3D] = []
var exit_floor_route: Node3D
var profile_store: Profiles
var creator: CrewCreator
var next_after_creator := Mode.MENU
var crew_profiles: Dictionary = {}
var rack_choice := 0
var pantry_choice := 0


func _ready() -> void:
	if profile_store == null:
		profile_store = Profiles.new()
	var keys := {"left": KEY_A, "right": KEY_D, "forward": KEY_W, "back": KEY_S,
		"use": KEY_E, "discard": KEY_Q, "start_shift": KEY_R, "flashlight": KEY_F,
		"jump": KEY_SPACE, "camera": KEY_C, "next_slot": KEY_TAB, "browse_left": KEY_LEFT, "browse_right": KEY_RIGHT,
		"lean_left": KEY_Z, "lean_right": KEY_X, "slide": KEY_CTRL}
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var key := InputEventKey.new()
			key.physical_keycode = keys[action]
			InputMap.action_add_event(action, key)
	_build_room()
	shift = Shift.new()
	shift.sandbox = lab_scene
	add_child(shift)
	_build_menu()
	if lab_scene:
		_open_lab()
		return
	multiplayer.peer_connected.connect(_peer_joined)
	multiplayer.connected_to_server.connect(_publish_local_profile)
	multiplayer.peer_disconnected.connect(_peer_left)
	multiplayer.connection_failed.connect(_reset.bind("Could not connect to the host."))
	multiplayer.server_disconnected.connect(_reset.bind("The host has left."))


func host_game() -> void:
	if mode != Mode.MENU or lab_scene:
		return
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_server(PORT, CAPACITY - 1)
	if error != OK:
		status.text = "Could not host on UDP port %d." % PORT
		return
	mode = Mode.HOST
	multiplayer.multiplayer_peer = peer
	crew_profiles[1] = profile_store.active().duplicate()
	_spawn(1, _spawn_point())
	_set_menu(false)


func join_game(host: String) -> void:
	if mode != Mode.MENU or lab_scene or host.strip_edges().is_empty():
		return
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(host.strip_edges(), PORT) != OK:
		status.text = "Could not start a connection. Check the address."
		return
	mode = Mode.CLIENT
	multiplayer.multiplayer_peer = peer
	status.text = "Connecting…"
	_set_menu(true)


func _open_lab() -> void:
	mode = Mode.HOST
	_spawn(1, Vector3(0, 0.02, 4.5))
	shift.act(1, Shift.Action.START, Vector3.ZERO, players)
	_set_menu(false)


func _open_breakout_rehearsal() -> void:
	if mode != Mode.MENU or lab_scene or not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		return
	mode = Mode.HOST
	_spawn(1, Vector3(0, 0.02, 4.5))
	shift.prepare_rehearsal(players)
	_set_menu(false)


func _start_exit_drill() -> void:
	if mode != Mode.HOST or not multiplayer.multiplayer_peer is OfflineMultiplayerPeer:
		return
	var cook: Player = players.get(multiplayer.get_unique_id())
	var repeat := shift.can_repeat_exit_drill()
	if cook == null or not shift.prepare_exit_drill():
		return
	if repeat:
		cook.position = exit_drill_origin
		cook.reset_movement()
		cook.set_look(exit_drill_look.x, exit_drill_look.y)
	else:
		exit_drill_origin = cook.position
		exit_drill_look = Vector2(cook.look_yaw, cook.look_pitch)
	_set_menu(false)


func _peer_joined(id: int) -> void:
	if mode == Mode.HOST:
		_spawn(id, _spawn_point())
		_receive_crew_profiles.rpc_id(id, crew_profiles)


func _peer_left(id: int) -> void:
	if mode == Mode.HOST and players.has(id):
		shift.recover_departing_supplies(id)
		_remove_player(id)
		if players.size() > 1:
			_receive_crew_profiles.rpc(crew_profiles)


func _publish_local_profile() -> void:
	if mode == Mode.CLIENT:
		_submit_crew_profile.rpc_id(1, profile_store.active())


@rpc("any_peer", "call_remote", "reliable")
func _submit_crew_profile(look: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id()
	if mode != Mode.HOST or not players.has(id) or crew_profiles.has(id):
		return
	crew_profiles[id] = Profiles.clean(look, _default_crew(id))
	players[id].set_profile(crew_profiles[id])
	_receive_crew_profiles.rpc(crew_profiles)


@rpc("authority", "call_remote", "reliable")
func _receive_crew_profiles(looks: Dictionary) -> void:
	if mode != Mode.CLIENT:
		return
	crew_profiles = looks
	for id in crew_profiles:
		if players.has(id):
			players[id].set_profile(crew_profiles[id])


func _default_crew(id: int) -> Dictionary:
	var look := Profiles.defaults()
	look.name = "Crew Mate"
	var shirts: Array = Profiles.PALETTES.shirt.keys()
	look.shirt = shirts[id % shirts.size()]
	return look


func _movement_input(yaw: float) -> Vector2:
	var axes := Input.get_vector("left", "right", "forward", "back")
	return axes.rotated(-yaw)


func _physics_process(delta: float) -> void:
	if mode == Mode.MENU or (menu.visible and (lab_scene or shift.rehearsal)):
		return
	var local_id := multiplayer.get_unique_id()
	var local: Player = players.get(local_id)
	var intent := Vector2.ZERO
	var lean_input := 0.0
	if local and not menu.visible:
		intent = _movement_input(local.look_yaw)
		lean_input = Input.get_axis("lean_left", "lean_right")
	network_tick = (network_tick + 1) % 3
	if mode == Mode.HOST:
		var now := Time.get_ticks_msec()
		for id in players:
			var movement := Vector2.ZERO
			if id == 1:
				movement = intent
			elif now - int(intent_times.get(id, -1000)) < 350:
				movement = intents[id]
			players[id].move_on_host(movement, delta)
		for id in pending_actions:
			for request in pending_actions[id]:
				if request[0] == Shift.Action.JUMP:
					players[id].jump_on_host()
				elif request[0] == Shift.Action.SLIDE:
					var direction: Vector3 = request[1]
					players[id].slide_on_host(Vector2(direction.x, direction.z))
				else:
					shift.act(id, request[0], request[1], players, request[2], request[3], request[4])
					if request[0] == Shift.Action.NEXT_SLOT:
						_send_inventory(id)
					elif request[0] == Shift.Action.START:
						for player_id in players:
							_send_inventory(player_id)
		pending_actions.clear()
		shift.tick(delta, players, _respawn)
		if network_tick == 0 and players.size() > 1:
			var snapshot := {}
			var lowered := {}
			for id in players:
				snapshot[id] = players[id].position
				if players[id].posture != Player.Posture.STANDING:
					lowered[id] = players[id].posture
			_receive_snapshot.rpc(snapshot, shift.snapshot(), lowered)
	elif local:
		if network_tick == 0:
			_send_intent.rpc_id(1, intent)
		for player in players.values():
			player.interpolate_on_client(delta)
	if not shift.can_swing():
		local_swing_ready_msec = 0
	shift.update_visuals(delta, mode == Mode.CLIENT)
	var rally_open := shift.phase == Shift.Phase.BREAKOUT and shift.breakout_left == 0
	_update_exit_route(rally_open)
	for id in players:
		players[id].show_health(shift.health.get(id, Shift.MAX_HEALTH), Shift.MAX_HEALTH)
		players[id].show_bite_target(id == shift.bite_target and shift.bite_windup > 0.0)
		var item: int = shift.hands.get(id, Shift.Item.EMPTY)
		var mask: int = shift.toppings.get(id, 0)
		if shift.phase in [Shift.Phase.BREAKOUT_COUNTDOWN, Shift.Phase.BREAKOUT]:
			item = Shift.Item.EMPTY
			mask = 0
		var tool := shift.weapon_for(id)
		var look := Vector3i(item, mask, tool if item == Shift.Item.EMPTY else 0)
		if shown_items.get(id, Vector3i(-1, 0, 0)) != look:
			shown_items[id] = look
			players[id].show_held(shift.held_model(item, mask, tool))
	if local:
		local.update_camera(lean_input, delta)
		_update_reticle(local_id, local.front_facing, delta)
		var header := "MUTATION LAB" if lab_scene else "%d / %d crew · NIGHT SHIFT" % [players.size(), CAPACITY]
		if shift.rehearsal:
			header = "SOLO BREAKOUT REHEARSAL"
		header += "  ·  %s" % local.profile.name
		if not lab_scene and shift.phase == Shift.Phase.READY and players.size() > 1:
			var guests := PackedStringArray()
			for id in players:
				if id != local_id:
					guests.append(players[id].profile.name)
			for first in range(0, guests.size(), 2):
				header += "\n" + "   /   ".join(guests.slice(first, first + 2))
		var waiting := _rally_waiting() if rally_open else ""
		var bite_cook: Player = players.get(shift.bite_target)
		var bite_cook_name: String = bite_cook.profile.name if bite_cook != null else ""
		hud.text = "%s\n%s%s" % [
			header, shift.briefing(local_id, local.position, rack_choice, pantry_choice, bite_cook_name), waiting]


func _rally_waiting() -> String:
	var missing := PackedStringArray()
	for id in shift.exit_crew:
		if players.has(id) and not shift.exit_ready.has(id):
			var cook: Player = players[id]
			var point := cook.target if mode == Mode.CLIENT else cook.position
			missing.append("%s in %s" % [cook.profile.name, Shift.room_location(point)])
	var lines := PackedStringArray()
	for first in range(0, missing.size(), 2):
		lines.append(", ".join(missing.slice(first, first + 2)))
	return "\nStill outside the exit\n" + "\n".join(lines) if not lines.is_empty() else ""


func _update_reticle(id: int, front_facing: bool, delta: float) -> void:
	var confirmed_hit: int = shift.last_hit_msec.get(id, 0)
	hit_marker_time = maxf(0.0, hit_marker_time - delta)
	if confirmed_hit > seen_hit_msec:
		seen_hit_msec = confirmed_hit
		hit_marker_time = HIT_MARKER_TIME if not menu.visible else 0.0
	var hit := hit_marker_time > 0.0
	var recovering := shift.can_swing() and _local_swing_recovering(id)
	var crosshair := "·" if recovering else "+"
	reticle.text = "×" if hit else crosshair
	reticle.modulate = Color("ffdb76") if hit else Color.WHITE
	reticle.visible = not menu.visible and (hit or not front_facing)


func _local_swing_recovering(id: int) -> bool:
	return Time.get_ticks_msec() < local_swing_ready_msec or shift.swing_recovering(id)


@rpc("any_peer", "call_remote", "unreliable_ordered")
func _send_intent(intent: Vector2) -> void:
	var id := multiplayer.get_remote_sender_id()
	if mode == Mode.HOST and players.has(id) and intent.is_finite():
		intents[id] = intent.limit_length()
		intent_times[id] = Time.get_ticks_msec()


func request_action(action: int, aim := Vector3.ZERO, choice := 0) -> void:
	var expected_item := Vector2i.ZERO
	var expected_slot := -1
	if action == Shift.Action.USE:
		var id := multiplayer.get_unique_id()
		var cook: Player = players.get(id)
		if cook != null and shift.can_pick_up_brine_heart(cook.position):
			action = Shift.Action.PICK_UP_BRINE_HEART
		elif cook != null and shift.can_pick_up_find(cook.position):
			action = Shift.Action.PICK_UP_FIND
			choice = shift.scavenging.drop_kind
		elif cook != null:
			var station := shift.nearby_station(cook.position)
			match station:
				Shift.Station.HANDOFF:
					if shift.breakout_meal_waiting_for_injury():
						return
					var sharing := (shift.phase == Shift.Phase.BREAKOUT
						and not shift.tray_holds_ordinary_item() and not shift.can_load_first_breakout_meal(id))
					action = Shift.Action.SHARE_BREAKOUT_MEAL if sharing else Shift.Action.USE_TRAY
					choice = shift.tray_revision
					expected_item = shift.held_item(id)
					expected_slot = shift.active_slots.get(id, 0)
				Shift.Station.PANTRY:
					action = Shift.Action.USE_PANTRY
					expected_item = shift.held_item(id)
					expected_slot = shift.active_slots.get(id, 0)
				Shift.Station.RACK:
					if choice < 0 or choice >= Shift.Weapons.STOCK.size():
						return
					if shift.phase in [Shift.Phase.OPEN, Shift.Phase.WON] and shift.rack_shortfall(choice) > 0:
						return
					action = Shift.Action.USE_RACK
				Shift.Station.STOCK, Shift.Station.MYSTERY:
					if shift.phase == Shift.Phase.OPEN:
						action = Shift.Action.BUY_PATTY
						choice = station
						expected_item = shift.held_item(id)
						expected_slot = shift.active_slots.get(id, 0)
				Shift.Station.GRILL:
					if shift.phase == Shift.Phase.OPEN:
						action = Shift.Action.USE_GRILL
						choice = shift.grill_offer()
						expected_item = shift.held_item(id)
						expected_slot = shift.active_slots.get(id, 0)
				Shift.Station.BUNS, Shift.Station.CHEESE, Shift.Station.VODKA, Shift.Station.PICKLES, Shift.Station.LETTUCE:
					if shift.phase == Shift.Phase.OPEN:
						action = Shift.Action.USE_RECIPE_STATION
						choice = station
						expected_item = shift.held_item(id)
						expected_slot = shift.active_slots.get(id, 0)
						if station == Shift.Station.BUNS and expected_item.x == Shift.Item.MYSTERY_COOKED:
							action = Shift.Action.BUN_MYSTERY
							choice = shift.mystery_bun_risk()
					elif shift.phase == Shift.Phase.WON and station == Shift.Station.PICKLES:
						if shift.gear_up_pickle_shortfall() > 0:
							return
						action = Shift.Action.FINISH_WITH_PICKLES
						expected_item = shift.held_item(id)
						expected_slot = shift.active_slots.get(id, 0)
				Shift.Station.WINDOW:
					if shift.phase == Shift.Phase.OPEN:
						choice = shift.order_offer(id)
						action = Shift.Action.SERVE_ORDER_ACCEPT_HEART_LOSS if shift.order_risks_brine_heart(choice) else Shift.Action.SERVE_ORDER
						expected_item = shift.held_item(id)
						expected_slot = shift.active_slots.get(id, 0)
					elif shift.phase in [Shift.Phase.WON, Shift.Phase.BREAKOUT_COUNTDOWN, Shift.Phase.BREAKOUT]:
						action = Shift.Action.USE_BREAKOUT_WINDOW
						choice = int(id == 1 and shift.can_confirm_breakout_without_heart())
						expected_item = shift.held_item(id)
						expected_slot = shift.active_slots.get(id, 0)
					elif id == 1 and shift.can_retry_breakout():
						action = Shift.Action.RETRY_BREAKOUT
	if mode == Mode.HOST:
		_queue_action(1, action, aim, choice, expected_item, expected_slot)
	elif mode == Mode.CLIENT:
		_send_action.rpc_id(1, action, aim, choice, expected_item, expected_slot)


@rpc("any_peer", "call_remote", "reliable")
func _send_action(action: int, aim: Vector3, choice: int, expected_item: Vector2i, expected_slot: int) -> void:
	var id := multiplayer.get_remote_sender_id()
	if (mode == Mode.HOST and players.has(id) and action >= Shift.Action.USE and action <= Shift.Action.BUY_PATTY
			and action not in [Shift.Action.START, Shift.Action.RETRY_BREAKOUT]):
		_queue_action(id, action, aim, choice, expected_item, expected_slot)


func _queue_action(id: int, action: int, aim: Vector3, choice: int, expected_item := Vector2i.ZERO, expected_slot := -1) -> void:
	var queue: Array = pending_actions.get(id, [])
	if queue.size() < 4:
		queue.append([action, aim, choice, expected_item, expected_slot])
		pending_actions[id] = queue


func _send_inventory(id: int) -> void:
	if id != 1:
		_receive_inventory.rpc_id(id, shift.active_slots[id], shift.pockets[id])


@rpc("authority", "call_remote", "reliable")
func _receive_inventory(selected: int, slots: Array) -> void:
	if mode == Mode.CLIENT:
		var id := multiplayer.get_unique_id()
		shift.active_slots[id] = selected
		shift.pockets[id] = slots


@rpc("authority", "call_remote", "unreliable_ordered")
func _receive_snapshot(snapshot: Dictionary, kitchen: Dictionary, lowered := {}) -> void:
	if mode != Mode.CLIENT:
		return
	for id in players.keys():
		if not snapshot.has(id):
			_remove_player(id)
	for id in snapshot:
		if not players.has(id):
			_spawn(id, snapshot[id])
			if id == multiplayer.get_unique_id():
				status.text = "Connected."
				_set_menu(false)
		var player: Player = players[id]
		var posture: Player.Posture = lowered.get(id, Player.Posture.STANDING)
		if id != multiplayer.get_unique_id():
			var offset := (snapshot[id] as Vector3) - player.target
			if offset.length_squared() > 0.005:
				player.avatar.rotation.y = atan2(offset.x, offset.z)
		player.target = snapshot[id]
		# Use the position that has standing clearance before raising a trailing client pose.
		if posture == Player.Posture.STANDING and player.posture != Player.Posture.STANDING:
			player.position = player.target
		player.posture = posture
	shift.receive(kitchen)


func _spawn_point() -> Vector3:
	for slot in range(CAPACITY):
		var point := Vector3(-5 + 1.4 * slot, 0.02, 4.5)
		var clear := true
		for player in players.values():
			if player.position.distance_to(point) < 0.9:
				clear = false
		if clear:
			return point
	return Vector3(0, 0.02, 3)


func _spawn(id: int, point: Vector3) -> void:
	var player: Player = Player.new()
	player.setup(point, COLORS[id % COLORS.size()])
	add_child(player)
	players[id] = player
	shift.add_player(id)
	var is_local := id == multiplayer.get_unique_id()
	var look: Dictionary = crew_profiles.get(id, profile_store.active() if is_local else _default_crew(id))
	player.set_profile(look)
	if is_local:
		player.enable_view()


func _remove_player(id: int) -> void:
	players[id].queue_free()
	players.erase(id)
	intents.erase(id)
	intent_times.erase(id)
	pending_actions.erase(id)
	shown_items.erase(id)
	crew_profiles.erase(id)
	shift.remove_player(id)


func _respawn(id: int) -> void:
	players[id].position = _spawn_point()
	players[id].reset_movement()


func _reset(message: String) -> void:
	mode = Mode.MENU
	var peer := multiplayer.multiplayer_peer
	if peer is ENetMultiplayerPeer:
		peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	for id in players.keys():
		_remove_player(id)
	crew_profiles.clear()
	seen_hit_msec = 0
	hit_marker_time = 0.0
	local_swing_ready_msec = 0
	exit_drill_origin = Vector3.ZERO
	exit_drill_look = Vector2.ZERO
	shift.reset()
	shift.update_visuals(0.0, false)
	_update_exit_route(false)
	lobby_camera.make_current()
	status.text = message
	_set_menu(true)


func _input(event: InputEvent) -> void:
	var local: Player = players.get(multiplayer.get_unique_id())
	if local == null:
		return
	if event.is_action_pressed("ui_cancel") and (not event is InputEventKey or not event.echo):
		_set_menu(not menu.visible)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and not menu.visible:
		local.look(event.relative)
	elif not menu.visible:
		if lab_scene and event is InputEventKey and event.pressed and not event.echo and _lab_key(event.physical_keycode):
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("flashlight"):
			local.toggle_flashlight()
		elif event.is_action_pressed("jump"):
			request_action(Shift.Action.JUMP)
		elif event.is_action_pressed("slide"):
			# Carry the press-time direction so this request does not depend on a 20 Hz intent arriving first.
			var direction := _movement_input(local.look_yaw)
			request_action(Shift.Action.SLIDE, Vector3(direction.x, 0.0, direction.y))
		elif event.is_action_pressed("camera"):
			local.toggle_camera()
		elif event.is_action_pressed("next_slot"):
			request_action(Shift.Action.NEXT_SLOT)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("browse_left") or event.is_action_pressed("browse_right"):
			var step := -1 if event.is_action_pressed("browse_left") else 1
			match shift.nearby_station(local.position):
				Shift.Station.RACK:
					rack_choice = posmod(rack_choice + step, Shift.Weapons.STOCK.size())
				Shift.Station.PANTRY:
					pantry_choice = shift.browse_pantry(pantry_choice, step)
		elif event.is_action_pressed("use"):
			var station := shift.nearby_station(local.position)
			request_action(Shift.Action.USE, Vector3.ZERO, rack_choice if station == Shift.Station.RACK else pantry_choice)
		elif event.is_action_pressed("discard"):
			request_action(Shift.Action.DISCARD)
		elif event.is_action_pressed("start_shift") and mode == Mode.HOST:
			request_action(Shift.Action.START)
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var id := multiplayer.get_unique_id()
			if not shift.can_swing() or _local_swing_recovering(id):
				return
			var tool := shift.weapon_for(id)
			local_swing_ready_msec = Time.get_ticks_msec() + int(Shift.Weapons.CATALOG[tool].cooldown)
			var forward := -local.view.global_transform.basis.z
			local.animate_swing()
			if tool == Shift.Weapons.Kind.FLAMETHROWER:
				local.flash_flame()
			request_action(Shift.Action.SWING, Vector3(forward.x, 0, forward.z))


func _unhandled_key_input(event: InputEvent) -> void:
	if creator != null and creator.visible and event.is_action_pressed("ui_cancel"):
		_close_creator()
		get_viewport().set_input_as_handled()


func _lab_key(key: Key) -> bool:
	if key >= KEY_F5 and key <= KEY_F8:
		shift.scavenging.sample(key - KEY_F5)
		return true
	if key == KEY_0 or key == KEY_KP_0:
		shift.lab_clear()
		return true
	if key >= KEY_1 and key <= KEY_8:
		shift.lab_spawn(key - KEY_1)
		return true
	if key >= KEY_KP_1 and key <= KEY_KP_8:
		shift.lab_spawn(key - KEY_KP_1)
		return true
	return false


func _set_menu(open: bool) -> void:
	if creator:
		creator.hide()
	menu.visible = open
	connect_options.visible = mode == Mode.MENU and not lab_scene
	leave.visible = mode != Mode.MENU
	if not lab_scene:
		leave.text = "Back to title" if shift.rehearsal else "Leave kitchen"
	camera_button.visible = players.has(multiplayer.get_unique_id())
	var repeat := shift.can_repeat_exit_drill()
	exit_drill_button.visible = repeat or (shift.rehearsal and shift.phase == Shift.Phase.WON)
	exit_drill_button.text = "Repeat exit route" if repeat else "Practice exit route"
	lean_hint.visible = camera_button.visible
	hud.visible = not open
	reticle.visible = not open
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED


func _camera_from_menu() -> void:
	var player: Player = players.get(multiplayer.get_unique_id())
	if player:
		player.toggle_camera()
		_set_menu(false)


func _open_creator(destination: int) -> void:
	if mode != Mode.MENU or creator == null:
		return
	if destination == Mode.CLIENT and address.text.strip_edges().is_empty():
		status.text = "Enter the host address first."
		return
	next_after_creator = destination
	menu.hide()
	var caption := "Done"
	if destination == Mode.HOST:
		caption = "Host as this character"
	elif destination == Mode.CLIENT:
		caption = "Join as this character"
	creator.open(caption)


func _close_creator() -> void:
	_set_menu(true)


func _confirm_creator() -> void:
	_close_creator()
	match next_after_creator:
		Mode.HOST:
			host_game()
		Mode.CLIENT:
			join_game(address.text)


func _build_menu() -> void:
	var overlay := CanvasLayer.new()
	add_child(overlay)
	var screen := CenterContainer.new()
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu = PanelContainer.new()
	menu.custom_minimum_size.x = 430
	var style := StyleBoxFlat.new()
	style.bg_color = Color("201814f5")
	style.border_color = Color("e79c58")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 22
	style.content_margin_bottom = 22
	menu.add_theme_stylebox_override("panel", style)
	screen.add_child(menu)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	menu.add_child(column)
	var title := Label.new()
	title.text = "MUTATION LAB" if lab_scene else "OMAR'S BURGER SHACK"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("ffcf91"))
	column.add_child(title)
	status = Label.new()
	status.text = "Local free practice · 1–8 release a specimen" if lab_scene else "After midnight · Host or join the night crew"
	column.add_child(status)
	connect_options = VBoxContainer.new()
	connect_options.add_theme_constant_override("separation", 8)
	column.add_child(connect_options)
	_add_button(connect_options, "Host kitchen", _open_creator.bind(Mode.HOST))
	address = LineEdit.new()
	address.text = "127.0.0.1"
	address.placeholder_text = "Host address"
	connect_options.add_child(address)
	address.text_submitted.connect(func(_host: String) -> void: _open_creator(Mode.CLIENT))
	_add_button(connect_options, "Join kitchen", _open_creator.bind(Mode.CLIENT))
	_add_button(connect_options, "Customize character", _open_creator.bind(Mode.MENU))
	_add_button(connect_options, "Mutation Lab · solo practice", get_tree().change_scene_to_file.bind("res://game/lab.tscn"))
	_add_button(connect_options, "Breakout · solo rehearsal", _open_breakout_rehearsal)
	if lab_scene:
		_add_button(column, "Resume lab", _set_menu.bind(false))
		leave = _add_button(column, "Back to title", get_tree().change_scene_to_file.bind("res://game/main.tscn"))
	else:
		leave = _add_button(column, "Leave kitchen", _reset.bind("Ready to host or join."))
		creator = CrewCreator.new()
		screen.add_child(creator)
		creator.build(profile_store)
		creator.dismissed.connect(_close_creator)
		creator.confirmed.connect(_confirm_creator)
	camera_button = _add_button(column, "Switch camera (C)", _camera_from_menu)
	exit_drill_button = _add_button(column, "Practice exit route", _start_exit_drill)
	lean_hint = Label.new()
	lean_hint.text = "Hold Z / X to lean · Tap Ctrl while moving to slide"
	lean_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(lean_hint)
	_add_button(column, "Quit", get_tree().quit)
	hud = Label.new()
	hud.position = Vector2(16, 14)
	hud.add_theme_font_size_override("font_size", 18)
	hud.add_theme_color_override("font_shadow_color", Color.BLACK)
	hud.add_theme_constant_override("shadow_offset_x", 2)
	hud.add_theme_constant_override("shadow_offset_y", 2)
	overlay.add_child(hud)
	reticle = Label.new()
	reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reticle.text = "+"
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.add_theme_color_override("font_outline_color", Color.BLACK)
	reticle.add_theme_constant_override("outline_size", 4)
	overlay.add_child(reticle)
	reticle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_set_menu(true)


func _add_button(parent: Control, caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.pressed.connect(action)
	parent.add_child(button)
	return button


func _build_room() -> void:
	var room_environment := WorldEnvironment.new()
	var lighting := Environment.new()
	lighting.background_mode = Environment.BG_COLOR
	lighting.background_color = Color("101623")
	lighting.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	lighting.ambient_light_color = Color("b9d9e0") if lab_scene else Color("c2bbc9")
	lighting.ambient_light_energy = 0.54 if lab_scene else 0.37
	room_environment.environment = lighting
	add_child(room_environment)
	_box(Vector3(0, -0.12, 0), Vector3(14, 0.24, 12), Color("181419"))
	for x in range(14):
		for z in range(12):
			var tile_color := Color("66263b") if (x + z) % 2 == 0 else Color("19181e")
			_box(Vector3(x - 6.5, 0.005, z - 5.5), Vector3(0.987, 0.01, 0.987), tile_color, false)
	var wall := Color("404c49") if lab_scene else Color("48353d")
	var barrier := _box(Vector3(0, 1.65, -6), Vector3(14, 3.3, 0.23), wall)
	barrier.hide()
	_box(Vector3(0, 0.57, -6), Vector3(14, 1.14, 0.23), wall, false)
	_box(Vector3(0, 3.00, -6), Vector3(14, 0.60, 0.23), wall, false)
	_box(Vector3(0, 1.95, -6), Vector3(7.06, 1.62, 0.23), wall, false)
	for side in [-1, 1]:
		_box(Vector3(side * 6.385, 1.95, -6), Vector3(1.23, 1.62, 0.23), wall, false)
	_build_side_rooms(wall)
	_box(Vector3(-7, 1.65, 0), Vector3(0.23, 3.3, 12), wall)
	_box(Vector3(7, 1.65, 0), Vector3(0.23, 3.3, 12), wall)
	_box(Vector3(0, 3.36, 0), Vector3(14, 0.13, 12), Color("29262c"), false)
	_box(Vector3(0, 0.48, -1), Vector3(6.8, 0.96, 1.08), Color("58282e"))
	_box(Vector3(0, 1.0, -1), Vector3(7.0, 0.13, 1.23), Color("a88673"))
	var customer: Player = Player.new()
	customer.setup(Vector3(0.84, 0.02, 0.05), Color("e7ac42"))
	add_child(customer)
	_box(Vector3(0, 0.51, -4.4), Vector3(4.4, 1.02, 1.1), Color("575356"))
	for x in [-1.55, -0.52, 0.52, 1.55]:
		_box(Vector3(x, 1.04, -4.4), Vector3(0.88, 0.045, 0.82), Color("262326"), false)
	_box(Vector3(0, 2.37, -5.81), Vector3(6.6, 1.15, 0.1), Color("402027"), false)
	var decor := ShackDecor.new()
	add_child(decor)
	decor.dress(lab_scene)
	lobby_camera = Camera3D.new()
	lobby_camera.position = Vector3(5.5, 2.6, 4.5)
	add_child(lobby_camera)
	lobby_camera.look_at(Vector3(0, 1.4, -3.5))
	lobby_camera.make_current()


func _build_side_rooms(wall: Color) -> void:
	const CENTERS := [-4.65, 0.0, 4.65]
	const NAMES := ["BREAK ROOM", "COLD STORAGE", "STOCKROOM"]
	const FLOORS := [Color("50333a"), Color("394e59"), Color("4e4837")]
	const LIGHTS := [Color("f1b57f"), Color("9ae2ff"), STOCKROOM_SIGN_COLOR]
	for index in range(CENTERS.size()):
		var x: float = CENTERS[index]
		_box(Vector3(x, -0.12, 8.2), Vector3(4.68, 0.24, 4.4), FLOORS[index])
		for side in [-1, 1]:
			_box(Vector3(x + side * 1.67, 1.65, 6), Vector3(1.33, 3.3, 0.23), wall)
		_box(Vector3(x, 2.82, 6), Vector3(2.02, 0.96, 0.25), wall)
		_box(Vector3(x, 2.62, 5.855), Vector3(1.90, 0.33, 0.07), Color("2c252b"), false)
		var sign_board := Label3D.new()
		sign_board.text = NAMES[index]
		sign_board.font_size = 54
		sign_board.pixel_size = 0.0034
		sign_board.modulate = LIGHTS[index]
		sign_board.position = Vector3(x, 2.62, 5.806)
		sign_board.rotation.y = PI
		add_child(sign_board)
		if index == 2:
			stockroom_sign = sign_board
		elif not lab_scene:
			_add_exit_route_sign("EXIT VIA DINING", Vector3(x, 2.62, 6.18))
		_box(Vector3(x, 3.19, 8.36), Vector3(0.94, 0.06, 0.22), LIGHTS[index], false)
		var light := OmniLight3D.new()
		light.position = Vector3(x, 2.99, 8.36)
		light.light_color = LIGHTS[index]
		light.light_energy = 1.04
		light.omni_range = 5.4
		add_child(light)
	for x in [-7.0, -2.325, 2.325, 7.0]:
		_box(Vector3(x, 1.65, 8.2), Vector3(0.23, 3.3, 4.4), wall)
	_box(Vector3(-1.65, 1.65, 10.4), Vector3(10.70, 3.3, 0.23), wall)
	_box(Vector3(6.30, 1.65, 10.4), Vector3(1.40, 3.3, 0.23), wall)
	_box(Vector3(4.65, 2.88, 10.4), Vector3(1.90, 0.84, 0.23), wall)
	_box(Vector3(0, 3.36, 8.2), Vector3(14, 0.13, 4.4), Color("29262c"), false)
	# Back-wall furniture leaves a clear lane in and out of each doorway.
	_box(Vector3(-4.65, 0.38, 9.56), Vector3(2.2, 0.76, 0.64), Color("733d48"))
	_box(Vector3(-4.65, 0.91, 9.83), Vector3(2.2, 0.64, 0.22), Color("8c4b55"))
	for x in [-1.38, 1.38]:
		_box(Vector3(x, 0.55, 9.52), Vector3(0.91, 1.10, 0.88), Color("53747f"))
		_box(Vector3(x, 0.79, 9.05), Vector3(0.62, 0.045, 0.055), Color("b8d6df"), false)
	for x in [3.35, 5.98]:
		_box(Vector3(x, 0.36, 9.54), Vector3(1.03, 0.72, 0.84), Color("795f4c"))
		_box(Vector3(x, 0.94, 9.60), Vector3(0.74, 0.44, 0.68), Color("9c7851"))
	_build_basement(wall)
	if not lab_scene:
		_add_exit_route_sign("EXIT UP RAMP", Vector3(Shift.EXIT_POINT.x, 0.5, 14.78))
		_build_exit_floor_route()


func _build_exit_floor_route() -> void:
	exit_floor_route = Node3D.new()
	exit_floor_route.hide()
	add_child(exit_floor_route)
	var paint := Props._paint(EXIT_SIGN_COLOR)
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var arm := BoxMesh.new()
	arm.size = Vector3(0.085, 0.016, 0.44)
	for x in [-4.65, -3.1, -1.55, 0.0, 1.55, 3.1]:
		_add_exit_chevron(Vector3(x, 0.026, 4.2), PI * 0.5, arm, paint)
	# Feed the two side doors into the dining lane, skirting the Pass Tray by Cold Storage.
	_add_exit_chevron(Vector3(-4.65, 0.026, 5.4), PI, arm, paint)
	_add_exit_chevron(Vector3(0.56, 0.026, 5.6), PI * 0.8, arm, paint)
	for z in [4.2, 5.45, 6.65]:
		_add_exit_chevron(Vector3(Shift.EXIT_POINT.x, 0.026, z), 0.0, arm, paint)


func _add_exit_chevron(point: Vector3, yaw: float, arm: BoxMesh, paint: StandardMaterial3D) -> void:
	var chevron := Node3D.new()
	chevron.position = point
	chevron.rotation.y = yaw
	exit_floor_route.add_child(chevron)
	for side in [-1, 1]:
		var stroke := Props._piece(chevron, arm, Vector3(side * 0.135, 0, 0), paint)
		stroke.rotation.y = -side * PI * 0.25


func _add_exit_route_sign(caption: String, point: Vector3) -> void:
	var sign_board := Label3D.new()
	sign_board.text = caption
	sign_board.font_size = 48
	sign_board.pixel_size = 0.0034
	sign_board.modulate = EXIT_SIGN_COLOR
	sign_board.position = point
	sign_board.hide()
	add_child(sign_board)
	exit_route_signs.append(sign_board)


func _update_exit_route(rally_open: bool) -> void:
	stockroom_sign.text = "STOCKROOM EXIT" if rally_open else "STOCKROOM"
	stockroom_sign.modulate = EXIT_SIGN_COLOR if rally_open else STOCKROOM_SIGN_COLOR
	for route_sign in exit_route_signs:
		route_sign.visible = rally_open
	if exit_floor_route != null:
		exit_floor_route.visible = rally_open


func _build_basement(wall: Color) -> void:
	var cement := Color("514e52")
	# The top plane meets both floors without a vertical lip at either end.
	var run := 4.18
	var slope := atan2(1.60, run)
	var top_center := Vector3(4.65, -0.8, 10.40 + run * 0.5)
	var thickness_offset := Vector3(0, cos(slope), sin(slope)) * 0.11
	var ramp := _box(top_center - thickness_offset, Vector3(1.92, 0.22, Vector2(run, 1.60).length()), cement)
	ramp.rotation.x = slope
	for x in [3.66, 5.64]:
		_box(Vector3(x, 0.18, 12.5), Vector3(0.20, 3.55, 4.24), wall)
	_box(Vector3(4.65, 2.12, 12.53), Vector3(2.09, 0.18, 4.25), wall, false)
	_box(Vector3(4.65, -1.72, 16.95), Vector3(4.60, 0.24, 4.78), cement)
	_box(Vector3(4.65, 1.83, 16.95), Vector3(4.60, 0.15, 4.78), wall, false)
	for x in [2.35, 6.95]:
		_box(Vector3(x, 0.12, 16.95), Vector3(0.22, 3.46, 4.78), wall)
	for x in [3.03, 6.27]:
		_box(Vector3(x, 0.12, 14.60), Vector3(1.35, 3.46, 0.24), wall)
	_box(Vector3(4.65, 0.12, 19.32), Vector3(4.60, 3.46, 0.23), wall)
	_box(Vector3(3.36, -1.14, 18.52), Vector3(0.76, 0.93, 0.83), Color("605143"))
	_box(Vector3(5.86, -1.19, 18.40), Vector3(0.71, 0.83, 0.72), Color("675752"))
	var concrete := PlaneMesh.new()
	concrete.size = Vector2(4.41, 4.56)
	var finish: StandardMaterial3D = Props._pattern("cellar_cement").duplicate()
	finish.uv1_scale = Vector3(3.0, 3.0, 1.0)
	Props._piece(self, concrete, Vector3(4.65, -1.593, 16.92), finish)
	for stripe in range(7):
		var tint := Color("ad8049") if stripe % 2 == 0 else Color("372b34")
		_box(Vector3(3.92 + stripe * 0.24, -1.587, 15.07), Vector3(0.23, 0.008, 0.21), tint, false)
	for stripe in range(6):
		_box(Vector3(4.36 + stripe * 0.115, -1.580, 17.75), Vector3(0.06, 0.012, 0.36), Color("29272c"), false)
	for y in [0.86, 1.08]:
		_box(Vector3(4.65, y, 19.13), Vector3(4.30, 0.073, 0.075), Color("74503d"), false)
		for x in [3.04, 4.08, 5.19, 6.25]:
			_box(Vector3(x, y, 19.11), Vector3(0.12, 0.107, 0.105), Color("a0775d"), false)
	_box(Vector3(4.65, 0.33, 19.12), Vector3(2.22, 0.47, 0.077), Color("473038"), false)
	var note := Label3D.new()
	note.text = "DRY STORAGE\nSTOP FEEDING THE CHICKEN"
	note.position = Vector3(4.65, 0.33, 19.065)
	note.rotation.y = PI
	note.font_size = 64
	note.pixel_size = 0.0021
	note.modulate = Color("debd91")
	add_child(note)
	var sign_board := Label3D.new()
	sign_board.text = "BASEMENT"
	sign_board.position = Vector3(4.65, 2.58, 10.265)
	sign_board.rotation.y = PI
	sign_board.pixel_size = 0.0041
	sign_board.modulate = Color("ffbe80")
	add_child(sign_board)
	for point in [Vector3(4.65, 1.78, 12.38), Vector3(4.65, 1.45, 17.25)]:
		var light := OmniLight3D.new()
		light.position = point
		light.light_color = Color("e0a771")
		light.light_energy = 1.1
		light.omni_range = 5.6
		add_child(light)


func _box(at: Vector3, size: Vector3, tint: Color, solid := true) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.95
	visual.mesh = mesh
	visual.material_override = material
	visual.position = at
	add_child(visual)
	if solid:
		var body := StaticBody3D.new()
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collider.shape = shape
		body.add_child(collider)
		visual.add_child(body)
	return visual
