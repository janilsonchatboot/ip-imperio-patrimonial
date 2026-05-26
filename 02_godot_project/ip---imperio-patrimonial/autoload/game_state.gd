extends Node

const Calendar := preload("res://scripts/core/calendar.gd")
const EconomyProcessor := preload("res://scripts/core/economy_processor.gd")
const Participant := preload("res://scripts/participants/participant.gd")

const PROPERTY_TYPES_CSV := "res://data/balance/property_types.csv"
const STOCKS_CSV := "res://data/balance/stocks.csv"
const RENT_RULES_CSV := "res://data/balance/rent_rules.csv"
const UPT_CSV := "res://data/balance/upt.csv"
const NEIGHBORHOODS_CSV := "res://data/balance/neighborhoods.csv"
const POPULATION_RULES_CSV := "res://data/balance/population_rules.csv"
const DEMAND_RULES_CSV := "res://data/balance/demand_rules.csv"
const OCCUPANCY_RULES_CSV := "res://data/balance/occupancy_rules.csv"
const URBAN_GROWTH_RULES_CSV := "res://data/balance/urban_growth_rules.csv"
const DEFAULT_MAP_GRID_WIDTH := 8
const DEFAULT_MAP_GRID_DEPTH := 8
const INITIAL_RELEASED_LOTS := 3
const AUCTION_MIN_INCREMENT := 1.0
const AUCTION_BID_EXTENSION_DAYS := 2

var game_name: String = "IP — Império Patrimonial"
var current_day: int = 1
var current_month: int = 1
var current_year: int = 1

var player: Dictionary = {}
var npcs: Array[Dictionary] = []
var map_lots: Dictionary = {}
var auctions: Dictionary = {}
var regional_population: Dictionary = {}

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
var neighborhoods: Dictionary = {}
var neighborhood_rows: Array[Dictionary] = []
var population_rules: Dictionary = {}
var demand_rules: Dictionary = {}
var occupancy_rules: Dictionary = {}
var urban_growth_rules: Dictionary = {}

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
		Participant.create_npc("npc_001", "Antônio Valença", 250000.0, "imobiliario_patrimonialista"),
		Participant.create_npc("npc_002", "Beatriz Monteiro", 350000.0, "empresarial"),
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
	neighborhood_rows = _load_csv_rows(NEIGHBORHOODS_CSV)
	neighborhoods = _rows_to_dictionary(neighborhood_rows, "id")
	population_rules = _load_csv_dictionary(POPULATION_RULES_CSV, "id")
	demand_rules = _load_csv_dictionary(DEMAND_RULES_CSV, "id")
	occupancy_rules = _load_csv_dictionary(OCCUPANCY_RULES_CSV, "id")
	urban_growth_rules = _load_csv_dictionary(URBAN_GROWTH_RULES_CSV, "id")
	building_types = _load_property_types(PROPERTY_TYPES_CSV)
	stock_types = _load_csv_dictionary(STOCKS_CSV, "ticker")

	if building_types.is_empty():
		push_error("Nenhum imóvel carregado de %s" % PROPERTY_TYPES_CSV)

	if stock_types.is_empty():
		push_error("Nenhuma ação carregada de %s" % STOCKS_CSV)

	if upt_lot_types.is_empty():
		push_error("Nenhuma regra de UPT carregada de %s" % UPT_CSV)

	if neighborhoods.is_empty():
		push_error("Nenhum bairro carregado de %s" % NEIGHBORHOODS_CSV)

	ensure_map_lots_initialized()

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
	return _rows_to_dictionary(rows, key_field)

