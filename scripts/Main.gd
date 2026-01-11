extends Control

const ITEMS_CSV_PATH := "res://docs/items_full.csv"
const ROUND_CSV_PATH := "res://docs/round_gold_health.csv"
const GRID_WIDTH := 6
const GRID_HEIGHT := 6
const BASE_USABLE_WIDTH := 4
const BASE_USABLE_HEIGHT := 4
const CELL_SIZE := 32
const SHOP_SLOTS := 5
const MAX_ITEMS_LOADED := 200
const REFRESH_CHEAP_LIMIT := 4
const REFRESH_CHEAP_COST := 1
const REFRESH_EXPENSIVE_COST := 2
const USE_FIXED_SEED := true
const RNG_SEED := 123456
const ENV_M1_TESTS := "M1_TESTS"
const ENV_M2_TESTS := "M2_TESTS"
const ENV_M3_TESTS := "M3_TESTS"
const ENV_M4_TESTS := "M4_TESTS"

const SLOT_STAR := "star"
const SLOT_DIAMOND := "diamond"
const SLOT_TRIANGLE := "triangle"

const BATTLE_TICK := 0.1
const BATTLE_DURATION := 30.0
const STAMINA_MAX := 10.0
const STAMINA_REGEN := 1.0
const PLAYER_COOLDOWN_BONUS := 0.05
const SLOT_SPEED_PER_CELL := 0.1

const RECIPES_CSV_PATH := "res://docs/recipes_full.csv"
const ROLES_CSV_PATH := "res://docs/roles.csv"
const BACKPACKS_CSV_PATH := "res://docs/backpacks.csv"
const ENEMY_AVAILABILITY_CSV_PATH := "res://docs/enemy_level_economy_battle_data_availability.csv"
const ICON_MANUAL_MAP_PATH := "res://docs/icon_manual_map.csv"
const SHOP_RARITY_CSV_PATH := "res://docs/shop_rarity_chance_by_round.csv"
const TRADE_BONUS_CSV_PATH := "res://docs/trade_bonus_items.csv"

const BASE_RETRIES := 5

const POISON_RULES_PATH := "res://docs/poison_rules.csv"
const FATIGUE_RULES_PATH := "res://docs/fatigue_rules.csv"
const INVINCIBILITY_RULES_PATH := "res://docs/invincibility_rules.csv"
const REFLECT_RULES_PATH := "res://docs/reflect_rules.csv"
const DAMAGE_TAKEN_RULES_PATH := "res://docs/damage_taken_rules.csv"
const RESISTANCE_RULES_PATH := "res://docs/resistance_rules.csv"
const CLEANSE_RULES_PATH := "res://docs/cleanse_rules.csv"
const UNHEALABLE_RULES_PATH := "res://docs/unhealable_rules.csv"
const CHANCE_RULES_PATH := "res://docs/chance_rules.csv"

const RULE_CSVS := {
	"poison": POISON_RULES_PATH,
	"fatigue": FATIGUE_RULES_PATH,
	"invincibility": INVINCIBILITY_RULES_PATH,
	"reflect": REFLECT_RULES_PATH,
	"damage_taken": DAMAGE_TAKEN_RULES_PATH,
	"resistance": RESISTANCE_RULES_PATH,
	"cleanse": CLEANSE_RULES_PATH,
	"unhealable": UNHEALABLE_RULES_PATH,
	"chance": CHANCE_RULES_PATH,
}

const KW_POISON := "\u4e2d\u6bd2"
const KW_FATIGUE := "\u75b2\u60eb"
const KW_INVINCIBLE := "\u65e0\u654c"
const KW_REFLECT := "\u53cd\u5f39"
const KW_RESIST := "\u62b5\u6297"
const KW_CLEANSE := "\u51c0\u5316"
const KW_UNHEALABLE := "\u4e0d\u6cbb"
const KW_CHANCE := "\u51e0\u7387"
const KW_DAMAGE_TAKEN := "\u627f\u53d7\u4f24\u5bb3"
const KW_DAMAGE_REDUCE := "\u4f24\u5bb3\u51cf\u5f31"
const KW_DAMAGE_EXTRA := "\u627f\u53d7\u989d\u5916\u4f24\u5bb3"

const IN_SHOP_YES := "\u662f"

var rng = RandomNumberGenerator.new()
var gold = 13
var round_index = 1
var player_hp = 0
var enemy_hp = 0
var round_stats = {}
var battle_done = false
var refresh_count = 0
var rules_enabled = {}
var items_total = 0
var recipes: Array = []
var roles_total = 0
var backpacks_total = 0
var items_by_name = {}
var item_source_by_name = {}
var item_manual_icon = {}
var recipe_item_names = {}
var enemy_availability_loaded = false
var enemy_availability_summary = ""
var sprite_resources = {}
var item_icon_paths = {}
var item_icon_cache = {}
var rarity_chance_by_round = {}
var items_pool_regular: Array = []
var items_pool_by_rarity = {}
var items_pool_skill_round3: Array = []
var items_pool_skill_round10: Array = []
var items_pool_subjob_round8: Array = []
var items_pool_backpacks: Array = []
var items_pool_treasure: Array = []
var items_pool_badge: Array = []
var items_pool_treasure_other: Array = []
var items_pool_by_job = {}
var shop_blocked = {}
var shop_discount_counter = 0
var shop_backpack_counter = 0
var pending_treasure_tag := ""
var trade_bonus_by_item = {}
var trade_offer = {}

var shop_offers: Array = []
var grid_cells: Array = []
var backpack_cells: Array = []
var placed_items = {}
var placed_backpacks = {}
var next_item_id = 1
var warehouse_items: Array = []
var retries := BASE_RETRIES
var wins := 0
var game_over := false

var held_item: Dictionary = {}
var held_rotation = 0

var gold_label: Label
var held_label: Label
var round_label: Label
var hp_label: Label
var progress_label: Label
var battle_label: Label
var battle_button: Button
var next_round_button: Button
var refresh_button: Button
var sell_button: Button
var craft_button: Button
var data_label: Label
var enemy_data_label: Label
var shop_list: VBoxContainer
var warehouse_list: VBoxContainer
var store_button: Button
var debug_label: Label
var grid_container: GridContainer
var cell_buttons: Array = []
var item_list_container: VBoxContainer
var hovered_slot_source_id := -1
var hovered_slot_is_backpack := false

func _ready() -> void:
	if USE_FIXED_SEED:
		rng.seed = RNG_SEED
	else:
		rng.randomize()
	_init_grid()
	_build_ui()
	_load_rule_csvs()
	_load_round_stats()
	_load_shop_rarity_table()
	_load_recipes()
	_load_items()
	_load_trade_bonus()
	_build_sprite_index()
	_build_item_icon_paths()
	_load_roles()
	_load_backpacks()
	_load_enemy_availability()
	_start_round()
	_refresh_shop()
	_update_ui()
	if _should_run_tests():
		_run_m1_tests()
	elif _should_run_m2_tests():
		_run_m2_tests()
	elif _should_run_m3_tests():
		_run_m3_tests()
	elif _should_run_m4_tests():
		_run_m4_tests()

func _unhandled_input(event: InputEvent) -> void:
	if held_item.is_empty():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			held_rotation = (held_rotation + 1) % 4
			_update_ui()

func _init_grid() -> void:
	grid_cells.clear()
	backpack_cells.clear()
	for y in range(GRID_HEIGHT):
		var row: Array = []
		var backpack_row: Array = []
		for x in range(GRID_WIDTH):
			row.append(-1)
			backpack_row.append(-1)
		grid_cells.append(row)
		backpack_cells.append(backpack_row)

func _build_ui() -> void:
	var root = HBoxContainer.new()
	root.anchor_right = 1.0
	root.anchor_bottom = 1.0
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(root)

	var shop_panel = VBoxContainer.new()
	shop_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(shop_panel)

	var shop_title = Label.new()
	shop_title.text = "Shop"
	shop_panel.add_child(shop_title)

	gold_label = Label.new()
	shop_panel.add_child(gold_label)

	held_label = Label.new()
	shop_panel.add_child(held_label)

	round_label = Label.new()
	shop_panel.add_child(round_label)

	hp_label = Label.new()
	shop_panel.add_child(hp_label)

	progress_label = Label.new()
	shop_panel.add_child(progress_label)

	battle_label = Label.new()
	shop_panel.add_child(battle_label)

	battle_button = Button.new()
	battle_button.text = "Start Battle"
	battle_button.pressed.connect(_on_battle_pressed)
	shop_panel.add_child(battle_button)

	next_round_button = Button.new()
	next_round_button.text = "Next Round"
	next_round_button.pressed.connect(_on_next_round_pressed)
	shop_panel.add_child(next_round_button)

	sell_button = Button.new()
	sell_button.text = "Sell Held"
	sell_button.pressed.connect(_on_sell_pressed)
	shop_panel.add_child(sell_button)

	refresh_button = Button.new()
	refresh_button.text = "Refresh"
	refresh_button.pressed.connect(_on_refresh_pressed)
	shop_panel.add_child(refresh_button)

	craft_button = Button.new()
	craft_button.text = "Craft"
	craft_button.pressed.connect(_on_craft_pressed)
	shop_panel.add_child(craft_button)

	data_label = Label.new()
	shop_panel.add_child(data_label)

	enemy_data_label = Label.new()
	shop_panel.add_child(enemy_data_label)

	shop_list = VBoxContainer.new()
	shop_panel.add_child(shop_list)

	store_button = Button.new()
	store_button.text = "Store Held"
	store_button.pressed.connect(_on_store_pressed)
	shop_panel.add_child(store_button)

	var warehouse_title = Label.new()
	warehouse_title.text = "Warehouse"
	shop_panel.add_child(warehouse_title)

	var warehouse_scroll = ScrollContainer.new()
	warehouse_scroll.custom_minimum_size = Vector2(0, 140)
	warehouse_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_panel.add_child(warehouse_scroll)

	warehouse_list = VBoxContainer.new()
	warehouse_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	warehouse_scroll.add_child(warehouse_list)

	var debug_title = Label.new()
	debug_title.text = "调试"
	shop_panel.add_child(debug_title)

	debug_label = Label.new()
	debug_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shop_panel.add_child(debug_label)

	var backpack_panel = VBoxContainer.new()
	backpack_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(backpack_panel)

	var backpack_title = Label.new()
	backpack_title.text = "Backpack"
	backpack_panel.add_child(backpack_title)

	var backpack_body = HBoxContainer.new()
	backpack_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	backpack_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	backpack_panel.add_child(backpack_body)

	grid_container = GridContainer.new()
	grid_container.columns = GRID_WIDTH
	grid_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	backpack_body.add_child(grid_container)

	var list_panel = VBoxContainer.new()
	list_panel.custom_minimum_size = Vector2(200, 0)
	list_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	backpack_body.add_child(list_panel)

	var list_title = Label.new()
	list_title.text = "Items"
	list_panel.add_child(list_title)

	var list_scroll = ScrollContainer.new()
	list_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_panel.add_child(list_scroll)

	item_list_container = VBoxContainer.new()
	item_list_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_scroll.add_child(item_list_container)

	cell_buttons.clear()
	for y in range(GRID_HEIGHT):
		var row: Array = []
		for x in range(GRID_WIDTH):
			var cell = Button.new()
			cell.text = "."
			cell.custom_minimum_size = Vector2(CELL_SIZE, CELL_SIZE)
			cell.pressed.connect(_on_cell_pressed.bind(x, y))
			cell.mouse_entered.connect(_on_cell_hover.bind(x, y))
			cell.mouse_exited.connect(_on_cell_hover_exit.bind(x, y))
			grid_container.add_child(cell)
			row.append(cell)
		cell_buttons.append(row)

func _load_items() -> void:
	items_pool_regular.clear()
	items_pool_by_rarity.clear()
	items_pool_skill_round3.clear()
	items_pool_skill_round10.clear()
	items_pool_subjob_round8.clear()
	items_pool_backpacks.clear()
	items_pool_treasure.clear()
	items_pool_badge.clear()
	items_pool_treasure_other.clear()
	items_pool_by_job.clear()
	items_by_name.clear()
	item_source_by_name.clear()
	items_total = 0
	var rows = _load_csv(ITEMS_CSV_PATH)
	if rows.is_empty():
		push_warning("CSV load failed: " + ITEMS_CSV_PATH)
		return
	var header: Array = rows[0]
	if not header.is_empty() and typeof(header[0]) == TYPE_STRING:
		header[0] = String(header[0]).lstrip("\ufeff")
	for i in range(1, rows.size()):
		var row: Array = rows[i]
		if row.size() != header.size():
			continue
		var item = {}
		for j in range(header.size()):
			item[header[j]] = row[j]
		items_total += 1
		var name = String(item.get("name", "")).strip_edges()
		var source_path = String(item.get("source_file", "")).strip_edges()
		if not name.is_empty() and not source_path.is_empty():
			if not item_source_by_name.has(name):
				item_source_by_name[name] = source_path
		var grid_str = String(item.get("grid", "")).strip_edges()
		var shape = _parse_shape(grid_str)
		var in_shop_value = String(item.get("in_shop", "")).strip_edges()
		var in_shop = in_shop_value == IN_SHOP_YES
		var is_round3 = in_shop_value.find("第3") >= 0
		var is_round10 = in_shop_value.find("第10") >= 0
		var is_subjob = in_shop_value.find("子职业物品") >= 0
		if shape["cells"].is_empty():
			if recipe_item_names.get(name, false):
				shape = _fallback_shape()
			elif in_shop:
				continue
		if shape["cells"].is_empty():
			continue
		item["shape"] = shape
		item["price_value"] = _parse_price(String(item.get("price", "")))
		if int(item["price_value"]) <= 0:
			item["price_value"] = 1
		if recipe_item_names.get(name, false) and not name.is_empty():
			if not items_by_name.has(name):
				items_by_name[name] = item
		if in_shop and items_pool_regular.size() < MAX_ITEMS_LOADED:
			items_pool_regular.append(item)
			var rarity = String(item.get("rarity", "")).strip_edges()
			if not rarity.is_empty():
				if not items_pool_by_rarity.has(rarity):
					items_pool_by_rarity[rarity] = []
				items_pool_by_rarity[rarity].append(item)
			var job_name = String(item.get("job", "")).strip_edges()
			if not job_name.is_empty():
				if not items_pool_by_job.has(job_name):
					items_pool_by_job[job_name] = []
				items_pool_by_job[job_name].append(item)
			var item_type = String(item.get("type", "")).strip_edges()
			if item_type.find("背包") >= 0 and items_pool_backpacks.size() < MAX_ITEMS_LOADED:
				items_pool_backpacks.append(item)
			if item_type.find("宝藏") >= 0 and items_pool_treasure.size() < MAX_ITEMS_LOADED:
				items_pool_treasure.append(item)
				if name.find("徽章") >= 0:
					if items_pool_badge.size() < MAX_ITEMS_LOADED:
						items_pool_badge.append(item)
		if is_round3 and items_pool_skill_round3.size() < MAX_ITEMS_LOADED:
			items_pool_skill_round3.append(item)
		if is_round10 and items_pool_skill_round10.size() < MAX_ITEMS_LOADED:
			items_pool_skill_round10.append(item)
		if is_subjob and items_pool_subjob_round8.size() < MAX_ITEMS_LOADED:
			items_pool_subjob_round8.append(item)
	items_pool_treasure_other.clear()
	for item in items_pool_treasure:
		var name = String(item.get("name", "")).strip_edges()
		if name.is_empty():
			continue
		if name.find("徽章") >= 0:
			continue
		items_pool_treasure_other.append(item)

