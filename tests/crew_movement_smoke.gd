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
	room._spawn(1, Vector3(0, 0.02, 3))
	room._spawn(GUEST, Vector3(-2, 0.02, 3))
	room._set_menu(false)
	var local: Player = room.players[1]
	var guest: Player = room.players[GUEST]
	var initial: Vector3 = local.position
	# The endpoint is clear across this thin wall, so an endpoint-only check would miss it.
	room._box(Vector3(0.36, 1.6, 3.0), Vector3(0.06, 3.2, 0.60), Color.BLACK)
	await physics_frame
	await physics_frame

	Input.action_press("lean_right")
	for frame in range(12):
		await physics_frame
		_step(room)
	Input.action_release("lean_right")
	var blocked := local.view.position.x
	if not _expect(blocked > 0.05 and blocked + local.lean_clearance.radius < 0.34
			and absf(local.position.x - initial.x) < 0.01,
			"the camera stopped before the wall and lean left the authoritative body in place"):
		return

	Input.action_press("back")
	Input.action_press("lean_right")
	for frame in range(15):
		await physics_frame
		_step(room)
	Input.action_release("back")
	Input.action_release("lean_right")
	if not _expect(local.view.position.x > Player.LEAN_DISTANCE - 0.02
			and local.position.z > initial.z + 0.9 and local.avatar.walk_strength > 0.9,
			"walking cleared the corner, allowed full lean and drove the host animation"):
		return
	local.toggle_camera()
	_step(room)
	if not _expect(local.front_view.current and local.view.position.x == 0.0
			and not local.name_tag.visible and not local.health_bar.visible,
			"front camera reset the lean and kept local indicators hidden"):
		return

	room.shift._bite(GUEST, room._respawn)
	room.shift._bite(GUEST, room._respawn)
	_step(room)
	var hurt: Dictionary = room.shift.snapshot().duplicate(true)
	if not _expect(guest.health_bar.text == "■ □ □" and not guest.health_bar.no_depth_test,
			"host damage updated the depth-tested overhead health bar"):
		return
	room.shift._bite(GUEST, room._respawn)
	var recovered: Dictionary = room.shift.snapshot().duplicate(true)
	var snapshot := {1: local.position, GUEST: guest.position}
	room._reset("Switch to offline snapshot playback.")
	room.mode = room.Mode.CLIENT
	var look := Profiles.defaults(1)
	look.name = "Grill Goblin Jr."
	look.pants = "will"
	room._receive_crew_profiles({GUEST: look})
	room._receive_snapshot(snapshot, hurt)
	guest = room.players[GUEST]
	for frame in range(12):
		snapshot[GUEST] += Vector3.FORWARD * Player.SPEED * STEP
		# Use fresh state here just as the transport would for each incoming snapshot.
		room._receive_snapshot(snapshot, hurt.duplicate(true))
		_step(room)
	if not _expect(guest.name_tag.text == look.name and guest.health_bar.text == "■ □ □"
			and guest.avatar.will_legs[1].visible and absf(guest.avatar.legs[0].rotation.x) > 0.3
			and is_equal_approx(guest.avatar.legs[0].rotation.x, -guest.avatar.legs[1].rotation.x),
			"the receiving room showed the named outfit, one health pip and opposing strides"):
		return
	room._receive_snapshot(snapshot, recovered)
	for frame in range(60):
		_step(room)
	if not _expect(guest.health_bar.text == "■ ■ ■" and guest.avatar.walk_strength < 0.01,
			"respawn health filled the teammate bar and a stationary snapshot ended the walk"):
		return

	var args := OS.get_cmdline_user_args()
	if args.size() == 1 and DisplayServer.get_name() != "headless":
		local = room.players[1]
		local.position = initial
		guest.position = initial + Vector3(-0.85, 0, -3.0)
		guest.avatar.rotation.y = 0.0
		guest.show_health(1, Shift.MAX_HEALTH)
		await process_frame
		await RenderingServer.frame_post_draw
		if not _expect(root.get_texture().get_image().save_png(args[0]) == OK, "saved the teammate indicator capture"):
			return

	print("PASS: offline host and receiver paths with two players, wall-safe lean, walk, wardrobe name and health.")
	quit()


func _step(room: Node3D) -> void:
	# Drive the real room tick while staying between RPC sends.
	room.network_tick = 0
	room._physics_process(STEP)


func _expect(ok: bool, description: String) -> bool:
	if not ok:
		printerr("FAIL: " + description)
		quit(1)
	return ok
