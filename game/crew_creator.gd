extends PanelContainer

signal confirmed
signal dismissed

const Profiles = preload("res://game/crew_profiles.gd")
const Avatar = preload("res://game/crew_avatar.gd")

var store: Profiles
var drafts: Array[Dictionary] = []
var slot := 0
var slot_buttons: Array[Button] = []
var name_edit: LineEdit
var palette_ids: Dictionary = {}
var palette_labels: Dictionary = {}
var palette_swatches: Dictionary = {}
var palette_arrows: Dictionary = {}
var accessory: OptionButton
var feedback: Label
var badge: Label
var continue_button: Button
var preview: Avatar
var preview_time := 0.0


func build(profiles: Profiles) -> void:
	store = profiles
	custom_minimum_size.x = 746
	add_theme_stylebox_override("panel", _panel_style(Color("201c25"), Color("925664"), 18))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 13)
	add_child(column)
	var title := _label("Crew wardrobe", 29, Color("ffd394"))
	column.add_child(title)
	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 8)
	column.add_child(slots)
	for index in range(Profiles.SLOT_COUNT):
		var button := _button(slots, "", _select.bind(index))
		button.toggle_mode = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot_buttons.append(button)
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 18)
	column.add_child(split)
	_build_preview(split)
	var fields := VBoxContainer.new()
	fields.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fields.add_theme_constant_override("separation", 10)
	split.add_child(fields)
	fields.add_child(_label("Display name", 17, Color("f3dbca")))
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Your name in the lobby and kitchen"
	name_edit.max_length = Profiles.NAME_LIMIT
	name_edit.custom_minimum_size.y = 34
	name_edit.text_changed.connect(func(_text: String) -> void: _refresh_preview())
	fields.add_child(name_edit)
	_palette_row(fields, "Shirt color", "shirt")
	_palette_row(fields, "Pants style", "pants")
	_palette_row(fields, "Skin tone", "skin")
	accessory = OptionButton.new()
	for option in Profiles.ACCESSORIES:
		accessory.add_item(option)
	accessory.item_selected.connect(func(_index: int) -> void: _refresh_preview())
	_field_row(fields, "Accessory", accessory)
	feedback = _label("Saved presets stay on this PC.", 15, Color("c6b7bc"))
	fields.add_child(feedback)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	column.add_child(buttons)
	_button(buttons, "Back", func() -> void: dismissed.emit())
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.add_child(spacer)
	_button(buttons, "Save preset", _save_only)
	continue_button = _button(buttons, "Continue", _confirm)
	continue_button.add_theme_stylebox_override("normal", _panel_style(Color("723849"), Color("d29169"), 8))
	hide()


func open(label: String) -> void:
	drafts = store.slots.duplicate(true)
	slot = store.selected
	continue_button.text = label
	_load_slot()
	show()
	name_edit.grab_focus()


func _process(delta: float) -> void:
	if visible and preview != null:
		preview_time += delta
		preview.rotation.y = sin(preview_time * 0.8) * 0.42


func _select(index: int) -> void:
	drafts[slot] = _read_form()
	slot = index
	_load_slot()


func _load_slot() -> void:
	var look: Dictionary = drafts[slot]
	name_edit.text = look.name
	for field in Profiles.PALETTES:
		palette_ids[field] = look[field]
	accessory.select(look.accessory)
	for index in range(slot_buttons.size()):
		slot_buttons[index].set_pressed_no_signal(index == slot)
		var name: String = drafts[index].name
		slot_buttons[index].text = "%d  %s" % [index + 1, name.left(16) + ("…" if name.length() > 16 else "")]
	feedback.text = "Saved presets stay on this PC."
	_refresh_preview()


func _read_form() -> Dictionary:
	return Profiles.clean({"name": name_edit.text, "shirt": palette_ids.shirt, "pants": palette_ids.pants,
		"skin": palette_ids.skin, "accessory": accessory.selected}, Profiles.defaults(slot))