func _load_recipes() -> void:
	recipes.clear()
	recipe_item_names.clear()
	var rows = _load_csv(RECIPES_CSV_PATH)
	if rows.is_empty():
		return
	var header: Array = rows[0]
	if not header.is_empty() and typeof(header[0]) == TYPE_STRING:
		header[0] = String(header[0]).lstrip("\ufeff")
	for i in range(1, rows.size()):
		var row: Array = rows[i]
		if row.size() != header.size():
			continue
		var entry = {}
		for j in range(header.size()):
			entry[header[j]] = row[j]
		var product = String(entry.get("product", "")).strip_edges()
		var ingredients = _parse_ingredients(String(entry.get("ingredients", "")))
		if product.is_empty() or ingredients.is_empty():
			continue
		recipes.append({
			"product": product,
			"ingredients": ingredients,
			"note": String(entry.get("note", "")).strip_edges(),
			"source_page": String(entry.get("source_page", "")).strip_edges(),
		})
		recipe_item_names[product] = true
		for ingredient in ingredients:
			recipe_item_names[ingredient] = true

func _load_roles() -> void:
	roles_total = 0
	var rows = _load_csv(ROLES_CSV_PATH)
	if rows.is_empty():
		return
	var header: Array = rows[0]
	if not header.is_empty() and typeof(header[0]) == TYPE_STRING:
		header[0] = String(header[0]).lstrip("\ufeff")
	for i in range(1, rows.size()):
		var row: Array = rows[i]
		if row.size() != header.size():
			continue
		roles_total += 1

func _load_backpacks() -> void:
	backpacks_total = 0
	var rows = _load_csv(BACKPACKS_CSV_PATH)
	if rows.is_empty():
		return
	var header: Array = rows[0]
	if not header.is_empty() and typeof(header[0]) == TYPE_STRING:
		header[0] = String(header[0]).lstrip("\ufeff")
	for i in range(1, rows.size()):
		var row: Array = rows[i]
		if row.size() != header.size():
			continue
		backpacks_total += 1

func _load_enemy_availability() -> void:
	enemy_availability_loaded = false
	enemy_availability_summary = ""
	var rows = _load_csv(ENEMY_AVAILABILITY_CSV_PATH)
	if rows.is_empty():
		return
	var header: Array = rows[0]
	if not header.is_empty() and typeof(header[0]) == TYPE_STRING:
		header[0] = String(header[0]).lstrip("\ufeff")
	var summaries: Array = []
	for i in range(1, rows.size()):
		var row: Array = rows[i]
		if row.size() != header.size():
			continue
		var entry = {}
		for j in range(header.size()):
			entry[header[j]] = row[j]
		var category = String(entry.get("category", "")).strip_edges()
		if category.is_empty():
			continue
		var status = String(entry.get("status", "")).strip_edges()
		if status.is_empty():
			summaries.append(category)
		else:
			summaries.append("%s: %s" % [category, status])
	if summaries.size() > 0:
		enemy_availability_loaded = true
		enemy_availability_summary = "; ".join(summaries)

func _build_sprite_index() -> void:
	sprite_resources.clear()
	var root = "res://extracted_pck/Items"
	_scan_sprite_imports(root)

func _scan_sprite_imports(path: String) -> void:
	var dir = DirAccess.open(path)
	if dir == null:
		return
	dir.list_dir_begin()
	var name = dir.get_next()
	while name != "":
		if name != "." and name != "..":
			var full_path = path.path_join(name)
			if dir.current_is_dir():
				_scan_sprite_imports(full_path)
			elif name.ends_with(".png.import"):
				_register_sprite_import(full_path)
		name = dir.get_next()
	dir.list_dir_end()

func _register_sprite_import(import_path: String) -> void:
	var file = FileAccess.open(import_path, FileAccess.READ)
	if file == null:
		return
	var res_path = ""
	var source_file = ""
	while not file.eof_reached():
		var line = file.get_line()
		if line.begins_with("path="):
			res_path = _extract_quoted_value(line)
		elif line.begins_with("source_file="):
			source_file = _extract_quoted_value(line)
	file.close()
	if res_path.is_empty() or source_file.is_empty():
		return
	if res_path.begins_with("res://"):
		res_path = "res://extracted_pck" + res_path.substr(5)
	var sprite_name = source_file.get_file().get_basename()
	if sprite_name.is_empty():
		return
	sprite_resources[sprite_name] = res_path

func _build_item_icon_paths() -> void:
	item_icon_paths.clear()
	item_icon_cache.clear()
	_load_icon_manual_map()
	if sprite_resources.is_empty():
		return
	for name in item_source_by_name.keys():
		var sprite_name = ""
		if item_manual_icon.has(name):
			sprite_name = String(item_manual_icon.get(name, ""))
		else:
			var source_file = String(item_source_by_name.get(name, ""))
			if source_file.is_empty():
				continue
			sprite_name = _extract_sprite_name_from_source(source_file)
		if sprite_name.is_empty():
			continue
		var icon_path = String(sprite_resources.get(sprite_name, ""))
		if not icon_path.is_empty():
			item_icon_paths[name] = icon_path
	for name in item_manual_icon.keys():
		if item_icon_paths.has(name):
			continue
		var sprite_name = String(item_manual_icon.get(name, ""))
		if sprite_name.is_empty():
			continue
		var icon_path = String(sprite_resources.get(sprite_name, ""))
		if not icon_path.is_empty():
			item_icon_paths[name] = icon_path

func _extract_sprite_name_from_source(source_path: String) -> String:
	var normalized = _normalize_path(source_path)
	var file = FileAccess.open(normalized, FileAccess.READ)
	if file == null:
		return ""
	var text = file.get_as_text()
	file.close()
	var start = text.find("File:")
	if start == -1:
		return ""
	var end = text.find(".png", start)
	if end == -1:
		end = text.find(".jpg", start)
	if end == -1:
		end = text.find(".jpeg", start)
	if end == -1:
		end = text.find(".gif", start)
	if end == -1:
		return ""
	return text.substr(start + 5, end - (start + 5))

func _normalize_path(path: String) -> String:
	return path.replace("\\", "/")

func _extract_quoted_value(line: String) -> String:
	var first = line.find("\"")
	if first == -1:
		return ""
	var last = line.find("\"", first + 1)
	if last == -1:
		return ""
	return line.substr(first + 1, last - first - 1)

func _load_icon_manual_map() -> void:
	item_manual_icon.clear()
	var rows = _load_csv(ICON_MANUAL_MAP_PATH)
	if rows.is_empty():
		return
	var header: Array = rows[0]
	if not header.is_empty() and typeof(header[0]) == TYPE_STRING:
		header[0] = String(header[0]).lstrip("\ufeff")
	for i in range(1, rows.size()):
		var row: Array = rows[i]
		if row.size() != header.size():
			continue
		var entry = {}
		for j in range(header.size()):
			entry[header[j]] = row[j]
		var item_name = String(entry.get("item_name", "")).strip_edges()
		var sprite_name = String(entry.get("manual_sprite_name", "")).strip_edges()
		if sprite_name.is_empty():
			sprite_name = String(entry.get("sprite_name", "")).strip_edges()
		if sprite_name.is_empty():
			sprite_name = String(entry.get("expected_sprite_name", "")).strip_edges()
		if item_name.is_empty() or sprite_name.is_empty():
			continue
		item_manual_icon[item_name] = sprite_name

func _load_round_stats() -> void:
	var rows = _load_csv(ROUND_CSV_PATH)
	if rows.is_empty():
		return
	var header: Array = rows[0]
	if not header.is_empty() and typeof(header[0]) == TYPE_STRING:
		header[0] = String(header[0]).lstrip("\ufeff")
	for i in range(1, rows.size()):
		var row: Array = rows[i]
		if row.size() != header.size():
			continue
		var entry = {}
		for j in range(header.size()):
			entry[header[j]] = row[j]
		var round_value = int(entry.get("round_number", "0"))
		if round_value <= 0:
			continue
		round_stats[round_value] = {
			"gold": int(entry.get("gold", "0")),
			"health": int(entry.get("health", "0")),
		}

func _load_shop_rarity_table() -> void:
	rarity_chance_by_round.clear()
	var rows = _load_csv(SHOP_RARITY_CSV_PATH)
	if rows.is_empty():
		return
	var header: Array = rows[0]
	if not header.is_empty() and typeof(header[0]) == TYPE_STRING:
		header[0] = String(header[0]).lstrip("\ufeff")
	for i in range(1, rows.size()):
		var row: Array = rows[i]
		if row.size() != header.size():
			continue
		var entry = {}
		for j in range(header.size()):
			entry[header[j]] = row[j]
		var rarity = String(entry.get("rarity", "")).strip_edges()
		var label = String(entry.get("round_label", "")).strip_edges()
		var chance = float(entry.get("chance_percent", "0"))
		if rarity.is_empty() or label.is_empty():
			continue
		if not rarity_chance_by_round.has(label):
			rarity_chance_by_round[label] = {}
		rarity_chance_by_round[label][rarity] = chance

func _load_trade_bonus() -> void:
	trade_bonus_by_item.clear()
	var rows = _load_csv(TRADE_BONUS_CSV_PATH)
	if rows.is_empty():
		return
	var header: Array = rows[0]
	if not header.is_empty() and typeof(header[0]) == TYPE_STRING:
		header[0] = String(header[0]).lstrip("\ufeff")
	for i in range(1, rows.size()):
		var row: Array = rows[i]
		if row.size() != header.size():
			continue
		var entry = {}
		for j in range(header.size()):
			entry[header[j]] = row[j]
		var name = String(entry.get("item_name", "")).strip_edges()
		var bonus = float(entry.get("bonus_percent", "0"))
		if name.is_empty():
			continue
		trade_bonus_by_item[name] = bonus

func _load_rule_csvs() -> void:
	rules_enabled.clear()
	for key in RULE_CSVS.keys():
		var rows = _load_csv(RULE_CSVS[key])
		rules_enabled[key] = rows.size() > 1

func _start_round() -> void:
	var stats = round_stats.get(round_index, null)
	if stats == null:
		stats = {"gold": 13, "health": 25}
	if round_index == 1 and wins == 0:
		retries = BASE_RETRIES
		game_over = false
	if round_index == 8 and retries < BASE_RETRIES:
		retries += 1
	if round_index == 1:
		gold = int(stats["gold"])
	else:
		gold += int(stats["gold"])
	player_hp = int(stats["health"])
	enemy_hp = int(stats["health"])
	battle_done = false
	refresh_count = 0
	shop_blocked.clear()
	battle_label.text = "Battle: not started"
	battle_button.disabled = false
	next_round_button.disabled = true

func _refresh_shop(charge_cost: bool = false) -> void:
	var previous_offers = shop_offers.duplicate()
	shop_offers.clear()
	if items_pool_regular.is_empty():
		_update_shop_ui()
		return
	if charge_cost:
		var cost = _get_refresh_cost()
		if gold < cost:
			_update_shop_ui()
			return
		gold -= cost
		refresh_count += 1
		_mark_shop_skipped(previous_offers)
		pending_treasure_tag = ""
	else:
		pending_treasure_tag = _roll_treasure_tag()
	_tick_shop_blocked()
	var special_slots: Array = _build_special_shop_slots()
	var used_names = {}
	for i in range(SHOP_SLOTS):
		var offer = {}
		if i < special_slots.size():
			offer = _pick_special_offer(special_slots[i], used_names)
		if offer.is_empty():
			offer = _pick_regular_offer(used_names)
		if offer.is_empty():
			continue
		var name = String(offer.get("item", {}).get("name", "")).strip_edges()
		if not name.is_empty():
			used_names[name] = true
		shop_offers.append(offer)
	trade_offer = _maybe_add_trade_offer(used_names)
	if not trade_offer.is_empty():
		shop_offers.append(trade_offer)
	_update_shop_ui()

func _update_shop_ui() -> void:
	for child in shop_list.get_children():
		child.queue_free()
	for item in shop_offers:
		if String(item.get("offer_type", "")) == "trade":
			_add_trade_row(item)
			continue
		var offer = item
		var data = offer.get("item", {})
		var row = HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var rarity = String(data.get("rarity", "")).strip_edges()
		var strip = ColorRect.new()
		strip.custom_minimum_size = Vector2(6, 0)
		strip.color = _rarity_color(rarity)
		strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		strip.size_flags_vertical = Control.SIZE_EXPAND_FILL
		row.add_child(strip)
		var btn = Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name = String(data.get("name", "Item"))
		var price = int(offer.get("price", data.get("price_value", 1)))
		var suffix = " (折扣)" if bool(offer.get("discounted", false)) else ""
		btn.text = "%s (%d)%s" % [name, price, suffix]
		var icon = _get_item_icon_texture(name)
		if icon != null:
			btn.icon = icon
			btn.icon_text_gap = 4
		btn.pressed.connect(_on_shop_item_pressed.bind(offer))
		row.add_child(btn)
		shop_list.add_child(row)

