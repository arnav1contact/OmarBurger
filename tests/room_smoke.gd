extends SceneTree

const Room = preload("res://game/main.tscn")
const WAIT_FRAMES := 480


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or args[0] not in ["host", "join"]:
		_fail("Pass -- host or -- join.")
		return
	var room = Room.instantiate()
	root.add_child(room)
	var is_host := args[0] == "host"
	if is_host:
		room.host_game()
		if room.players.size() != 1:
			_fail("Host failed to start. Is UDP port 26042 occupied?")
			return
	else:
		room.join_game("127.0.0.1")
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
	print("PASS: %s saw both players, replicated movement, and handled departure." % args[0])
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
