extends SceneTree

const Room = preload("res://game/main.tscn")
const Player = preload("res://game/player.gd")
const Profiles = preload("res://game/crew_profiles.gd")
const Shift = preload("res://game/shift.gd")
const STEP := 1.0 / 60.0
const GUEST := 2


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var room = Room.instantiate()
	room.profile_store = Profiles.new("res://tests/nonexistent_presets.cfg")
	root.add_child(room)
	room.set_physics_process(false)
	room.mode = room.Mode.HOST
	room._spawn(1, Vector3(-3, 0.02, 3))
	room._spawn(GUEST, Vector3(0, 0.02, 3))
	room._set_menu(false)
	var local: Player = room.players[1]
	var guest: Player = room.players[GUEST]
	var ceiling: MeshInstance3D = room._box(Vector3(1.53, 1.23, 3), Vector3(1.50, 0.30, 1.5), Color.BLACK)
	var wall: MeshInstance3D = room._box(Vector3(2.25, 1.6, 3), Vector3(0.06, 3.2, 1.5), Color.BLACK)
	await _step(room, 8)

	var ctrl := InputEventKey.new()
	ctrl.physical_keycode = KEY_CTRL
	ctrl.pressed = true
	room._input(ctrl)
	await _step(room)
	if not _expect(local.posture == Player.Posture.STANDING, "Ctrl alone did not slide"):
		return
	Input.action_press("right")
	room._input(ctrl)
	Input.action_release("right")
	await _step(room)
	if not _expect(local.posture == Player.Posture.SLIDING
			and is_equal_approx(local.view.position.y, Player.CROUCH_EYE_HEIGHT),
			"Ctrl with movement started a slide and dropped the view"):
		return
	var start_x := local.position.x
	await _step(room, 8)
	if not _expect(local.position.x - start_x > Player.SPEED * STEP * 8,
			"the slide carried momentum faster than walking after the key was released"):
		return
	await _step(room, 19)
	var end_x := local.position.x
	room.request_action(Shift.Action.SLIDE, Vector3.RIGHT)
	await _step(room, 5)
	if not _expect(local.posture == Player.Posture.STANDING and local.recovery_time > 0
			and is_equal_approx(local.position.x, end_x),
			"the burst ended on time and recovery rejected another request"):
		return
	await _step(room, 42)
	room.request_action(Shift.Action.JUMP)
	room.request_action(Shift.Action.SLIDE, Vector3.LEFT)
	await _step(room, 8)
	room.request_action(Shift.Action.SLIDE, Vector3.LEFT)
	await _step(room)
	if not _expect(local.position.y > 0.3 and local.posture == Player.Posture.STANDING,
			"the host rejected slide requests at jump launch and in the air"):
		return

	# Exercise the same queued action used by a guest after RPC sender validation.
	room._queue_action(GUEST, Shift.Action.SLIDE, Vector3.RIGHT * 100.0, 0)
	await _step(room)
	if not _expect(guest.posture == Player.Posture.STANDING, "the host rejected out-of-range direction"):
		return
	room._queue_action(GUEST, Shift.Action.SLIDE, Vector3.RIGHT, 0)
	await _step(room, 10)
	if not _expect(guest.posture == Player.Posture.SLIDING
			and guest.position.x > ceiling.position.x - 0.75
			and is_equal_approx(guest.body_shape.height, Player.CROUCH_HEIGHT),
			"the shorter capsule carried the guest under the low ceiling"):
		return
	var sliding_position := guest.position
	await _step(room, 12)
	var wall_face: float = wall.position.x - 0.03
	if not _expect(guest.posture == Player.Posture.CROUCHED
			and absf(guest.position.x + Player.BODY_RADIUS - wall_face) < 0.025,
			"the authoritative wall ended the slide early and the ceiling prevented standing"):
		return
	var crouched_position := guest.position
	await _step(room, 42)
	room._queue_action(GUEST, Shift.Action.SLIDE, Vector3.LEFT, 0)
	await _step(room)
	if not _expect(guest.posture == Player.Posture.CROUCHED and guest.recovery_time == 0.0
			and guest.position.is_equal_approx(crouched_position),
			"finished recovery did not let the guest start another slide under the ceiling"):
		return
	room.intents[GUEST] = Vector2.LEFT
	for frame in range(40):
		room.intent_times[GUEST] = Time.get_ticks_msec()
		await _step(room)
	if not _expect(guest.posture == Player.Posture.STANDING
			and is_equal_approx(guest.body_shape.height, Player.STAND_HEIGHT),
			"the guest could move out from under the ceiling and stand"):
		return
	room._queue_action(GUEST, Shift.Action.SLIDE, Vector3.RIGHT, 0)
	await _step(room)
	if not _expect(guest.posture == Player.Posture.SLIDING, "another slide started after recovery"):
		return
	room._respawn(GUEST)
	if not _expect(guest.posture == Player.Posture.STANDING and guest.slide_time == 0.0
			and guest.velocity == Vector3.ZERO, "respawn cleared the active slide"):
		return

	var kitchen: Dictionary = room.shift.snapshot().duplicate(true)
	room._reset("Switch to offline snapshot playback.")
	room.mode = room.Mode.CLIENT
	var positions := {1: sliding_position, GUEST: sliding_position + Vector3.FORWARD}
	room._receive_snapshot(positions, kitchen.duplicate(true),
		{1: Player.Posture.SLIDING, GUEST: Player.Posture.SLIDING})
	await _step(room)
	local = room.players[1]
	guest = room.players[GUEST]
	if not _expect(is_equal_approx(local.view.position.y, Player.CROUCH_EYE_HEIGHT)
			and guest.avatar.scale.y < 0.7 and guest.avatar.legs[0].rotation.x < -0.9,
			"the receiving room lowered the local view and showed the teammate's slide pose"):
		return
	positions[GUEST] = crouched_position + Vector3.FORWARD
	room._receive_snapshot(positions, kitchen.duplicate(true), {GUEST: Player.Posture.CROUCHED})
	await _step(room)
	if not _expect(guest.avatar.scale.y < 0.7 and is_equal_approx(local.view.position.y, Player.EYE_HEIGHT),
			"the receiver kept the obstructed teammate crouched while restoring the local view"):
		return
	positions[GUEST] = Vector3(0, 0.02, 2)
	room._receive_snapshot(positions, kitchen)
	await _step(room)
	if not _expect(guest.avatar.scale.y == 1.0 and guest.position == positions[GUEST],
			"the receiver restored the standing teammate at the position with clearance"):
		return
	print("PASS: crouch slide input, momentum, recovery, jump rejection, ceiling clearance, wall collision, respawn and snapshot poses.")
	quit()


func _step(room: Node3D, frames := 1) -> void:
	for frame in range(frames):
		await physics_frame
		room.network_tick = 0
		room._physics_process(STEP)


func _expect(ok: bool, description: String) -> bool:
	if not ok:
		printerr("FAIL: " + description)
		quit(1)
	return ok