func _rows_to_dictionary(rows: Array[Dictionary], key_field: String) -> Dictionary:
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
	var monthly_result: float = 0.0
	var income_received: float = 0.0
	var expense_paid: float = 0.0
	var npc_actions: Array = []
	var completed_constructions := _process_construction_progress()
	var finalized_auctions := _process_auction_deadlines()
	if not completed_constructions.is_empty():
		EventBus.emit("construction_progress_updated", {
			"date": get_game_date_text(),
			"completed": completed_constructions
		})
	if not finalized_auctions.is_empty():
		EventBus.emit("auction_deadlines_processed", {
			"date": get_game_date_text(),
			"finalized": finalized_auctions
		})

	if month_changed:
		var regional_result := recalculate_regional_population_demand("monthly_cycle")
		var revenue_result := recalculate_asset_revenues_from_regional_demand("monthly_cycle")
		var economy_result := EconomyProcessor.process_monthly_cash_flow(player_cash, player_monthly_income)
		monthly_result = float(economy_result["monthly_result"])
		income_received = float(economy_result["income_received"])
		expense_paid = float(economy_result["expense_paid"])
		player = Participant.add_cash(player, monthly_result)
		if monthly_result != 0.0:
			var category: String = "monthly_income" if monthly_result > 0.0 else "monthly_expense"
			var flow_type: String = "income" if monthly_result > 0.0 else "expense"
			player = Participant.record_transaction(player, _create_transaction(category, monthly_result, "Fechamento mensal", flow_type, "core", ""))
		_process_npc_monthly_income()
		npc_actions = process_npc_simple_actions(2)
		EventBus.emit("month_processed", {
			"date": get_game_date_text(),
			"monthly_result": monthly_result,
			"income_received": income_received,
			"expense_paid": expense_paid,
			"cash": player_cash,
			"regional_population": regional_result,
			"asset_revenues": revenue_result,
			"npc_actions": npc_actions
		})

	if year_changed:
		EventBus.emit("year_started", {
			"date": get_game_date_text(),
			"year": current_year
		})

	return {
		"month_changed": month_changed,
		"year_changed": year_changed,
		"monthly_result": monthly_result,
		"income_received": income_received,
		"expense_paid": expense_paid,
		"completed_constructions": completed_constructions,
		"finalized_auctions": finalized_auctions,
		"npc_actions": npc_actions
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
		"map": {
			"lots": get_map_lots_snapshot(),
			"regional_population": get_regional_population_snapshot()
		},
		"auctions": get_auctions_snapshot(),
		"participants": {
			"player": get_player_participant_snapshot(),
			"npcs": get_npc_participants_snapshot()
		},
		"gazeta": {
			"news_items": _get_gazeta_news_snapshot()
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

	var map_data = data.get("map", {})
	if typeof(map_data) == TYPE_DICTIONARY:
		var lots_data = map_data.get("lots", {})
		if typeof(lots_data) == TYPE_DICTIONARY:
			map_lots = lots_data.duplicate(true)
		var regional_population_data = map_data.get("regional_population", {})
		if typeof(regional_population_data) == TYPE_DICTIONARY:
			regional_population = regional_population_data.duplicate(true)

	var auction_data = data.get("auctions", {})
	if typeof(auction_data) == TYPE_DICTIONARY:
		auctions = auction_data.duplicate(true)

	var gazeta_data = data.get("gazeta", {})
	if typeof(gazeta_data) == TYPE_DICTIONARY and has_node("/root/Gazeta"):
		var news_data = gazeta_data.get("news_items", [])
		if typeof(news_data) == TYPE_ARRAY:
			Gazeta.load_news_snapshot(news_data)

	EventBus.emit("game_loaded", get_state_snapshot())
	return true

func _process_npc_monthly_income() -> void:
	var updated_npcs: Array[Dictionary] = []
	for npc in npcs:
		var monthly_income: float = float(npc.get("monthly_income", 0.0))
		var economy_result := EconomyProcessor.process_monthly_cash_flow(float(npc.get("cash", 0.0)), monthly_income)
		var monthly_result: float = float(economy_result["monthly_result"])
		var updated_npc := Participant.add_cash(npc, monthly_result)
		if monthly_result != 0.0:
			var category: String = "monthly_income" if monthly_result > 0.0 else "monthly_expense"
			var flow_type: String = "income" if monthly_result > 0.0 else "expense"
			updated_npc = Participant.record_transaction(
				updated_npc,
				_create_transaction(category, monthly_result, "Fechamento mensal NPC", flow_type, "core", "")
			)
		updated_npcs.append(updated_npc)
	npcs = updated_npcs

func process_npc_simple_actions(max_actions: int = 2) -> Array:
	ensure_map_lots_initialized()
	var actions: Array = []
	if max_actions <= 0:
		return actions

	for npc in npcs:
		if actions.size() >= max_actions:
			break
		if typeof(npc) != TYPE_DICTIONARY:
			continue

		var npc_id: String = str(npc.get("id", ""))
		if npc_id.is_empty():
			continue
		if _participant_has_active_construction(npc_id):
			continue

		var construction_plan: Dictionary = _find_npc_owned_empty_lot_construction_plan(npc)
		if not construction_plan.is_empty():
			var construction_result: Dictionary = start_construction_on_lot(
				str(construction_plan.get("lot_id", "")),
				str(construction_plan.get("building_id", "")),
				npc_id
			)
			if bool(construction_result.get("ok", false)):
				actions.append({
					"npc_id": npc_id,
					"npc_name": str(npc.get("name", npc_id)),
					"action": "started_construction",
					"lot_id": str(construction_plan.get("lot_id", "")),
					"building_id": str(construction_plan.get("building_id", "")),
					"construction": construction_result
				})
				continue

		var plan: Dictionary = _find_npc_simple_auction_plan(npc)
		if plan.is_empty():
			continue

		var lot_id: String = str(plan.get("lot_id", ""))
		var auction_result: Dictionary = start_public_land_auction(lot_id, npc_id)
		if not bool(auction_result.get("ok", false)):
			continue

		var auction: Dictionary = auction_result.get("auction", {})
		var auction_id: String = str(auction.get("id", ""))
		var bid_amount: float = float(plan.get("bid_amount", auction.get("minimum_bid", 0.0)))
		var bid_result: Dictionary = place_auction_bid(auction_id, npc_id, bid_amount)
		if not bool(bid_result.get("ok", false)):
			continue

		actions.append({
			"npc_id": npc_id,
			"npc_name": str(npc.get("name", npc_id)),
			"action": "entered_public_land_auction",
			"lot_id": lot_id,
			"building_id": str(plan.get("building_id", "")),
			"auction_id": auction_id,
			"bid_amount": bid_amount,
			"score": float(plan.get("score", 0.0)),
			"auction": get_auction_state(auction_id)
		})

	if not actions.is_empty():
		EventBus.emit("npc_simple_actions_processed", {
			"date": get_game_date_text(),
			"actions": actions
		})
	return actions

func _process_construction_progress() -> Array:
	var completed: Array = []
	for lot_id in map_lots.keys():
		var lot: Dictionary = map_lots.get(lot_id, {})
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("status", "")) != "under_construction":
			continue

		var remaining := int(lot.get("construction_days_remaining", 0))
		remaining = max(0, remaining - 1)
		lot["construction_days_remaining"] = remaining
		map_lots[lot_id] = lot.duplicate(true)

		if remaining <= 0:
			var result := _complete_construction_project(str(lot_id))
			if bool(result.get("ok", false)):
				completed.append(result)
	return completed

func _process_auction_deadlines() -> Array:
	var finalized: Array = []
	for auction_id in auctions.keys():
		var auction: Dictionary = auctions.get(auction_id, {})
		if typeof(auction) != TYPE_DICTIONARY:
			continue
		if str(auction.get("status", "")) != "active":
			continue

		var days_remaining: int = int(auction.get("days_remaining", auction.get("duration_days", 3)))
		days_remaining -= 1
		auction["days_remaining"] = max(0, days_remaining)
		auctions[auction_id] = auction.duplicate(true)

		if days_remaining <= 0:
			var result := finalize_auction(str(auction_id))
			if bool(result.get("ok", false)):
				finalized.append(result)
	return finalized

func _complete_construction_project(lot_id: String) -> Dictionary:
	var lot := get_lot_state(lot_id)
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "lot_id": lot_id}

	var building_id := str(lot.get("planned_building_type", ""))
	if building_id.is_empty():
		return {"ok": false, "reason": "Lote sem obra planejada.", "lot_id": lot_id}

	var building_data := get_building_data(building_id)
	if building_data.is_empty():
		return {"ok": false, "reason": "Tipo de construcao desconhecido.", "lot_id": lot_id, "building_id": building_id}

	var participant_id := str(lot.get("owner_id", ""))
	var participant := _get_participant_by_id(participant_id)
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "lot_id": lot_id, "participant_id": participant_id}

	lot["status"] = "owned"
	lot["building_type"] = building_id
	lot["planned_building_type"] = ""
	lot["construction_days_remaining"] = 0
	lot["visual_state"] = "ativo_concluido"
	lot["building_market_value"] = float(building_data.get("market_value", 0.0))
	lot["monthly_revenue"] = float(building_data.get("monthly_revenue", 0.0))
	lot["monthly_cost"] = float(building_data.get("monthly_cost", 0.0))
	lot["monthly_income"] = float(building_data.get("monthly_income", 0.0))
	lot["upt_occupied"] = int(building_data.get("upt_cost", 0))
	map_lots[lot_id] = lot.duplicate(true)

	var asset_id := "%s_%s" % [lot_id, building_id]
	var updated_participant := Participant.add_asset(participant, _create_building_asset(asset_id, lot, building_data))
	_set_participant_by_id(participant_id, updated_participant)

	var result := {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": float(lot.get("building_cost", building_data.get("cost", 0.0))),
		"lot": get_lot_state(lot_id),
		"participant": _get_participant_by_id(participant_id)
	}
	EventBus.emit("building_constructed", result)
	recalculate_regional_population_demand("building_constructed")
	recalculate_asset_revenues_from_regional_demand("building_constructed")
	return result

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

func get_auctions_snapshot() -> Dictionary:
	return auctions.duplicate(true)

func _get_gazeta_news_snapshot() -> Array:
	if has_node("/root/Gazeta"):
		return Gazeta.get_news_snapshot()
	return []

func get_auction_state(auction_id: String) -> Dictionary:
	return auctions.get(auction_id, {}).duplicate(true)

func get_active_auction_for_lot(lot_id: String) -> Dictionary:
	for auction in auctions.values():
		if typeof(auction) != TYPE_DICTIONARY:
			continue
		if str(auction.get("lot_id", "")) == lot_id and str(auction.get("status", "")) == "active":
			return auction.duplicate(true)
	return {}

func get_active_purchase_auction_count(participant_id: String) -> int:
	var count := 0
	for auction in auctions.values():
		if typeof(auction) != TYPE_DICTIONARY:
			continue
		if str(auction.get("status", "")) != "active":
			continue
		if str(auction.get("highest_bidder_id", "")) == participant_id:
			count += 1
	return count

func purchase_lot(lot_id: String, participant_id: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	var lot := get_lot_state(lot_id)
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "lot_id": lot_id}
	if str(lot.get("status", "")) != "available":
		return {"ok": false, "reason": "Lote indisponivel para compra.", "lot_id": lot_id}

	var participant := _get_participant_by_id(participant_id)
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "lot_id": lot_id, "participant_id": participant_id}

	var price := float(lot.get("price", 0.0))
	if price <= 0.0:
		return {"ok": false, "reason": "Preco invalido.", "lot_id": lot_id}
	if not Participant.can_afford(participant, price):
		return {"ok": false, "reason": "Saldo insuficiente.", "lot_id": lot_id, "required_cash": price, "current_cash": float(participant.get("cash", 0.0))}

	var updated_participant := Participant.spend_cash(participant, price)
	if not bool(updated_participant.get("transaction_ok", false)):
		return {"ok": false, "reason": "Falha ao descontar caixa.", "lot_id": lot_id}

	lot["status"] = "owned"
	lot["owner_id"] = participant_id
	lot["visual_state"] = "terreno_vazio"
	map_lots[lot_id] = lot.duplicate(true)

	updated_participant = Participant.add_asset(updated_participant, _create_land_asset(lot))
	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction("land_purchase", -price, "Compra do terreno %s" % lot_id, "expense", "land", lot_id)
	)
	_set_participant_by_id(participant_id, updated_participant)

	var result := {
		"ok": true,
		"lot_id": lot_id,
		"participant_id": participant_id,
		"price": price,
		"lot": get_lot_state(lot_id),
		"participant": _get_participant_by_id(participant_id)
	}
	EventBus.emit("lot_purchased", result)
	return result

