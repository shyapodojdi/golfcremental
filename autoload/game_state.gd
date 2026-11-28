extends Node

const SAVE_PATH := "user://save.json"
const UPGRADES_DIR := "res://data/upgrades"
var config: GameConfig

var score: float = 0.0
var levels: Dictionary = {} 
var inventory: Dictionary = {}
var placed: Array = []       
var placing := false          
var last_goal: Dictionary = {} 
var in_menu := false           
var catalog: Array[UpgradeData] = []
var crystals: float = 0.0

func balance_of(u: UpgradeData) -> float:
	return crystals if u.currency == UpgradeData.Currency.CRYSTALS else score

func add_crystals(amount: float) -> void:
	crystals += amount
	Events.crystals_changed.emit(crystals)

func _ready() -> void:
	config = load("res://data/config/game_config.tres") as GameConfig
	if config == null:
		push_warning("Конфиг не найден")
		config = GameConfig.new()
	config.sanitize()
	_load_catalog()
	load_game()
	_load_catalog()
	load_game()
	var t := Timer.new()
	t.wait_time = 15.0
	t.autostart = true
	t.timeout.connect(save_game)
	add_child(t)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


func _load_catalog() -> void:
	var raw: Array = []
	for file_name in DirAccess.get_files_at(UPGRADES_DIR):
		var fn := file_name.trim_suffix(".remap")
		if fn.ends_with(".tres"):
			var res = load(UPGRADES_DIR.path_join(fn))
			if res is UpgradeData:
				raw.append(res)
			else:
				push_warning("Каталог: не удалось загрузить " + fn)
	var result := CatalogValidator.validate(raw)
	for e in result.errors:
		push_warning("Каталог: " + e)
	catalog.assign(result.valid)
	catalog.sort_custom(func(a: UpgradeData, b: UpgradeData) -> bool:
		if a.tree_pos.y != b.tree_pos.y:
			return a.tree_pos.y > b.tree_pos.y
		return a.tree_pos.x < b.tree_pos.x)


func get_upgrade(id: String) -> UpgradeData:
	for u in catalog:
		if u.id == id:
			return u
	return null


func level_of(id: String) -> int:
	return int(levels.get(id, 0))


func stat(key: String) -> float:
	var v: float = config.base_stats().get(key, 0.0)
	for u in catalog:
		if u.kind == UpgradeData.Kind.STAT and u.stat_key == key:
			v += level_of(u.id) * u.per_level
	return v


func cost_of(u: UpgradeData) -> float:
	return floorf(u.base_cost * pow(u.cost_growth, level_of(u.id)))


func is_maxed(u: UpgradeData) -> bool:
	return u.max_level > 0 and level_of(u.id) >= u.max_level


func is_unlocked(u: UpgradeData) -> bool:
	return u.parent_id == "" or level_of(u.parent_id) > 0


func can_buy(u: UpgradeData) -> bool:
	return is_unlocked(u) and not is_maxed(u) and balance_of(u) >= cost_of(u)


func add_score(amount: float) -> void:
	score += amount
	Events.score_changed.emit(score)


func buy(u: UpgradeData) -> bool:
	if not can_buy(u):
		return false
	if u.currency == 0: score -= cost_of(u)
	else: crystals-= cost_of(u)
	levels[u.id] = level_of(u.id) + 1
	if u.kind == UpgradeData.Kind.PLACEABLE:
		inventory[u.id] = int(inventory.get(u.id, 0)) + 1
		Events.inventory_changed.emit()
	Events.score_changed.emit(score)
	Events.crystals_changed.emit(crystals)
	Events.upgrade_bought.emit(u.id)
	return true


func save_game() -> void:
	var data := {"score": score, "levels": levels, "inventory": inventory, "placed": placed, "crystals": crystals}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not parsed is Dictionary:
		push_warning("Сейв повреждён: сохранена копия .bak, старт с нуля")
		DirAccess.copy_absolute(SAVE_PATH, SAVE_PATH + ".bak")
		return
	score = maxf(_num(parsed.get("score"), 0.0), 0.0)
	crystals = maxf(_num(parsed.get("crystals"), 0.0), 0.0)
	levels = {}
	var lv = parsed.get("levels")
	if lv is Dictionary:
		for id in lv:
			var u := get_upgrade(str(id))
			if u == null:
				push_warning("Сейв: неизвестный апгрейд " + str(id))
				continue
			var n := maxi(int(_num(lv[id], 0.0)), 0)
			levels[u.id] = mini(n, u.max_level) if u.max_level > 0 else n
	inventory = {}
	var inv = parsed.get("inventory")
	if inv is Dictionary:
		for id in inv:
			var u := get_upgrade(str(id))
			if u and u.kind == UpgradeData.Kind.PLACEABLE:
				inventory[u.id] = maxi(int(_num(inv[id], 0.0)), 0)
	placed = []
	var pl = parsed.get("placed")
	if pl is Array:
		for p in pl:
			if not p is Dictionary:
				continue
			var u := get_upgrade(str(p.get("id", "")))
			var pos := Vector2(_num(p.get("x"), -1.0), _num(p.get("y"), -1.0))
			if u and u.kind == UpgradeData.Kind.PLACEABLE and Rect2(16, 16, 608, 328).has_point(pos):
				placed.append({"id": u.id, "x": pos.x, "y": pos.y})


func _num(v: Variant, fallback: float) -> float:
	if (v is float or v is int) and is_finite(float(v)):
		return float(v)
	return fallback


func reset_save() -> void:
	score = 0.0
	levels.clear()
	inventory.clear()
	placed.clear()
	crystals = 0.0 
	last_goal.clear()
	placing = false
	save_game()
