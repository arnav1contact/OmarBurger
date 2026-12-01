extends RefCounted

const PATH := "user://crew_presets.cfg"
const SLOT_COUNT := 3
const NAME_LIMIT := 24
const ACCESSORIES := ["None", "Chef's Hat", "Glasses", "Burger Crown", "Sunglasses", "Paper Fry Hat", "Aviators", "Booger", "Propeller Cap"]
# Keep these IDs stable when adding reward or pass cosmetics later.
const PALETTES := {
	"shirt": {"maroon": ["Maroon", Color("aa3b47")], "teal": ["Teal", Color("34847a")],
		"indigo": ["Indigo", Color("4f52a1")], "mustard": ["Mustard", Color("d79936")],
		"pink": ["Pink", Color("e074a5")], "mint": ["Mint", Color("a7d5a0")],
		"cream": ["Cream", Color("eee0ba")], "charcoal": ["Charcoal", Color("34313c")]},
	"pants": {"blue": ["Blue", Color("384564")], "beige": ["Beige", Color("ba9a75")],
		"gray": ["Gray", Color("646877")], "white": ["White", Color("e2ded7")],
		"brown": ["Brown", Color("674636")], "will": ["Will", Color("192946")]},
	"skin": {"porcelain": ["Skin Tone 1", Color("f5d7c2")], "fair": ["Skin Tone 2", Color("f0ba9b")],
		"peach": ["Skin Tone 3", Color("dc9b68")], "golden": ["Skin Tone 4", Color("c78751")],
		"tan": ["Skin Tone 5", Color("ac704e")], "umber": ["Skin Tone 6", Color("975b3d")],
		"deep": ["Skin Tone 7", Color("734334")], "rich": ["Skin Tone 8", Color("50302b")]},
}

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
		slots.append(clean(value if value is Dictionary else {}, defaults(index), true))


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
		"shirt": ["maroon", "teal", "indigo"][index],
		"pants": ["blue", "brown", "gray"][index],
		"skin": ["peach", "umber", "fair"][index],
		"accessory": [1, 3, 4][index],
	}


static func clean(look: Dictionary, fallback: Dictionary, migrate := false) -> Dictionary:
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
	var legacy_will: bool = migrate and pants_style is bool and pants_style and look.get("pants") is Color
	return {
		"name": fallback.name if name.is_empty() else name,
		"shirt": _palette_id("shirt", look.get("shirt"), fallback.shirt, migrate),
		"pants": "will" if legacy_will else _palette_id("pants", look.get("pants"), fallback.pants, migrate),
		"skin": _palette_id("skin", look.get("skin"), fallback.skin, migrate),
		"accessory": accessory if accessory is int and accessory >= 0 and accessory < ACCESSORIES.size() else fallback.accessory,
	}


static func color_for(field: String, id: String) -> Color:
	return PALETTES[field][id][1]


static func _palette_id(field: String, value: Variant, fallback: String, migrate: bool) -> String:
	var palette: Dictionary = PALETTES[field]
	if value is String and palette.has(value):
		return value
	if not migrate or value is not Color or not Vector3(value.r, value.g, value.b).is_finite():
		return fallback
	var legacy := Vector3(value.r, value.g, value.b)
	var best := fallback
	var distance := INF
	for id in palette:
		if id == "will":
			continue
		var color: Color = palette[id][1]
		var gap := legacy.distance_squared_to(Vector3(color.r, color.g, color.b))
		if gap < distance:
			distance = gap
			best = id
	return best