func construct_on_lot(lot_id: String, building_id: String, participant_id: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	var lot := get_lot_state(lot_id)
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "lot_id": lot_id}
	if str(lot.get("status", "")) != "owned":
		return {"ok": false, "reason": "Lote nao pertence a participante.", "lot_id": lot_id}
	if str(lot.get("owner_id", "")) != participant_id:
		return {"ok": false, "reason": "Participante nao e dono do lote.", "lot_id": lot_id, "participant_id": participant_id}
	if not str(lot.get("building_type", "")).is_empty():
		return {"ok": false, "reason": "Lote ja possui construcao.", "lot_id": lot_id}

	var building_data := get_building_data(building_id)
	if building_data.is_empty():
		return {"ok": false, "reason": "Tipo de construcao desconhecido.", "lot_id": lot_id, "building_id": building_id}
	if not can_build_on_lot(building_id, int(lot.get("upt_capacity", 0))):
		return {"ok": false, "reason": "Construcao excede a capacidade UPT do lote.", "lot_id": lot_id, "building_id": building_id}

	var participant := _get_participant_by_id(participant_id)
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "lot_id": lot_id, "participant_id": participant_id}

	var cost := float(building_data.get("cost", 0.0))
	if cost <= 0.0:
		return {"ok": false, "reason": "Custo invalido.", "lot_id": lot_id, "building_id": building_id}
	if not Participant.can_afford(participant, cost):
		return {"ok": false, "reason": "Saldo insuficiente.", "lot_id": lot_id, "building_id": building_id, "required_cash": cost, "current_cash": float(participant.get("cash", 0.0))}

	var updated_participant := Participant.spend_cash(participant, cost)
	if not bool(updated_participant.get("transaction_ok", false)):
		return {"ok": false, "reason": "Falha ao descontar caixa.", "lot_id": lot_id, "building_id": building_id}

	lot["building_type"] = building_id
	lot["visual_state"] = "ativo_concluido"
	lot["building_cost"] = cost
	lot["building_market_value"] = float(building_data.get("market_value", 0.0))
	lot["monthly_revenue"] = float(building_data.get("monthly_revenue", 0.0))
	lot["monthly_cost"] = float(building_data.get("monthly_cost", 0.0))
	lot["monthly_income"] = float(building_data.get("monthly_income", 0.0))
	lot["upt_occupied"] = int(building_data.get("upt_cost", 0))
	map_lots[lot_id] = lot.duplicate(true)

	var asset_id := "%s_%s" % [lot_id, building_id]
	updated_participant = Participant.add_asset(updated_participant, _create_building_asset(asset_id, lot, building_data))
	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction("construction", -cost, "Construcao %s em %s" % [str(building_data.get("name", building_id)), lot_id], "expense", "construction", asset_id)
	)
	_set_participant_by_id(participant_id, updated_participant)

	var result := {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": cost,
		"lot": get_lot_state(lot_id),
		"participant": _get_participant_by_id(participant_id)
	}
	EventBus.emit("building_constructed", result)
	recalculate_regional_population_demand("building_constructed")
	recalculate_asset_revenues_from_regional_demand("building_constructed")
	return result

func start_construction_on_lot(lot_id: String, building_id: String, participant_id: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	var lot := get_lot_state(lot_id)
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "lot_id": lot_id}
	if str(lot.get("status", "")) != "owned":
		return {"ok": false, "reason": "Lote nao esta livre para obra.", "lot_id": lot_id}
	if str(lot.get("owner_id", "")) != participant_id:
		return {"ok": false, "reason": "Participante nao e dono do lote.", "lot_id": lot_id, "participant_id": participant_id}
	if not str(lot.get("building_type", "")).is_empty():
		return {"ok": false, "reason": "Lote ja possui construcao.", "lot_id": lot_id}
	if not str(lot.get("planned_building_type", "")).is_empty():
		return {"ok": false, "reason": "Lote ja possui obra em andamento.", "lot_id": lot_id}

	var building_data := get_building_data(building_id)
	if building_data.is_empty():
		return {"ok": false, "reason": "Tipo de construcao desconhecido.", "lot_id": lot_id, "building_id": building_id}
	if not can_build_on_lot(building_id, int(lot.get("upt_capacity", 0))):
		return {"ok": false, "reason": "Construcao excede a capacidade UPT do lote.", "lot_id": lot_id, "building_id": building_id}

	var participant := _get_participant_by_id(participant_id)
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "lot_id": lot_id, "participant_id": participant_id}

	var cost := float(building_data.get("cost", 0.0))
	if cost <= 0.0:
		return {"ok": false, "reason": "Custo invalido.", "lot_id": lot_id, "building_id": building_id}
	if not Participant.can_afford(participant, cost):
		return {"ok": false, "reason": "Saldo insuficiente.", "lot_id": lot_id, "building_id": building_id, "required_cash": cost, "current_cash": float(participant.get("cash", 0.0))}

	var updated_participant := Participant.spend_cash(participant, cost)
	if not bool(updated_participant.get("transaction_ok", false)):
		return {"ok": false, "reason": "Falha ao descontar caixa.", "lot_id": lot_id, "building_id": building_id}

	var construction_days := _get_building_construction_days(building_data)
	lot["status"] = "under_construction"
	lot["visual_state"] = "obra_em_andamento"
	lot["planned_building_type"] = building_id
	lot["construction_days_total"] = construction_days
	lot["construction_days_remaining"] = construction_days
	lot["building_cost"] = cost
	lot["upt_occupied"] = int(building_data.get("upt_cost", 0))
	map_lots[lot_id] = lot.duplicate(true)

	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction("construction_started", -cost, "Inicio da obra %s em %s" % [str(building_data.get("name", building_id)), lot_id], "expense", "construction", "%s_%s" % [lot_id, building_id])
	)
	_set_participant_by_id(participant_id, updated_participant)

	var result := {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": cost,
		"construction_days": construction_days,
		"lot": get_lot_state(lot_id),
		"participant": _get_participant_by_id(participant_id)
	}
	EventBus.emit("construction_started", result)
	return result

func start_public_land_auction(lot_id: String, requested_by: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	var lot := get_lot_state(lot_id)
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "lot_id": lot_id}
	if str(lot.get("status", "")) != "available":
		return {"ok": false, "reason": "Lote indisponivel para leilao.", "lot_id": lot_id}

	var requester := _get_participant_by_id(requested_by)
	if requester.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "lot_id": lot_id, "participant_id": requested_by}

	var active_count := get_active_purchase_auction_count(requested_by)
	var operation_check := Participant.can_start_operation(requester, Participant.OPERATION_PURCHASE_AUCTION, active_count)
	if not bool(operation_check.get("allowed", false)):
		return {"ok": false, "reason": str(operation_check.get("reason", "Limite de leilao atingido.")), "lot_id": lot_id}

	var existing := get_active_auction_for_lot(lot_id)
	if not existing.is_empty():
		return {"ok": false, "reason": "Lote ja possui leilao ativo.", "lot_id": lot_id, "auction_id": existing.get("id", "")}

	var auction_id := _create_auction_id(lot_id)
	var minimum_bid := float(lot.get("price", 0.0))
	var duration_days := _get_public_land_auction_duration_days(lot)
	var auction := {
		"id": auction_id,
		"type": "public_land",
		"status": "active",
		"seller_id": "imperio",
		"lot_id": lot_id,
		"requested_by": requested_by,
		"minimum_bid": minimum_bid,
		"minimum_increment": AUCTION_MIN_INCREMENT,
		"current_bid": 0.0,
		"highest_bidder_id": "",
		"bids": [],
		"created_date": get_game_date_text(),
		"duration_days": duration_days,
		"days_remaining": duration_days,
		"winner_id": "",
		"final_price": 0.0
	}
	auctions[auction_id] = auction.duplicate(true)

	lot["status"] = "in_auction"
	lot["visual_state"] = "em_leilao_publico"
	map_lots[lot_id] = lot.duplicate(true)

	var result := {"ok": true, "auction": get_auction_state(auction_id), "lot": get_lot_state(lot_id)}
	EventBus.emit("public_land_auction_started", result)
	return result

