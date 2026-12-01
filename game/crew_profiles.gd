extends RefCounted

const PATH := "user://crew_presets.cfg"
const SLOT_COUNT := 3
const NAME_LIMIT := 24
const WILL_PANTS := Color("192946")
const ACCESSORIES := ["None", "Chef's Hat", "Glasses", "Burger Crown", "Sunglasses", "Paper Fry Hat"]

var selected := 0
var slots: Array[Dictionary] = []
var path: String


func _init(file_path := PATH) -> void:
	path = file_path
	var config := ConfigFile.new()
	config.load(path)
	var stored_selection: Variant = config.get_value("crew", "selected", 0)
	selected = clampi(stored_selection, 0, SLOT_COUNT - 1) if stored_selection is int else 0
	for index in range(SLOT_COUNT):
		var value: Variant = config.get_value("presets", str(index), {})
		slots.append(clean(value if value is Dictionary else {}, defaults(index)))


func save_slot(index: int, look: Dictionary) -> Error:
	var safe := clean(look, defaults(index))
	var config := ConfigFile.new()
	config.set_value("crew", "selected", index)
	for slot in range(SLOT_COUNT):
		config.set_value("presets", str(slot), safe if slot == index else slots[slot])
	var result := config.save(path)
	if result == OK:
		slots[index] = safe
		selected = index
	return result


func active() -> Dictionary:
	return slots[selected]


static func defaults(index := 0) -> Dictionary:
	return {
		"name": ["Line Cook", "Grill Goblin", "Night Crew"][index],
		"shirt": [Color("aa3b47"), Color("34847a"), Color("4f52a1")][index],
		"pants": [Color("384564"), Color("433541"), Color("343943")][index],
		"skin": [Color("dc9b68"), Color("975b3d"), Color("f0ba9b")][index],
		"accessory": [1, 3, 4][index],
		"will_pants": false,
	}


static func clean(look: Dictionary, fallback: Dictionary) -> Dictionary:
	var candidate: Variant = look.get("name", "")
	var name := ""
	if candidate is String:
		for index in range(mini(candidate.length(), NAME_LIMIT * 3)):
			var code: int = candidate.unicode_at(index)
			# Keep visible Unicode text but discard control characters and direction overrides.
			if code >= 32 and not (code >= 127 and code <= 159) and not (code >= 0x2028 and code <= 0x202E) and not (code >= 0x2066 and code <= 0x2069):
				name += candidate[index]
			if name.length() == NAME_LIMIT:
				break
	name = name.strip_edges()
	var accessory: Variant = look.get("accessory", fallback.accessory)
	var pants_style: Variant = look.get("will_pants", false)
	var will_pants: bool = pants_style is bool and pants_style
	return {
		"name": fallback.name if name.is_empty() else name,
		"shirt": _color(look.get("shirt"), fallback.shirt),
		"pants": WILL_PANTS if will_pants else _color(look.get("pants"), fallback.pants),
		"skin": _color(look.get("skin"), fallback.skin),
		"accessory": clampi(accessory, 0, ACCESSORIES.size() - 1) if accessory is int else fallback.accessory,
		"will_pants": will_pants,
	}


static func _color(value: Variant, fallback: Color) -> Color:
	if value is not Color or not Vector3(value.r, value.g, value.b).is_finite():
		return fallback
	# Keep skin and clothes opaque, including when the profile came from another peer.
	return Color(clampf(value.r, 0.0, 1.0), clampf(value.g, 0.0, 1.0), clampf(value.b, 0.0, 1.0))
