extends Node

const Calendar := preload("res://scripts/core/calendar.gd")
const EconomyProcessor := preload("res://scripts/core/economy_processor.gd")
const Participant := preload("res://scripts/participants/participant.gd")

const PROPERTY_TYPES_CSV := "res://data/balance/property_types.csv"
const STOCKS_CSV := "res://data/balance/stocks.csv"
const RENT_RULES_CSV := "res://data/balance/rent_rules.csv"
const UPT_CSV := "res://data/balance/upt.csv"

var game_name: String = "IP — Império Patrimonial"
var current_day: int = 1
var current_month: int = 1
var current_year: int = 1

var player: Dictionary = {}
var npcs: Array[Dictionary] = []

var _player_cash_fallback: float = 250000.0
var _player_net_worth_fallback: float = 250000.0
var _player_monthly_income_fallback: float = 0.0

var player_cash: float:
	get:
		return float(player.get("cash", _player_cash_fallback))
	set(value):
		_player_cash_fallback = value
		if not player.is_empty():
			player["cash"] = value
			player = Participant.refresh_financials(player)

var player_net_worth: float:
	get:
		return float(player.get("net_worth", _player_net_worth_fallback))
	set(value):
		_player_net_worth_fallback = value
		if not player.is_empty():
			player["manual_net_worth_adjustment"] = value - float(player.get("cash", 0.0)) - Participant.calculate_asset_value(player) + Participant.calculate_debt_value(player)
			player["net_worth"] = value

var player_monthly_income: float:
	get:
		return float(player.get("monthly_income", _player_monthly_income_fallback))
	set(value):
		_player_monthly_income_fallback = value
		if not player.is_empty():
			player["manual_monthly_revenue"] = (
				value
				+ Participant.calculate_monthly_costs(player)
				- Participant.calculate_gross_monthly_revenue(player)
				+ float(player.get("manual_monthly_revenue", 0.0))
			)
			player["gross_monthly_revenue"] = Participant.calculate_gross_monthly_revenue(player)
			player["monthly_income"] = value
			player = Participant.refresh_level(player)

var building_types: Dictionary = {}
var stock_types: Dictionary = {}
var rent_rules: Dictionary = {}
var upt_lot_types: Dictionary = {}

func _ready() -> void:
	_initialize_participants()
	load_balance_data()
	EventBus.emit("game_started", get_state_snapshot())

func _initialize_participants() -> void:
	if player.is_empty():
		player = Participant.create_player(_player_cash_fallback, _player_monthly_income_fallback, _player_net_worth_fallback)
		player = Participant.refresh_financials(player)
	if npcs.is_empty():
		npcs = _create_initial_npcs()

func _create_initial_npcs() -> Array[Dictionary]:
	return [
		Participant.create_npc("npc_001", "Antônio Valença", 500000.0, "empresarial"),
		Participant.create_npc("npc_002", "Beatriz Monteiro", 350000.0, "imobiliario_patrimonialista"),
		Participant.create_npc("npc_003", "Carlos Dantas", 300000.0, "investidor"),
		Participant.create_npc("npc_004", "Dra. Helena Fontes", 280000.0, "institucional"),
		Participant.create_npc("npc_005", "Marina Albuquerque", 240000.0, "filantropo"),
		Participant.create_npc("npc_006", "Roberto Leiloeiro", 260000.0, "agressivo_leiloes"),
		Participant.create_npc("npc_007", "Sérgio Prudente", 220000.0, "conservador"),
		Participant.create_npc("npc_008", "Vitor Saldanha", 230000.0, "especulador"),
		Participant.create_npc("npc_009", "Lúcia Andrade", 320000.0, "gestor_organizado"),
		Participant.create_npc("npc_010", "Mauro Risco", 180000.0, "problematico_legal"),
		Participant.create_npc("npc_011", "Clara do Mar", 300000.0, "turistico_hoteleiro"),
		Participant.create_npc("npc_012", "Eduardo Infra", 450000.0, "concessionario_infraestrutura")
	]

func load_balance_data() -> void:
	rent_rules = _load_csv_dictionary(RENT_RULES_CSV, "id")
	upt_lot_types = _load_csv_dictionary(UPT_CSV, "id")
	building_types = _load_property_types(PROPERTY_TYPES_CSV)
	stock_types = _load_csv_dictionary(STOCKS_CSV, "ticker")

	if building_types.is_empty():
		push_error("Nenhum imóvel carregado de %s" % PROPERTY_TYPES_CSV)

	if stock_types.is_empty():
		push_error("Nenhuma ação carregada de %s" % STOCKS_CSV)

	if upt_lot_types.is_empty():
		push_error("Nenhuma regra de UPT carregada de %s" % UPT_CSV)

func _load_csv_rows(path: String) -> Array[Dictionary]:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Falha ao abrir CSV: %s" % path)
		return []

	var headers := PackedStringArray(file.get_csv_line())
	var rows: Array[Dictionary] = []

	while not file.eof_reached():
		var values := PackedStringArray(file.get_csv_line())
		if values.size() == 0 or (values.size() == 1 and values[0].strip_edges().is_empty()):
			continue

		var row: Dictionary = {}
		for index in range(headers.size()):
			var key := headers[index]
			var value := ""
			if index < values.size():
				value = values[index]
			row[key] = _convert_csv_value(value)
		rows.append(row)

	return rows

