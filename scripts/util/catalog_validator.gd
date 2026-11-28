class_name CatalogValidator
extends RefCounted


static func validate(items: Array) -> Dictionary:
	var errors: PackedStringArray = []
	var ok: Array[UpgradeData] = []
	var seen := {}
	for u in items:
		var err := _check_one(u)
		if err == "" and seen.has(u.id):
			err = "дубликат id"
		if err != "":
			errors.append("%s: %s" % [u.id if u else "?", err])
			continue
		seen[u.id] = u
		ok.append(u)
	var changed := true 
	while changed:
		changed = false
		for u in ok.duplicate():
			var err := _check_parent(u, seen)
			if err != "":
				errors.append("%s: %s" % [u.id, err])
				ok.erase(u)
				seen.erase(u.id)
				changed = true
	return {"valid": ok, "errors": errors}


static func _check_one(u: UpgradeData) -> String:
	if u == null:
		return "не загрузился"
	if u.id.strip_edges() == "":
		return "пустой id"
	if u.base_cost < 0.0:
		return "отрицательная цена"
	if u.cost_growth < 1.0:
		return "cost_growth меньше 1"
	if u.max_level < 0:
		return "отрицательный max_level"
	if u.kind == UpgradeData.Kind.PLACEABLE and u.scene == null:
		return "для объекта не задана сцена"
	if u.kind == UpgradeData.Kind.STAT and u.stat_key == "":
		return "для характеристики не задан stat_key"
	return ""


static func _check_parent(u: UpgradeData, seen: Dictionary) -> String:
	var cur := u
	var steps := 0
	while cur.parent_id != "":
		if not seen.has(cur.parent_id):
			return "родитель «%s» не найден" % cur.parent_id
		cur = seen[cur.parent_id]
		steps += 1
		if cur == u or steps > 64:
			return "цикл в дереве"
	return ""
