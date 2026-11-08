extends RefCounted
## Hooks operate only on battle copies. Equipment and prestige are applied first.

static func outgoing(actor: Dictionary, target: Dictionary, action: String, roll: int, raw: int) -> int:
	if raw <= 0 or not actor.has("class"):
		return raw
	match actor.role:
		"burst":
			if action == "burst":
				raw += maxi(1, actor.power / 6)
				if roll == 20:
					raw += maxi(1, actor.power / 4)
		"flank":
			if target.position > 0:
				raw += maxi(1, actor.power / 5)
		"pierce":
			if target.get("exposed", 0) > 0:
				raw += maxi(1, actor.power / 5)
			if not actor.get("opening_used", false):
				actor.opening_used = true
				raw += maxi(1, actor.power / 5)
	return raw

static func incoming(target: Dictionary, raw: int) -> int:
	if raw <= 0 or not target.has("class"):
		return raw
	if target.role == "flank" and not target.get("evaded", false):
		target.evaded = true
		return 0
	if target.role == "guard" and target.hp * 2 <= target.max_hp:
		return maxi(1, raw - maxi(1, target.armor / 2))
	return raw

static func healing(actor: Dictionary, target: Dictionary, amount: int) -> int:
	if actor.has("class") and actor.role == "heal" and target.hp * 2 <= target.max_hp:
		amount += maxi(1, actor.power / 4)
	return mini(amount, target.max_hp - target.hp)

static func shield(actor: Dictionary, target: Dictionary, amount: int) -> int:
	if actor.has("class") and ((actor.role == "guard" and actor == target)
		or (actor.role == "heal" and actor != target)):
		amount += maxi(1, actor.power / 4)
	return amount