func _add_trade_row(offer: Dictionary) -> void:
	var row = HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var strip = ColorRect.new()
	strip.custom_minimum_size = Vector2(6, 0)
	strip.color = Color8(200, 160, 90)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(strip)
	var btn = Button.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var source = String(offer.get("source_name", "")).strip_edges()
	var target = offer.get("target_item", {})
	var target_name = String(target.get("name", "Item")).strip_edges()
	var extra_cost = int(offer.get("extra_cost", 0))
	btn.text = "Trade: %s -> %s (+%d)" % [source, target_name, extra_cost]
	var icon = _get_item_icon_texture(target_name)
	if icon != null:
		btn.icon = icon
		btn.icon_text_gap = 4
	btn.pressed.connect(_on_trade_offer_pressed.bind(offer))
	row.add_child(btn)
	shop_list.add_child(row)

func _on_shop_item_pressed(offer: Dictionary) -> void:
	if not held_item.is_empty():
		return
	var item = offer.get("item", {})
	var price = int(offer.get("price", item.get("price_value", 1)))
	if gold < price:
		return
	gold -= price
	warehouse_items.append(item)
	var name = String(item.get("name", "")).strip_edges()
	if not name.is_empty():
		_block_item(name, 1)
	shop_offers.erase(offer)
	_update_shop_ui()
	_update_ui()

func _on_trade_offer_pressed(offer: Dictionary) -> void:
	if not held_item.is_empty():
		return
	var source_id = int(offer.get("source_id", -1))
	if source_id == -1:
		return
	if not placed_items.has(source_id):
		battle_label.text = "Trade: missing source"
		return
	var extra_cost = int(offer.get("extra_cost", 0))
	if gold < extra_cost:
		battle_label.text = "Trade: not enough gold"
		return
	gold -= extra_cost
	_remove_item(source_id)
	var target = offer.get("target_item", {})
	warehouse_items.append(target)
	shop_offers.erase(offer)
	_update_shop_ui()
	_update_ui()

func _on_cell_pressed(x: int, y: int) -> void:
	var cell_id = grid_cells[y][x]
	if held_item.is_empty():
		if cell_id == -1:
			var backpack_id = backpack_cells[y][x]
			if backpack_id == -1:
				return
			_pick_up_backpack(backpack_id)
			_update_ui()
			return
		_pick_up_item(cell_id)
		_update_ui()
		return
	var rotated = _rotate_shape(held_item["shape"], held_rotation)
	var anchor = rotated.get("anchor", Vector2i(0, 0))
	var origin = Vector2i(x, y) - anchor
	if _place_held_item(origin):
		_update_ui()

func _on_cell_hover(x: int, y: int) -> void:
	var cell_id = grid_cells[y][x]
	if cell_id != -1:
		hovered_slot_source_id = cell_id
		hovered_slot_is_backpack = false
	else:
		var backpack_id = backpack_cells[y][x]
		if backpack_id != -1:
			hovered_slot_source_id = backpack_id
			hovered_slot_is_backpack = true
		else:
			hovered_slot_source_id = -1
			hovered_slot_is_backpack = false
	_update_grid_view()

func _on_cell_hover_exit(x: int, y: int) -> void:
	hovered_slot_source_id = -1
	hovered_slot_is_backpack = false
	_update_grid_view()

func _place_held_item(origin: Vector2i) -> bool:
	if _is_backpack_item(held_item):
		return _place_backpack(origin)
	return _place_normal_item(origin)

func _pick_up_item(item_id: int) -> void:
	var entry = placed_items.get(item_id, null)
	if entry == null:
		return
	for y in range(GRID_HEIGHT):
		for x in range(GRID_WIDTH):
			if grid_cells[y][x] == item_id:
				grid_cells[y][x] = -1
	placed_items.erase(item_id)
	warehouse_items.append(entry["data"])
	held_item = {}
	held_rotation = 0

func _place_normal_item(origin: Vector2i) -> bool:
	var shape = _rotate_shape(held_item["shape"], held_rotation)
	if not _can_place_normal(shape, origin):
		return false
	var item_id = next_item_id
	next_item_id += 1
	var anchor = shape.get("anchor", Vector2i(0, 0))
	for cell in shape["cells"]:
		var pos = origin + cell
		grid_cells[pos.y][pos.x] = item_id
	placed_items[item_id] = {
		"data": held_item,
		"origin": origin,
		"anchor": origin + anchor,
		"rotation": held_rotation,
		"shape": shape,
	}
	held_item = {}
	held_rotation = 0
	return true

func _place_backpack(origin: Vector2i) -> bool:
	var shape = _rotate_shape(held_item["shape"], held_rotation)
	if not _can_place_backpack(shape, origin):
		return false
	var item_id = next_item_id
	next_item_id += 1
	var anchor = shape.get("anchor", Vector2i(0, 0))
	for cell in shape["cells"]:
		var pos = origin + cell
		backpack_cells[pos.y][pos.x] = item_id
	placed_backpacks[item_id] = {
		"data": held_item,
		"origin": origin,
		"anchor": origin + anchor,
		"rotation": held_rotation,
		"shape": shape,
	}
	held_item = {}
	held_rotation = 0
	return true

func _pick_up_backpack(item_id: int) -> void:
	var entry = placed_backpacks.get(item_id, null)
	if entry == null:
		return
	if _backpack_has_overlay(entry):
		battle_label.text = "Backpack blocked by items"
		return
	for y in range(GRID_HEIGHT):
		for x in range(GRID_WIDTH):
			if backpack_cells[y][x] == item_id:
				backpack_cells[y][x] = -1
	placed_backpacks.erase(item_id)
	warehouse_items.append(entry["data"])
	held_item = {}
	held_rotation = 0

func _backpack_has_overlay(entry: Dictionary) -> bool:
	var origin = entry.get("origin", Vector2i(0, 0))
	var shape = entry.get("shape", {})
	for cell in shape.get("cells", []):
		var pos = origin + cell
		if pos.x < 0 or pos.y < 0 or pos.x >= GRID_WIDTH or pos.y >= GRID_HEIGHT:
			continue
		if grid_cells[pos.y][pos.x] != -1:
			return true
	return false

func _can_place_normal(shape: Dictionary, origin: Vector2i) -> bool:
	for cell in shape["cells"]:
		var pos = origin + cell
		if pos.x < 0 or pos.y < 0:
			return false
		if pos.x >= GRID_WIDTH or pos.y >= GRID_HEIGHT:
			return false
		if not _is_cell_usable(pos):
			return false
		if grid_cells[pos.y][pos.x] != -1:
			return false
	return true

func _can_place_backpack(shape: Dictionary, origin: Vector2i) -> bool:
	for cell in shape["cells"]:
		var pos = origin + cell
		if pos.x < 0 or pos.y < 0:
			return false
		if pos.x >= GRID_WIDTH or pos.y >= GRID_HEIGHT:
			return false
		if backpack_cells[pos.y][pos.x] != -1:
			return false
		if grid_cells[pos.y][pos.x] != -1:
			return false
	return true

func _is_cell_usable(pos: Vector2i) -> bool:
	if pos.x < BASE_USABLE_WIDTH and pos.y < BASE_USABLE_HEIGHT:
		return true
	if pos.x < 0 or pos.y < 0 or pos.x >= GRID_WIDTH or pos.y >= GRID_HEIGHT:
		return false
	return backpack_cells[pos.y][pos.x] != -1

func _is_backpack_item(item: Dictionary) -> bool:
	var item_type = String(item.get("type", "")).strip_edges()
	return item_type.find("背包") >= 0

func _update_ui() -> void:
	gold_label.text = "Gold: %d" % gold
	if held_item.is_empty():
		held_label.text = "Held: (none)"
	else:
		var name = String(held_item.get("name", "Item"))
		held_label.text = "Held: %s (R to rotate)" % name
	round_label.text = "Round: %d" % round_index
	hp_label.text = "HP: %d vs %d" % [player_hp, enemy_hp]
	if progress_label != null:
		progress_label.text = "Wins: %d | Retries: %d" % [wins, retries]
	sell_button.disabled = held_item.is_empty()
	if store_button != null:
		store_button.disabled = held_item.is_empty()
	var refresh_cost = _get_refresh_cost()
	refresh_button.text = "Refresh (%d)" % refresh_cost
	refresh_button.disabled = gold < refresh_cost
	if craft_button != null:
		var can_craft = held_item.is_empty() and not placed_items.is_empty() and recipes.size() > 0
		craft_button.disabled = not can_craft
	if data_label != null:
		data_label.text = "Data: items %d, recipes %d, roles %d, backpacks %d" % [
			items_total,
			recipes.size(),
			roles_total,
			backpacks_total,
		]
	if enemy_data_label != null:
		if enemy_availability_loaded and not enemy_availability_summary.is_empty():
			enemy_data_label.text = "Enemy/Level data: " + enemy_availability_summary
		elif enemy_availability_loaded:
			enemy_data_label.text = "Enemy/Level data: loaded"
		else:
			enemy_data_label.text = "Enemy/Level data: missing"
	_update_grid_view()
	_update_item_list()
	_update_warehouse_ui()
	_update_debug_panel()

func _update_grid_view() -> void:
	var hover_info = _build_hover_slot_map()
	var hover_map = hover_info.get("map", {})
	var hover_source = String(hover_info.get("source", "")).strip_edges()
	for y in range(GRID_HEIGHT):
		for x in range(GRID_WIDTH):
			var cell = cell_buttons[y][x]
			var pos = Vector2i(x, y)
			var item_id = grid_cells[y][x]
			var backpack_id = backpack_cells[y][x]
			if item_id == -1:
				if hover_map.has(pos):
					cell.text = _slot_type_char(String(hover_map[pos]))
					cell.icon = null
					cell.tooltip_text = _build_hover_slot_tooltip(String(hover_map[pos]), hover_source)
				elif backpack_id != -1:
					var backpack_entry = placed_backpacks.get(backpack_id, {})
					var data = backpack_entry.get("data", {})
					var name = String(data.get("name", ""))
					var icon = _get_item_icon_texture(name)
					if icon != null:
						cell.icon = icon
						cell.text = ""
					else:
						cell.icon = null
						cell.text = _format_item_short(name)
					cell.tooltip_text = _build_item_tooltip(data)
				elif _is_cell_usable(pos):
					cell.text = "."
					cell.icon = null
					cell.tooltip_text = ""
				else:
					cell.text = "-"
					cell.icon = null
					cell.tooltip_text = ""
				continue
			var entry = placed_items.get(item_id, null)
			if entry == null:
				cell.text = "?"
				cell.icon = null
				cell.tooltip_text = ""
				continue
			var data = entry.get("data", {})
			var name = String(data.get("name", ""))
			var icon = _get_item_icon_texture(name)
			if icon != null:
				cell.icon = icon
				cell.text = ""
			else:
				cell.icon = null
				cell.text = _format_item_short(name)
			cell.tooltip_text = _build_item_tooltip(data)

func _format_item_short(name: String) -> String:
	var trimmed = name.strip_edges()
	if trimmed.is_empty():
		return "?"
	if trimmed.length() <= 2:
		return trimmed
	return trimmed.left(2)

func _build_item_tooltip(data: Dictionary) -> String:
	var name = String(data.get("name", "")).strip_edges()
	var effect = String(data.get("effect", "")).strip_edges()
	var extra_attrs = String(data.get("extra_attrs", "")).strip_edges()
	var price = int(data.get("price_value", 0))
	var parts: Array = []
	if not name.is_empty():
		parts.append(name)
	if not effect.is_empty():
		parts.append(effect)
	if not extra_attrs.is_empty():
		parts.append(extra_attrs)
	if price > 0:
		parts.append("价格: %d" % price)
	return "\n".join(parts)

func _build_slot_cell_map() -> Dictionary:
	var slots = {}
	for item_id in placed_items.keys():
		_add_slot_cells(slots, item_id, placed_items.get(item_id, {}))
	for item_id in placed_backpacks.keys():
		_add_slot_cells(slots, item_id, placed_backpacks.get(item_id, {}))
	return {"slots": slots}

func _add_slot_cells(slots: Dictionary, item_id: int, entry: Dictionary) -> void:
	var origin = entry.get("origin", Vector2i(0, 0))
	var shape = entry.get("shape", {})
	var data = entry.get("data", {})
	var name = String(data.get("name", "")).strip_edges()
	var slot_cells: Array = shape.get("slot_cells", [])
	for slot in slot_cells:
		var pos = origin + slot.get("pos", Vector2i(0, 0))
		if pos.x < 0 or pos.y < 0 or pos.x >= GRID_WIDTH or pos.y >= GRID_HEIGHT:
			continue
		var list: Array = slots.get(pos, [])
		list.append({
			"type": slot.get("type", SLOT_STAR),
			"source_id": int(item_id),
			"source_name": name,
		})
		slots[pos] = list

func _choose_slot_char(slot_entries: Array) -> String:
	var has_star = false
	var has_diamond = false
	var has_triangle = false
	for entry in slot_entries:
		var slot_type = String(entry.get("type", ""))
		if slot_type == SLOT_STAR:
			has_star = true
		elif slot_type == SLOT_DIAMOND:
			has_diamond = true
		elif slot_type == SLOT_TRIANGLE:
			has_triangle = true
	if has_star:
		return "*"
	if has_diamond:
		return "D"
	if has_triangle:
		return "T"
	return "*"

func _build_slot_tooltip(slot_entries: Array) -> String:
	var type_chars: Array = []
	var sources: Array = []
	for entry in slot_entries:
		var slot_type = String(entry.get("type", ""))
		var source = String(entry.get("source_name", "")).strip_edges()
		var type_char = _slot_type_char(slot_type)
		if not type_chars.has(type_char):
			type_chars.append(type_char)
		if not source.is_empty() and not sources.has(source):
			sources.append(source)
	var tooltip = "功能格: " + " ".join(type_chars)
	if sources.is_empty():
		return tooltip
	return tooltip + "\n来源: " + ", ".join(sources)

func _slot_type_char(slot_type: String) -> String:
	match slot_type:
		SLOT_DIAMOND:
			return "D"
		SLOT_TRIANGLE:
			return "T"
		_:
			return "*"

