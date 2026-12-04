extends RefCounted

const Mutant = preload("res://game/mutant.gd")

enum Kind { BEEF, MYSTERY_MEAT, MOLDY_CHEESE, VODKA, PICKLES, LETTUCE, BASEMENT_EGG, ROACH_CAVIAR, MIDNIGHT_GLAZE, BRINE_HEART }
enum Tier { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY, SUPER_RARE }
const TIERS := ["Common", "Uncommon", "Rare", "Epic", "Legendary", "Super Duper Extremely Epicly Rare"]

const CATALOG := {
	Kind.BEEF: {"name": "Ground Beef", "cost": 5, "tier": Tier.COMMON},
	Kind.MYSTERY_MEAT: {"name": "Omar's Mystery Meat", "cost": 2, "tier": Tier.COMMON},
	Kind.MOLDY_CHEESE: {"name": "Moldy Cheese", "cost": 0, "tier": Tier.UNCOMMON, "value": 7, "risk": 0.35, "mutant": Mutant.Kind.SLOPWICH},
	Kind.VODKA: {"name": "Arch's Vodka", "cost": 0, "tier": Tier.RARE, "value": 9, "risk": 0.28, "mutant": Mutant.Kind.BUNSHEE},
	Kind.PICKLES: {"name": "Dill Pickles", "cost": 2, "tier": Tier.COMMON, "value": 3, "risk": 0.0},
	Kind.LETTUCE: {"name": "Shredded Lettuce", "cost": 1, "tier": Tier.COMMON, "value": 2, "risk": 0.0},
	Kind.BASEMENT_EGG: {"name": "Basement Egg", "cost": 0, "tier": Tier.EPIC, "value": 13, "risk": 0.08, "mutant": Mutant.Kind.STACK_ATTACK},
	Kind.ROACH_CAVIAR: {"name": "Roach Caviar", "cost": 0, "tier": Tier.LEGENDARY, "value": 19, "risk": 0.16, "mutant": Mutant.Kind.PICKLEBACK},
	Kind.MIDNIGHT_GLAZE: {"name": "Midnight Glaze", "cost": 0, "tier": Tier.SUPER_RARE, "value": 32, "risk": 0.20, "mutant": Mutant.Kind.SEAR_SCREAM},
	Kind.BRINE_HEART: {"name": "Brine Heart", "cost": 0, "tier": Tier.LEGENDARY, "value": 16, "risk": 0.0},
}

const TOPPINGS := [Kind.MOLDY_CHEESE, Kind.VODKA, Kind.PICKLES, Kind.LETTUCE, Kind.BASEMENT_EGG, Kind.ROACH_CAVIAR, Kind.MIDNIGHT_GLAZE, Kind.BRINE_HEART]
const FINDS := [Kind.MOLDY_CHEESE, Kind.VODKA, Kind.BASEMENT_EGG, Kind.ROACH_CAVIAR, Kind.MIDNIGHT_GLAZE, Kind.BRINE_HEART]
const SPECIALS := [Kind.PICKLES, Kind.LETTUCE]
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
