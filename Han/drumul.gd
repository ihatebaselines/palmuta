extends RefCounted

# IDs 0–9 belong to the original reels. They are separate from campaign endings.
const HOME = 10
const BANK = 11
const FARE = 100
const VERSION = 3
const ROUTE_KEYS = ["Purcar_invins", "Martor", "opened_Zavor", "Petruț_liber", "Petruț_invins"]

static func collected(d, count):
	return d.day == count and not d.rest and not d.lost

static func seven(d, count):
	return collected(d, count) and d.somes and not d.chess.is_empty()

static func has_key(d, count):
	return seven(d, count) and "Purcar_invins" in d.keys and "Martor" in d.keys

static func freed(d, count):
	return d.get("caiac",false) and has_key(d, count) and "Petruț_liber" in d.keys

static func available(d, count, id):
	match id:
		7: return d.mocan and not d.lost
		4: return seven(d, count) and "Purcar_invins" not in d.keys
		5: return freed(d, count) and "Petruț_invins" not in d.keys
	return false

static func board(d, count, id):
	match id:
		HOME: return collected(d, count) and d.bilet
		BANK: return freed(d, count) and "Petruț_invins" in d.keys
	return false

static func reset(d):
	d.bilet = false
	for key in ROUTE_KEYS:
		d.keys.erase(key)

static func restore(d, count):
	var old = d.route_version < VERSION
	d.route_version = VERSION
	var unlocked = []
	for id in d.ending:
		if id in [HOME, BANK] and id not in unlocked:
			unlocked.append(id)
		elif id in range(10) and id not in d.memories:
			d.memories.append(id)
	d.ending = unlocked
	if not collected(d, count):
		reset(d)
		return
	# Old saves let the prisoner out before the host duel. Preserve a legitimate
	# host victory, but play the new last match after receiving the key.
	if old or not has_key(d, count):
		var won_host = seven(d, count) and "Purcar_invins" in d.keys
		for key in ROUTE_KEYS:
			d.keys.erase(key)
		if won_host:
			d.keys.append_array(["Purcar_invins", "Martor"])
	elif not freed(d, count):
		d.keys.erase("Petruț_invins")
