extends SceneTree

const Room = preload("res://game/main.tscn")
const Profiles = preload("res://game/crew_profiles.gd")
const Player = preload("res://game/player.gd")
const Shift = preload("res://game/shift.gd")
const HOST := 1
const GUEST := 2


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var room = Room.instantiate()
	room.profile_store = Profiles.new("res://tests/nonexistent_presets.cfg")
	root.add_child(room)
	room.set_physics_process(false)
	room._spawn(HOST, Shift.STATIONS[Shift.Station.WINDOW] + Vector3(0, 0.02, 0.91))
	room._spawn(GUEST, Vector3(-3, 0.02, 3))
	await physics_frame
	await physics_frame
	var passed := await _check_swings(room)
	if passed:
		print("PASS: the reticle showed swing recovery, returned to ready locally, and flashed only for confirmed local hits.")
	quit(0 if passed else 1)


func _check_swings(room) -> bool:
	var kitchen: Shift = room.shift
	kitchen.act(HOST, Shift.Action.START, Vector3.ZERO, room.players)
	kitchen.cash = kitchen.target_cash
	kitchen.tick(0.0, room.players, room._respawn)
	kitchen.act(HOST, Shift.Action.USE, Vector3.ZERO, room.players)
	var host: Player = room.players[HOST]
	host.show_held(kitchen.held_model(Shift.Item.EMPTY, 0))
	room.mode = room.Mode.HOST
	room._set_menu(false)
	var attack := InputEventMouseButton.new()
	attack.button_index = MOUSE_BUTTON_LEFT
	attack.pressed = true
	room._input(attack)
	if not _expect(room.pending_actions.is_empty() and host.swing_tween == null,
			"a countdown click neither queued an attack nor animated a swing"):
		return false
	kitchen.tick(Shift.BREAKOUT_COUNTDOWN, room.players, room._respawn)
	if not _expect(kitchen.phase == Shift.Phase.BREAKOUT and kitchen.enemy != null, "the host started the breakout"):
		return false
	room._input(attack)
	if not _expect(room.pending_actions.get(HOST, []).size() == 1 and host.swing_tween != null,
			"a fresh click after the countdown queued and animated the swing"):
		return false
	var queued_swing := host.swing_tween
	room._input(attack)
	room._update_reticle(HOST, false, 0.0)
	if not _expect(room.pending_actions.get(HOST, []).size() == 1 and host.swing_tween == queued_swing
			and room.reticle.text == "·" and not kitchen.swing_recovering(HOST),
			"a second click before the host resolved the swing kept the first request and showed recovery"):
		return false
	room.pending_actions.clear()
	room.mode = room.Mode.MENU
	var swing_point := kitchen.enemy.position + Vector3(0, 0.02, 1.35)
	room.players[GUEST].position = swing_point
	kitchen.act(GUEST, Shift.Action.SWING, Vector3.FORWARD, room.players)
	var guest_hit := var_to_bytes(kitchen.snapshot())
	room.players[HOST].position = swing_point
	kitchen.act(HOST, Shift.Action.SWING, Vector3.BACK, room.players)
	kitchen.act(HOST, Shift.Action.SWING, Vector3.FORWARD, room.players)
	if not _expect(kitchen.enemy_health == 2 and kitchen.last_hit_msec.has(GUEST) and not kitchen.last_hit_msec.has(HOST),
			"the guest hit landed and the host miss and cooldown produced no confirmation"):
		return false
	var previous_swing := host.swing_tween
	room.mode = room.Mode.HOST
	room._input(attack)
	if not _expect(room.pending_actions.is_empty() and host.swing_tween == previous_swing,
			"clicking during recovery neither queued an attack nor restarted the swing animation"):
		return false
	room.mode = room.Mode.MENU
	var host_miss := var_to_bytes(kitchen.snapshot())
	await _wait_for_swing(kitchen)
	host.set_look(0.0, 0.0)
	room.mode = room.Mode.HOST
	room._input(attack)
	room.network_tick = 0
	room._physics_process(0.0)
	room.mode = room.Mode.MENU
	if not _expect(kitchen.enemy_health == 1, "the first click after recovery landed normally"):
		return false
	var host_hit := var_to_bytes(kitchen.snapshot())
	await _wait_for_swing(kitchen)
	kitchen.act(HOST, Shift.Action.SWING, Vector3.FORWARD, room.players)
	if not _expect(kitchen.enemy == null, "the finishing swing landed"):
		return false
	var finishing_hit := var_to_bytes(kitchen.snapshot())

	var positions := {HOST: swing_point, GUEST: swing_point}
	room._reset("Switch to offline snapshot playback.")
	room.mode = room.Mode.CLIENT
	_play_snapshot(room, positions, guest_hit)
	if not _expect(room.reticle.visible and room.reticle.text == "+", "the other cook's hit did not flash the local reticle"):
		return false
	_play_snapshot(room, positions, host_miss)
	if not _expect(room.reticle.visible and room.reticle.text == "·", "a local miss showed recovery without a hit flash"):
		return false
	await _wait_for_swing(kitchen)
	room._update_reticle(HOST, false, 0.0)
	if not _expect(room.reticle.text == "+", "the ready reticle returned without another snapshot"):
		return false
	_play_snapshot(room, positions, host_hit)
	if not _expect(room.reticle.visible and room.reticle.text == "×", "the local hit flashed the first-person reticle"):
		return false
	_play_snapshot(room, positions, host_hit, 0.25)
	if not _expect(room.reticle.text == "·", "a duplicate snapshot showed recovery after the hit flash expired"):
		return false
	room.players[HOST].toggle_camera()
	_play_snapshot(room, positions, host_hit)
	if not _expect(not room.reticle.visible, "front-facing view hid the normal reticle"):
		return false
	_play_snapshot(room, positions, finishing_hit)
	if not _expect(room.reticle.visible and room.reticle.text == "×", "the finishing hit flashed in front-facing view after the mutant disappeared"):
		return false
	room._set_menu(true)
	_play_snapshot(room, positions, finishing_hit)
	if not _expect(not room.reticle.visible, "the pause menu hid the marker"):
		return false
	room._set_menu(false)
	var warning := bytes_to_var(guest_hit) as Dictionary
	warning.bite_target = GUEST
	warning.bite_windup = Shift.BREAKOUT_BITE_WINDUP
	_play_snapshot(room, positions, var_to_bytes(warning))
	var guest_tag: Label3D = room.players[GUEST].name_tag
	var guest_name: String = room.players[GUEST].profile.name
	if not _expect(guest_tag.visible and guest_tag.text == "! " + guest_name
			and not room.players[HOST].name_tag.visible,
			"snapshot playback marked only the teammate targeted by the bite"):
		return false
	room.network_tick = 0
	room._physics_process(Shift.BREAKOUT_BITE_WINDUP)
	if not _expect(guest_tag.text == guest_name, "the target nameplate reset when the windup expired without another snapshot"):
		return false
	_play_snapshot(room, positions, var_to_bytes(warning))
	_play_snapshot(room, positions, guest_hit)
	return _expect(guest_tag.text == guest_name, "a snapshot clearing the bite removed the nameplate warning immediately")


func _wait_for_swing(kitchen: Shift) -> void:
	while Time.get_ticks_msec() < int(kitchen.swings[HOST]):
		await process_frame


func _play_snapshot(room, positions: Dictionary, kitchen_state: PackedByteArray, delta := 0.0) -> void:
	room._receive_snapshot(positions, bytes_to_var(kitchen_state))
	room.network_tick = 0
	room._physics_process(delta)


func _expect(ok: bool, description: String) -> bool:
	if not ok:
		printerr("FAIL: " + description)
	return ok