func _refresh_preview() -> void:
	var look := _read_form()
	preview.apply(look)
	badge.text = look.name
	for field in Profiles.PALETTES:
		palette_labels[field].text = Profiles.PALETTES[field][look[field]][0]
		palette_swatches[field].color = Profiles.color_for(field, look[field])


func _persist() -> bool:
	if store.save_slot(slot, _read_form()) != OK:
		feedback.text = "Couldn't save this preset. Try again."
		return false
	drafts[slot] = store.active().duplicate()
	_load_slot()
	feedback.text = "Preset %d saved." % (slot + 1)
	return true


func _save_only() -> void:
	_persist()


func _confirm() -> void:
	if _persist():
		confirmed.emit()


func _build_preview(row: HBoxContainer) -> void:
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(271, 302)
	frame.add_theme_stylebox_override("panel", _panel_style(Color("15151e"), Color("564151"), 7))
	row.add_child(frame)
	var column := VBoxContainer.new()
	frame.add_child(column)
	var holder := SubViewportContainer.new()
	holder.stretch = true
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(holder)
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	holder.add_child(viewport)
	var stage := Node3D.new()
	viewport.add_child(stage)
	var lighting := WorldEnvironment.new()
	lighting.environment = Environment.new()
	lighting.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	lighting.environment.ambient_light_color = Color("f1d8ce")
	lighting.environment.ambient_light_energy = 0.58
	stage.add_child(lighting)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-34, -30, 0)
	key.light_color = Color("ffe3bd")
	key.light_energy = 1.25
	stage.add_child(key)
	var platform := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 0.64
	disc.bottom_radius = 0.68
	disc.height = 0.14
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("573743")
	platform.material_override = material
	platform.mesh = disc
	platform.position.y = -0.095
	stage.add_child(platform)
	preview = Avatar.new()
	stage.add_child(preview)
	preview.build()
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.43
	camera.position = Vector3(0, 1.37, 4.2)
	stage.add_child(camera)
	camera.look_at(Vector3(0, 0.98, 0))
	camera.make_current()
	badge = _label("", 17, Color("ffc995"))
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.clip_text = true
	column.add_child(badge)


func _palette_row(fields: VBoxContainer, title: String, field: String) -> void:
	var options := HBoxContainer.new()
	options.add_theme_constant_override("separation", 6)
	_field_row(fields, title, options)
	var previous := _button(options, "‹", _cycle.bind(field, -1))
	previous.custom_minimum_size.x = 35
	previous.tooltip_text = "Previous " + title.to_lower()
	var choice := PanelContainer.new()
	choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choice.add_theme_stylebox_override("panel", _panel_style(Color("191722"), Color("4e3e4e"), 5))
	options.add_child(choice)
	var middle := HBoxContainer.new()
	middle.add_theme_constant_override("separation", 10)
	choice.add_child(middle)
	var swatch := ColorRect.new()
	swatch.custom_minimum_size.x = 23
	middle.add_child(swatch)
	palette_swatches[field] = swatch
	var label := _label("", 16, Color("f3dbca"))
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	middle.add_child(label)
	palette_labels[field] = label
	var next := _button(options, "›", _cycle.bind(field, 1))
	next.custom_minimum_size.x = 35
	next.tooltip_text = "Next " + title.to_lower()
	palette_arrows[field] = [previous, next]


func _cycle(field: String, step: int) -> void:
	var choices: Array = Profiles.PALETTES[field].keys()
	palette_ids[field] = choices[posmod(choices.find(palette_ids[field]) + step, choices.size())]
	_refresh_preview()


func _field_row(fields: VBoxContainer, title: String, input: Control) -> void:
	var row := HBoxContainer.new()
	fields.add_child(row)
	var label := _label(title, 16, Color("f3dbca"))
	label.custom_minimum_size.x = 119
	row.add_child(label)
	input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	input.custom_minimum_size.y = 31
	row.add_child(input)


func _label(caption: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = caption
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(root: Control, caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 35
	button.pressed.connect(action)
	root.add_child(button)
	return button


func _panel_style(fill: Color, border: Color, margin: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = margin
	style.content_margin_right = margin
	style.content_margin_top = margin
	style.content_margin_bottom = margin
	return style