func place_auction_bid(auction_id: String, participant_id: String, amount: float) -> Dictionary:
	var auction := get_auction_state(auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id}

	var participant := _get_participant_by_id(participant_id)
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "auction_id": auction_id, "participant_id": participant_id}
	if not Participant.can_afford(participant, amount):
		return {"ok": false, "reason": "Saldo insuficiente.", "auction_id": auction_id, "participant_id": participant_id, "required_cash": amount, "current_cash": float(participant.get("cash", 0.0))}

	var minimum_bid := float(auction.get("minimum_bid", 0.0))
	var current_bid := float(auction.get("current_bid", 0.0))
	var minimum_increment := float(auction.get("minimum_increment", AUCTION_MIN_INCREMENT))
	var required_bid = max(minimum_bid, current_bid + minimum_increment)
	if amount < required_bid:
		return {"ok": false, "reason": "Lance abaixo do minimo.", "auction_id": auction_id, "required_bid": required_bid}

	if str(auction.get("highest_bidder_id", "")) != participant_id:
		var active_count := get_active_purchase_auction_count(participant_id)
		var operation_check := Participant.can_start_operation(participant, Participant.OPERATION_PURCHASE_AUCTION, active_count)
		if not bool(operation_check.get("allowed", false)):
			return {"ok": false, "reason": str(operation_check.get("reason", "Limite de leilao atingido.")), "auction_id": auction_id}

	var bids: Array = auction.get("bids", [])
	bids.append({
		"participant_id": participant_id,
		"amount": amount,
		"date": get_game_date_text()
	})
	auction["bids"] = bids
	auction["current_bid"] = amount
	auction["highest_bidder_id"] = participant_id
	if int(auction.get("days_remaining", 0)) <= AUCTION_BID_EXTENSION_DAYS:
		auction["days_remaining"] = AUCTION_BID_EXTENSION_DAYS
	auctions[auction_id] = auction.duplicate(true)

	var result := {"ok": true, "auction": get_auction_state(auction_id)}
	EventBus.emit("auction_bid_placed", result)
	return result

func process_npc_auction_bids(auction_id: String, max_rounds: int = 3) -> Dictionary:
	var auction := get_auction_state(auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id, "bids": []}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id, "bids": []}

	var lot := get_lot_state(str(auction.get("lot_id", "")))
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "auction_id": auction_id, "bids": []}

	var npc_bids: Array = []
	for _round_index in range(max(0, max_rounds)):
		auction = get_auction_state(auction_id)
		var best_npc: Dictionary = {}
		var best_bid := 0.0
		var required_bid: float = max(
			float(auction.get("minimum_bid", 0.0)),
			float(auction.get("current_bid", 0.0)) + float(auction.get("minimum_increment", AUCTION_MIN_INCREMENT))
		)

		for npc in npcs:
			if typeof(npc) != TYPE_DICTIONARY:
				continue
			var npc_id := str(npc.get("id", ""))
			if npc_id.is_empty() or npc_id == str(auction.get("highest_bidder_id", "")):
				continue

			var operation_check := Participant.can_start_operation(
				npc,
				Participant.OPERATION_PURCHASE_AUCTION,
				get_active_purchase_auction_count(npc_id)
			)
			if not bool(operation_check.get("allowed", false)):
				continue

			var bid_limit := _get_npc_auction_bid_limit(npc, lot)
			if bid_limit < required_bid or not Participant.can_afford(npc, required_bid):
				continue

			var proposed_bid: float = min(bid_limit, required_bid)
			if proposed_bid > best_bid:
				best_bid = proposed_bid
				best_npc = npc

		if best_npc.is_empty():
			break

		var bid_result := place_auction_bid(auction_id, str(best_npc.get("id", "")), best_bid)
		if not bool(bid_result.get("ok", false)):
			break

		npc_bids.append({
			"participant_id": str(best_npc.get("id", "")),
			"name": str(best_npc.get("name", "")),
			"amount": best_bid
		})

	var result := {
		"ok": true,
		"auction": get_auction_state(auction_id),
		"bids": npc_bids
	}
	if not npc_bids.is_empty():
		EventBus.emit("npc_auction_bids_processed", result)
	return result

func finalize_auction(auction_id: String) -> Dictionary:
	var auction := get_auction_state(auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id}

	var lot_id := str(auction.get("lot_id", ""))
	var lot := get_lot_state(lot_id)
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "auction_id": auction_id, "lot_id": lot_id}

	var winner_id := str(auction.get("highest_bidder_id", ""))
	if winner_id.is_empty():
		auction["status"] = "closed_no_bids"
		auctions[auction_id] = auction.duplicate(true)
		lot["status"] = "available"
		lot["visual_state"] = "terreno_vazio"
		map_lots[lot_id] = lot.duplicate(true)
		var no_bid_result := {"ok": true, "auction": get_auction_state(auction_id), "lot": get_lot_state(lot_id)}
		EventBus.emit("auction_finalized", no_bid_result)
		return no_bid_result

	var participant := _get_participant_by_id(winner_id)
	var final_price := float(auction.get("current_bid", 0.0))
	if participant.is_empty():
		return {"ok": false, "reason": "Vencedor inexistente.", "auction_id": auction_id, "participant_id": winner_id}
	if not Participant.can_afford(participant, final_price):
		return {"ok": false, "reason": "Vencedor sem caixa para liquidar.", "auction_id": auction_id, "participant_id": winner_id, "required_cash": final_price}

	var updated_participant := Participant.spend_cash(participant, final_price)
	if not bool(updated_participant.get("transaction_ok", false)):
		return {"ok": false, "reason": "Falha ao descontar caixa do vencedor.", "auction_id": auction_id}

	lot["status"] = "owned"
	lot["owner_id"] = winner_id
	lot["visual_state"] = "terreno_vazio"
	map_lots[lot_id] = lot.duplicate(true)

	var land_asset := _create_land_asset(lot)
	land_asset["market_value"] = final_price
	updated_participant = Participant.add_asset(updated_participant, land_asset)
	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction("auction_land_purchase", -final_price, "Arremate do terreno %s" % lot_id, "expense", "auction", lot_id)
	)
	_set_participant_by_id(winner_id, updated_participant)

	auction["status"] = "closed"
	auction["winner_id"] = winner_id
	auction["final_price"] = final_price
	auctions[auction_id] = auction.duplicate(true)

	var result := {
		"ok": true,
		"auction": get_auction_state(auction_id),
		"lot": get_lot_state(lot_id),
		"winner": _get_participant_by_id(winner_id)
	}
	EventBus.emit("auction_finalized", result)
	return result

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

func _get_building_construction_days(building_data: Dictionary) -> int:
	if building_data.has("construction_days"):
		return max(1, int(building_data.get("construction_days", 1)))
	var upt_cost := int(building_data.get("upt_cost", 1))
	return max(1, upt_cost * 7)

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

func get_neighborhoods() -> Dictionary:
	return neighborhoods.duplicate(true)

func get_neighborhood_data(neighborhood_id: String) -> Dictionary:
	return neighborhoods.get(neighborhood_id, {})

func get_all_neighborhood_ids() -> PackedStringArray:
	return PackedStringArray(neighborhoods.keys())

func get_upt_lot_types() -> Dictionary:
	return upt_lot_types.duplicate()

func get_upt_lot_data(lot_type_id: String) -> Dictionary:
	return upt_lot_types.get(lot_type_id, {})

func get_population_rules() -> Dictionary:
	return population_rules.duplicate(true)

func get_demand_rules() -> Dictionary:
	return demand_rules.duplicate(true)

func get_occupancy_rules() -> Dictionary:
	return occupancy_rules.duplicate(true)

func get_urban_growth_rules() -> Dictionary:
	return urban_growth_rules.duplicate(true)

func create_lot_config(grid_x: int, grid_z: int, grid_depth: int = 8) -> Dictionary:
	var lot_id := "Lot_%02d_%02d" % [grid_x, grid_z]
	if map_lots.has(lot_id):
		return map_lots[lot_id].duplicate(true)

	var neighborhood := _get_neighborhood_for_lot(grid_x, grid_z, grid_depth)
	var lot_type_id := _select_lot_type_for_neighborhood(neighborhood, grid_x, grid_z)
	var lot_data := get_upt_lot_data(lot_type_id)
	var upt_capacity := int(lot_data.get("upt_value", 2))
	var price := calculate_land_price(neighborhood, lot_type_id)
	var lot_index := grid_x * grid_depth + grid_z
	var status := "blocked"
	if lot_index < INITIAL_RELEASED_LOTS:
		status = "available"

	var config := {
		"lot_id": lot_id,
		"grid_x": grid_x,
		"grid_z": grid_z,
		"status": status,
		"owner_id": "",
		"neighborhood_id": str(neighborhood.get("id", "")),
		"neighborhood_name": str(neighborhood.get("name", "Sem bairro")),
		"location_class": str(neighborhood.get("location_class", "C")),
		"regional_vocation": str(neighborhood.get("vocation", "")),
		"zone": str(neighborhood.get("zone", "")),
		"market_demand": float(neighborhood.get("market_demand", 1.0)),
		"tourism_factor": float(neighborhood.get("tourism_factor", 1.0)),
		"lot_type_id": lot_type_id,
		"upt_capacity": upt_capacity,
		"upt_occupied": 0,
		"price": price,
		"building_type": "",
		"planned_building_type": "",
		"visual_state": _get_default_lot_visual_state(status, "", ""),
		"construction_days_total": 0,
		"construction_days_remaining": 0,
		"building_cost": 0.0,
		"building_market_value": 0.0,
		"monthly_revenue": 0.0,
		"monthly_cost": 0.0,
		"monthly_income": 0.0
	}
	map_lots[lot_id] = config.duplicate(true)
	return config

