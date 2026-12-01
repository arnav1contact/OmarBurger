extends SceneTree

const Room = preload("res://game/main.tscn")
const Shift = preload("res://game/shift.gd")
const WAIT_FRAMES := 480


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or args[0] not in ["host", "join", "capacity-host", "capacity-join"]:
		_fail("Pass -- host, -- join, -- capacity-host, or -- capacity-join.")
		return
	var room = Room.instantiate()
	root.add_child(room)
	var is_host := args[0].ends_with("host")
	if is_host:
		room.host_game()
		if room.players.size() != 1:
			_fail("Host failed to start. Is UDP port 26042 occupied?")
			return
	else:
		room.join_game("127.0.0.1")
	if args[0].begins_with("capacity-"):
		if not await _until(func() -> bool: return room.players.size() == 8):
			_fail("Eight players did not spawn.")
			return
		print("PASS: %s saw eight players." % args[0])
		await create_timer(1.0).timeout
		quit()
		return
	if not await _until(func() -> bool: return room.players.size() == 2):
		_fail("Both players did not spawn.")
		return
	var client_id: int = room.players.keys().filter(func(id: int) -> bool: return id != 1)[0]
	var initial_z: float = room.players[client_id].position.z
	if not is_host:
		Input.action_press("forward")
	var moved := await _until(func() -> bool:
		return room.players.has(client_id) and room.players[client_id].position.z < initial_z - 1.0
	)
	if not is_host:
		Input.action_release("forward")
	if not moved:
		_fail("Client movement did not reach this instance.")
		return
	if not is_host:
		room.request_action(Shift.Action.JUMP)
	if not await _until(func() -> bool: return room.players.has(client_id) and room.players[client_id].position.y > 0.38):
		_fail("Client jump did not reach this instance.")
		return
	if is_host:
		if not await _until(func() -> bool: return room.players.size() == 1):
			_fail("Host did not remove departed client.")
			return
	else:
		room._reset("Smoke test completed.")
		if not room.players.is_empty() or not room.menu.visible:
			_fail("Leaving the kitchen did not restore the menu.")
			return
		for frame in range(15):
			await physics_frame
	print("PASS: %s saw both players, replicated movement and jumping, and handled departure." % args[0])
	quit()


func _until(check: Callable) -> bool:
	for frame in range(WAIT_FRAMES):
		if check.call():
			return true
		await physics_frame
	return false


func _fail(message: String) -> void:
	printerr("FAIL: " + message)
	quit(1)