func _build_hover_slot_map() -> Dictionary:
	if hovered_slot_source_id == -1:
		return {"map": {}, "source": ""}
	var entry = {}
	if hovered_slot_is_backpack:
		entry = placed_backpacks.get(hovered_slot_source_id, {})
	else:
		entry = placed_items.get(hovered_slot_source_id, {})
	if entry.is_empty():
		return {"map": {}, "source": ""}
	var origin = entry.get("origin", Vector2i(0, 0))
	var shape = entry.get("shape", {})
	var data = entry.get("data", {})
	var name = String(data.get("name", "")).strip_edges()
	var slot_cells: Array = shape.get("slot_cells", [])
	var map = {}
	for slot in slot_cells:
		var pos = origin + slot.get("pos", Vector2i(0, 0))
		if pos.x < 0 or pos.y < 0 or pos.x >= GRID_WIDTH or pos.y >= GRID_HEIGHT:
			continue
		map[pos] = String(slot.get("type", SLOT_STAR))
	return {"map": map, "source": name}

func _build_hover_slot_tooltip(slot_type: String, source_name: String) -> String:
	var tooltip = "功能格: " + _slot_type_char(slot_type)
	if source_name.is_empty():
		return tooltip
	return tooltip + "\n来源: " + source_name

func _build_item_slot_links(slot_map: Dictionary) -> Dictionary:
	var result = {}
	for y in range(GRID_HEIGHT):
		for x in range(GRID_WIDTH):
			var pos = Vector2i(x, y)
			if not slot_map.has(pos):
				continue
			var item_id = grid_cells[y][x]
			if item_id == -1:
				continue
			var slots: Array = slot_map[pos]
			for slot in slots:
				if int(slot.get("source_id", -1)) == item_id:
					continue
				var entry = result.get(item_id, null)
				if entry == null:
					entry = {
						"counts": {
							SLOT_STAR: 0,
							SLOT_DIAMOND: 0,
							SLOT_TRIANGLE: 0,
						},
						"sources": {
							SLOT_STAR: [],
							SLOT_DIAMOND: [],
							SLOT_TRIANGLE: [],
						},
					}
				var slot_type = String(slot.get("type", SLOT_STAR))
				entry["counts"][slot_type] = int(entry["counts"].get(slot_type, 0)) + 1
				var source_name = String(slot.get("source_name", "")).strip_edges()
				if not source_name.is_empty() and not entry["sources"][slot_type].has(source_name):
					entry["sources"][slot_type].append(source_name)
				result[item_id] = entry
	return result

func _rarity_color(rarity: String) -> Color:
	match rarity:
		"普通":
			return Color8(180, 180, 180)
		"罕见":
			return Color8(90, 200, 120)
		"稀有":
			return Color8(80, 150, 255)
		"史诗":
			return Color8(190, 120, 255)
		"传说":
			return Color8(255, 180, 80)
		"神话":
			return Color8(255, 90, 90)
		"特别":
			return Color8(120, 200, 255)
		_:
			return Color8(120, 120, 120)

func _update_item_list() -> void:
	if item_list_container == null:
		return
	for child in item_list_container.get_children():
		child.queue_free()
	if placed_items.is_empty() and placed_backpacks.is_empty():
		return
	var counts = {}
	var item_data = {}
	for entry in _iter_all_items():
		var data = entry.get("data", {})
		var name = String(data.get("name", "")).strip_edges()
		if name.is_empty():
			continue
		counts[name] = int(counts.get(name, 0)) + 1
		if not item_data.has(name):
			item_data[name] = data
	var names: Array = counts.keys()
	names.sort()
	for name in names:
		var row = HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var icon_rect = TextureRect.new()
		icon_rect.custom_minimum_size = Vector2(24, 24)
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var icon = _get_item_icon_texture(String(name))
		if icon != null:
			icon_rect.texture = icon
		row.add_child(icon_rect)
		var label = Label.new()
		var count = int(counts[name])
		label.text = "%s x%d" % [name, count] if count > 1 else String(name)
		label.tooltip_text = _build_item_tooltip(item_data[name])
		row.add_child(label)
		item_list_container.add_child(row)

func _update_warehouse_ui() -> void:
	if warehouse_list == null:
		return
	for child in warehouse_list.get_children():
		child.queue_free()
	if warehouse_items.is_empty():
		return
	for i in range(warehouse_items.size()):
		var item = warehouse_items[i]
		var row = HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var icon_rect = TextureRect.new()
		icon_rect.custom_minimum_size = Vector2(24, 24)
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var name = String(item.get("name", "")).strip_edges()
		var icon = _get_item_icon_texture(name)
		if icon != null:
			icon_rect.texture = icon
		row.add_child(icon_rect)
		var btn = Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.text = name if not name.is_empty() else "Item"
		btn.tooltip_text = _build_item_tooltip(item)
		btn.pressed.connect(_on_warehouse_item_pressed.bind(i))
		row.add_child(btn)
		warehouse_list.add_child(row)

func _update_debug_panel() -> void:
	if debug_label == null:
		return
	var treasure = _get_treasure_chance_for_round(round_index)
	var badge_chance = float(treasure.get("badge", 0.0))
	var other_chance = float(treasure.get("other", 0.0))
	var trade_chance = _calculate_trade_chance()
	var trade_sources = _collect_trade_sources()
	var subjobs = _collect_active_subjob_jobs()
	var trade_text = "交易概率：%.0f%%" % (trade_chance * 100.0)
	if trade_sources.is_empty():
		trade_text += "（来源：无）"
	else:
		trade_text += "（来源：" + ", ".join(trade_sources) + "）"
	var treasure_text = "宝藏概率：徽章 %.0f%%，其他 %.0f%%" % [badge_chance * 100.0, other_chance * 100.0]
	if not pending_treasure_tag.is_empty():
		treasure_text += "（本回合命中：" + _format_treasure_tag(pending_treasure_tag) + "）"
	var subjob_text = "子职业联动：" + (", ".join(subjobs) if not subjobs.is_empty() else "无")
	var trade_offer_text = "交易条目：无"
	if not trade_offer.is_empty():
		var source_name = String(trade_offer.get("source_name", "")).strip_edges()
		var target_name = String(trade_offer.get("target_item", {}).get("name", "")).strip_edges()
		var extra_cost = int(trade_offer.get("extra_cost", 0))
		trade_offer_text = "交易条目：%s -> %s（+%d）" % [source_name, target_name, extra_cost]
	debug_label.text = "\n".join([treasure_text, trade_text, trade_offer_text, subjob_text])

func _format_treasure_tag(tag: String) -> String:
	match tag:
		"treasure_badge":
			return "徽章"
		"treasure_other":
			return "其他宝藏"
		_:
			return tag

func _collect_trade_sources() -> Array:
	var sources = {}
	for entry in _iter_all_items():
		var data = entry.get("data", {})
		var name = String(data.get("name", "")).strip_edges()
		if name.is_empty():
			continue
		if trade_bonus_by_item.has(name):
			sources[name] = true
	var names: Array = sources.keys()
	names.sort()
	return names

func _on_warehouse_item_pressed(index: int) -> void:
	if not held_item.is_empty():
		return
	if index < 0 or index >= warehouse_items.size():
		return
	held_item = warehouse_items[index]
	held_rotation = 0
	warehouse_items.remove_at(index)
	_update_ui()

func _on_store_pressed() -> void:
	if held_item.is_empty():
		return
	warehouse_items.append(held_item)
	held_item = {}
	held_rotation = 0
	_update_ui()

func _get_item_icon_texture(name: String) -> Texture2D:
	if name.is_empty():
		return null
	if _is_test_mode():
		return null
	var path = String(item_icon_paths.get(name, ""))
	if path.is_empty():
		return null
	if item_icon_cache.has(path):
		return item_icon_cache[path]
	var tex = load(path)
	if tex is Texture2D:
		item_icon_cache[path] = tex
		return tex
	return null

func _is_test_mode() -> bool:
	return _should_run_tests() or _should_run_m2_tests() or _should_run_m3_tests() or _should_run_m4_tests()

func _on_battle_pressed() -> void:
	if battle_done or game_over:
		return
	_simulate_battle()
	battle_button.disabled = true
	next_round_button.disabled = false
	_update_ui()

func _on_next_round_pressed() -> void:
	if not battle_done or game_over:
		return
	round_index += 1
	_start_round()
	_refresh_shop()
	_update_ui()

func _simulate_battle() -> void:
	var player_profile = _collect_rule_profile()
	var result = _simulate_battle_full(player_profile)
	player_hp = int(result["player_hp"])
	enemy_hp = int(result["enemy_hp"])
	if enemy_hp <= 0 and player_hp > 0:
		battle_label.text = "Battle: win"
		wins += 1
	else:
		battle_label.text = "Battle: loss"
		retries = max(0, retries - 1)
		if retries <= 0:
			battle_label.text = "Battle: loss (game over)"
			game_over = true
	battle_done = true

func _roll(chance: float) -> bool:
	return rng.randf() <= chance

func _simulate_battle_full(player_profile: Dictionary) -> Dictionary:
	var player = player_profile.duplicate(true)
	var enemy = _default_profile()
	var player_hp_local = int(player_hp)
	var enemy_hp_local = int(enemy_hp)
	var player_shield = int(player.get("start_shield", 0))
	var enemy_shield = int(enemy.get("start_shield", 0))

	var slot_info = _build_slot_cell_map()
	var slot_map = slot_info.get("slots", {})
	var slot_links = _build_item_slot_links(slot_map)
	var combat_data = _build_combat_items(player, slot_links)
	var player_items: Array = combat_data.get("items", [])
	var player_by_id: Dictionary = combat_data.get("by_id", {})
	_apply_bag_of_stones_repeatable(player_by_id, slot_map)

	var enemy_items: Array = [_build_enemy_item()]

	if rules_enabled.get("poison", false):
		enemy["poison_stacks"] += _apply_resistance(int(player["inflict_poison"]), float(enemy["resist_chance"]))
		player["poison_stacks"] += _apply_resistance(int(enemy["inflict_poison"]), float(player["resist_chance"]))
	if rules_enabled.get("fatigue", false):
		enemy["fatigue_stacks"] += _apply_resistance(int(player["inflict_fatigue"]), float(enemy["resist_chance"]))
		player["fatigue_stacks"] += _apply_resistance(int(enemy["inflict_fatigue"]), float(player["resist_chance"]))

	var player_hit = 0.85
	var enemy_hit = 0.8
	if rules_enabled.get("fatigue", false):
		player_hit = max(0.0, player_hit - 0.05 * float(player["fatigue_stacks"]))
		enemy_hit = max(0.0, enemy_hit - 0.05 * float(enemy["fatigue_stacks"]))
	var player_crit = clamp(0.05 + float(player["crit_bonus"]), 0.0, 1.0)
	var enemy_crit = 0.05

	var player_stamina = STAMINA_MAX
	var enemy_stamina = STAMINA_MAX
	var dot_timer = 2.0
	var time = 0.0
	while time < BATTLE_DURATION and player_hp_local > 0 and enemy_hp_local > 0:
		time += BATTLE_TICK
		player_stamina = min(STAMINA_MAX, player_stamina + STAMINA_REGEN * BATTLE_TICK)
		enemy_stamina = min(STAMINA_MAX, enemy_stamina + STAMINA_REGEN * BATTLE_TICK)

		dot_timer -= BATTLE_TICK
		if dot_timer <= 0.0:
			dot_timer += 2.0
			if rules_enabled.get("cleanse", false):
				var cleanse_player = int(player["cleanse_stacks"])
				player["poison_stacks"] = max(0, int(player["poison_stacks"]) - cleanse_player)
				player["fatigue_stacks"] = max(0, int(player["fatigue_stacks"]) - cleanse_player)
				var cleanse_enemy = int(enemy["cleanse_stacks"])
				enemy["poison_stacks"] = max(0, int(enemy["poison_stacks"]) - cleanse_enemy)
				enemy["fatigue_stacks"] = max(0, int(enemy["fatigue_stacks"]) - cleanse_enemy)
			if rules_enabled.get("poison", false):
				if int(enemy["poison_stacks"]) > 0:
					enemy_hp_local -= int(enemy["poison_stacks"])
				if int(player["poison_stacks"]) > 0:
					player_hp_local -= int(player["poison_stacks"])
			if player_hp_local <= 0 or enemy_hp_local <= 0:
				break

		var hit_modifier = 1.0
		if player_hit > 0.0:
			hit_modifier = player_hit / 0.85

		for item in player_items:
			if bool(item.get("disabled", false)):
				continue
			item["cooldown_left"] = float(item.get("cooldown_left", 0.0)) - BATTLE_TICK
			if float(item["cooldown_left"]) > 0.0:
				continue
			if float(item.get("stamina_cost", 0.0)) > player_stamina:
				continue
			player_stamina -= float(item.get("stamina_cost", 0.0))
			var item_hit = float(item.get("hit_chance", player_hit)) * hit_modifier
			item_hit = clamp(item_hit, 0.0, 1.0)
			if _roll(item_hit):
				var damage = _roll_damage(int(item["damage_min"]), int(item["damage_max"]))
				if _roll(player_crit):
					damage = int(round(float(damage) * 2.0))
				if rules_enabled.get("damage_taken", false):
					damage = int(round(float(damage) * float(enemy["damage_taken_multiplier"])))
				var dealt = damage
				if enemy_shield > 0:
					var absorbed = min(enemy_shield, dealt)
					enemy_shield -= absorbed
					dealt -= absorbed
				if dealt > 0:
					if rules_enabled.get("invincibility", false) and int(enemy["invincible_ticks"]) > 0:
						enemy["invincible_ticks"] = int(enemy["invincible_ticks"]) - 1
						dealt = 0
					else:
						enemy_hp_local -= dealt
				if dealt > 0 and rules_enabled.get("reflect", false) and float(enemy["reflect_percent"]) > 0.0:
					player_hp_local -= int(round(float(dealt) * float(enemy["reflect_percent"])))
			if bool(item.get("one_shot", false)) and not bool(item.get("repeatable", false)):
				item["disabled"] = true
			else:
				item["cooldown_left"] = float(item.get("cooldown", 0.0))

		var enemy_hit_modifier = 1.0
		if enemy_hit > 0.0:
			enemy_hit_modifier = enemy_hit / 0.8

		for item in enemy_items:
			item["cooldown_left"] = float(item.get("cooldown_left", 0.0)) - BATTLE_TICK
			if float(item["cooldown_left"]) > 0.0:
				continue
			if float(item.get("stamina_cost", 0.0)) > enemy_stamina:
				continue
			enemy_stamina -= float(item.get("stamina_cost", 0.0))
			var item_hit = float(item.get("hit_chance", enemy_hit)) * enemy_hit_modifier
			item_hit = clamp(item_hit, 0.0, 1.0)
			if _roll(item_hit):
				var damage = _roll_damage(int(item["damage_min"]), int(item["damage_max"]))
				if _roll(enemy_crit):
					damage = int(round(float(damage) * 2.0))
				if rules_enabled.get("damage_taken", false):
					damage = int(round(float(damage) * float(player["damage_taken_multiplier"])))
				var dealt = damage
				if player_shield > 0:
					var absorbed = min(player_shield, dealt)
					player_shield -= absorbed
					dealt -= absorbed
				if dealt > 0:
					if rules_enabled.get("invincibility", false) and int(player["invincible_ticks"]) > 0:
						player["invincible_ticks"] = int(player["invincible_ticks"]) - 1
						dealt = 0
					else:
						player_hp_local -= dealt
				if dealt > 0 and rules_enabled.get("reflect", false) and float(player["reflect_percent"]) > 0.0:
					enemy_hp_local -= int(round(float(dealt) * float(player["reflect_percent"])))
			item["cooldown_left"] = float(item.get("cooldown", 0.0))

	return {
		"player_hp": player_hp_local,
		"enemy_hp": enemy_hp_local,
		"player_shield": player_shield,
		"enemy_shield": enemy_shield,
	}