func ensure_map_lots_initialized(
	grid_width: int = DEFAULT_MAP_GRID_WIDTH,
	grid_depth: int = DEFAULT_MAP_GRID_DEPTH
) -> void:
	for x in range(grid_width):
		for z in range(grid_depth):
			create_lot_config(x, z, grid_depth)

func update_lot_state(lot_state: Dictionary) -> void:
	var lot_id := str(lot_state.get("lot_id", ""))
	if lot_id.is_empty():
		return
	var normalized_lot: Dictionary = lot_state.duplicate(true)
	normalized_lot["visual_state"] = _normalize_lot_visual_state(normalized_lot)
	map_lots[lot_id] = normalized_lot

func set_lot_visual_state(lot_id: String, visual_state: String, reason: String = "") -> Dictionary:
	ensure_map_lots_initialized()
	var lot := get_lot_state(lot_id)
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "lot_id": lot_id}
	if not _is_valid_visual_state(visual_state):
		return {"ok": false, "reason": "Estado visual invalido.", "lot_id": lot_id, "visual_state": visual_state}

	var previous_visual_state := str(lot.get("visual_state", ""))
	lot["visual_state"] = visual_state
	map_lots[lot_id] = lot.duplicate(true)

	var result := {
		"ok": true,
		"lot_id": lot_id,
		"previous_visual_state": previous_visual_state,
		"visual_state": visual_state,
		"reason": reason,
		"lot": get_lot_state(lot_id)
	}
	EventBus.emit("lot_visual_state_changed", result)
	if not str(lot.get("building_type", "")).is_empty():
		recalculate_regional_population_demand("visual_state_changed")
	return result

func get_lot_state(lot_id: String) -> Dictionary:
	var lot: Dictionary = map_lots.get(lot_id, {}).duplicate(true)
	if not lot.is_empty():
		lot["visual_state"] = _normalize_lot_visual_state(lot)
	return lot

func get_map_lots_snapshot() -> Dictionary:
	return map_lots.duplicate(true)

func get_regional_population_snapshot() -> Dictionary:
	if regional_population.is_empty():
		recalculate_regional_population_demand("snapshot")
	return regional_population.duplicate(true)

func get_regional_population_summary(neighborhood_id: String) -> Dictionary:
	if regional_population.is_empty() or not regional_population.has(neighborhood_id):
		recalculate_regional_population_demand("summary")
	return regional_population.get(neighborhood_id, {}).duplicate(true)

func recalculate_regional_population_demand(reason: String = "manual") -> Dictionary:
	ensure_map_lots_initialized()
	var summaries: Dictionary = {}

	for neighborhood_id in neighborhoods.keys():
		var neighborhood: Dictionary = get_neighborhood_data(str(neighborhood_id))
		summaries[neighborhood_id] = {
			"neighborhood_id": str(neighborhood_id),
			"neighborhood_name": str(neighborhood.get("name", neighborhood_id)),
			"location_class": str(neighborhood.get("location_class", "")),
			"regional_vocation": str(neighborhood.get("vocation", "")),
			"market_demand": float(neighborhood.get("market_demand", 1.0)),
			"tourism_factor": float(neighborhood.get("tourism_factor", 1.0)),
			"population_capacity": 0,
			"population": 0,
			"occupancy_rate": 0.0,
			"residential_upt": 0,
			"commercial_upt": 0,
			"tourism_upt": 0,
			"active_buildings": 0,
			"commercial_demand_index": 0.0,
			"service_demand_index": 0.0,
			"urban_growth_score": 0.0
		}

	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		var neighborhood_id := str(lot.get("neighborhood_id", ""))
		if neighborhood_id.is_empty() or not summaries.has(neighborhood_id):
			continue

		var building_id := str(lot.get("building_type", ""))
		if building_id.is_empty():
			continue

		var visual_state := str(lot.get("visual_state", ""))
		if visual_state in ["degradado_abandonado", "interditado", "bloqueado"]:
			continue

		var building_data := get_building_data(building_id)
		if building_data.is_empty():
			continue

		var summary: Dictionary = summaries[neighborhood_id]
		var category := str(building_data.get("category", ""))
		var upt_used := int(building_data.get("upt_cost", lot.get("upt_occupied", 0)))
		summary["active_buildings"] = int(summary["active_buildings"]) + 1

		match category:
			"residential":
				var capacity := _calculate_residential_capacity(building_data, lot)
				var occupancy_factor := _calculate_lot_occupancy_factor(lot)
				summary["population_capacity"] = int(summary["population_capacity"]) + capacity
				summary["population"] = int(summary["population"]) + int(round(float(capacity) * occupancy_factor))
				summary["residential_upt"] = int(summary["residential_upt"]) + upt_used
			"commercial":
				summary["commercial_upt"] = int(summary["commercial_upt"]) + upt_used
			"tourism":
				summary["tourism_upt"] = int(summary["tourism_upt"]) + upt_used
			_:
				summary["service_demand_index"] = float(summary["service_demand_index"]) + 0.05

		summaries[neighborhood_id] = summary

	for neighborhood_id in summaries.keys():
		var summary: Dictionary = summaries[neighborhood_id]
		var population := int(summary["population"])
		var capacity := int(summary["population_capacity"])
		var base_demand := float(summary["market_demand"])
		var tourism_factor := float(summary["tourism_factor"])
		var commercial_upt := int(summary["commercial_upt"])
		var tourism_upt := int(summary["tourism_upt"])
		var active_buildings := int(summary["active_buildings"])
		var commercial_population_divisor: float = max(1.0, _get_rule_value(demand_rules, "commercial_population_divisor", 1000.0))
		var service_population_divisor: float = max(1.0, _get_rule_value(demand_rules, "service_population_divisor", 1200.0))
		var tourism_upt_weight: float = _get_rule_value(demand_rules, "tourism_upt_weight", 0.03)
		var commercial_service_weight: float = _get_rule_value(demand_rules, "commercial_upt_service_weight", 0.04)
		var population_growth_weight: float = _get_rule_value(urban_growth_rules, "population_growth_weight", 0.001)
		var active_building_growth_weight: float = _get_rule_value(urban_growth_rules, "active_building_growth_weight", 0.08)
		var commercial_upt_growth_weight: float = _get_rule_value(urban_growth_rules, "commercial_upt_growth_weight", 0.03)
		var tourism_upt_growth_weight: float = _get_rule_value(urban_growth_rules, "tourism_upt_growth_weight", 0.03)

		if capacity > 0:
			summary["occupancy_rate"] = _round_to(float(population) / float(capacity), 3)
		summary["commercial_demand_index"] = _round_to(base_demand + (float(population) / commercial_population_divisor) + (float(tourism_upt) * tourism_factor * tourism_upt_weight), 3)
		summary["service_demand_index"] = _round_to(base_demand + (float(population) / service_population_divisor) + (float(commercial_upt) * commercial_service_weight), 3)
		summary["urban_growth_score"] = _round_to(
			(float(population) * population_growth_weight)
			+ (float(active_buildings) * active_building_growth_weight)
			+ (float(commercial_upt) * commercial_upt_growth_weight)
			+ (float(tourism_upt) * tourism_upt_growth_weight),
			3
		)
		summaries[neighborhood_id] = summary

	regional_population = summaries.duplicate(true)
	var result := {
		"reason": reason,
		"regions": regional_population.duplicate(true)
	}
	EventBus.emit("regional_population_updated", result)
	return result