func _load_csv_dictionary(path: String, key_field: String) -> Dictionary:
	var rows := _load_csv_rows(path)
	var result: Dictionary = {}

	for row in rows:
		var key := str(row.get(key_field, ""))
		if key.is_empty():
			continue
		result[key] = row

	return result

func _load_property_types(path: String) -> Dictionary:
	var rows := _load_csv_rows(path)
	var result: Dictionary = {}

	for row in rows:
		var building_id := str(row.get("id", ""))
		if building_id.is_empty():
			continue

		var market_value := float(row.get("base_class_b_value", 0.0))
		var monthly_revenue := calculate_monthly_rent(market_value, float(row.get("rent_rate", 0.005)))
		if bool(row.get("tourism_sensitive", false)):
			monthly_revenue = calculate_tourism_monthly_revenue(market_value, float(row.get("rent_rate", 0.005)), 0.65)

		var monthly_cost := market_value * float(row.get("monthly_cost_rate", 0.0))
		row["cost"] = float(row.get("construction_cost", 0.0))
		row["market_value"] = market_value
		row["monthly_revenue"] = monthly_revenue
		row["monthly_cost"] = monthly_cost
		row["monthly_income"] = monthly_revenue - monthly_cost
		row["upt_cost"] = int(row.get("upt_cost", 1))
		row["height"] = float(row.get("visual_height", 1.4))
		row["color_offset"] = float(row.get("color_offset", 0.0))
		result[building_id] = row

	return result

func _convert_csv_value(value: String):
	var normalized := value.strip_edges()
	var lowered := normalized.to_lower()

	if lowered == "true":
		return true
	if lowered == "false":
		return false
	if normalized.is_empty():
		return ""
	if normalized.is_valid_int():
		return int(normalized)
	if normalized.is_valid_float():
		return float(normalized)

	return value

func get_game_date_text() -> String:
	return Calendar.format_date(current_day, current_month, current_year)

func advance_day() -> Dictionary:
	var calendar_result := Calendar.advance_day(current_day, current_month, current_year)

	current_day = int(calendar_result["day"])
	current_month = int(calendar_result["month"])
	current_year = int(calendar_result["year"])

	var month_changed: bool = bool(calendar_result["month_changed"])
	var year_changed: bool = bool(calendar_result["year_changed"])
	var income_received := 0.0

	if month_changed:
		var economy_result := EconomyProcessor.process_monthly_income(player_cash, player_monthly_income)
		player = Participant.add_cash(player, float(economy_result["income_received"]))
		player = Participant.record_transaction(player, _create_transaction("monthly_income", float(economy_result["income_received"]), "Fechamento mensal", "income", "core", ""))
		_process_npc_monthly_income()
		income_received = float(economy_result["income_received"])
		EventBus.emit("month_processed", {
			"date": get_game_date_text(),
			"income_received": income_received,
			"cash": player_cash
		})

	if year_changed:
		EventBus.emit("year_started", {
			"date": get_game_date_text(),
			"year": current_year
		})

	return {
		"month_changed": month_changed,
		"year_changed": year_changed,
		"income_received": income_received
	}

func get_state_snapshot() -> Dictionary:
	return {
		"date": get_game_date_text(),
		"day": current_day,
		"month": current_month,
		"year": current_year,
		"player_cash": player_cash,
		"player_net_worth": player_net_worth,
		"player_monthly_income": player_monthly_income,
		"player": get_player_participant_snapshot(),
		"npcs": get_npc_participants_snapshot(),
		"participants": {
			"player": get_player_participant_snapshot(),
			"npcs": get_npc_participants_snapshot()
		}
	}

func save_game(path: String = "user://savegame.json") -> bool:
	return Persistence.save_json(path, get_state_snapshot())

func load_game(path: String = "user://savegame.json") -> bool:
	var data = Persistence.load_json(path)
	if typeof(data) != TYPE_DICTIONARY:
		return false

	current_day = int(data.get("day", current_day))
	current_month = int(data.get("month", current_month))
	current_year = int(data.get("year", current_year))

	var player_data = data.get("player", {})
	if typeof(player_data) == TYPE_DICTIONARY and not player_data.is_empty():
		player = Participant.refresh_financials(player_data)
	else:
		player = Participant.create_player(
			float(data.get("player_cash", player_cash)),
			float(data.get("player_monthly_income", player_monthly_income)),
			float(data.get("player_net_worth", player_net_worth))
		)
		player = Participant.refresh_financials(player)

	var npc_data = data.get("npcs", [])
	if typeof(npc_data) == TYPE_ARRAY:
		npcs = []
		for npc in npc_data:
			if typeof(npc) == TYPE_DICTIONARY:
				npcs.append(Participant.refresh_financials(npc))
	if npcs.is_empty():
		npcs = _create_initial_npcs()

	EventBus.emit("game_loaded", get_state_snapshot())
	return true