func _build_combat_items(profile: Dictionary, slot_links: Dictionary) -> Dictionary:
	var items: Array = []
	var by_id: Dictionary = {}
	for item_id in placed_items.keys():
		var entry = placed_items.get(item_id, {})
		var data = entry.get("data", {})
		var name = String(data.get("name", "")).strip_edges()
		var extra_attrs = String(data.get("extra_attrs", "")).strip_edges()
		var stats = _parse_extra_attrs(extra_attrs)
		var damage_min = int(stats.get("damage_min", 0))
		var damage_max = int(stats.get("damage_max", 0))
		var base_cooldown = float(stats.get("cooldown", 0.0))
		if damage_max <= 0 or base_cooldown <= 0.0:
			continue
		var hit_chance = float(stats.get("hit_chance", 0.0))
		if hit_chance <= 0.0:
			hit_chance = 0.85
		var stamina_cost = float(stats.get("stamina_cost", 0.0))
		var shape = entry.get("shape", {})
		var slot_types: Array = shape.get("slot_types", [])
		var speed_bonus = float(profile.get("cooldown_speed_bonus", 0.0)) + PLAYER_COOLDOWN_BONUS
		for slot_type in slot_types:
			speed_bonus += float(profile["slot_speed_bonus"].get(slot_type, 0.0))
		var link = slot_links.get(item_id, null)
		if link != null:
			var counts = link.get("counts", {})
			speed_bonus += int(counts.get(SLOT_STAR, 0)) * SLOT_SPEED_PER_CELL
			speed_bonus += int(counts.get(SLOT_DIAMOND, 0)) * SLOT_SPEED_PER_CELL
			speed_bonus += int(counts.get(SLOT_TRIANGLE, 0)) * SLOT_SPEED_PER_CELL
		var cooldown = _apply_cooldown_speed(base_cooldown, speed_bonus)
		var effect_text = String(data.get("effect", ""))
		var one_shot = effect_text.find("每场战斗只能投掷一次") >= 0 or effect_text.find("单次触发") >= 0
		var throwable = effect_text.find("投掷") >= 0 or name.find("石头") >= 0 or name.find("遗迹石") >= 0
		var item = {
			"id": int(item_id),
			"name": name,
			"damage_min": damage_min,
			"damage_max": damage_max,
			"cooldown": cooldown,
			"cooldown_left": cooldown,
			"stamina_cost": stamina_cost,
			"hit_chance": hit_chance,
			"one_shot": one_shot,
			"repeatable": false,
			"throwable": throwable,
			"disabled": false,
		}
		items.append(item)
		by_id[item_id] = item
	return {"items": items, "by_id": by_id}

func _apply_bag_of_stones_repeatable(items_by_id: Dictionary, slot_map: Dictionary) -> void:
	for pos in slot_map.keys():
		var slots: Array = slot_map[pos]
		for slot in slots:
			if String(slot.get("source_name", "")).strip_edges() != "一袋石头":
				continue
			if String(slot.get("type", "")) != SLOT_STAR:
				continue
			var target_id = grid_cells[pos.y][pos.x]
			if target_id == -1:
				continue
			var target = items_by_id.get(target_id, null)
			if target == null:
				continue
			if bool(target.get("throwable", false)):
				target["repeatable"] = true

func _parse_extra_attrs(text: String) -> Dictionary:
	var result = {
		"damage_min": 0,
		"damage_max": 0,
		"cooldown": 0.0,
		"stamina_cost": 0.0,
		"hit_chance": 0.0,
	}
	if text.is_empty():
		return result
	var parts = text.split(";")
	for part in parts:
		var trimmed = String(part).strip_edges()
		if trimmed.is_empty():
			continue
		if trimmed.find("伤害=") >= 0:
			var numbers = _extract_all_floats(trimmed)
			if numbers.size() >= 2:
				result["damage_min"] = int(numbers[0])
				result["damage_max"] = int(numbers[1])
			elif numbers.size() == 1:
				result["damage_min"] = int(numbers[0])
				result["damage_max"] = int(numbers[0])
		elif trimmed.find("冷却=") >= 0:
			result["cooldown"] = _extract_float(trimmed)
		elif trimmed.find("耐力消耗") >= 0:
			result["stamina_cost"] = _extract_float(trimmed)
		elif trimmed.find("命中率") >= 0:
			var value = _extract_float(trimmed)
			if trimmed.find("%") >= 0:
				value /= 100.0
			result["hit_chance"] = value
	return result

func _apply_cooldown_speed(base_cooldown: float, speed_bonus: float) -> float:
	if base_cooldown <= 0.0:
		return 0.0
	var clamped = clamp(speed_bonus, -0.9, 10.0)
	if clamped >= 0.0:
		return base_cooldown / (1.0 + clamped)
	return base_cooldown * (1.0 - clamped)

func _roll_damage(min_damage: int, max_damage: int) -> int:
	var low = min(min_damage, max_damage)
	var high = max(min_damage, max_damage)
	if high <= low:
		return low
	return rng.randi_range(low, high)

func _build_enemy_item() -> Dictionary:
	var base_damage = max(1, 2 + int(round(float(round_index) / 2.0)))
	var base_cd = 2.2
	var cooldown = _apply_cooldown_speed(base_cd, -PLAYER_COOLDOWN_BONUS)
	return {
		"name": "Enemy",
		"damage_min": base_damage,
		"damage_max": base_damage,
		"cooldown": cooldown,
		"cooldown_left": cooldown,
		"stamina_cost": 1.0,
		"hit_chance": 0.8,
	}

func _should_run_m2_tests() -> bool:
	return OS.get_environment(ENV_M2_TESTS) == "1"

func _should_run_m3_tests() -> bool:
	return OS.get_environment(ENV_M3_TESTS) == "1"

func _should_run_m4_tests() -> bool:
	return OS.get_environment(ENV_M4_TESTS) == "1"

func _run_m2_tests() -> void:
	var results: Array = []
	results.append(_test_rules_loaded())
	results.append(_test_poison_rule())
	results.append(_test_fatigue_rule())
	results.append(_test_invincible_rule())
	results.append(_test_reflect_rule())
	results.append(_test_damage_taken_rule())
	results.append(_test_resistance_rule())
	results.append(_test_cleanse_rule())
	results.append(_test_unhealable_rule())
	results.append(_test_chance_rule())
	for result in results:
		var status = "PASS" if result["ok"] else "FAIL"
		print("[M2] ", result["name"], ": ", status, " - ", result["detail"])
	get_tree().quit()

func _run_m3_tests() -> void:
	var results: Array = []
	results.append(_test_m3_data_loaded())
	results.append(_test_enemy_availability())
	results.append(_test_item_variety())
	results.append(_test_crafting())
	for result in results:
		var status = "PASS" if result["ok"] else "FAIL"
		print("[M3] ", result["name"], ": ", status, " - ", result["detail"])
	get_tree().quit()

func _run_m4_tests() -> void:
	var results: Array = []
	results.append(_test_slot_parsing())
	results.append(_test_slot_overlap())
	results.append(_test_bag_of_stones_repeatable())
	results.append(_test_battle_core())
	results.append(_test_shop_special_rounds())
	results.append(_test_shop_skip_blocking())
	results.append(_test_backpack_extension())
	results.append(_test_warehouse_flow())
	results.append(_test_trade_chance())
	results.append(_test_treasure_chance())
	for result in results:
		var status = "PASS" if result["ok"] else "FAIL"
		print("[M4] ", result["name"], ": ", status, " - ", result["detail"])
	get_tree().quit()

func _test_rules_loaded() -> Dictionary:
	var required = [
		"poison",
		"fatigue",
		"invincibility",
		"reflect",
		"damage_taken",
		"resistance",
		"cleanse",
		"unhealable",
		"chance",
	]
	for key in required:
		if not rules_enabled.get(key, false):
			return {"name": "rules_loaded", "ok": false, "detail": "missing " + key}
	return {"name": "rules_loaded", "ok": true, "detail": "all loaded"}

func _test_poison_rule() -> Dictionary:
	var profile = _default_profile()
	profile["inflict_poison"] = 3
	var result = _simulate_battle_with_profiles(profile, {"ticks": 3, "player_attack": 0, "enemy_attack": 0})
	var ok = result["enemy_hp"] < 25
	return {"name": "poison", "ok": ok, "detail": "enemy_hp=%d" % int(result["enemy_hp"])}

func _test_fatigue_rule() -> Dictionary:
	var profile = _default_profile()
	profile["inflict_fatigue"] = 3
	var result = _simulate_battle_with_profiles(profile, {"ticks": 1, "player_attack": 0, "enemy_attack": 0, "enemy_hit": 1.0})
	var ok = float(result["enemy_hit_final"]) < 1.0
	return {"name": "fatigue", "ok": ok, "detail": "enemy_hit=%.2f" % float(result["enemy_hit_final"])}

func _test_invincible_rule() -> Dictionary:
	var profile = _default_profile()
	profile["invincible_ticks"] = 1
	var result = _simulate_battle_with_profiles(profile, {"ticks": 1, "player_attack": 0, "enemy_attack": 5, "enemy_hit": 1.0})
	var ok = int(result["player_hp"]) == 25
	return {"name": "invincible", "ok": ok, "detail": "player_hp=%d" % int(result["player_hp"])}

func _test_reflect_rule() -> Dictionary:
	var profile = _default_profile()
	profile["reflect_percent"] = 0.5
	var result = _simulate_battle_with_profiles(profile, {"ticks": 1, "player_attack": 0, "enemy_attack": 4, "enemy_hit": 1.0})
	var ok = int(result["enemy_hp"]) < 25
	return {"name": "reflect", "ok": ok, "detail": "enemy_hp=%d" % int(result["enemy_hp"])}

func _test_damage_taken_rule() -> Dictionary:
	var profile = _default_profile()
	profile["damage_taken_multiplier"] = 0.5
	var result = _simulate_battle_with_profiles(profile, {"ticks": 1, "player_attack": 0, "enemy_attack": 4, "enemy_hit": 1.0})
	var ok = int(result["player_hp"]) == 23
	return {"name": "damage_taken", "ok": ok, "detail": "player_hp=%d" % int(result["player_hp"])}

func _test_resistance_rule() -> Dictionary:
	var profile = _default_profile()
	profile["inflict_poison"] = 2
	var enemy_profile = _default_profile()
	enemy_profile["resist_chance"] = 1.0
	var result = _simulate_battle_with_profiles(profile, {"ticks": 1, "player_attack": 0, "enemy_attack": 0}, enemy_profile)
	var ok = int(result["enemy_poison_stacks"]) == 0
	return {"name": "resistance", "ok": ok, "detail": "enemy_poison=%d" % int(result["enemy_poison_stacks"])}

func _test_cleanse_rule() -> Dictionary:
	var profile = _default_profile()
	profile["cleanse_stacks"] = 1
	var enemy_profile = _default_profile()
	enemy_profile["inflict_poison"] = 2
	var result = _simulate_battle_with_profiles(profile, {"ticks": 1, "player_attack": 0, "enemy_attack": 0}, enemy_profile)
	var ok = int(result["player_poison_stacks"]) <= 1
	return {"name": "cleanse", "ok": ok, "detail": "player_poison=%d" % int(result["player_poison_stacks"])}

func _test_unhealable_rule() -> Dictionary:
	var profile = _default_profile()
	profile["unhealable"] = true
	var result = _simulate_battle_with_profiles(profile, {"ticks": 1, "player_attack": 0, "enemy_attack": 0, "player_heal": 5})
	var ok = int(result["player_hp"]) == 20
	return {"name": "unhealable", "ok": ok, "detail": "player_hp=%d" % int(result["player_hp"])}

func _test_chance_rule() -> Dictionary:
	var profile = _default_profile()
	profile["crit_bonus"] = 1.0
	var result = _simulate_battle_with_profiles(profile, {"ticks": 1, "player_attack": 2, "enemy_attack": 0, "player_hit": 1.0, "player_crit": 0.0})
	var ok = int(result["enemy_hp"]) <= 21
	return {"name": "chance", "ok": ok, "detail": "enemy_hp=%d" % int(result["enemy_hp"])}

func _test_m3_data_loaded() -> Dictionary:
	var ok = items_total > 0 and recipes.size() > 0 and roles_total > 0 and backpacks_total > 0
	var detail = "items=%d recipes=%d roles=%d backpacks=%d" % [items_total, recipes.size(), roles_total, backpacks_total]
	return {"name": "data_loaded", "ok": ok, "detail": detail}

func _test_enemy_availability() -> Dictionary:
	var ok = enemy_availability_loaded
	var detail = enemy_availability_summary if not enemy_availability_summary.is_empty() else "missing"
	return {"name": "enemy_availability", "ok": ok, "detail": detail}

func _test_item_variety() -> Dictionary:
	var unique = {}
	for item in items_pool_regular:
		var name = String(item.get("name", "")).strip_edges()
		if name.is_empty():
			continue
		unique[name] = true
		if unique.size() >= 2:
			break
	var ok = unique.size() >= 2
	return {"name": "item_variety", "ok": ok, "detail": "unique=%d" % unique.size()}

