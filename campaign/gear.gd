extends RefCounted

const SLOTS := ["Arma", "Capacete", "Armadura", "Botas", "Acessório", "Relíquia"]
const RARITIES := ["Comum", "Incomum", "Raro", "Épico", "Lendário"]
const FAMILIES := [
	["Espada votiva", 0, 0], ["Vara de brasas", 0, 1], ["Adagas de fumaça", 0, 2],
	["Cajado de sal", 0, 3], ["Arco de junco", 0, 4],
	["Elmo da vigília", 1, -1], ["Capuz de viagem", 1, -1], ["Diadema âmbar", 1, -1], ["Máscara de osso", 1, -1],
	["Cota das pontes", 2, -1], ["Manto de cinzas", 2, -1], ["Colete do correio", 2, -1], ["Túnica de farol", 2, -1],
	["Botas de vau", 3, -1], ["Grevas de ferro", 3, -1], ["Botinas de pinho", 3, -1], ["Sandálias votivas", 3, -1],
	["Anel do estuário", 4, -1], ["Fivela de cobre", 4, -1], ["Broche de concha", 4, -1], ["Pulseira de vidro", 4, -1],
	["Farol de bolso", 5, -1], ["Sino de névoa", 5, -1], ["Mapa do eclipse", 5, -1], ["Fragmento de maré", 5, -1]
]

static func roll(rng: RandomNumberGenerator, stage: int) -> Dictionary:
	var chance := rng.randi_range(1, 100)
	var rarity := int(chance > 60) + int(chance > 85) + int(chance > 95) + int(chance > 99)
	return {"family": rng.randi_range(0, FAMILIES.size() - 1), "rarity": rarity,
		"quality": mini(10000, stage / 3 + rarity * 2 + rng.randi_range(1, 3))}

static func valid(item: Variant) -> bool:
	return item is Dictionary and item.get("family") is int and item.family >= 0 \
		and item.family < FAMILIES.size() and item.get("rarity") is int and item.rarity >= 0 \
		and item.rarity < RARITIES.size() and item.get("quality") is int and item.quality in range(1, 10001)

static func slot(item: Dictionary) -> int:
	return FAMILIES[item.family][1]

static func eligible(item: Dictionary, hero: int) -> bool:
	var restriction: int = FAMILIES[item.family][2]
	return restriction < 0 or restriction == hero

static func bonus(item: Dictionary) -> Dictionary:
	var quality: int = item.quality
	match slot(item):
		0, 5: return {"power": quality}
		1, 2: return {"armor": quality}
		3: return {"speed": 1 + quality / 6}
		_: return {"max_hp": quality * 5}

static func describe(item: Dictionary) -> String:
	var stats := bonus(item)
	var attribute: String = stats.keys()[0]
	var labels := {"power": "dano", "armor": "defesa", "speed": "velocidade", "max_hp": "PV"}
	return "%s · %s · +%d %s" % [FAMILIES[item.family][0], RARITIES[item.rarity], stats[attribute], labels[attribute]]