func recalculate_asset_revenues_from_regional_demand(reason: String = "manual") -> Dictionary:
	if regional_population.is_empty():
		recalculate_regional_population_demand("asset_revenue")

	var player_result := _recalculate_participant_asset_revenues(player)
	player = player_result.get("participant", player)

	var updated_npcs: Array[Dictionary] = []
	var updated_npc_assets := 0
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_result := _recalculate_participant_asset_revenues(npc)
		updated_npcs.append(npc_result.get("participant", npc))
		updated_npc_assets += int(npc_result.get("updated_assets", 0))
	npcs = updated_npcs

	var result := {
		"reason": reason,
		"player_updated_assets": int(player_result.get("updated_assets", 0)),
		"npc_updated_assets": updated_npc_assets
	}
	EventBus.emit("asset_revenues_recalculated", result)
	return result

func get_region_upt_summary(neighborhood_id: String) -> Dictionary:
	ensure_map_lots_initialized()
	var neighborhood := get_neighborhood_data(neighborhood_id)
	var summary := {
		"neighborhood_id": neighborhood_id,
		"neighborhood_name": neighborhood.get("name", neighborhood_id),
		"location_class": neighborhood.get("location_class", ""),
		"regional_vocation": neighborhood.get("vocation", ""),
		"zone": neighborhood.get("zone", ""),
		"lot_count": 0,
		"available_lots": 0,
		"blocked_lots": 0,
		"owned_lots": 0,
		"upt_total": 0,
		"upt_occupied": 0,
		"upt_available": 0
	}

	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("neighborhood_id", "")) != neighborhood_id:
			continue

		var status := str(lot.get("status", ""))
		var upt_capacity := int(lot.get("upt_capacity", 0))
		var upt_occupied := int(lot.get("upt_occupied", 0))
		summary["lot_count"] = int(summary["lot_count"]) + 1
		summary["upt_total"] = int(summary["upt_total"]) + upt_capacity
		summary["upt_occupied"] = int(summary["upt_occupied"]) + upt_occupied
		if status == "available":
			summary["available_lots"] = int(summary["available_lots"]) + 1
		elif status == "blocked":
			summary["blocked_lots"] = int(summary["blocked_lots"]) + 1
		elif status == "owned":
			summary["owned_lots"] = int(summary["owned_lots"]) + 1

	summary["upt_available"] = int(summary["upt_total"]) - int(summary["upt_occupied"])
	return summary

func get_all_region_upt_summaries() -> Dictionary:
	ensure_map_lots_initialized()
	var summaries := {}
	for neighborhood_id in neighborhoods.keys():
		var summary := get_region_upt_summary(str(neighborhood_id))
		if int(summary.get("lot_count", 0)) > 0:
			summaries[neighborhood_id] = summary
	return summaries

func get_map_upt_summary() -> Dictionary:
	ensure_map_lots_initialized()
	var summary := {
		"lot_count": 0,
		"available_lots": 0,
		"blocked_lots": 0,
		"owned_lots": 0,
		"upt_total": 0,
		"upt_occupied": 0,
		"upt_available": 0
	}

	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		var status := str(lot.get("status", ""))
		var upt_capacity := int(lot.get("upt_capacity", 0))
		var upt_occupied := int(lot.get("upt_occupied", 0))
		summary["lot_count"] = int(summary["lot_count"]) + 1
		summary["upt_total"] = int(summary["upt_total"]) + upt_capacity
		summary["upt_occupied"] = int(summary["upt_occupied"]) + upt_occupied
		if status == "available":
			summary["available_lots"] = int(summary["available_lots"]) + 1
		elif status == "blocked":
			summary["blocked_lots"] = int(summary["blocked_lots"]) + 1
		elif status == "owned":
			summary["owned_lots"] = int(summary["owned_lots"]) + 1

	summary["upt_available"] = int(summary["upt_total"]) - int(summary["upt_occupied"])
	return summary

func unlock_next_lots_for_region(neighborhood_id: String, count: int = 3) -> Array[String]:
	ensure_map_lots_initialized()
	if count <= 0:
		return []

	var blocked_lots: Array[Dictionary] = []
	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("neighborhood_id", "")) == neighborhood_id and str(lot.get("status", "")) == "blocked":
			blocked_lots.append(lot.duplicate(true))

	blocked_lots.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("price", 0.0)) < float(b.get("price", 0.0))
	)

	var unlocked: Array[String] = []
	for lot in blocked_lots:
		if unlocked.size() >= count:
			break
		var lot_id := str(lot.get("lot_id", ""))
		if lot_id.is_empty():
			continue
		lot["status"] = "available"
		map_lots[lot_id] = lot.duplicate(true)
		unlocked.append(lot_id)

	return unlocked

func manifest_interest_in_lot(lot_id: String, participant_id: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	var lot := get_lot_state(lot_id)
	if lot.is_empty():
		return {"unlocked": false, "reason": "Lote inexistente.", "lot_id": lot_id}
	if str(lot.get("status", "")) != "blocked":
		return {"unlocked": false, "reason": "Lote nao esta bloqueado.", "lot_id": lot_id}

	var neighborhood_id := str(lot.get("neighborhood_id", ""))
	var reputation_required := _get_unlock_reputation_requirement(str(lot.get("location_class", "C")))
	var participant := player
	if participant_id != "player":
		participant = _get_npc_by_id(participant_id)
	var institutional_reputation := float(participant.get("reputation", {}).get("institutional", 0.0))

	if institutional_reputation < reputation_required:
		return {
			"unlocked": false,
			"reason": "Reputacao institucional insuficiente.",
			"required_reputation": reputation_required,
			"current_reputation": institutional_reputation,
			"lot_id": lot_id
		}

	lot["status"] = "available"
	map_lots[lot_id] = lot.duplicate(true)
	return {
		"unlocked": true,
		"unlocked_lots": [lot_id],
		"lot_id": lot_id,
		"neighborhood_id": neighborhood_id
	}

func calculate_land_price(neighborhood: Dictionary, lot_type_id: String) -> float:
	var lot_data := get_upt_lot_data(lot_type_id)
	var upt_capacity := float(lot_data.get("upt_value", 2.0))
	var area_m2 := upt_capacity * 18.0
	var price_m2 := float(neighborhood.get("price_m2", 3500.0))
	var demand := float(neighborhood.get("market_demand", 1.0))
	var class_factor := _get_location_class_factor(str(neighborhood.get("location_class", "C")))
	return round(price_m2 * area_m2 * demand * class_factor)

func _get_neighborhood_for_lot(grid_x: int, grid_z: int, grid_depth: int) -> Dictionary:
	var ordered := _get_neighborhood_rows_by_access_order()
	if ordered.is_empty():
		return {}
	var index := (grid_x * grid_depth + grid_z) % ordered.size()
	return ordered[index]

func _get_neighborhood_rows_by_access_order() -> Array[Dictionary]:
	var ordered: Array[Dictionary] = []
	for location_class in ["D", "C", "B", "A", "S"]:
		for row in neighborhood_rows:
			if str(row.get("location_class", "")) == location_class:
				ordered.append(row)
	return ordered

func _select_lot_type_for_neighborhood(neighborhood: Dictionary, grid_x: int, grid_z: int) -> String:
	var location_class := str(neighborhood.get("location_class", "C"))
	var variation := (grid_x + grid_z) % 4
	match location_class:
		"S":
			if variation == 0:
				return "lot_strategic"
			return "lot_large"
		"A":
			if variation <= 1:
				return "lot_medium"
			return "lot_large"
		"B":
			if variation == 0:
				return "lot_medium"
			return "lot_small"
		"C":
			if variation == 0:
				return "lot_medium"
			return "lot_small"
		"D":
			if variation == 0:
				return "lot_small"
			return "lot_micro"
	return "lot_small"

func _get_location_class_factor(location_class: String) -> float:
	match location_class:
		"S":
			return 1.55
		"A":
			return 1.25
		"B":
			return 1.0
		"C":
			return 0.85
		"D":
			return 0.65
	return 1.0

func _calculate_residential_capacity(building_data: Dictionary, lot: Dictionary) -> int:
	var base_area_m2 := float(building_data.get("base_area_m2", 0.0))
	var upt_used: int = max(1, int(building_data.get("upt_cost", lot.get("upt_occupied", 1))))
	var area_per_unit: float = max(1.0, _get_rule_value(population_rules, "area_per_residential_unit_m2", 45.0))
	var people_per_unit: int = max(1, int(_get_rule_value(population_rules, "people_per_unit", 4.0)))
	var units: int = max(1, int(round(base_area_m2 / area_per_unit)))
	return max(1, units * people_per_unit * upt_used)

func _calculate_lot_occupancy_factor(lot: Dictionary) -> float:
	var demand := float(lot.get("market_demand", 1.0))
	var class_factor := _get_location_class_factor(str(lot.get("location_class", "C")))
	var visual_state := str(lot.get("visual_state", ""))
	var visual_factor := 1.0
	for rule in occupancy_rules.values():
		if typeof(rule) != TYPE_DICTIONARY:
			continue
		if str(rule.get("visual_state", "")) == visual_state:
			visual_factor = float(rule.get("occupancy_factor", visual_factor))
			break

	var max_occupancy_rate := _get_rule_value(population_rules, "max_occupancy_rate", 0.98)
	return clamp(demand * class_factor * visual_factor, 0.0, max_occupancy_rate)

func _round_to(value: float, decimals: int) -> float:
	var multiplier := pow(10.0, float(decimals))
	return round(value * multiplier) / multiplier

func _get_rule_value(rules: Dictionary, rule_id: String, fallback: float) -> float:
	var rule: Dictionary = rules.get(rule_id, {})
	if rule.is_empty():
		return fallback
	return float(rule.get("value", fallback))

func _participant_has_active_construction(participant_id: String) -> bool:
	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("owner_id", "")) != participant_id:
			continue
		if str(lot.get("status", "")) == "under_construction":
			return true
	return false