func _test_crafting() -> Dictionary:
	for recipe in recipes:
		var ingredients = recipe.get("ingredients", [])
		if ingredients.is_empty():
			continue
		_init_grid()
		placed_items.clear()
		placed_backpacks.clear()
		next_item_id = 1
		held_item = {}
		held_rotation = 0
		_place_test_backpack_full()
		var placement_ok = true
		for ingredient in ingredients:
			var name = String(ingredient)
			var item = items_by_name.get(name, null)
			if item == null:
				placement_ok = false
				break
			held_item = item
			held_rotation = 0
			var placement = _find_valid_placement(item["shape"])
			if placement.is_empty():
				placement_ok = false
				break
			held_rotation = placement["rotation"]
			if not _place_held_item(placement["origin"]):
				placement_ok = false
				break
		if not placement_ok:
			continue
		var before_count = placed_items.size()
		var crafted = _try_craft()
		var product = String(recipe.get("product", ""))
		var ok = crafted and not held_item.is_empty() and String(held_item.get("name", "")) == product
		ok = ok and placed_items.size() < before_count
		return {"name": "crafting", "ok": ok, "detail": "product=" + product}
	return {"name": "crafting", "ok": false, "detail": "no craftable recipe"}

func _place_test_item(item: Dictionary, origin: Vector2i) -> int:
	var shape = item.get("shape", _fallback_shape())
	var item_id = next_item_id
	next_item_id += 1
	for cell in shape["cells"]:
		var pos = origin + cell
		if pos.x < 0 or pos.y < 0 or pos.x >= GRID_WIDTH or pos.y >= GRID_HEIGHT:
			continue
		grid_cells[pos.y][pos.x] = item_id
	placed_items[item_id] = {
		"data": item,
		"origin": origin,
		"anchor": origin + shape.get("anchor", Vector2i(0, 0)),
		"rotation": 0,
		"shape": shape,
	}
	return item_id

func _place_test_backpack_full() -> void:
	var rows: Array = []
	for i in range(GRID_HEIGHT):
		rows.append("######")
	var shape = _parse_shape("/".join(rows))
	var item = {
		"name": "测试背包",
		"type": "背包",
		"shape": shape,
	}
	held_item = item
	held_rotation = 0
	_place_backpack(Vector2i(0, 0))
	held_item = {}
	held_rotation = 0

func _test_slot_parsing() -> Dictionary:
	var shape = _parse_shape("#D*T")
	var slot_cells: Array = shape.get("slot_cells", [])
	var types = {}
	for slot in slot_cells:
		types[String(slot.get("type", ""))] = true
	var ok = shape["cells"].size() == 1 and types.has(SLOT_STAR) and types.has(SLOT_DIAMOND) and types.has(SLOT_TRIANGLE)
	var detail = "slots=%d cells=%d" % [slot_cells.size(), shape["cells"].size()]
	return {"name": "slot_parsing", "ok": ok, "detail": detail}

func _test_slot_overlap() -> Dictionary:
	_init_grid()
	placed_items.clear()
	next_item_id = 1
	var provider = {
		"name": "slot_provider",
		"shape": _parse_shape("#*"),
	}
	var target = {
		"name": "slot_target",
		"shape": _parse_shape("#"),
		"extra_attrs": "伤害=2-2; 冷却=1s; 命中率=100%",
	}
	_place_test_item(provider, Vector2i(0, 0))
	var target_id = _place_test_item(target, Vector2i(1, 0))
	var slot_map = _build_slot_cell_map().get("slots", {})
	var links = _build_item_slot_links(slot_map)
	var entry = links.get(target_id, {})
	var counts = entry.get("counts", {})
	var ok = int(counts.get(SLOT_STAR, 0)) == 1
	return {"name": "slot_overlap", "ok": ok, "detail": "star=%d" % int(counts.get(SLOT_STAR, 0))}

func _test_bag_of_stones_repeatable() -> Dictionary:
	_init_grid()
	placed_items.clear()
	next_item_id = 1
	var bag = {
		"name": "一袋石头",
		"shape": _parse_shape("#*"),
	}
	var stone = {
		"name": "遗迹石：火焰",
		"shape": _parse_shape("#"),
		"effect": "每场战斗只能投掷一次。",
		"extra_attrs": "伤害=4-4; 冷却=1s; 命中率=100%",
	}
	_place_test_item(bag, Vector2i(0, 0))
	var stone_id = _place_test_item(stone, Vector2i(1, 0))
	var slot_map = _build_slot_cell_map().get("slots", {})
	var links = _build_item_slot_links(slot_map)
	var combat = _build_combat_items(_default_profile(), links)
	var by_id: Dictionary = combat.get("by_id", {})
	var before = bool(by_id.get(stone_id, {}).get("repeatable", false))
	_apply_bag_of_stones_repeatable(by_id, slot_map)
	var after = bool(by_id.get(stone_id, {}).get("repeatable", false))
	var one_shot = bool(by_id.get(stone_id, {}).get("one_shot", false))
	var ok = one_shot and not before and after
	return {"name": "bag_of_stones", "ok": ok, "detail": "one_shot=%s repeatable=%s" % [str(one_shot), str(after)]}

func _test_battle_core() -> Dictionary:
	_init_grid()
	placed_items.clear()
	next_item_id = 1
	var weapon = {
		"name": "test_blade",
		"shape": _parse_shape("#"),
		"extra_attrs": "伤害=5-5; 冷却=0.5s; 命中率=100%; 耐力消耗=0",
	}
	_place_test_item(weapon, Vector2i(0, 0))
	var saved_player = player_hp
	var saved_enemy = enemy_hp
	player_hp = 20
	enemy_hp = 20
	var result = _simulate_battle_full(_collect_rule_profile())
	player_hp = saved_player
	enemy_hp = saved_enemy
	var ok = int(result.get("enemy_hp", 20)) < 20
	return {"name": "battle_core", "ok": ok, "detail": "enemy_hp=%d" % int(result.get("enemy_hp", 20))}

func _test_shop_special_rounds() -> Dictionary:
	if items_pool_skill_round3.is_empty():
		return {"name": "shop_special_rounds", "ok": true, "detail": "skill pool empty"}
	var saved_round = round_index
	var saved_offers = shop_offers.duplicate()
	var saved_blocked = shop_blocked.duplicate()
	round_index = 3
	gold = 999
	shop_blocked.clear()
	_refresh_shop(false)
	var skill_names = {}
	for item in items_pool_skill_round3:
		var name = String(item.get("name", "")).strip_edges()
		if not name.is_empty():
			skill_names[name] = true
	var found = false
	for offer in shop_offers:
		var item = offer.get("item", {})
		var name = String(item.get("name", "")).strip_edges()
		if skill_names.has(name):
			found = true
			break
	round_index = saved_round
	shop_offers = saved_offers
	shop_blocked = saved_blocked
	return {"name": "shop_special_rounds", "ok": found, "detail": "round3_skill=%s" % str(found)}

func _test_shop_skip_blocking() -> Dictionary:
	var saved_round = round_index
	var saved_regular = items_pool_regular.duplicate()
	var saved_by_rarity = items_pool_by_rarity.duplicate(true)
	var saved_offers = shop_offers.duplicate()
	var saved_blocked = shop_blocked.duplicate()
	var saved_rarity_table = rarity_chance_by_round.duplicate(true)
	var saved_discount = shop_discount_counter
	var saved_backpack = shop_backpack_counter
	round_index = 1
	gold = 999
	shop_blocked.clear()
	shop_discount_counter = 0
	shop_backpack_counter = 0
	var item_a = {"name": "Test A", "rarity": "普通", "price_value": 1, "shape": _fallback_shape()}
	var item_b = {"name": "Test B", "rarity": "普通", "price_value": 1, "shape": _fallback_shape()}
	var item_c = {"name": "Test C", "rarity": "普通", "price_value": 1, "shape": _fallback_shape()}
	items_pool_regular = [item_a, item_b, item_c]
	items_pool_by_rarity = {"普通": [item_a, item_b, item_c]}
	rarity_chance_by_round = {"1": {"普通": 100}}
	_refresh_shop(false)
	var blocked_names = {}
	for offer in shop_offers:
		if String(offer.get("offer_type", "")) == "trade":
			continue
		var name = String(offer.get("item", {}).get("name", "")).strip_edges()
		if not name.is_empty():
			blocked_names[name] = true
	_refresh_shop(true)
	var blocked_hit = false
	for offer in shop_offers:
		if String(offer.get("offer_type", "")) == "trade":
			continue
		var name = String(offer.get("item", {}).get("name", "")).strip_edges()
		if blocked_names.has(name):
			blocked_hit = true
			break
	round_index = saved_round
	items_pool_regular = saved_regular
	items_pool_by_rarity = saved_by_rarity
	shop_offers = saved_offers
	shop_blocked = saved_blocked
	rarity_chance_by_round = saved_rarity_table
	shop_discount_counter = saved_discount
	shop_backpack_counter = saved_backpack
	return {"name": "shop_skip_blocking", "ok": not blocked_hit, "detail": "blocked_hit=%s" % str(blocked_hit)}

func _test_backpack_extension() -> Dictionary:
	_init_grid()
	placed_items.clear()
	placed_backpacks.clear()
	next_item_id = 1
	var backpack_item = {
		"name": "测试背包",
		"type": "背包",
		"shape": _parse_shape("##"),
	}
	held_item = backpack_item
	held_rotation = 0
	var backpack_ok = _place_backpack(Vector2i(4, 0))
	held_item = {}
	held_rotation = 0
	var normal_item = {
		"name": "测试物品",
		"type": "配饰",
		"shape": _parse_shape("#"),
	}
	var can_place = _can_place_normal(normal_item["shape"], Vector2i(4, 0))
	return {"name": "backpack_extension", "ok": backpack_ok and can_place, "detail": "place=%s usable=%s" % [str(backpack_ok), str(can_place)]}

func _test_warehouse_flow() -> Dictionary:
	warehouse_items.clear()
	held_item = {}
	var item = {"name": "测试物品", "price_value": 2, "shape": _parse_shape("#")}
	warehouse_items.append(item)
	_on_warehouse_item_pressed(0)
	if held_item.is_empty():
		return {"name": "warehouse_flow", "ok": false, "detail": "pickup failed"}
	_init_grid()
	placed_items.clear()
	placed_backpacks.clear()
	var placed = _place_normal_item(Vector2i(0, 0))
	return {"name": "warehouse_flow", "ok": placed and held_item.is_empty(), "detail": "placed=%s" % str(placed)}

func _test_trade_chance() -> Dictionary:
	var saved_bonus = trade_bonus_by_item.duplicate()
	trade_bonus_by_item = {"测试物品": 50}
	_init_grid()
	placed_items.clear()
	placed_backpacks.clear()
	var item = {"name": "测试物品", "shape": _parse_shape("#")}
	_place_test_item(item, Vector2i(0, 0))
	var chance = _calculate_trade_chance()
	trade_bonus_by_item = saved_bonus
	var ok = abs(chance - 0.5) < 0.01
	return {"name": "trade_chance", "ok": ok, "detail": "chance=%.2f" % chance}

func _test_treasure_chance() -> Dictionary:
	var round1 = _get_treasure_chance_for_round(1)
	var round4 = _get_treasure_chance_for_round(4)
	var ok = abs(float(round1.get("badge", 0.0)) - 0.20) < 0.01
	ok = ok and abs(float(round1.get("other", 0.0)) - 0.0) < 0.01
	ok = ok and abs(float(round4.get("badge", 0.0)) - 0.07) < 0.01
	ok = ok and abs(float(round4.get("other", 0.0)) - 0.07) < 0.01
	return {"name": "treasure_chance", "ok": ok, "detail": "r1=%.2f/%.2f r4=%.2f/%.2f" % [
		float(round1.get("badge", 0.0)),
		float(round1.get("other", 0.0)),
		float(round4.get("badge", 0.0)),
		float(round4.get("other", 0.0)),
	]}

func _default_profile() -> Dictionary:
	return {
		"inflict_poison": 0,
		"inflict_fatigue": 0,
		"poison_stacks": 0,
		"fatigue_stacks": 0,
		"invincible_ticks": 0,
		"reflect_percent": 0.0,
		"damage_taken_multiplier": 1.0,
		"resist_chance": 0.0,
		"cleanse_stacks": 0,
		"crit_bonus": 0.0,
		"unhealable": false,
		"start_shield": 0,
		"cooldown_speed_bonus": 0.0,
		"slot_speed_bonus": {
			SLOT_STAR: 0.0,
			SLOT_DIAMOND: 0.0,
			SLOT_TRIANGLE: 0.0,
		},
	}

func _iter_all_items() -> Array:
	var entries: Array = []
	for entry in placed_items.values():
		entries.append(entry)
	for entry in placed_backpacks.values():
		entries.append(entry)
	return entries

func _collect_rule_profile() -> Dictionary:
	var profile = _default_profile()
	for entry in _iter_all_items():
		var data = entry.get("data", {})
		var effect = String(data.get("effect", ""))
		_apply_effect_text(profile, effect)
	return profile

func _apply_effect_text(profile: Dictionary, effect: String) -> void:
	if effect.is_empty():
		return
	var value = _extract_number(effect)
	var has_percent = effect.find("%") >= 0
	var speed_bonus = _extract_percent_value(effect)
	if effect.find("护盾") >= 0 and effect.find("战斗开始") >= 0:
		if value > 0:
			profile["start_shield"] += value
	if effect.find(KW_POISON) >= 0 and rules_enabled.get("poison", false):
		profile["inflict_poison"] += max(1, value)
	if effect.find(KW_FATIGUE) >= 0 and rules_enabled.get("fatigue", false):
		profile["inflict_fatigue"] += max(1, value)
	if effect.find(KW_INVINCIBLE) >= 0 and rules_enabled.get("invincibility", false):
		profile["invincible_ticks"] += max(1, value)
	if effect.find(KW_REFLECT) >= 0 and rules_enabled.get("reflect", false):
		var reflect_value = 0.25
		if value > 0:
			reflect_value = (float(value) / 100.0) if has_percent else float(value)
		profile["reflect_percent"] = max(profile["reflect_percent"], reflect_value)
	if effect.find(KW_RESIST) >= 0 and rules_enabled.get("resistance", false):
		var resist_value = 0.1
		if value > 0:
			resist_value = (float(value) / 100.0) if has_percent else float(value) * 0.1
		profile["resist_chance"] = clamp(profile["resist_chance"] + resist_value, 0.0, 1.0)
	if effect.find(KW_CLEANSE) >= 0 and rules_enabled.get("cleanse", false):
		profile["cleanse_stacks"] += max(1, value)
	if effect.find(KW_UNHEALABLE) >= 0 and rules_enabled.get("unhealable", false):
		profile["unhealable"] = true
	if effect.find(KW_CHANCE) >= 0 and rules_enabled.get("chance", false):
		profile["crit_bonus"] += max(1, value) * 0.05
	if effect.find("触发快") >= 0 and speed_bonus > 0.0:
		_apply_speed_bonus(profile, effect, speed_bonus, true)
	if effect.find("触发慢") >= 0 and speed_bonus > 0.0:
		_apply_speed_bonus(profile, effect, speed_bonus, false)
	if rules_enabled.get("damage_taken", false) and effect.find(KW_DAMAGE_TAKEN) >= 0:
		if effect.find(KW_DAMAGE_REDUCE) >= 0:
			profile["damage_taken_multiplier"] *= 0.9
		elif effect.find(KW_DAMAGE_EXTRA) >= 0:
			profile["damage_taken_multiplier"] *= 1.1

