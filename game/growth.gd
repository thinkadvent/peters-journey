extends RefCounted

const STATIONS = ["01", "10", "25", "39"]
# Matches arcade.NAMES, including the two different challenges at station 10.
const BADGES = ["fish", "net", "basket", "rowing", "balance", "seek", "bread"]

static func _first(p, key: String) -> bool:
	if p.has(key):
		if p.error_message!="": p.mark(key)
		return false
	# Progress keeps a session copy and sets error_message on write failure.
	p.mark(key)
	return p.has(key)

static func found(p, index: int) -> int:
	if index < 0 or index >= STATIONS.size():
		return 0
	var mask := 0
	for slot in 2:
		if p.has("trail_%s_%d" % [STATIONS[index], slot]):
			mask |= 1 << slot
	return mask

static func inspect_item(p, index: int, slot: int) -> bool:
	if index < 0 or index >= STATIONS.size() or slot not in [0, 1]:
		return false
	return _first(p, "trail_%s_%d" % [STATIONS[index], slot])

static func solved(p, index: int) -> bool:
	return found(p, index) == 3 and p.has("trail_%s_solved" % STATIONS[index])

static func solve(p, index: int) -> bool:
	return found(p, index) == 3 and _first(p, "trail_%s_solved" % STATIONS[index])

static func restore(p, arcade) -> void:
	arcade.badges.clear()
	for i in BADGES.size():
		if p.has("badge_" + BADGES[i]):
			arcade.badges[i] = true

static func award(p, arcade) -> bool:
	var changed := false
	for i in BADGES.size():
		if arcade.badges.get(i, false) and _first(p, "badge_" + BADGES[i]):
			changed = true
	return changed

static func xp(p) -> int:
	var total := 0
	for index in STATIONS.size():
		var mask := found(p, index)
		total += (mask & 1) + (mask >> 1)
		if mask == 3 and solved(p, index):
			total += 2
	for id in BADGES:
		if p.has("badge_" + id):
			total += 1
	return total

static func level(p) -> int:
	var points := xp(p)
	if points >= 16: return 5
	if points >= 12: return 4
	if points >= 6: return 3
	if points >= 2: return 2
	return 1
