extends SceneTree

const Room = preload("res://game/main.tscn")
const Profiles = preload("res://game/crew_profiles.gd")
const HOST_LOOK := {"name": "Midnight Manager", "shirt": Color("ca4759"), "pants": Profiles.WILL_PANTS, "skin": Color("ba7b58"), "accessory": 3, "will_pants": true}
const GUEST_LOOK := {"name": "Pickle Inspector", "shirt": Color("448c6c"), "pants": Color("735094"), "skin": Color("efd1a8"), "accessory": 4, "will_pants": false}


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if not _expect(args.size() == 2 and args[0] in ["host", "join", "visual"], "pass a role and a disposable preset file path"):
		return
	var room = Room.instantiate()
	room.profile_store = Profiles.new(args[1])
	root.add_child(room)
	room._open_creator(room.Mode.MENU)
	var creator = room.creator
	if not _expect(creator.visible and creator.slot_buttons.size() == 3 and room.players.is_empty(), "creator opened off-network with exactly three slots"):
		return
	var looks := [Profiles.defaults(), HOST_LOOK, GUEST_LOOK]
	for index in range(looks.size()):
		creator.slot_buttons[index].pressed.emit()
		_fill(creator, looks[index])
		creator._save_only()
		if not _expect(creator.preview.current_accessory == looks[index].accessory and creator.preview.shirt.albedo_color == looks[index].shirt
				and creator.preview.will_details.visible == looks[index].will_pants, "preview updated after choosing clothes and accessory"):
			return
	var reloaded := Profiles.new(args[1])
	if not _expect(reloaded.slots == looks and reloaded.selected == 2, "all three named presets survived save and reload"):
		return
	var safe := Profiles.clean({"name": " X\nY ", "shirt": Color(2, -1, 0.5, 0), "accessory": 99}, Profiles.defaults())
	if not _expect(safe.name == "XY" and safe.shirt == Color(1, 0, 0.5) and safe.accessory == Profiles.ACCESSORIES.size() - 1,
			"look data was sanitized before use"):
		return
	creator.dismissed.emit()
	if not _expect(room.menu.visible and not creator.visible and room.players.is_empty(), "back returned to title without connecting"):
		return
	if args[0] == "visual":
		room._open_creator(room.Mode.MENU)
		creator.slot_buttons[1].pressed.emit()
		await create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		var rendered := root.get_texture().get_image()
		if not _expect(rendered.save_png(args[1].get_base_dir().path_join("creator.png")) == OK, "creator screenshot saved"):
			return
		print("PASS: visual preview and three persistent presets.")
		quit()
		return
	var host := args[0] == "host"
	room._open_creator(room.Mode.HOST if host else room.Mode.CLIENT)
	creator.slot_buttons[1 if host else 2].pressed.emit()
	if not _expect(creator.visible and room.mode == room.Mode.MENU and room.players.is_empty(), "host and join wait for character confirmation"):
		return
	creator.continue_button.pressed.emit()
	for frame in range(480):
		if room.players.size() == 2:
			var id: int = room.players.keys().filter(func(peer_id): return peer_id != 1)[0]
			if _matches(room.players[1], HOST_LOOK) and _matches(room.players[id], GUEST_LOOK):
				var local: int = 1 if host else id
				var remote: int = id if host else 1
				if not _expect(not room.players[local].name_tag.visible and room.players[remote].name_tag.visible,
						"remote name was visible overhead"):
					return
				await physics_frame
				await physics_frame
				if not _expect(room.hud.text.contains(HOST_LOOK.name) and room.hud.text.contains(GUEST_LOOK.name),
						"lobby roster showed both display names"):
					return
				print("PASS: %s saw both saved names and appearances." % args[0])
				await create_timer(1.0 if host else 0.6).timeout
				quit()
				return
		await physics_frame
	_expect(false, "host and guest received both appearances")


func _fill(creator, look: Dictionary) -> void:
	creator.name_edit.text = look.name
	creator.shirt.color = look.shirt
	creator.pants.color = look.pants
	creator.pants.color_changed.emit(look.pants)
	if look.will_pants:
		creator.will_pants.set_pressed_no_signal(true)
		creator.will_pants.pressed.emit()
	creator.skin.color = look.skin
	creator.accessory.select(look.accessory)
	creator.accessory.item_selected.emit(look.accessory)


func _matches(player, expected: Dictionary) -> bool:
	return player.profile == expected and player.name_tag.text == expected.name \
		and player.avatar.shirt.albedo_color == expected.shirt and player.avatar.pants.albedo_color == expected.pants \
		and player.avatar.skin.albedo_color == expected.skin and player.avatar.current_accessory == expected.accessory \
		and player.avatar.will_details.visible == expected.will_pants


func _expect(ok: bool, description: String) -> bool:
	if not ok:
		printerr("FAIL: " + description)
		quit(1)
	return ok