func _apply_speed_bonus(profile: Dictionary, effect: String, bonus: float, faster: bool) -> void:
	var delta = bonus if faster else -bonus
	if effect.find("星星") >= 0:
		profile["slot_speed_bonus"][SLOT_STAR] = float(profile["slot_speed_bonus"][SLOT_STAR]) + delta
	elif effect.find("钻石") >= 0 or effect.find("菱形") >= 0:
		profile["slot_speed_bonus"][SLOT_DIAMOND] = float(profile["slot_speed_bonus"][SLOT_DIAMOND]) + delta
	elif effect.find("三角") >= 0:
		profile["slot_speed_bonus"][SLOT_TRIANGLE] = float(profile["slot_speed_bonus"][SLOT_TRIANGLE]) + delta
	else:
		profile["cooldown_speed_bonus"] = float(profile["cooldown_speed_bonus"]) + delta

func _extract_number(text: String) -> int:
	var digits = ""
	for ch in text:
		if ch.is_valid_int():
			digits += ch
	return int(digits) if digits.length() > 0 else 0

func _extract_float(text: String) -> float:
	var digits = ""
	var seen_dot = false
	for ch in text:
		if ch.is_valid_int():
			digits += ch
		elif ch == "." and not seen_dot:
			digits += "."
			seen_dot = true
		elif digits.length() > 0:
			break
	return float(digits) if digits.length() > 0 else 0.0

func _extract_percent_value(text: String) -> float:
	if text.find("%") == -1:
		return 0.0
	var value = _extract_float(text)
	if value <= 0.0:
		return 0.0
	return value / 100.0

func _extract_all_floats(text: String) -> Array:
	var results: Array = []
	var buffer = ""
	var seen_dot = false
	for ch in text:
		if ch.is_valid_int():
			buffer += ch
		elif ch == "." and not seen_dot:
			buffer += "."
			seen_dot = true
		else:
			if buffer.length() > 0:
				results.append(float(buffer))
				buffer = ""
				seen_dot = false
	if buffer.length() > 0:
		results.append(float(buffer))
	return results

func _simulate_battle_with_profiles(player_profile: Dictionary, config: Dictionary = {}, enemy_profile_override: Dictionary = {}) -> Dictionary:
	var player = player_profile.duplicate()
	var enemy = _default_profile()
	for key in enemy_profile_override.keys():
		enemy[key] = enemy_profile_override[key]
	var player_hp_local = int(config.get("player_hp", player_hp))
	var enemy_hp_local = int(config.get("enemy_hp", enemy_hp))
	var ticks = int(config.get("ticks", 10))
	var player_attack = int(config.get("player_attack", max(1, placed_items.size())))
	var enemy_attack = int(config.get("enemy_attack", max(1, 2 + int(round_index / 2))))
	var player_hit = float(config.get("player_hit", 0.85))
	var enemy_hit = float(config.get("enemy_hit", 0.8))
	var player_crit = float(config.get("player_crit", 0.1))
	var enemy_crit = float(config.get("enemy_crit", 0.05))
	var player_heal = int(config.get("player_heal", 0))

	if rules_enabled.get("poison", false):
		enemy["poison_stacks"] += _apply_resistance(player["inflict_poison"], enemy["resist_chance"])
		player["poison_stacks"] += _apply_resistance(enemy["inflict_poison"], player["resist_chance"])
	if rules_enabled.get("fatigue", false):
		enemy["fatigue_stacks"] += _apply_resistance(player["inflict_fatigue"], enemy["resist_chance"])
		player["fatigue_stacks"] += _apply_resistance(enemy["inflict_fatigue"], player["resist_chance"])
	if rules_enabled.get("fatigue", false):
		player_hit = max(0.0, player_hit - 0.05 * float(player["fatigue_stacks"]))
		enemy_hit = max(0.0, enemy_hit - 0.05 * float(enemy["fatigue_stacks"]))
	if rules_enabled.get("chance", false):
		player_crit = clamp(player_crit + float(player["crit_bonus"]), 0.0, 1.0)
		enemy_crit = clamp(enemy_crit + float(enemy["crit_bonus"]), 0.0, 1.0)

	if player_heal > 0:
		if rules_enabled.get("unhealable", false) and bool(player["unhealable"]):
			player_hp_local -= player_heal
		else:
			player_hp_local += player_heal

	for i in range(ticks):
		if enemy_hp_local <= 0 or player_hp_local <= 0:
			break
		if rules_enabled.get("cleanse", false):
			var cleanse_player = int(player["cleanse_stacks"])
			player["poison_stacks"] = max(0, int(player["poison_stacks"]) - cleanse_player)
			player["fatigue_stacks"] = max(0, int(player["fatigue_stacks"]) - cleanse_player)
			var cleanse_enemy = int(enemy["cleanse_stacks"])
			enemy["poison_stacks"] = max(0, int(enemy["poison_stacks"]) - cleanse_enemy)
			enemy["fatigue_stacks"] = max(0, int(enemy["fatigue_stacks"]) - cleanse_enemy)
		if rules_enabled.get("poison", false):
			if int(enemy["poison_stacks"]) > 0:
				enemy_hp_local -= int(enemy["poison_stacks"])
			if int(player["poison_stacks"]) > 0:
				player_hp_local -= int(player["poison_stacks"])
		if enemy_hp_local <= 0 or player_hp_local <= 0:
			break
		if player_attack > 0 and _roll(player_hit):
			var dmg = player_attack
			if _roll(player_crit):
				dmg *= 2
			if rules_enabled.get("damage_taken", false):
				dmg = int(round(dmg * float(enemy["damage_taken_multiplier"])))
			enemy_hp_local -= dmg
		if enemy_hp_local <= 0:
			break
		if enemy_attack > 0 and _roll(enemy_hit):
			var dmg_e = enemy_attack
			if _roll(enemy_crit):
				dmg_e *= 2
			if rules_enabled.get("damage_taken", false):
				dmg_e = int(round(dmg_e * float(player["damage_taken_multiplier"])))
			if rules_enabled.get("invincibility", false) and int(player["invincible_ticks"]) > 0:
				player["invincible_ticks"] = int(player["invincible_ticks"]) - 1
			else:
				player_hp_local -= dmg_e
				if rules_enabled.get("reflect", false) and float(player["reflect_percent"]) > 0.0:
					enemy_hp_local -= int(round(float(dmg_e) * float(player["reflect_percent"])))

	return {
		"player_hp": player_hp_local,
		"enemy_hp": enemy_hp_local,
		"player_hit_final": player_hit,
		"enemy_hit_final": enemy_hit,
		"player_poison_stacks": player["poison_stacks"],
		"enemy_poison_stacks": enemy["poison_stacks"],
	}

func _apply_resistance(stacks: int, resist_chance: float) -> int:
	var applied = 0
	for i in range(stacks):
		if not _roll(resist_chance):
			applied += 1
	return applied

func _should_run_tests() -> bool:
	return OS.get_environment(ENV_M1_TESTS) == "1"

func _run_m1_tests() -> void:
	var results: Array = []
	results.append(_test_round_setup())
	results.append(_test_refresh_costs())
	results.append(_test_buy_place_sell())
	results.append(_test_three_rounds())
	for result in results:
		var status = "PASS" if result["ok"] else "FAIL"
		print("[M1] ", result["name"], ": ", status, " - ", result["detail"])
	get_tree().quit()

func _test_round_setup() -> Dictionary:
	var ok = gold > 0 and player_hp > 0 and enemy_hp > 0
	return {"name": "round_setup", "ok": ok, "detail": "gold=%d hp=%d" % [gold, player_hp]}

func _pick_shop_offer_that_fits_base() -> Dictionary:
	for offer in shop_offers:
		var item = offer.get("item", {})
		var shape = item.get("shape", {})
		if _shape_fits_base(shape):
			return offer
	for item in items_pool_regular:
		var shape = item.get("shape", {})
		if _shape_fits_base(shape):
			return {"item": item, "price": int(item.get("price_value", 1)), "discounted": false}
	return {}

func _shape_fits_base(shape: Dictionary) -> bool:
	for cell in shape.get("cells", []):
		if int(cell.x) >= BASE_USABLE_WIDTH or int(cell.y) >= BASE_USABLE_HEIGHT:
			return false
	return true

func _test_refresh_costs() -> Dictionary:
	var start_gold = 50
	gold = start_gold
	refresh_count = 0
	_refresh_shop(true)
	var cost1 = start_gold - gold
	for i in range(REFRESH_CHEAP_LIMIT - 1):
		_refresh_shop(true)
	var cost2 = _get_refresh_cost()
	var ok = cost1 == REFRESH_CHEAP_COST and cost2 == REFRESH_EXPENSIVE_COST
	return {"name": "refresh_costs", "ok": ok, "detail": "first=%d next=%d" % [cost1, cost2]}

func _test_buy_place_sell() -> Dictionary:
	_init_grid()
	placed_items.clear()
	placed_backpacks.clear()
	warehouse_items.clear()
	next_item_id = 1
	_refresh_shop()
	if shop_offers.is_empty():
		return {"name": "buy_place_sell", "ok": false, "detail": "shop empty"}
	gold = 50
	var offer = _pick_shop_offer_that_fits_base()
	if offer.is_empty():
		return {"name": "buy_place_sell", "ok": false, "detail": "no fitting offer"}
	_on_shop_item_pressed(offer)
	if warehouse_items.is_empty():
		return {"name": "buy_place_sell", "ok": false, "detail": "buy failed"}
	_on_warehouse_item_pressed(0)
	if held_item.is_empty():
		return {"name": "buy_place_sell", "ok": false, "detail": "pickup warehouse failed"}
	var placement = _find_valid_placement(held_item["shape"])
	if placement.is_empty():
		return {"name": "buy_place_sell", "ok": false, "detail": "no placement"}
	held_rotation = placement["rotation"]
	var placed = _place_held_item(placement["origin"])
	if not placed:
		return {"name": "buy_place_sell", "ok": false, "detail": "place failed"}
	var item_id = next_item_id - 1
	_pick_up_item(item_id)
	if warehouse_items.is_empty():
		return {"name": "buy_place_sell", "ok": false, "detail": "pickup failed"}
	_on_warehouse_item_pressed(warehouse_items.size() - 1)
	if held_item.is_empty():
		return {"name": "buy_place_sell", "ok": false, "detail": "warehouse pull failed"}
	_on_sell_pressed()
	var ok = held_item.is_empty() and gold > 0
	return {"name": "buy_place_sell", "ok": ok, "detail": "gold=%d" % gold}

func _find_valid_placement(shape: Dictionary) -> Dictionary:
	var is_backpack = false
	if held_item.has("type"):
		is_backpack = _is_backpack_item(held_item)
	for rotation in range(4):
		var rotated = _rotate_shape(shape, rotation)
		var anchor = rotated.get("anchor", Vector2i(0, 0))
		for y in range(GRID_HEIGHT):
			for x in range(GRID_WIDTH):
				var origin = Vector2i(x, y) - anchor
				var can_place = _can_place_backpack(rotated, origin) if is_backpack else _can_place_normal(rotated, origin)
				if can_place:
					return {"origin": origin, "rotation": rotation}
	return {}

func _test_three_rounds() -> Dictionary:
	round_index = 1
	_start_round()
	for i in range(3):
		_simulate_battle()
		_on_next_round_pressed()
	var ok = round_index == 4
	return {"name": "three_rounds", "ok": ok, "detail": "round=%d" % round_index}

func _get_refresh_cost() -> int:
	if refresh_count < REFRESH_CHEAP_LIMIT:
		return REFRESH_CHEAP_COST
	return REFRESH_EXPENSIVE_COST

func _mark_shop_skipped(offers: Array) -> void:
	if offers.is_empty():
		return
	var skip_rounds = 2 if round_index <= 3 else 3
	for offer in offers:
		if String(offer.get("offer_type", "")) == "trade":
			continue
		var item = offer.get("item", {})
		var name = String(item.get("name", "")).strip_edges()
		if name.is_empty():
			continue
		_block_item(name, skip_rounds)

func _block_item(name: String, rounds: int) -> void:
	if name.is_empty():
		return
	var current = int(shop_blocked.get(name, 0))
	shop_blocked[name] = max(current, rounds)

func _tick_shop_blocked() -> void:
	if shop_blocked.is_empty():
		return
	var to_remove: Array = []
	for name in shop_blocked.keys():
		var remaining = int(shop_blocked.get(name, 0)) - 1
		if remaining <= 0:
			to_remove.append(name)
		else:
			shop_blocked[name] = remaining
	for name in to_remove:
		shop_blocked.erase(name)

func _build_special_shop_slots() -> Array:
	var slots: Array = []
	if round_index == 3 and not items_pool_skill_round3.is_empty():
		slots.append("skill_round3")
	if round_index == 10 and not items_pool_skill_round10.is_empty():
		slots.append("skill_round10")
	if round_index == 8 and not items_pool_subjob_round8.is_empty():
		slots.append("subjob_round8")
	if not pending_treasure_tag.is_empty():
		slots.append(pending_treasure_tag)
	var subjob_jobs = _collect_active_subjob_jobs()
	for job_name in subjob_jobs:
		slots.append("job:" + job_name)
	return slots

