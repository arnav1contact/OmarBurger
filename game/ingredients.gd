extends RefCounted

const Mutant = preload("res://game/mutant.gd")

enum Kind { BEEF, MYSTERY_MEAT, MOLDY_CHEESE, VODKA, PICKLES, LETTUCE }

const CATALOG := {
	Kind.BEEF: {"name": "Ground Beef", "cost": 5},
	Kind.MYSTERY_MEAT: {"name": "Omar's Mystery Meat", "cost": 2},
	Kind.MOLDY_CHEESE: {"name": "Moldy Cheese", "cost": 2, "value": 7, "risk": 0.35, "mutant": Mutant.Kind.SLOPWICH},
	Kind.VODKA: {"name": "Arch's Vodka", "cost": 3, "value": 9, "risk": 0.28, "mutant": Mutant.Kind.BUNSHEE},
	Kind.PICKLES: {"name": "Dill Pickles", "cost": 2, "value": 3, "risk": 0.0},
	Kind.LETTUCE: {"name": "Shredded Lettuce", "cost": 1, "value": 2, "risk": 0.0},
}

const TOPPINGS := [Kind.MOLDY_CHEESE, Kind.VODKA, Kind.PICKLES, Kind.LETTUCE]
const SPECIALS := [Kind.PICKLES, Kind.MOLDY_CHEESE, Kind.VODKA, Kind.LETTUCE]
const SPECIAL_BONUS := 5


static func flag(kind: int) -> int:
	return 1 << kind


static func topping_value(mask: int) -> int:
	var value := 0
	for kind in TOPPINGS:
		if mask & flag(kind):
			value += CATALOG[kind].value
	return value


static func topping_names(mask: int) -> String:
	var names := PackedStringArray()
	for kind in TOPPINGS:
		if mask & flag(kind):
			names.append(CATALOG[kind].name)
	return ", ".join(names)