func _find_npc_owned_empty_lot_construction_plan(npc: Dictionary) -> Dictionary:
	var npc_id: String = str(npc.get("id", ""))
	var npc_cash: float = float(npc.get("cash", 0.0))
	var building_ids: Array[String] = _get_npc_preferred_building_ids(str(npc.get("personality_id", "")))
	var best_plan: Dictionary = {}
	var best_score: float = -1.0

	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("owner_id", "")) != npc_id:
			continue
		if str(lot.get("status", "")) != "owned":
			continue
		if not str(lot.get("building_type", "")).is_empty():
			continue
		if not str(lot.get("planned_building_type", "")).is_empty():
			continue

		var lot_capacity: int = int(lot.get("upt_capacity", 0))
		for building_id in building_ids:
			var building_data: Dictionary = get_building_data(building_id)
			if building_data.is_empty():
				continue
			if int(building_data.get("upt_cost", 0)) > lot_capacity:
				continue

			var construction_cost: float = float(building_data.get("cost", 0.0))
			if construction_cost <= 0.0 or construction_cost > npc_cash * 0.75:
				continue

			var score: float = _score_npc_lot_building_fit(npc, lot, building_data)
			if score > best_score:
				best_score = score
				best_plan = {
					"lot_id": str(lot.get("lot_id", "")),
					"building_id": building_id,
					"score": score,
					"construction_cost": construction_cost
				}

	return best_plan

func _find_npc_simple_auction_plan(npc: Dictionary) -> Dictionary:
	var npc_cash: float = float(npc.get("cash", 0.0))
	var building_ids: Array[String] = _get_npc_preferred_building_ids(str(npc.get("personality_id", "")))
	var best_plan: Dictionary = {}
	var best_score: float = -1.0

	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue
		if str(lot.get("status", "")) != "available":
			continue

		var lot_price: float = float(lot.get("price", 0.0))
		var lot_capacity: int = int(lot.get("upt_capacity", 0))
		var bid_limit: float = _get_npc_auction_bid_limit(npc, lot)
		if bid_limit < lot_price or lot_price > npc_cash * 0.60:
			continue

		for building_id in building_ids:
			var building_data: Dictionary = get_building_data(building_id)
			if building_data.is_empty():
				continue
			if int(building_data.get("upt_cost", 0)) > lot_capacity:
				continue

			var construction_cost: float = float(building_data.get("cost", 0.0))
			var total_commitment: float = lot_price + construction_cost
			if total_commitment <= 0.0 or total_commitment > npc_cash * 0.75:
				continue

			var score: float = _score_npc_lot_building_fit(npc, lot, building_data)
			if score > best_score:
				best_score = score
				best_plan = {
					"lot_id": str(lot.get("lot_id", "")),
					"building_id": building_id,
					"score": score,
					"bid_amount": lot_price,
					"bid_limit": bid_limit,
					"total_commitment": total_commitment
				}

	return best_plan

func _get_npc_preferred_building_ids(personality_id: String) -> Array[String]:
	match personality_id:
		"turistico_hoteleiro":
			return ["pousada_simples", "hotel_pequeno", "loja_pequena", "casa_simples"]
		"empresarial", "gestor_organizado":
			return ["loja_pequena", "mercado_bairro", "sala_comercial", "casa_simples"]
		"imobiliario_patrimonialista", "conservador", "especulador":
			return ["casa_simples", "casa_media", "apartamento_medio", "kitnet_simples"]
		"agressivo_leiloes", "problematico_legal":
			return ["loja_pequena", "casa_simples", "sala_comercial"]
		_:
			return ["casa_simples", "loja_pequena", "kitnet_simples"]

func _score_npc_lot_building_fit(npc: Dictionary, lot: Dictionary, building_data: Dictionary) -> float:
	var score: float = float(lot.get("market_demand", 1.0))
	score += _get_location_class_factor(str(lot.get("location_class", "C"))) * 0.5

	var personality_id: String = str(npc.get("personality_id", ""))
	var category: String = str(building_data.get("category", ""))
	var vocation: String = str(lot.get("regional_vocation", ""))

	if personality_id == "turistico_hoteleiro" and category == "tourism":
		score += float(lot.get("tourism_factor", 1.0))
	if personality_id == "imobiliario_patrimonialista" and category == "residential":
		score += 0.6
	if personality_id in ["empresarial", "gestor_organizado"] and category == "commercial":
		score += 0.6
	if category == "tourism" and vocation.contains("tur"):
		score += 0.5
	if category == "commercial" and vocation.contains("comercial"):
		score += 0.3
	if category == "residential" and vocation.contains("residencial"):
		score += 0.3

	return score

func _recalculate_participant_asset_revenues(participant: Dictionary) -> Dictionary:
	var updated := participant.duplicate(true)
	var assets: Array = updated.get("assets", [])
	var updated_assets := 0

	for index in range(assets.size()):
		var asset_data = assets[index]
		if typeof(asset_data) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = asset_data.duplicate(true)
		var building_id := str(asset.get("building_type", ""))
		if building_id.is_empty():
			continue

		var building_data := get_building_data(building_id)
		if building_data.is_empty():
			continue

		var base_revenue := float(asset.get("base_monthly_revenue", building_data.get("monthly_revenue", 0.0)))
		var monthly_cost := float(asset.get("monthly_cost", building_data.get("monthly_cost", 0.0)))
		var demand_factor := _calculate_asset_revenue_demand_factor(asset, building_data)
		var maturity_factor := _calculate_asset_maturity_revenue_factor(asset)
		var adjusted_revenue := _round_to(base_revenue * demand_factor * maturity_factor, 2)

		asset["base_monthly_revenue"] = base_revenue
		asset["demand_revenue_factor"] = demand_factor
		asset["maturity_revenue_factor"] = maturity_factor
		asset["monthly_revenue"] = adjusted_revenue
		asset["monthly_cost"] = monthly_cost
		asset["monthly_income"] = adjusted_revenue - monthly_cost
		asset = _advance_asset_maturity(asset)
		assets[index] = asset
		updated_assets += 1

		var lot_id := str(asset.get("landplot_id", ""))
		if not lot_id.is_empty() and map_lots.has(lot_id):
			var lot: Dictionary = map_lots.get(lot_id, {}).duplicate(true)
			lot["monthly_revenue"] = adjusted_revenue
			lot["monthly_cost"] = monthly_cost
			lot["monthly_income"] = adjusted_revenue - monthly_cost
			lot["demand_revenue_factor"] = demand_factor
			lot["maturity_revenue_factor"] = maturity_factor
			lot["business_maturity"] = float(asset.get("business_maturity", 100.0))
			map_lots[lot_id] = lot.duplicate(true)

	updated["assets"] = assets
	updated = Participant.refresh_financials(updated)
	return {
		"participant": updated,
		"updated_assets": updated_assets
	}