func _pick_special_offer(tag: String, used_names: Dictionary) -> Dictionary:
	var pool: Array = []
	if tag == "skill_round3":
		pool = items_pool_skill_round3
	elif tag == "skill_round10":
		pool = items_pool_skill_round10
	elif tag == "subjob_round8":
		pool = items_pool_subjob_round8
	elif tag == "treasure_badge":
		pool = items_pool_badge
	elif tag == "treasure_other":
		pool = items_pool_treasure_other
	elif tag.begins_with("job:"):
		var job_name = tag.replace("job:", "")
		pool = items_pool_by_job.get(job_name, [])
	if pool.is_empty():
		return {}
	return _build_offer_from_pool(pool, used_names, false)

func _pick_regular_offer(used_names: Dictionary) -> Dictionary:
	if items_pool_regular.is_empty():
		return {}
	if shop_backpack_counter >= 9 and not items_pool_backpacks.is_empty():
		var offer = _build_offer_from_pool(items_pool_backpacks, used_names, false)
		if not offer.is_empty():
			shop_backpack_counter = 0
			return offer
	var rarity = _roll_rarity_for_round(round_index)
	var pool = items_pool_by_rarity.get(rarity, [])
	var offer = _build_offer_from_pool(pool, used_names, false)
	if offer.is_empty():
		offer = _build_offer_from_pool(items_pool_regular, used_names, false)
	return offer

func _build_offer_from_pool(pool: Array, used_names: Dictionary, allow_blocked: bool) -> Dictionary:
	if pool.is_empty():
		return {}
	var candidate = _pick_from_pool(pool, used_names, allow_blocked)
	if candidate.is_empty():
		return {}
	var price_value = int(candidate.get("price_value", 1))
	var discount = _roll_discount()
	var final_price = max(1, int(round(float(price_value) * (0.5 if discount else 1.0))))
	if discount:
		shop_discount_counter = 0
	else:
		shop_discount_counter += 1
	var item_type = String(candidate.get("type", "")).strip_edges()
	if item_type.find("背包") >= 0:
		shop_backpack_counter = 0
	else:
		shop_backpack_counter += 1
	return {"item": candidate, "price": final_price, "discounted": discount}

func _pick_from_pool(pool: Array, used_names: Dictionary, allow_blocked: bool) -> Dictionary:
	var candidates: Array = []
	for item in pool:
		var name = String(item.get("name", "")).strip_edges()
		if name.is_empty():
			continue
		if used_names.has(name):
			continue
		if not allow_blocked and shop_blocked.has(name):
			continue
		candidates.append(item)
	if candidates.is_empty():
		for item in pool:
			var name = String(item.get("name", "")).strip_edges()
			if name.is_empty():
				continue
			if used_names.has(name):
				continue
			if not allow_blocked and shop_blocked.has(name):
				continue
			candidates.append(item)
	if candidates.is_empty():
		return {}
	return candidates[rng.randi_range(0, candidates.size() - 1)]

func _roll_rarity_for_round(round_value: int) -> String:
	if rarity_chance_by_round.is_empty():
		return ""
	var label = "12-18" if round_value >= 12 else str(round_value)
	var table = rarity_chance_by_round.get(label, {})
	if table.is_empty():
		table = rarity_chance_by_round.get("12-18", {})
	if table.is_empty():
		return ""
	var total = 0.0
	for chance in table.values():
		total += float(chance)
	if total <= 0.0:
		return ""
	var roll = rng.randf_range(0.0, total)
	var acc = 0.0
	for rarity in table.keys():
		acc += float(table[rarity])
		if roll <= acc:
			return String(rarity)
	return String(table.keys()[table.keys().size() - 1])

func _roll_discount() -> bool:
	if shop_discount_counter >= 15:
		return true
	return rng.randf() < 0.1

func _roll_treasure_tag() -> String:
	if items_pool_treasure.is_empty():
		return ""
	var chances = _get_treasure_chance_for_round(round_index)
	var badge_chance = float(chances.get("badge", 0.0))
	var other_chance = float(chances.get("other", 0.0))
	if badge_chance > 0.0 and not items_pool_badge.is_empty():
		if rng.randf() < badge_chance:
			return "treasure_badge"
	if other_chance > 0.0 and not items_pool_treasure_other.is_empty():
		if rng.randf() < other_chance:
			return "treasure_other"
	return ""

func _get_treasure_chance_for_round(round_value: int) -> Dictionary:
	var badge = 0.0
	var other = 0.0
	if round_value <= 3:
		badge = 0.20
	elif round_value >= 4:
		badge = 0.07
		other = 0.07
	return {"badge": badge, "other": other}

func _collect_active_subjob_jobs() -> Array:
	var jobs = {}
	for entry in _iter_all_items():
		_register_subjob_from_item(jobs, entry.get("data", {}))
	for item in warehouse_items:
		_register_subjob_from_item(jobs, item)
	var names: Array = jobs.keys()
	names.sort()
	return names

func _register_subjob_from_item(jobs: Dictionary, item: Dictionary) -> void:
	var in_shop_value = String(item.get("in_shop", "")).strip_edges()
	if in_shop_value.find("子职业物品") == -1:
		return
	var job_name = String(item.get("job", "")).strip_edges()
	if job_name.is_empty() or job_name == "通用":
		return
	jobs[job_name] = true

func _maybe_add_trade_offer(used_names: Dictionary) -> Dictionary:
	if trade_bonus_by_item.is_empty():
		return {}
	var chance = _calculate_trade_chance()
	if chance <= 0.0:
		return {}
	if not _roll(chance):
		return {}
	var source = _pick_trade_source_item()
	if source.is_empty():
		return {}
	var source_id = int(source.get("id", -1))
	var source_item = source.get("data", {})
	var source_name = String(source_item.get("name", "")).strip_edges()
	var target = _pick_trade_target(used_names, source_name)
	if target.is_empty():
		return {}
	var extra_cost = rng.randi_range(1, 2)
	return {
		"offer_type": "trade",
		"source_id": source_id,
		"source_name": source_name,
		"source_price": int(source_item.get("price_value", 1)),
		"target_item": target,
		"extra_cost": extra_cost,
	}

func _calculate_trade_chance() -> float:
	var total = 0.0
	for entry in _iter_all_items():
		var data = entry.get("data", {})
		var name = String(data.get("name", "")).strip_edges()
		if trade_bonus_by_item.has(name):
			total += float(trade_bonus_by_item[name]) / 100.0
	return clamp(total, 0.0, 1.0)

func _pick_trade_source_item() -> Dictionary:
	if placed_items.is_empty():
		return {}
	var ids = placed_items.keys()
	var idx = rng.randi_range(0, ids.size() - 1)
	var item_id = int(ids[idx])
	var entry = placed_items.get(item_id, {})
	if entry.is_empty():
		return {}
	return {"id": item_id, "data": entry.get("data", {})}

func _pick_trade_target(used_names: Dictionary, source_name: String) -> Dictionary:
	if items_pool_regular.is_empty():
		return {}
	var candidate = _pick_from_pool(items_pool_regular, used_names, false)
	if candidate.is_empty():
		return {}
	if String(candidate.get("name", "")).strip_edges() == source_name:
		candidate = _pick_from_pool(items_pool_regular, used_names, true)
	return candidate

func _on_refresh_pressed() -> void:
	_refresh_shop(true)
	_update_ui()

func _on_sell_pressed() -> void:
	if held_item.is_empty():
		return
	var price = int(held_item.get("price_value", 1))
	var sell_value = max(1, int(round(price * 0.5)))
	gold += sell_value
	held_item = {}
	held_rotation = 0
	_update_ui()

func _on_craft_pressed() -> void:
	if not held_item.is_empty():
		battle_label.text = "Craft: holding item"
		return
	var crafted = _try_craft()
	if crafted:
		var name = String(held_item.get("name", ""))
		battle_label.text = "Craft: " + (name if not name.is_empty() else "success")
	else:
		battle_label.text = "Craft: no match"
	_update_ui()

func _try_craft() -> bool:
	if recipes.is_empty():
		return false
	var counts = {}
	var name_to_ids = {}
	for item_id in placed_items.keys():
		var entry = placed_items.get(item_id, {})
		var data = entry.get("data", {})
		var name = String(data.get("name", "")).strip_edges()
		if name.is_empty():
			continue
		counts[name] = int(counts.get(name, 0)) + 1
		if not name_to_ids.has(name):
			name_to_ids[name] = []
		name_to_ids[name].append(item_id)
	for recipe in recipes:
		var ingredients = recipe.get("ingredients", [])
		if ingredients.is_empty():
			continue
		if _recipe_matches(counts, ingredients):
			_consume_ingredients(name_to_ids, ingredients)
			_create_held_item(String(recipe.get("product", "")))
			return true
	return false

func _recipe_matches(counts: Dictionary, ingredients: Array) -> bool:
	var temp = counts.duplicate()
	for ingredient in ingredients:
		var name = String(ingredient)
		var have = int(temp.get(name, 0))
		if have <= 0:
			return false
		temp[name] = have - 1
	return true

func _consume_ingredients(name_to_ids: Dictionary, ingredients: Array) -> void:
	for ingredient in ingredients:
		var name = String(ingredient)
		var ids = name_to_ids.get(name, [])
		if ids.is_empty():
			continue
		var item_id = ids.pop_back()
		_remove_item(int(item_id))

func _remove_item(item_id: int) -> void:
	for y in range(GRID_HEIGHT):
		for x in range(GRID_WIDTH):
			if grid_cells[y][x] == item_id:
				grid_cells[y][x] = -1
	placed_items.erase(item_id)

func _create_held_item(name: String) -> void:
	var item = items_by_name.get(name, null)
	if item == null:
		item = {
			"name": name,
			"shape": _fallback_shape(),
			"price_value": 1,
		}
	else:
		item = item.duplicate(true)
	held_item = item
	held_rotation = 0

func _fallback_shape() -> Dictionary:
	return {
		"width": 1,
		"height": 1,
		"cells": [Vector2i(0, 0)],
		"slot_cells": [],
		"slot_types": [],
		"effect_cells": [],
	}

func _load_csv(path: String) -> Array:
	var rows: Array = []
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("Missing CSV: " + path)
		return rows
	while not file.eof_reached():
		var line = file.get_line()
		if line.is_empty():
			continue
		rows.append(_parse_csv_line(line))
	file.close()
	return rows

func _parse_csv_line(line: String) -> PackedStringArray:
	var result: PackedStringArray = []
	var current = ""
	var in_quotes = false
	var i = 0
	while i < line.length():
		var ch = line[i]
		if ch == "\"":
			if in_quotes and i + 1 < line.length() and line[i + 1] == "\"":
				current += "\""
				i += 1
			else:
				in_quotes = not in_quotes
		elif ch == "," and not in_quotes:
			result.append(current)
			current = ""
		else:
			current += ch
		i += 1
	result.append(current)
	return result

func _parse_ingredients(text: String) -> Array:
	var result: Array = []
	var parts = text.split("+")
	for part in parts:
		var name = String(part).strip_edges()
		if not name.is_empty():
			result.append(name)
	return result

func _parse_price(price_str: String) -> int:
	var digits = ""
	for ch in price_str:
		if ch.is_valid_int():
			digits += ch
	return int(digits) if digits.length() > 0 else 1

func _parse_shape(grid_str: String) -> Dictionary:
	var cleaned = grid_str.strip_edges()
	if cleaned.is_empty() or cleaned == "#":
		cleaned = "#"
	var rows = cleaned.split("/")
	var width = 0
	for row in rows:
		width = max(width, row.length())
	var solid_cells: Array = []
	var star_cells: Array = []
	var slot_cells: Array = []
	var slot_types = {}
	for y in range(rows.size()):
		var row = rows[y]
		for x in range(row.length()):
			var ch = row[x]
			if ch == "#":
				solid_cells.append(Vector2i(x, y))
			elif ch == "*":
				star_cells.append(Vector2i(x, y))
				slot_cells.append({"pos": Vector2i(x, y), "type": SLOT_STAR})
				slot_types[SLOT_STAR] = true
			elif ch == "D":
				slot_cells.append({"pos": Vector2i(x, y), "type": SLOT_DIAMOND})
				slot_types[SLOT_DIAMOND] = true
			elif ch == "T":
				slot_cells.append({"pos": Vector2i(x, y), "type": SLOT_TRIANGLE})
				slot_types[SLOT_TRIANGLE] = true
			elif ch != ".":
				solid_cells.append(Vector2i(x, y))
	return {
		"width": width,
		"height": rows.size(),
		"cells": solid_cells,
		"slot_cells": slot_cells,
		"slot_types": slot_types.keys(),
		"effect_cells": star_cells,
		"anchor": _compute_anchor(solid_cells),
	}

func _rotate_shape(shape: Dictionary, rotation: int) -> Dictionary:
	var out_cells: Array = shape["cells"]
	var out_effect: Array = shape.get("effect_cells", [])
	var out_slots: Array = shape.get("slot_cells", [])
	var out_slot_types: Array = shape.get("slot_types", [])
	var out_w = int(shape["width"])
	var out_h = int(shape["height"])
	var steps = int(rotation) % 4
	for i in range(steps):
		var new_cells: Array = []
		for cell in out_cells:
			new_cells.append(Vector2i(out_h - 1 - cell.y, cell.x))
		out_cells = new_cells
		var new_effect: Array = []
		for cell in out_effect:
			new_effect.append(Vector2i(out_h - 1 - cell.y, cell.x))
		out_effect = new_effect
		var new_slots: Array = []
		for slot in out_slots:
			var pos = slot.get("pos", Vector2i(0, 0))
			new_slots.append({
				"pos": Vector2i(out_h - 1 - pos.y, pos.x),
				"type": slot.get("type", SLOT_STAR),
			})
		out_slots = new_slots
		var tmp = out_w
		out_w = out_h
		out_h = tmp
	return {
		"width": out_w,
		"height": out_h,
		"cells": out_cells,
		"effect_cells": out_effect,
		"slot_cells": out_slots,
		"slot_types": out_slot_types,
		"anchor": _compute_anchor(out_cells),
	}

func _compute_anchor(cells: Array) -> Vector2i:
	if cells.is_empty():
		return Vector2i(0, 0)
	var min_x = int(cells[0].x)
	var min_y = int(cells[0].y)
	for cell in cells:
		min_x = min(min_x, int(cell.x))
		min_y = min(min_y, int(cell.y))
	return Vector2i(min_x, min_y)
