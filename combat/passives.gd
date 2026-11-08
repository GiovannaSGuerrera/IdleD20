extends RefCounted
## Applied once to the battle copy, after equipment and campaign bonuses.

const MODIFIERS := {
	"guard": {"max_hp": 10, "armor": 3},
	"burst": {"power": 3, "speed": 1},
	"flank": {"power": 2, "speed": 2},
	"heal": {"max_hp": 8, "power": 2},
	"pierce": {"power": 2, "armor": 2},
}

static func apply(unit: Dictionary) -> void:
	if not unit.has("class"):
		return
	var bonuses: Dictionary = MODIFIERS.get(unit.role, {})
	for stat in bonuses:
		unit[stat] += bonuses[stat]