func _process_npc_monthly_income() -> void:
	var updated_npcs: Array[Dictionary] = []
	for npc in npcs:
		var monthly_income := float(npc.get("monthly_income", 0.0))
		var updated_npc := Participant.add_cash(npc, monthly_income)
		if monthly_income != 0.0:
			updated_npc = Participant.record_transaction(
				updated_npc,
				_create_transaction("monthly_income", monthly_income, "Fechamento mensal NPC", "income", "core", "")
			)
		updated_npcs.append(updated_npc)
	npcs = updated_npcs

func can_afford(amount: float) -> bool:
	return Participant.can_afford(player, amount)

func spend_cash(
	amount: float,
	reason: String = "Despesa",
	category: String = "expense",
	source_module: String = "",
	asset_id: String = ""
) -> bool:
	if amount <= 0:
		return false

	if not can_afford(amount):
		return false

	player = Participant.spend_cash(player, amount)
	player = Participant.record_transaction(player, _create_transaction(category, -amount, reason, "expense", source_module, asset_id))
	return true

func add_net_worth(amount: float) -> void:
	player = Participant.add_net_worth(player, amount)

func add_monthly_income(amount: float) -> void:
	player = Participant.add_monthly_income(player, amount)

func add_player_asset(asset: Dictionary) -> void:
	player = Participant.add_asset(player, asset)

func add_player_debt(debt: Dictionary) -> void:
	player = Participant.add_debt(player, debt)

func add_player_professional(professional: Dictionary) -> void:
	player = Participant.add_professional(player, professional)

func adjust_player_reputation(reputation_key: String, delta: float) -> void:
	player = Participant.adjust_reputation(player, reputation_key, delta)

func set_player_legal_state(legal_state: String) -> void:
	player = Participant.set_legal_state(player, legal_state)

func get_player_financial_summary() -> Dictionary:
	return Participant.get_financial_summary(player)

func can_player_start_operation(operation_type: String, current_active: int = 0, quantity: int = 1) -> Dictionary:
	return Participant.can_start_operation(player, operation_type, current_active, quantity)

func get_player_financial_ledger() -> Array:
	return player.get("financial_ledger", []).duplicate(true)

func get_player_participant_snapshot() -> Dictionary:
	return player.duplicate(true)

func get_npc_participants_snapshot() -> Array[Dictionary]:
	return npcs.duplicate(true)

func get_player_level() -> int:
	return int(player.get("level", Participant.calculate_level(player_monthly_income)))

func get_player_level_name() -> String:
	return Participant.get_level_name(get_player_level())

func get_player_operational_limits() -> Dictionary:
	return Participant.get_operational_limits(get_player_participant_snapshot())

func _create_transaction(
	category: String,
	amount: float,
	description: String,
	flow_type: String,
	source_module: String = "",
	asset_id: String = ""
) -> Dictionary:
	return {
		"date": get_game_date_text(),
		"category": category,
		"amount": amount,
		"description": description,
		"flow_type": flow_type,
		"source_module": source_module,
		"asset_id": asset_id
	}

func calculate_monthly_rent(market_value: float, rent_rate: float = 0.005) -> float:
	return market_value * rent_rate

func calculate_tourism_monthly_revenue(market_value: float, rent_rate: float, occupancy_factor: float) -> float:
	return calculate_monthly_rent(market_value, rent_rate) * occupancy_factor

func calculate_monthly_dividend(invested_value: float, annual_dividend_yield: float) -> float:
	return invested_value * annual_dividend_yield / 12.0

func calculate_map_share_percent(occupied_upt: int, total_upt: int = 6000) -> float:
	if total_upt <= 0:
		return 0.0
	return float(occupied_upt) / float(total_upt) * 100.0

func can_build_on_lot(building_id: String, lot_upt_capacity: int) -> bool:
	var building_data := get_building_data(building_id)
	if building_data.is_empty():
		return false
	return int(building_data.get("upt_cost", 0)) <= lot_upt_capacity

func get_cash_text() -> String:
	return "R$ %.2f" % player_cash

func get_net_worth_text() -> String:
	return "R$ %.2f" % player_net_worth

func get_monthly_income_text() -> String:
	return "R$ %.2f" % player_monthly_income

func get_building_types() -> Dictionary:
	return building_types.duplicate()

func get_building_data(building_id: String) -> Dictionary:
	return building_types.get(building_id, {})

func get_building_name(building_id: String) -> String:
	return building_types.get(building_id, {}).get("name", "Desconhecido")

func get_all_building_ids() -> PackedStringArray:
	return PackedStringArray(building_types.keys())

func get_stock_types() -> Dictionary:
	return stock_types.duplicate()

func get_stock_data(ticker: String) -> Dictionary:
	return stock_types.get(ticker, {})

func get_all_stock_tickers() -> PackedStringArray:
	return PackedStringArray(stock_types.keys())

func get_upt_lot_types() -> Dictionary:
	return upt_lot_types.duplicate()

func get_upt_lot_data(lot_type_id: String) -> Dictionary:
	return upt_lot_types.get(lot_type_id, {})
