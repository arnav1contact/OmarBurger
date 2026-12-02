extends RefCounted

enum Kind { SPATULA, MACHETE, SPIKED_BAT, FLAMETHROWER, PLUNGER, FRYING_PAN }

const CATALOG := [
	{"name": "Spatula", "price": 0, "reach": 2.0, "damage": 1, "cooldown": 420},
	{"name": "Machete", "price": 9, "reach": 2.14, "damage": 2, "cooldown": 470},
	{"name": "Spiked Bat", "price": 12, "reach": 2.35, "damage": 3, "cooldown": 820},
	{"name": "Flamethrower", "price": 18, "reach": 4.2, "damage": 1, "cooldown": 285},
	{"name": "Toilet Plunger", "price": 4, "reach": 2.06, "damage": 1, "cooldown": 300},
	{"name": "Frying Pan", "price": 7, "reach": 1.80, "damage": 2, "cooldown": 570},
]

const STOCK := [Kind.MACHETE, Kind.SPIKED_BAT, Kind.FLAMETHROWER, Kind.PLUNGER, Kind.FRYING_PAN]