func _calculate_asset_revenue_demand_factor(asset: Dictionary, building_data: Dictionary) -> float:
	var category := str(building_data.get("category", ""))
	if category != "commercial":
		return 1.0

	var neighborhood_id := str(asset.get("neighborhood_id", ""))
	var summary: Dictionary = regional_population.get(neighborhood_id, {})
	if summary.is_empty():
		return 1.0

	var demand_index: float = float(summary.get("commercial_demand_index", summary.get("market_demand", 1.0)))
	var upt_used: int = max(1, int(asset.get("upt_occupied", building_data.get("upt_cost", 1))))
	var required_per_upt: float = max(0.1, _get_rule_value(demand_rules, "common_business_required_demand_per_upt", 1.0))
	var required_demand: float = float(upt_used) * required_per_upt
	var min_factor: float = _get_rule_value(demand_rules, "empty_region_min_revenue_factor", 0.15)
	var max_factor: float = _get_rule_value(demand_rules, "full_demand_max_revenue_factor", 1.25)
	return _round_to(clamp(demand_index / required_demand, min_factor, max_factor), 3)

func _calculate_asset_maturity_revenue_factor(asset: Dictionary) -> float:
	var maturity_months: int = int(asset.get("maturity_months", 0))
	if maturity_months <= 0:
		return 1.0
	var maturity: float = clamp(float(asset.get("business_maturity", 100.0)), 0.0, 100.0)
	return _round_to(0.30 + (maturity / 100.0) * 0.85, 3)

func _advance_asset_maturity(asset: Dictionary) -> Dictionary:
	var updated := asset.duplicate(true)
	var maturity_months: int = int(updated.get("maturity_months", 0))
	if maturity_months <= 0:
		updated["business_maturity"] = 100.0
		return updated

	var maturity: float = float(updated.get("business_maturity", 0.0))
	if maturity >= 100.0:
		updated["business_maturity"] = 100.0
		return updated

	var monthly_gain: float = 100.0 / float(maturity_months)
	updated["business_maturity"] = min(100.0, maturity + monthly_gain)
	return updated

func _get_unlock_reputation_requirement(location_class: String) -> float:
	match location_class:
		"S":
			return 70.0
		"A":
			return 40.0
		"B":
			return 10.0
		"C":
			return 0.0
		"D":
			return -25.0
	return 0.0

func _create_land_asset(lot: Dictionary) -> Dictionary:
	return {
		"id": str(lot.get("lot_id", "")),
		"type": "land",
		"neighborhood_id": str(lot.get("neighborhood_id", "")),
		"location_class": str(lot.get("location_class", "")),
		"regional_vocation": str(lot.get("regional_vocation", "")),
		"lot_type_id": str(lot.get("lot_type_id", "")),
		"upt_capacity": int(lot.get("upt_capacity", 0)),
		"upt_occupied": int(lot.get("upt_occupied", 0)),
		"market_value": float(lot.get("price", 0.0)),
		"monthly_revenue": 0.0,
		"monthly_cost": 0.0,
		"monthly_income": 0.0
	}

func _create_building_asset(asset_id: String, lot: Dictionary, building_data: Dictionary) -> Dictionary:
	return {
		"id": asset_id,
		"type": "building",
		"building_type": str(building_data.get("id", lot.get("building_type", ""))),
		"category": str(building_data.get("category", "")),
		"business_size": str(building_data.get("business_size", "pequeno")),
		"asset_level": int(building_data.get("asset_level", 1)),
		"requires_accountant": bool(building_data.get("requires_accountant", false)),
		"maturity_months": int(building_data.get("maturity_months", 0)),
		"business_maturity": float(building_data.get("initial_maturity", 100.0)),
		"base_failure_risk": float(building_data.get("base_failure_risk", 0.0)),
		"landplot_id": str(lot.get("lot_id", "")),
		"neighborhood_id": str(lot.get("neighborhood_id", "")),
		"location_class": str(lot.get("location_class", "")),
		"regional_vocation": str(lot.get("regional_vocation", "")),
		"upt_capacity": int(lot.get("upt_capacity", 0)),
		"upt_occupied": int(lot.get("upt_occupied", 0)),
		"market_value": float(building_data.get("market_value", 0.0)),
		"base_monthly_revenue": float(building_data.get("monthly_revenue", 0.0)),
		"demand_revenue_factor": 1.0,
		"maturity_revenue_factor": _calculate_asset_maturity_revenue_factor({
			"maturity_months": int(building_data.get("maturity_months", 0)),
			"business_maturity": float(building_data.get("initial_maturity", 100.0))
		}),
		"monthly_revenue": float(building_data.get("monthly_revenue", 0.0)),
		"monthly_cost": float(building_data.get("monthly_cost", 0.0)),
		"monthly_income": float(building_data.get("monthly_income", 0.0))
	}

func _get_participant_by_id(participant_id: String) -> Dictionary:
	if participant_id == "player":
		return player
	return _get_npc_by_id(participant_id)

func _set_participant_by_id(participant_id: String, participant: Dictionary) -> void:
	if participant_id == "player":
		player = Participant.refresh_financials(participant)
		return

	for index in range(npcs.size()):
		if str(npcs[index].get("id", "")) == participant_id:
			npcs[index] = Participant.refresh_financials(participant)
			return

func _get_npc_auction_bid_limit(npc: Dictionary, lot: Dictionary) -> float:
	var lot_price := float(lot.get("price", 0.0))
	var cash := float(npc.get("cash", 0.0))
	var personality_id := str(npc.get("personality_id", ""))
	var multiplier := 1.0

	match personality_id:
		"agressivo_leiloes":
			multiplier = 1.35
		"imobiliario_patrimonialista":
			multiplier = 1.25
		"especulador":
			multiplier = 1.18
		"concessionario_infraestrutura":
			multiplier = 1.12
		"gestor_organizado", "empresarial":
			multiplier = 1.10
		"turistico_hoteleiro":
			multiplier = 1.08
		"investidor", "institucional":
			multiplier = 1.05
		"conservador", "filantropo":
			multiplier = 0.95
		"problematico_legal":
			multiplier = 1.15

	var location_class := str(lot.get("location_class", "C"))
	match location_class:
		"S":
			multiplier += 0.18
		"A":
			multiplier += 0.12
		"B":
			multiplier += 0.06
		"D":
			multiplier -= 0.08

	var vocation := str(lot.get("regional_vocation", ""))
	if personality_id == "turistico_hoteleiro" and vocation.contains("tur"):
		multiplier += 0.18
	if personality_id == "imobiliario_patrimonialista" and vocation.contains("residencial"):
		multiplier += 0.12
	if personality_id == "concessionario_infraestrutura" and vocation.contains("logistica"):
		multiplier += 0.10

	var max_cash_commitment := cash * 0.65
	return min(max_cash_commitment, lot_price * multiplier)

func _get_public_land_auction_duration_days(lot: Dictionary) -> int:
	var location_class := str(lot.get("location_class", "C"))
	match location_class:
		"S":
			return 3
		"A":
			return 2
		_:
			return 1

func _normalize_lot_visual_state(lot: Dictionary) -> String:
	var current := str(lot.get("visual_state", ""))
	if _is_valid_visual_state(current):
		return current

	return _get_default_lot_visual_state(
		str(lot.get("status", "")),
		str(lot.get("building_type", "")),
		str(lot.get("planned_building_type", ""))
	)

func _is_valid_visual_state(visual_state: String) -> bool:
	return visual_state in [
		"terreno_vazio",
		"obra_em_andamento",
		"ativo_concluido",
		"premium_reformado",
		"degradado_abandonado",
		"em_leilao_publico",
		"em_leilao_privado",
		"em_leilao_privado_aguardando_vendedor",
		"em_leilao_forcado",
		"em_leilao_concessao",
		"interditado",
		"em_recuperacao",
		"bloqueado"
	]

func _get_default_lot_visual_state(status: String, building_id: String, planned_building_id: String) -> String:
	match status:
		"blocked":
			return "bloqueado"
		"in_auction":
			return "em_leilao_publico"
		"under_construction":
			return "obra_em_andamento"

	if not planned_building_id.is_empty():
		return "obra_em_andamento"
	if not building_id.is_empty():
		return "ativo_concluido"
	return "terreno_vazio"

func _create_auction_id(lot_id: String) -> String:
	var normalized_lot_id := lot_id.to_lower()
	return "auction_%s_%04d" % [normalized_lot_id, auctions.size() + 1]

func _get_npc_by_id(npc_id: String) -> Dictionary:
	for npc in npcs:
		if str(npc.get("id", "")) == npc_id:
			return npc
	return {}
