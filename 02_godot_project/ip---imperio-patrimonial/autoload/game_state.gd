extends Node

const AssetRevenueProcessor := preload("res://scripts/core/asset_revenue_processor.gd")
const AnnualCycleProcessor := preload("res://scripts/core/annual_cycle_processor.gd")
const AuctionProcessor := preload("res://scripts/core/auction_processor.gd")
const BankFlowProcessor := preload("res://scripts/core/bank_flow_processor.gd")
const BankProcessor := preload("res://scripts/core/bank_processor.gd")
const Calendar := preload("res://scripts/core/calendar.gd")
const ConstructionProcessor := preload("res://scripts/core/construction_processor.gd")
const DataTableLoader := preload("res://scripts/core/data_table_loader.gd")
const EconomyProcessor := preload("res://scripts/core/economy_processor.gd")
const ProfessionalProcessor := preload("res://scripts/professionals/professional_processor.gd")
const EventCatalog := preload("res://scripts/core/event_catalog.gd")
const GovernanceProcessor := preload("res://scripts/core/governance_processor.gd")
const MapState := preload("res://scripts/map/map_state.gd")
const MonthlyCycleProcessor := preload("res://scripts/core/monthly_cycle_processor.gd")
const NpcActionExecutor := preload("res://scripts/npcs/npc_action_executor.gd")
const NpcCatalog := preload("res://scripts/npcs/npc_catalog.gd")
const NpcDecisionProcessor := preload("res://scripts/npcs/npc_decision_processor.gd")
const Participant := preload("res://scripts/participants/participant.gd")
const PopulationSystem := preload("res://scripts/population/population_system.gd")
const PopulationNewsConnector := preload("res://scripts/population/population_news_connector.gd")
const PropertyCatalogProcessor := preload("res://scripts/core/property_catalog_processor.gd")
const RegionUnlockProcessor := preload("res://scripts/map/region_unlock_processor.gd")
const TerrainProcessor := preload("res://scripts/core/terrain_processor.gd")

const PROPERTY_TYPES_CSV := "res://data/balance/property_types.csv"
const STOCKS_CSV := "res://data/balance/stocks.csv"
const RENT_RULES_CSV := "res://data/balance/rent_rules.csv"
const UPT_CSV := "res://data/balance/upt.csv"
const NEIGHBORHOODS_CSV := "res://data/balance/neighborhoods.csv"
const POPULATION_RULES_CSV := "res://data/balance/population_rules.csv"
const DEMAND_RULES_CSV := "res://data/balance/demand_rules.csv"
const OCCUPANCY_RULES_CSV := "res://data/balance/occupancy_rules.csv"
const URBAN_GROWTH_RULES_CSV := "res://data/balance/urban_growth_rules.csv"
const JOBS_RULES_CSV := "res://data/balance/jobs_rules.csv"
const CREDIT_RULES_CSV := "res://data/balance/credit_rules.csv"
const DECAY_RULES_CSV := "res://data/balance/decay_rules.csv"
const TAX_RULES_CSV := "res://data/balance/tax_rules.csv"
const GOVERNANCE_RULES_CSV := "res://data/balance/governance_rules.csv"
const PROFESSIONAL_TYPES_CSV := "res://data/balance/professional_types.csv"
const REGION_ADJACENCY_CSV := "res://data/balance/region_adjacency.csv"
const REGION_UNLOCK_RULES_CSV := "res://data/balance/region_unlock_rules.csv"
const REGION_UPT_DISTRIBUTION_CSV := "res://data/balance/region_upt_distribution.csv"
const ROAD_INFRASTRUCTURE_CSV := "res://data/balance/road_infrastructure.csv"
const DEFAULT_MAP_GRID_WIDTH := 50
const DEFAULT_MAP_GRID_DEPTH := 40
const MAP_REFERENCE_UPT := 11000

var game_name: String = "IP — Império Patrimonial"
var current_day: int = 1
var current_month: int = 1
var current_year: int = 1

var player: Dictionary = {}
var npcs: Array[Dictionary] = []
var map_lots: Dictionary = {}
var auctions: Dictionary = {}
var regional_population: Dictionary = {}
var region_unlock_projects: Dictionary = {}

var _player_cash_fallback: float = 250000.0
var _player_net_worth_fallback: float = 250000.0
var _player_monthly_income_fallback: float = 0.0
var _population_news_connector: PopulationNewsConnector = null

# Configurações
var autosave_enabled: bool = true
var autosave_path: String = "user://autosave.json"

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
				_sync_active_npcs_for_player_level()

var building_types: Dictionary = {}
var stock_types: Dictionary = {}
var rent_rules: Dictionary = {}
var upt_lot_types: Dictionary = {}
var neighborhoods: Dictionary = {}
var neighborhood_rows: Array[Dictionary] = []
var region_upt_distribution: Dictionary = {}
var road_infrastructure: Dictionary = {}
var population_rules: Dictionary = {}
var demand_rules: Dictionary = {}
var occupancy_rules: Dictionary = {}
var urban_growth_rules: Dictionary = {}
var jobs_rules: Dictionary = {}
var decay_rules: Dictionary = {}
var tax_rules: Dictionary = {}
var credit_rules: Dictionary = {}
var governance_rules: Dictionary = {}
var professional_types: Dictionary = {}
var region_adjacency_rows: Array[Dictionary] = []
var region_unlock_rules: Dictionary = {}

func _ready() -> void:
	_initialize_participants()
	load_balance_data()
	_init_population_news()
	EventBus.emit(EventCatalog.GAME_STARTED, get_state_snapshot())

func _initialize_participants() -> void:
	if player.is_empty():
		player = Participant.create_player(_player_cash_fallback, _player_monthly_income_fallback, _player_net_worth_fallback)
		player = Participant.refresh_financials(player)
	if npcs.is_empty():
		npcs = NpcCatalog.load_active_npcs_for_player_level(get_player_level())
	else:
		_sync_active_npcs_for_player_level()
	_ensure_participant_visual_identities()

func load_balance_data() -> void:
	rent_rules = DataTableLoader.load_csv_dictionary(RENT_RULES_CSV, "id")
	upt_lot_types = DataTableLoader.load_csv_dictionary(UPT_CSV, "id")
	neighborhood_rows = DataTableLoader.load_csv_rows(NEIGHBORHOODS_CSV)
	region_upt_distribution = DataTableLoader.load_csv_dictionary(REGION_UPT_DISTRIBUTION_CSV, "neighborhood_id")
	road_infrastructure = DataTableLoader.load_csv_dictionary(ROAD_INFRASTRUCTURE_CSV, "neighborhood_id")
	_apply_region_upt_distribution_to_neighborhoods()
	_apply_road_infrastructure_to_neighborhoods()
	neighborhoods = DataTableLoader.rows_to_dictionary(neighborhood_rows, "id")
	population_rules = DataTableLoader.load_csv_dictionary(POPULATION_RULES_CSV, "id")
	demand_rules = DataTableLoader.load_csv_dictionary(DEMAND_RULES_CSV, "id")
	occupancy_rules = DataTableLoader.load_csv_dictionary(OCCUPANCY_RULES_CSV, "id")
	urban_growth_rules = DataTableLoader.load_csv_dictionary(URBAN_GROWTH_RULES_CSV, "id")
	jobs_rules = DataTableLoader.load_csv_dictionary(JOBS_RULES_CSV, "id")
	decay_rules = DataTableLoader.load_csv_dictionary(DECAY_RULES_CSV, "id")
	tax_rules = DataTableLoader.load_csv_dictionary(TAX_RULES_CSV, "id")
	credit_rules = BankProcessor._get_rules()
	governance_rules = DataTableLoader.load_csv_dictionary(GOVERNANCE_RULES_CSV, "id")
	professional_types = ProfessionalProcessor.load_professional_types()
	region_adjacency_rows = DataTableLoader.load_csv_rows(REGION_ADJACENCY_CSV)
	region_unlock_rules = DataTableLoader.load_csv_dictionary(REGION_UNLOCK_RULES_CSV, "id")
	building_types = PropertyCatalogProcessor.load_property_types(PROPERTY_TYPES_CSV, tax_rules)
	stock_types = DataTableLoader.load_csv_dictionary(STOCKS_CSV, "ticker")

	if building_types.is_empty():
		push_error("Nenhum imóvel carregado de %s" % PROPERTY_TYPES_CSV)

	if stock_types.is_empty():
		push_error("Nenhuma ação carregada de %s" % STOCKS_CSV)

	if credit_rules.is_empty():
		push_error("Nenhuma regra de crédito carregada de %s" % CREDIT_RULES_CSV)

	if upt_lot_types.is_empty():
		push_error("Nenhuma regra de UPT carregada de %s" % UPT_CSV)

	if neighborhoods.is_empty():
		push_error("Nenhum bairro carregado de %s" % NEIGHBORHOODS_CSV)

	if region_unlock_rules.is_empty():
		push_error("Nenhuma regra de desbloqueio regional carregada de %s" % REGION_UNLOCK_RULES_CSV)

	if road_infrastructure.is_empty():
		push_error("Nenhuma regra de malha viária carregada de %s" % ROAD_INFRASTRUCTURE_CSV)

	ensure_map_lots_initialized()

func _apply_region_upt_distribution_to_neighborhoods() -> void:
	if region_upt_distribution.is_empty():
		return

	for index in range(neighborhood_rows.size()):
		var row: Dictionary = neighborhood_rows[index].duplicate(true)
		var neighborhood_id := str(row.get("id", ""))
		var distribution: Dictionary = region_upt_distribution.get(neighborhood_id, {})
		if distribution.is_empty():
			continue
		row["upt_total_reference"] = int(distribution.get("upt_total", 0))
		row["playable_lots_reference"] = int(distribution.get("playable_lots", 0))
		row["construction_min_reference"] = int(distribution.get("construction_min", 0))
		row["construction_max_reference"] = int(distribution.get("construction_max", 0))
		neighborhood_rows[index] = row

func _apply_road_infrastructure_to_neighborhoods() -> void:
	if road_infrastructure.is_empty():
		return

	for index in range(neighborhood_rows.size()):
		var row: Dictionary = neighborhood_rows[index].duplicate(true)
		var neighborhood_id := str(row.get("id", ""))
		var road_data: Dictionary = road_infrastructure.get(neighborhood_id, {})
		if road_data.is_empty():
			continue
		row["road_access"] = str(road_data.get("road_access", "local"))
		row["street_quality"] = int(road_data.get("street_quality", 50))
		row["main_access"] = int(road_data.get("main_access", 0))
		row["local_road_type"] = str(road_data.get("local_road_type", "rua_simples"))
		row["main_road_type"] = str(road_data.get("main_road_type", "avenida"))
		row["unlock_road_type"] = str(road_data.get("unlock_road_type", "rua_simples"))
		row["logistics_access"] = int(road_data.get("logistics_access", 0))
		neighborhood_rows[index] = row

func get_game_date_text() -> String:
	return Calendar.format_date(current_day, current_month, current_year)

func advance_day() -> Dictionary:
	_emit_day_started()
	var calendar_result := _advance_calendar_day()
	var month_changed: bool = bool(calendar_result["month_changed"])
	var year_changed: bool = bool(calendar_result["year_changed"])

	var construction_progress_result := _process_daily_construction_progress()
	var completed_constructions: Array = construction_progress_result.get("completed", [])
	var finalized_auctions := _process_auction_deadlines()
	var completed_region_unlocks := _process_region_unlock_projects()
	_emit_daily_domain_events(construction_progress_result, finalized_auctions)

	var monthly_cycle_result := _empty_monthly_cycle_result()
	if month_changed:
		monthly_cycle_result = _process_monthly_game_cycle()

	var annual_cycle_result := {}
	if year_changed:
		annual_cycle_result = _process_annual_game_cycle(
			completed_constructions,
			finalized_auctions,
			completed_region_unlocks
		)

	_emit_day_finished(month_changed, year_changed)

	return {
		"month_changed": month_changed,
		"year_changed": year_changed,
		"monthly_result": monthly_cycle_result.get("monthly_result", 0.0),
		"income_received": monthly_cycle_result.get("income_received", 0.0),
		"expense_paid": monthly_cycle_result.get("expense_paid", 0.0),
		"completed_constructions": completed_constructions,
		"finalized_auctions": finalized_auctions,
		"completed_region_unlocks": completed_region_unlocks,
		"npc_actions": monthly_cycle_result.get("npc_actions", []),
		"annual_result": annual_cycle_result
	}

func _emit_day_started() -> void:
	EventBus.emit(EventCatalog.DAY_STARTED, {
		"date": get_game_date_text(),
		"day": current_day,
		"month": current_month,
		"year": current_year
	})

func _advance_calendar_day() -> Dictionary:
	var calendar_result := Calendar.advance_day(current_day, current_month, current_year)
	current_day = int(calendar_result["day"])
	current_month = int(calendar_result["month"])
	current_year = int(calendar_result["year"])
	return calendar_result

func _process_daily_construction_progress() -> Dictionary:
	var construction_result := ConstructionProcessor.process_construction_progress(map_lots, building_types)
	var construction_updated_lots: Dictionary = construction_result.get("updated_lots", {})
	for lot_id in construction_updated_lots:
		map_lots[lot_id] = construction_updated_lots[lot_id]

	var completed_constructions: Array = construction_result.get("completed", [])
	for completed in completed_constructions:
		_apply_completed_construction(completed)
	construction_result["completed"] = completed_constructions
	return construction_result

func _apply_completed_construction(completed: Dictionary) -> void:
	var lot_id := str(completed.get("lot_id", ""))
	if not lot_id.is_empty() and completed.has("lot"):
		map_lots[lot_id] = completed["lot"]
		_finalize_linked_lots_for_completed_construction(lot_id, completed["lot"])

	var participant_id := str(completed.get("participant_id", ""))
	var building_id := str(completed.get("building_id", ""))
	if participant_id.is_empty() or building_id.is_empty():
		return

	var participant := _get_participant_by_id(participant_id)
	var building_data := get_building_data(building_id)
	if participant.is_empty() or building_data.is_empty():
		return

	var asset_id := "%s_%s" % [lot_id, building_id]
	var building_asset := ConstructionProcessor.create_building_asset(asset_id, completed.get("lot", {}), building_data)
	var updated_participant := Participant.add_asset(participant, building_asset)
	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction("construction", -completed.get("cost", 0.0), "Construcao %s em %s" % [str(building_data.get("name", building_id)), lot_id], "expense", "construction", asset_id)
	)
	_set_participant_by_id(participant_id, updated_participant)
	EventBus.emit(EventCatalog.BUILDING_CONSTRUCTED, {
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": completed.get("cost", 0.0),
		"lot": completed.get("lot", {}),
		"participant": updated_participant
	})

func _finalize_linked_lots_for_completed_construction(primary_lot_id: String, primary_lot: Dictionary) -> void:
	var linked_lot_ids: Array = primary_lot.get("linked_lot_ids", [])
	if linked_lot_ids.size() <= 1:
		return
	var building_id: String = str(primary_lot.get("building_type", primary_lot.get("planned_building_type", "")))
	for linked_lot_id_data in linked_lot_ids:
		var linked_lot_id: String = str(linked_lot_id_data)
		if linked_lot_id == primary_lot_id or not map_lots.has(linked_lot_id):
			continue
		var linked_lot: Dictionary = map_lots[linked_lot_id].duplicate(true)
		linked_lot["status"] = "owned"
		linked_lot["reserved_by_lot_id"] = primary_lot_id
		linked_lot["reserved_for_building_type"] = building_id
		linked_lot["visual_state"] = "area_anexada_concluida"
		map_lots[linked_lot_id] = linked_lot

func _emit_daily_domain_events(construction_progress_result: Dictionary, finalized_auctions: Array) -> void:
	var updated_lots: Dictionary = construction_progress_result.get("updated_lots", {})
	var completed_constructions: Array = construction_progress_result.get("completed", [])
	if not updated_lots.is_empty() or not completed_constructions.is_empty():
		EventBus.emit(EventCatalog.CONSTRUCTION_PROGRESS_UPDATED, {
			"date": get_game_date_text(),
			"updated_lots": updated_lots,
			"updated_lot_ids": updated_lots.keys(),
			"completed": completed_constructions
		})
	if not finalized_auctions.is_empty():
		EventBus.emit(EventCatalog.AUCTION_DEADLINES_PROCESSED, {
			"date": get_game_date_text(),
			"finalized": finalized_auctions
		})

func _empty_monthly_cycle_result() -> Dictionary:
	return {
		"monthly_result": 0.0,
		"income_received": 0.0,
		"expense_paid": 0.0,
		"npc_actions": []
	}

func _process_monthly_game_cycle() -> Dictionary:
	var monthly_lots: Dictionary = get_monthly_active_map_lots()
	var regional_result := recalculate_regional_population_demand("monthly_cycle", monthly_lots)
	var revenue_result := recalculate_asset_revenues_from_regional_demand("monthly_cycle")
	var player_monthly_result := _process_player_monthly_finances()
	_emit_pending_bills_generated(player_monthly_result)

	_process_npc_monthly_income()
	_process_monthly_credit_collection()
	_apply_monthly_governance()
	var npc_actions := process_npc_simple_actions(2, monthly_lots)

	if autosave_enabled:
		save_game(autosave_path)

	var result := {
		"monthly_result": float(player_monthly_result.get("monthly_result", 0.0)),
		"income_received": float(player_monthly_result.get("income_received", 0.0)),
		"expense_paid": float(player_monthly_result.get("expense_paid", 0.0)),
		"economy_result": player_monthly_result.get("economy_result", {}),
		"new_bills": player_monthly_result.get("new_bills", []),
		"pending_total": float(player_monthly_result.get("pending_total", 0.0)),
		"regional_population": regional_result,
		"asset_revenues": revenue_result,
		"npc_actions": npc_actions
	}
	_emit_month_processed(result)
	return result

func _process_annual_game_cycle(
	completed_constructions: Array,
	finalized_auctions: Array,
	completed_region_unlocks: Array
) -> Dictionary:
	var result := AnnualCycleProcessor.process_annual_cycle(
		player,
		npcs,
		get_map_upt_summary(),
		get_player_pending_bills_total(),
		current_year - 1,
		current_year,
		get_game_date_text(),
		completed_constructions,
		finalized_auctions,
		completed_region_unlocks
	)
	EventBus.emit(EventCatalog.YEAR_STARTED, result)
	return result

func _process_player_monthly_finances() -> Dictionary:
	var gross_revenue := float(player.get("gross_monthly_revenue", player_monthly_income))
	var monthly_costs := float(player.get("monthly_costs", 0.0))
	var player_monthly_result := MonthlyCycleProcessor.process_player_monthly_cycle(
		player,
		gross_revenue,
		monthly_costs,
		player_net_worth,
		tax_rules,
		current_month,
		current_year,
		get_game_date_text()
	)
	player = player_monthly_result.get("participant", player)
	_sync_active_npcs_for_player_level()
	return player_monthly_result

func _emit_pending_bills_generated(player_monthly_result: Dictionary) -> void:
	EventBus.emit(EventCatalog.PENDING_BILLS_GENERATED, {
		"participant_id": "player",
		"bills": player_monthly_result.get("new_bills", []),
		"total_amount": float(player_monthly_result.get("pending_total", 0.0)),
		"month": current_month,
		"year": current_year
	})

func _apply_monthly_governance() -> void:
	var governance_result: Dictionary = GovernanceProcessor.process_monthly_governance(
		player,
		npcs,
		governance_rules,
		current_month,
		current_year
	)
	var player_gov: Dictionary = governance_result.get("player", {})
	if not player_gov.is_empty():
		player = player_gov.get("participant", player)
		_emit_governance_participant_events("player", player_gov)

	var npc_results: Array = governance_result.get("npcs", [])
	for npc_result in npc_results:
		var npc_id := str(npc_result.get("participant_id", ""))
		if npc_id.is_empty():
			continue
		var updated_npc: Dictionary = npc_result.get("participant", {})
		if not updated_npc.is_empty():
			_set_participant_by_id(npc_id, updated_npc)
		_emit_governance_participant_events(npc_id, npc_result)

func _emit_governance_participant_events(participant_id: String, governance_data: Dictionary) -> void:
	var fines: Array = governance_data.get("fines", [])
	for fine in fines:
		EventBus.emit(EventCatalog.GOVERNANCE_FINE_APPLIED, fine)

	if governance_data.get("legal_state_changed", false):
		EventBus.emit(EventCatalog.GOVERNANCE_LEGAL_STATE_CHANGED, {
			"participant_id": participant_id,
			"previous_state": governance_data.get("previous_legal_state", "regular"),
			"new_state": governance_data.get("new_legal_state", "regular"),
			"infraction_count": governance_data.get("infractions_detected", 0)
		})

func _emit_month_processed(monthly_cycle_result: Dictionary) -> void:
	var economy_result: Dictionary = monthly_cycle_result.get("economy_result", {})
	var new_bills: Array = monthly_cycle_result.get("new_bills", [])
	EventBus.emit(EventCatalog.MONTH_PROCESSED, {
		"date": get_game_date_text(),
		"monthly_result": float(monthly_cycle_result.get("monthly_result", 0.0)),
		"income_received": float(monthly_cycle_result.get("income_received", 0.0)),
		"expense_paid": float(monthly_cycle_result.get("expense_paid", 0.0)),
		"cash": player_cash,
		"income_detail": economy_result.get("income_detail", {}),
		"expense_detail": economy_result.get("expense_detail", {}),
		"pending_bills_generated": new_bills.size(),
		"pending_bills_total": float(monthly_cycle_result.get("pending_total", 0.0)),
		"regional_population": monthly_cycle_result.get("regional_population", {}),
		"asset_revenues": monthly_cycle_result.get("asset_revenues", {}),
		"npc_actions": monthly_cycle_result.get("npc_actions", [])
	})

func _emit_day_finished(month_changed: bool, year_changed: bool) -> void:
	var payload := {
		"date": get_game_date_text(),
		"day": current_day,
		"month": current_month,
		"year": current_year,
		"month_changed": month_changed,
		"year_changed": year_changed
	}
	EventBus.emit(EventCatalog.DAY_ENDED, payload)
	EventBus.emit(EventCatalog.DAY_ADVANCED, payload)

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
			"regional_population": get_regional_population_snapshot(),
			"region_unlock_projects": get_region_unlock_projects_snapshot()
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
			npcs = NpcCatalog.load_active_npcs_for_player_level(get_player_level())
		_ensure_participant_visual_identities()

	var map_data = data.get("map", {})
	if typeof(map_data) == TYPE_DICTIONARY:
		var lots_data = map_data.get("lots", {})
		if typeof(lots_data) == TYPE_DICTIONARY:
			map_lots = lots_data.duplicate(true)
		var regional_population_data = map_data.get("regional_population", {})
		if typeof(regional_population_data) == TYPE_DICTIONARY:
			regional_population = regional_population_data.duplicate(true)
		var unlock_projects_data = map_data.get("region_unlock_projects", {})
		if typeof(unlock_projects_data) == TYPE_DICTIONARY:
			region_unlock_projects = unlock_projects_data.duplicate(true)

	var auction_data = data.get("auctions", {})
	if typeof(auction_data) == TYPE_DICTIONARY:
		auctions = auction_data.duplicate(true)

	var gazeta_data = data.get("gazeta", {})
	if typeof(gazeta_data) == TYPE_DICTIONARY and has_node("/root/Gazeta"):
		var news_data = gazeta_data.get("news_items", [])
		if typeof(news_data) == TYPE_ARRAY:
			Gazeta.load_news_snapshot(news_data)

	EventBus.emit(EventCatalog.GAME_LOADED, get_state_snapshot())
	return true

func _process_npc_monthly_income() -> void:
	var npc_monthly_result := MonthlyCycleProcessor.process_npc_monthly_cycle(
		npcs,
		tax_rules,
		current_month,
		current_year,
		get_game_date_text()
	)
	npcs = npc_monthly_result.get("npcs", npcs)

func process_npc_simple_actions(max_actions: int = 2, lots_override: Dictionary = {}) -> Array:
	ensure_map_lots_initialized()
	var source_lots: Dictionary = lots_override if not lots_override.is_empty() else map_lots
	var action_plan := NpcDecisionProcessor.plan_simple_monthly_actions(
		npcs,
		source_lots,
		building_types,
		professional_types,
		max_actions
	)

	var actions: Array = NpcActionExecutor.execute_simple_monthly_action_plans(self, action_plan, max_actions)
	if not actions.is_empty():
		EventBus.emit(EventCatalog.NPC_SIMPLE_ACTIONS_PROCESSED, {
			"date": get_game_date_text(),
			"actions": actions
		})
	return actions

func _process_auction_deadlines() -> Array:
	process_all_npc_auction_bids(1)
	var auction_result := AuctionProcessor.process_auction_deadlines(auctions)
	var updated_auctions: Dictionary = auction_result.get("updated_auctions", {})
	var expired: Array = auction_result.get("expired", [])

	# Aplica atualizações de dias nos leilões
	for auction_id in updated_auctions:
		auctions[auction_id] = updated_auctions[auction_id]

	# Finaliza leilões expirados
	var finalized: Array = []
	for auction_id in expired:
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

	var result := ConstructionProcessor.complete_construction_project(lot, building_data, participant)
	if bool(result.get("ok", false)):
		map_lots[lot_id] = result.get("lot", map_lots[lot_id])
		if not participant_id.is_empty() and result.has("participant"):
			_set_participant_by_id(participant_id, result["participant"])
		EventBus.emit(EventCatalog.BUILDING_CONSTRUCTED, result)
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

# Retorna as contas pendentes do jogador
func get_player_pending_bills() -> Array:
	return player.get("pending_bills", []).duplicate(true)

# Retorna o total de contas pendentes do jogador
func get_player_pending_bills_total() -> Dictionary:
	return Participant.get_pending_bills_total(player)

# Paga manualmente todas as contas pendentes do jogador
# Retorna dicionario com resultado da operacao
func pay_player_pending_bills() -> Dictionary:
	var payment_result := Participant.pay_pending_bills(player)
	player = payment_result.get("participant", player)

	if payment_result.get("total_paid", 0.0) > 0.0:
		EventBus.emit(EventCatalog.BILLS_PAID, {
			"date": get_game_date_text(),
			"total_paid": payment_result["total_paid"],
			"paid_bills": payment_result.get("paid_bills", []),
			"unpaid_bills": payment_result.get("unpaid_bills", []),
			"remaining_cash": payment_result.get("remaining_cash", player_cash)
		})

	return payment_result

# Paga manualmente uma conta pendente especifica do jogador
# Retorna dicionario com resultado da operacao
func pay_player_pending_bill(bill_index: int) -> Dictionary:
	var payment_result := Participant.pay_pending_bill(player, bill_index)
	player = payment_result.get("participant", player)

	if payment_result.get("total_paid", 0.0) > 0.0:
		EventBus.emit(EventCatalog.BILLS_PAID, {
			"date": get_game_date_text(),
			"total_paid": payment_result["total_paid"],
			"paid_bills": payment_result.get("paid_bills", []),
			"unpaid_bills": payment_result.get("unpaid_bills", []),
			"remaining_cash": payment_result.get("remaining_cash", player_cash),
			"payment_mode": "single",
			"bill_index": bill_index
		})

	return payment_result

func get_player_participant_snapshot() -> Dictionary:
	return player.duplicate(true)

func get_npc_participants_snapshot() -> Array[Dictionary]:
	return npcs.duplicate(true)

func get_total_npc_catalog_count() -> int:
	return NpcCatalog.load_initial_npc_rows().size()

func get_participant_color_hex(participant_id: String) -> String:
	var participant: Dictionary = _get_participant_by_id(participant_id)
	if participant.is_empty():
		return Participant.get_default_color_hex(participant_id)
	return str(participant.get("color_hex", Participant.get_default_color_hex(participant_id)))

func get_participant_color(participant_id: String, fallback: Color = Color(0.58, 0.54, 0.48, 1.0)) -> Color:
	var color_hex: String = get_participant_color_hex(participant_id)
	return Color.from_string(color_hex, fallback)

func get_player_level() -> int:
	return int(player.get("level", Participant.calculate_level(player_monthly_income)))

func get_player_level_name() -> String:
	return Participant.get_level_name(get_player_level())

func get_player_operational_limits() -> Dictionary:
	return Participant.get_operational_limits(get_player_participant_snapshot())

func get_auctions_snapshot() -> Dictionary:
	return AuctionProcessor.get_auctions_snapshot(auctions)

func _init_population_news() -> void:
	_population_news_connector = PopulationNewsConnector.new()
	_population_news_connector.start()

func _get_gazeta_news_snapshot() -> Array:
	if has_node("/root/Gazeta"):
		return Gazeta.get_news_snapshot()
	return []

func get_auction_state(auction_id: String) -> Dictionary:
	return AuctionProcessor.get_auction_state(auctions, auction_id)

func get_active_auction_for_lot(lot_id: String) -> Dictionary:
	return AuctionProcessor.get_active_auction_for_lot(auctions, lot_id)

func get_current_auction_for_lot(lot_id: String) -> Dictionary:
	return AuctionProcessor.get_current_auction_for_lot(auctions, lot_id)

func get_active_purchase_auction_count(participant_id: String) -> int:
	return AuctionProcessor.get_active_purchase_auction_count(auctions, participant_id)

func get_active_concession_auction_count(participant_id: String) -> int:
	return AuctionProcessor.get_active_concession_auction_count(auctions, participant_id)

func get_active_sale_auction_count(participant_id: String) -> int:
	return AuctionProcessor.get_active_sale_auction_count(auctions, participant_id)

func get_private_sale_asking_price(lot_id: String) -> float:
	ensure_map_lots_initialized()
	return AuctionProcessor.get_private_sale_asking_price(get_lot_state(_get_primary_building_lot_id(lot_id)))

func get_concession_catalog() -> Dictionary:
	return AuctionProcessor.get_concession_catalog()

func get_concession_state(concession_id: String) -> Dictionary:
	return AuctionProcessor.get_concession_state(concession_id)

func purchase_lot(lot_id: String, participant_id: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	var lot := get_lot_state(lot_id)
	var participant := _get_participant_by_id(participant_id)
	var purchase_result := TerrainProcessor.purchase_lot(lot, participant, participant_id, get_game_date_text())
	if not bool(purchase_result.get("ok", false)):
		return purchase_result

	var updated_lot: Dictionary = purchase_result.get("lot", lot)
	var updated_participant: Dictionary = purchase_result.get("participant", participant)
	map_lots[lot_id] = updated_lot.duplicate(true)
	_set_participant_by_id(participant_id, updated_participant)

	var result := {
		"ok": true,
		"lot_id": lot_id,
		"participant_id": participant_id,
		"price": float(purchase_result.get("price", 0.0)),
		"lot": get_lot_state(lot_id),
		"participant": _get_participant_by_id(participant_id)
	}
	EventBus.emit(EventCatalog.LOT_PURCHASED, result)
	return result

func construct_on_lot(lot_id: String, building_id: String, participant_id: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	var lot := get_lot_state(lot_id)
	var building_data := get_building_data(building_id)
	var participant := _get_participant_by_id(participant_id)
	var construction_result := TerrainProcessor.construct_on_lot(lot, building_data, building_id, participant, participant_id, get_game_date_text())
	if not bool(construction_result.get("ok", false)):
		return construction_result

	var updated_lot: Dictionary = construction_result.get("lot", lot)
	var updated_participant: Dictionary = construction_result.get("participant", participant)
	map_lots[lot_id] = updated_lot.duplicate(true)
	_set_participant_by_id(participant_id, updated_participant)

	var result := {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": float(construction_result.get("cost", 0.0)),
		"lot": get_lot_state(lot_id),
		"participant": _get_participant_by_id(participant_id)
	}
	EventBus.emit(EventCatalog.BUILDING_CONSTRUCTED, result)
	recalculate_regional_population_demand("building_constructed")
	recalculate_asset_revenues_from_regional_demand("building_constructed")
	return result

func start_construction_on_lot(lot_id: String, building_id: String, participant_id: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	var lot := get_lot_state(lot_id)
	var building_data := get_building_data(building_id)
	var participant := _get_participant_by_id(participant_id)
	var construction_result := TerrainProcessor.start_construction_on_lot_group(lot, map_lots, building_data, building_id, participant, participant_id, get_game_date_text())
	if not bool(construction_result.get("ok", false)):
		return construction_result

	var updated_lot: Dictionary = construction_result.get("lot", lot)
	var updated_participant: Dictionary = construction_result.get("participant", participant)
	var updated_lots: Dictionary = construction_result.get("updated_lots", {})
	for updated_lot_id in updated_lots.keys():
		map_lots[str(updated_lot_id)] = (updated_lots[updated_lot_id] as Dictionary).duplicate(true)
	if updated_lots.is_empty():
		map_lots[lot_id] = updated_lot.duplicate(true)
	_set_participant_by_id(participant_id, updated_participant)

	var result := {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": float(construction_result.get("cost", 0.0)),
		"construction_days": int(construction_result.get("construction_days", 0)),
		"lot": get_lot_state(lot_id),
		"updated_lots": updated_lots,
		"lot_group": construction_result.get("lot_group", {}),
		"participant": _get_participant_by_id(participant_id)
	}
	EventBus.emit(EventCatalog.CONSTRUCTION_STARTED, result)
	return result

func get_building_lot_group_preview(lot_id: String, building_id: String, participant_id: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	return TerrainProcessor.get_building_lot_group(
		get_lot_state(lot_id),
		map_lots,
		get_building_data(building_id),
		participant_id,
		true
	)

func get_demolition_quote(lot_id: String) -> Dictionary:
	ensure_map_lots_initialized()
	var primary_lot_id: String = _get_primary_building_lot_id(lot_id)
	return TerrainProcessor.get_demolition_quote(get_lot_state(primary_lot_id))

func demolish_building_on_lot(lot_id: String, participant_id: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	var primary_lot_id: String = _get_primary_building_lot_id(lot_id)
	var lot := get_lot_state(primary_lot_id)
	var participant := _get_participant_by_id(participant_id)
	var demolition_result := TerrainProcessor.demolish_building_group(
		lot,
		map_lots,
		participant,
		participant_id,
		get_game_date_text()
	)
	if not bool(demolition_result.get("ok", false)):
		return demolition_result

	var updated_lots: Dictionary = demolition_result.get("updated_lots", {})
	for updated_lot_id in updated_lots.keys():
		map_lots[str(updated_lot_id)] = (updated_lots[updated_lot_id] as Dictionary).duplicate(true)
	_set_participant_by_id(participant_id, demolition_result.get("participant", participant))

	var result := {
		"ok": true,
		"operation": "demolition",
		"lot_id": primary_lot_id,
		"building_id": str(demolition_result.get("building_id", "")),
		"participant_id": participant_id,
		"cost": float(demolition_result.get("cost", 0.0)),
		"lot": get_lot_state(primary_lot_id),
		"updated_lots": updated_lots,
		"participant": _get_participant_by_id(participant_id)
	}
	EventBus.emit(EventCatalog.LOT_VISUAL_STATE_CHANGED, result)
	recalculate_regional_population_demand("building_demolished")
	recalculate_asset_revenues_from_regional_demand("building_demolished")
	return result

func get_reform_lot_group_preview(lot_id: String, building_id: String, participant_id: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	var primary_lot_id: String = _get_primary_building_lot_id(lot_id)
	return TerrainProcessor.get_reform_lot_group_preview(
		get_lot_state(primary_lot_id),
		map_lots,
		get_building_data(building_id),
		building_id,
		participant_id
	)

func get_reform_cost(lot_id: String, building_id: String) -> float:
	ensure_map_lots_initialized()
	var primary_lot_id: String = _get_primary_building_lot_id(lot_id)
	return TerrainProcessor.get_reform_cost(get_lot_state(primary_lot_id), get_building_data(building_id))

func reform_building_on_lot(lot_id: String, building_id: String, participant_id: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	var primary_lot_id: String = _get_primary_building_lot_id(lot_id)
	var lot := get_lot_state(primary_lot_id)
	var participant := _get_participant_by_id(participant_id)
	var reform_result := TerrainProcessor.reform_building_group(
		lot,
		map_lots,
		get_building_data(building_id),
		building_id,
		participant,
		participant_id,
		get_game_date_text()
	)
	if not bool(reform_result.get("ok", false)):
		return reform_result

	var updated_lots: Dictionary = reform_result.get("updated_lots", {})
	for updated_lot_id in updated_lots.keys():
		map_lots[str(updated_lot_id)] = (updated_lots[updated_lot_id] as Dictionary).duplicate(true)
	_set_participant_by_id(participant_id, reform_result.get("participant", participant))

	var result := {
		"ok": true,
		"operation": "reform",
		"lot_id": primary_lot_id,
		"building_id": building_id,
		"previous_building_id": str(reform_result.get("previous_building_id", "")),
		"participant_id": participant_id,
		"cost": float(reform_result.get("cost", 0.0)),
		"construction_days": int(reform_result.get("construction_days", 0)),
		"lot": get_lot_state(primary_lot_id),
		"updated_lots": updated_lots,
		"lot_group": reform_result.get("lot_group", {}),
		"participant": _get_participant_by_id(participant_id)
	}
	EventBus.emit(EventCatalog.CONSTRUCTION_STARTED, result)
	return result

func get_construction_fast_track_quote(lot_id: String) -> Dictionary:
	ensure_map_lots_initialized()
	var lot := get_lot_state(lot_id)
	var building_id := str(lot.get("planned_building_type", ""))
	return TerrainProcessor.get_construction_fast_track_quote(lot, get_building_data(building_id))

func fast_track_construction_on_lot(lot_id: String, participant_id: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	var lot := get_lot_state(lot_id)
	var building_id := str(lot.get("planned_building_type", ""))
	var participant := _get_participant_by_id(participant_id)
	var fast_track_result := TerrainProcessor.fast_track_construction(
		lot,
		get_building_data(building_id),
		participant,
		participant_id,
		get_game_date_text()
	)
	if not bool(fast_track_result.get("ok", false)):
		return fast_track_result

	var updated_lot: Dictionary = fast_track_result.get("lot", lot)
	var updated_participant: Dictionary = fast_track_result.get("participant", participant)
	map_lots[lot_id] = updated_lot.duplicate(true)
	_set_participant_by_id(participant_id, updated_participant)

	var result := {
		"ok": true,
		"lot_id": lot_id,
		"building_id": building_id,
		"participant_id": participant_id,
		"cost": float(fast_track_result.get("cost", 0.0)),
		"reduced_days": int(fast_track_result.get("reduced_days", 0)),
		"remaining_days": int(fast_track_result.get("remaining_days", 0)),
		"new_remaining_days": int(fast_track_result.get("new_remaining_days", 0)),
		"lot": get_lot_state(lot_id),
		"updated_lots": {lot_id: get_lot_state(lot_id)},
		"participant": _get_participant_by_id(participant_id)
	}
	EventBus.emit(EventCatalog.CONSTRUCTION_PROGRESS_UPDATED, result)
	return result

func start_public_land_auction(lot_id: String, requested_by: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	var lot := get_lot_state(lot_id)

	var requester := _get_participant_by_id(requested_by)
	if requester.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "lot_id": lot_id, "participant_id": requested_by}

	var active_count := get_active_purchase_auction_count(requested_by)
	var operation_check := Participant.can_start_operation(requester, Participant.OPERATION_PURCHASE_AUCTION, active_count)
	if not bool(operation_check.get("allowed", false)):
		return {"ok": false, "reason": str(operation_check.get("reason", "Limite de leilao atingido.")), "lot_id": lot_id}

	var auction_result := AuctionProcessor.start_public_land_auction(
		auctions,
		lot,
		lot_id,
		requested_by,
		get_game_date_text()
	)
	if not bool(auction_result.get("ok", false)):
		return auction_result

	var updated_auctions: Dictionary = auction_result.get("auctions", auctions)
	var updated_lot: Dictionary = auction_result.get("lot", lot)
	auctions = updated_auctions
	map_lots[lot_id] = updated_lot.duplicate(true)

	var auction_id := str(auction_result.get("auction", {}).get("id", ""))
	var result := {"ok": true, "auction": get_auction_state(auction_id), "lot": get_lot_state(lot_id)}
	EventBus.emit(EventCatalog.PUBLIC_LAND_AUCTION_STARTED, result)
	return result

func start_concession_auction(concession_id: String, requested_by: String = "player") -> Dictionary:
	var requester := _get_participant_by_id(requested_by)
	if requester.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "concession_id": concession_id, "participant_id": requested_by}

	var active_count := get_active_concession_auction_count(requested_by)
	var operation_check := Participant.can_start_operation(requester, Participant.OPERATION_CONCESSION, active_count)
	if not bool(operation_check.get("allowed", false)):
		return {"ok": false, "reason": str(operation_check.get("reason", "Concessao indisponivel.")), "concession_id": concession_id}

	var auction_result := AuctionProcessor.start_concession_auction(
		auctions,
		concession_id,
		requested_by,
		get_game_date_text()
	)
	if not bool(auction_result.get("ok", false)):
		return auction_result

	var updated_auctions: Dictionary = auction_result.get("auctions", auctions)
	auctions = updated_auctions

	var auction_id := str(auction_result.get("auction", {}).get("id", ""))
	var result := {
		"ok": true,
		"auction": get_auction_state(auction_id),
		"concession": get_concession_state(concession_id)
	}
	EventBus.emit(EventCatalog.CONCESSION_AUCTION_STARTED, result)
	return result

func start_private_sale_auction(lot_id: String, seller_id: String = "player", asking_price: float = 0.0) -> Dictionary:
	ensure_map_lots_initialized()
	var primary_lot_id: String = _get_primary_building_lot_id(lot_id)
	var lot := get_lot_state(primary_lot_id)
	var seller := _get_participant_by_id(seller_id)
	if seller.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "lot_id": primary_lot_id, "participant_id": seller_id}

	var active_count := get_active_sale_auction_count(seller_id)
	var operation_check := Participant.can_start_operation(seller, Participant.OPERATION_SALE_AUCTION, active_count)
	if not bool(operation_check.get("allowed", false)):
		return {"ok": false, "reason": str(operation_check.get("reason", "Limite de venda em leilao atingido.")), "lot_id": primary_lot_id}

	var auction_result := AuctionProcessor.start_private_sale_auction(
		auctions,
		lot,
		primary_lot_id,
		seller_id,
		asking_price,
		get_game_date_text()
	)
	if not bool(auction_result.get("ok", false)):
		return auction_result

	auctions = auction_result.get("auctions", auctions)
	map_lots[primary_lot_id] = (auction_result.get("lot", lot) as Dictionary).duplicate(true)

	var auction_id := str(auction_result.get("auction", {}).get("id", ""))
	var result := {"ok": true, "auction": get_auction_state(auction_id), "lot": get_lot_state(primary_lot_id)}
	EventBus.emit(EventCatalog.PRIVATE_SALE_AUCTION_STARTED, result)
	return result

func place_auction_bid(auction_id: String, participant_id: String, amount: float) -> Dictionary:
	var auction := get_auction_state(auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id}
	if str(auction.get("seller_id", "")) == participant_id:
		return {"ok": false, "reason": "Vendedor nao pode dar lance no proprio ativo.", "auction_id": auction_id, "participant_id": participant_id}

	var participant := _get_participant_by_id(participant_id)
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "auction_id": auction_id, "participant_id": participant_id}
	if not Participant.can_afford(participant, amount):
		return {"ok": false, "reason": "Saldo insuficiente.", "auction_id": auction_id, "participant_id": participant_id, "required_cash": amount, "current_cash": float(participant.get("cash", 0.0))}

	var required_bid: float = AuctionProcessor.get_required_bid(auction)
	if amount < required_bid:
		return {"ok": false, "reason": "Lance abaixo do minimo.", "auction_id": auction_id, "required_bid": required_bid}

	if str(auction.get("highest_bidder_id", "")) != participant_id:
		var operation_type := Participant.OPERATION_PURCHASE_AUCTION
		var active_count := get_active_purchase_auction_count(participant_id)
		if str(auction.get("type", "")) == "concession":
			operation_type = Participant.OPERATION_CONCESSION
			active_count = get_active_concession_auction_count(participant_id)
		var operation_check := Participant.can_start_operation(participant, operation_type, active_count)
		if not bool(operation_check.get("allowed", false)):
			return {"ok": false, "reason": str(operation_check.get("reason", "Limite de leilao atingido.")), "auction_id": auction_id}

	var bid_result := AuctionProcessor.place_bid(auctions, auction_id, participant_id, amount, get_game_date_text())
	if not bool(bid_result.get("ok", false)):
		return bid_result
	var updated_auctions: Dictionary = bid_result.get("auctions", auctions)
	auctions = updated_auctions

	var result := {"ok": true, "auction": get_auction_state(auction_id)}
	EventBus.emit(EventCatalog.AUCTION_BID_PLACED, result)
	return result

func process_npc_auction_bids(auction_id: String, max_rounds: int = 3) -> Dictionary:
	var auction := get_auction_state(auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id, "bids": []}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id, "bids": []}

	var auction_subject := _get_auction_subject_for_npc_decision(auction)
	if auction_subject.is_empty():
		return {"ok": false, "reason": "Objeto do leilao inexistente.", "auction_id": auction_id, "bids": []}

	var npc_bids: Array = []
	for _round_index in range(max(0, max_rounds)):
		auction = get_auction_state(auction_id)
		var active_purchase_counts: Dictionary = {}
		var active_concession_counts: Dictionary = {}
		for npc in npcs:
			if typeof(npc) != TYPE_DICTIONARY:
				continue
			var npc_id := str(npc.get("id", ""))
			if not npc_id.is_empty():
				active_purchase_counts[npc_id] = get_active_purchase_auction_count(npc_id)
				active_concession_counts[npc_id] = get_active_concession_auction_count(npc_id)

		var bid_plan := NpcDecisionProcessor.select_auction_bid_candidate(
			npcs,
			auction,
			auction_subject,
			active_purchase_counts,
			active_concession_counts
		)
		if bid_plan.is_empty():
			break

		var best_bid := float(bid_plan.get("amount", 0.0))
		var bid_result := place_auction_bid(auction_id, str(bid_plan.get("participant_id", "")), best_bid)
		if not bool(bid_result.get("ok", false)):
			break

		npc_bids.append({
			"participant_id": str(bid_plan.get("participant_id", "")),
			"name": str(bid_plan.get("name", "")),
			"amount": best_bid
		})

	var result := {
		"ok": true,
		"auction": get_auction_state(auction_id),
		"bids": npc_bids
	}
	if not npc_bids.is_empty():
		EventBus.emit(EventCatalog.NPC_AUCTION_BIDS_PROCESSED, result)
	return result

func process_all_npc_auction_bids(max_rounds_per_auction: int = 1) -> Dictionary:
	var processed: Array = []
	for auction_id_data in auctions.keys():
		var auction_id := str(auction_id_data)
		var auction: Dictionary = get_auction_state(auction_id)
		if str(auction.get("status", "")) != "active":
			continue
		var result: Dictionary = process_npc_auction_bids(auction_id, max_rounds_per_auction)
		if bool(result.get("ok", false)) and not (result.get("bids", []) as Array).is_empty():
			processed.append(result)
	return {
		"ok": true,
		"processed": processed
	}

func _get_auction_subject_for_npc_decision(auction: Dictionary) -> Dictionary:
	var auction_type := str(auction.get("type", ""))
	if auction_type == "concession":
		var concession := get_concession_state(str(auction.get("concession_id", "")))
		if concession.is_empty():
			return {}
		var concession_subject := concession.duplicate(true)
		concession_subject["price"] = float(concession.get("minimum_bid", auction.get("minimum_bid", 0.0)))
		concession_subject["market_value"] = float(concession.get("market_value", auction.get("appraisal_value", 0.0)))
		concession_subject["regional_vocation"] = str(concession.get("service_type", "infraestrutura"))
		concession_subject["location_class"] = "A"
		concession_subject["auction_subject_type"] = "concession"
		return concession_subject

	var lot_id := str(auction.get("lot_id", ""))
	if lot_id.is_empty():
		return {}
	return get_lot_state(lot_id)

func finalize_auction(auction_id: String) -> Dictionary:
	var auction := get_auction_state(auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	if str(auction.get("status", "")) != "active":
		return {"ok": false, "reason": "Leilao nao esta ativo.", "auction_id": auction_id}
	if int(auction.get("days_remaining", 0)) > 0:
		return {
			"ok": false,
			"reason": "Leilao ainda dentro do prazo.",
			"auction_id": auction_id,
			"days_remaining": int(auction.get("days_remaining", 0))
		}
	if str(auction.get("type", "")) == "concession":
		return _finalize_concession_auction(auction_id, auction)
	if str(auction.get("type", "")) == "private_sale":
		return _finalize_private_sale_auction_deadline(auction_id, auction)

	var lot_id := str(auction.get("lot_id", ""))
	var lot := get_lot_state(lot_id)
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "auction_id": auction_id, "lot_id": lot_id}

	var winner_id := str(auction.get("highest_bidder_id", ""))
	if winner_id.is_empty():
		var empty_result := AuctionProcessor.finalize_without_bids(auctions, auction_id, lot)
		if not bool(empty_result.get("ok", false)):
			return empty_result
		var empty_auctions: Dictionary = empty_result.get("auctions", auctions)
		var empty_lot: Dictionary = empty_result.get("lot", lot)
		auctions = empty_auctions
		map_lots[lot_id] = empty_lot.duplicate(true)
		var no_bid_result := {"ok": true, "auction": get_auction_state(auction_id), "lot": get_lot_state(lot_id)}
		EventBus.emit(EventCatalog.AUCTION_FINALIZED, no_bid_result)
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

	var close_result := AuctionProcessor.finalize_with_winner(auctions, auction_id, lot, winner_id)
	if not bool(close_result.get("ok", false)):
		return close_result
	var closed_auctions: Dictionary = close_result.get("auctions", auctions)
	var closed_lot: Dictionary = close_result.get("lot", lot)
	auctions = closed_auctions
	map_lots[lot_id] = closed_lot.duplicate(true)

	var land_asset := _create_land_asset(get_lot_state(lot_id))
	land_asset["market_value"] = final_price
	updated_participant = Participant.add_asset(updated_participant, land_asset)
	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction("auction_land_purchase", -final_price, "Arremate do terreno %s" % lot_id, "expense", "auction", lot_id)
	)
	_set_participant_by_id(winner_id, updated_participant)

	var result := {
		"ok": true,
		"auction": get_auction_state(auction_id),
		"lot": get_lot_state(lot_id),
		"winner": _get_participant_by_id(winner_id)
	}
	EventBus.emit(EventCatalog.AUCTION_FINALIZED, result)
	return result

func accept_private_sale_auction(auction_id: String, seller_id: String = "player") -> Dictionary:
	var auction := get_auction_state(auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	var lot_id := str(auction.get("lot_id", ""))
	var lot := get_lot_state(lot_id)
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "auction_id": auction_id, "lot_id": lot_id}

	var buyer_id := str(auction.get("highest_bidder_id", ""))
	var buyer := _get_participant_by_id(buyer_id)
	var seller := _get_participant_by_id(seller_id)
	var final_price := float(auction.get("current_bid", 0.0))
	if buyer.is_empty():
		return {"ok": false, "reason": "Comprador inexistente.", "auction_id": auction_id, "participant_id": buyer_id}
	if seller.is_empty():
		return {"ok": false, "reason": "Vendedor inexistente.", "auction_id": auction_id, "participant_id": seller_id}
	if not Participant.can_afford(buyer, final_price):
		return {"ok": false, "reason": "Comprador sem caixa para liquidar.", "auction_id": auction_id, "participant_id": buyer_id, "required_cash": final_price}

	var accept_result := AuctionProcessor.accept_private_sale(auctions, auction_id, lot, seller_id)
	if not bool(accept_result.get("ok", false)):
		return accept_result

	auctions = accept_result.get("auctions", auctions)
	map_lots[lot_id] = (accept_result.get("lot", lot) as Dictionary).duplicate(true)
	_transfer_private_sale_lot_group(lot_id, seller_id, buyer_id, final_price)

	var result := {
		"ok": true,
		"auction": get_auction_state(auction_id),
		"lot": get_lot_state(lot_id),
		"seller": _get_participant_by_id(seller_id),
		"buyer": _get_participant_by_id(buyer_id)
	}
	EventBus.emit(EventCatalog.AUCTION_FINALIZED, result)
	return result

func reject_private_sale_auction(auction_id: String, seller_id: String = "player") -> Dictionary:
	var auction := get_auction_state(auction_id)
	if auction.is_empty():
		return {"ok": false, "reason": "Leilao inexistente.", "auction_id": auction_id}
	var lot_id := str(auction.get("lot_id", ""))
	var lot := get_lot_state(lot_id)
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "auction_id": auction_id, "lot_id": lot_id}

	var reject_result := AuctionProcessor.reject_private_sale(auctions, auction_id, lot, seller_id)
	if not bool(reject_result.get("ok", false)):
		return reject_result

	auctions = reject_result.get("auctions", auctions)
	map_lots[lot_id] = (reject_result.get("lot", lot) as Dictionary).duplicate(true)

	var result := {"ok": true, "auction": get_auction_state(auction_id), "lot": get_lot_state(lot_id)}
	EventBus.emit(EventCatalog.AUCTION_FINALIZED, result)
	return result

func _finalize_private_sale_auction_deadline(auction_id: String, auction: Dictionary) -> Dictionary:
	var lot_id := str(auction.get("lot_id", ""))
	var lot := get_lot_state(lot_id)
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "auction_id": auction_id, "lot_id": lot_id}

	if str(auction.get("highest_bidder_id", "")).is_empty():
		var empty_result := AuctionProcessor.close_private_sale_without_bids(auctions, auction_id, lot)
		if not bool(empty_result.get("ok", false)):
			return empty_result
		auctions = empty_result.get("auctions", auctions)
		map_lots[lot_id] = (empty_result.get("lot", lot) as Dictionary).duplicate(true)
		var no_bid_result := {"ok": true, "auction": get_auction_state(auction_id), "lot": get_lot_state(lot_id)}
		EventBus.emit(EventCatalog.AUCTION_FINALIZED, no_bid_result)
		return no_bid_result

	var waiting_result := AuctionProcessor.mark_private_sale_waiting_seller_decision(auctions, auction_id, lot)
	if not bool(waiting_result.get("ok", false)):
		return waiting_result
	auctions = waiting_result.get("auctions", auctions)
	map_lots[lot_id] = (waiting_result.get("lot", lot) as Dictionary).duplicate(true)
	var result := {"ok": true, "auction": get_auction_state(auction_id), "lot": get_lot_state(lot_id)}
	EventBus.emit(EventCatalog.PRIVATE_SALE_DECISION_REQUIRED, result)
	return result

func _finalize_concession_auction(auction_id: String, auction: Dictionary) -> Dictionary:
	var winner_id := str(auction.get("highest_bidder_id", ""))
	if winner_id.is_empty():
		var empty_result := AuctionProcessor.finalize_concession_without_bids(auctions, auction_id)
		if not bool(empty_result.get("ok", false)):
			return empty_result
		var empty_auctions: Dictionary = empty_result.get("auctions", auctions)
		auctions = empty_auctions
		var no_bid_result := {"ok": true, "auction": get_auction_state(auction_id)}
		EventBus.emit(EventCatalog.AUCTION_FINALIZED, no_bid_result)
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

	var close_result := AuctionProcessor.finalize_concession_with_winner(auctions, auction_id, winner_id)
	if not bool(close_result.get("ok", false)):
		return close_result
	var closed_auctions: Dictionary = close_result.get("auctions", auctions)
	auctions = closed_auctions

	var concession_asset := _create_concession_asset(get_auction_state(auction_id))
	updated_participant = Participant.add_asset(updated_participant, concession_asset)
	updated_participant = Participant.record_transaction(
		updated_participant,
		_create_transaction(
			"concession_auction_purchase",
			-final_price,
			"Arremate da concessao %s" % str(concession_asset.get("name", "")),
			"expense",
			"auction",
			str(concession_asset.get("id", ""))
		)
	)
	_set_participant_by_id(winner_id, updated_participant)

	var result := {
		"ok": true,
		"auction": get_auction_state(auction_id),
		"concession": concession_asset,
		"winner": _get_participant_by_id(winner_id)
	}
	EventBus.emit(EventCatalog.AUCTION_FINALIZED, result)
	return result

func _transfer_private_sale_lot_group(primary_lot_id: String, seller_id: String, buyer_id: String, final_price: float) -> void:
	var primary_lot := get_lot_state(primary_lot_id)
	var lot_ids: Array = primary_lot.get("linked_lot_ids", [])
	if lot_ids.is_empty():
		lot_ids = [primary_lot_id]

	var seller := _get_participant_by_id(seller_id)
	var buyer := _get_participant_by_id(buyer_id)
	buyer = Participant.spend_cash(buyer, final_price)
	seller = Participant.add_cash(seller, final_price)

	for lot_id_data in lot_ids:
		var lot_id := str(lot_id_data)
		if not map_lots.has(lot_id):
			continue
		var lot: Dictionary = map_lots[lot_id].duplicate(true)
		seller = Participant.remove_asset_by_id(seller, lot_id)
		lot["owner_id"] = buyer_id
		lot["status"] = "owned"
		map_lots[lot_id] = lot
		buyer = Participant.add_asset(buyer, _create_land_asset(lot))

	var building_id := str(primary_lot.get("building_type", ""))
	if not building_id.is_empty():
		var building_asset_id := "%s_%s" % [primary_lot_id, building_id]
		seller = Participant.remove_asset_by_id(seller, building_asset_id)
		var building_data := get_building_data(building_id)
		if not building_data.is_empty():
			buyer = Participant.add_asset(
				buyer,
				ConstructionProcessor.create_building_asset(building_asset_id, get_lot_state(primary_lot_id), building_data)
			)

	seller = Participant.record_transaction(
		seller,
		_create_transaction("private_sale_income", final_price, "Venda privada do ativo %s" % primary_lot_id, "income", "auction", primary_lot_id)
	)
	buyer = Participant.record_transaction(
		buyer,
		_create_transaction("private_sale_purchase", -final_price, "Compra privada do ativo %s" % primary_lot_id, "expense", "auction", primary_lot_id)
	)

	_set_participant_by_id(seller_id, seller)
	_set_participant_by_id(buyer_id, buyer)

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

func calculate_monthly_rent(rent_base_value: float, rent_rate: float = 0.01) -> float:
	return PropertyCatalogProcessor.calculate_monthly_rent(rent_base_value, rent_rate)

func calculate_tourism_monthly_revenue(rent_base_value: float, rent_rate: float, occupancy_factor: float) -> float:
	return PropertyCatalogProcessor.calculate_tourism_monthly_revenue(rent_base_value, rent_rate, occupancy_factor)

func calculate_monthly_dividend(invested_value: float, annual_dividend_yield: float) -> float:
	return invested_value * annual_dividend_yield / 12.0

func calculate_map_share_percent(occupied_upt: int, total_upt: int = MAP_REFERENCE_UPT) -> float:
	if total_upt <= 0:
		return 0.0
	return float(occupied_upt) / float(total_upt) * 100.0

func can_build_on_lot(building_id: String, lot_upt_capacity: int) -> bool:
	var building_data := get_building_data(building_id)
	if building_data.is_empty():
		return false
	return int(building_data.get("upt_cost", 0)) <= lot_upt_capacity

func _get_building_construction_days(building_data: Dictionary) -> int:
	return ConstructionProcessor.get_building_construction_days(building_data)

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

func get_road_infrastructure() -> Dictionary:
	return road_infrastructure.duplicate(true)

func get_road_infrastructure_for_region(neighborhood_id: String) -> Dictionary:
	return road_infrastructure.get(neighborhood_id, {}).duplicate(true)

func get_initial_map_neighborhood_id() -> String:
	return MapState.get_initial_neighborhood_id(neighborhood_rows)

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

func get_decay_rules() -> Dictionary:
	return decay_rules.duplicate(true)

# ═══════════════════════════════════════════════════════════
# Profissionais (Módulo 17)
# ═══════════════════════════════════════════════════════════

## Contrata um profissional para o jogador.
## Retorna dicionário com resultado da operação.
func hire_professional(type_id: String, participant_id: String = "player") -> Dictionary:
	var ptype := ProfessionalProcessor.get_professional_type(professional_types, type_id)
	if ptype.is_empty():
		return {"ok": false, "reason": "Tipo de profissional inexistente.", "type_id": type_id}

	var participant := _get_participant_by_id(participant_id)
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "participant_id": participant_id}

	var monthly_cost := float(ptype.get("monthly_cost", 0.0))
	var hire_result := ProfessionalProcessor.hire_professional_for_participant(
		participant,
		ptype,
		professional_types,
		_create_transaction("professional_hire", -monthly_cost, "Contratacao: %s" % ptype.get("name", type_id), "expense", "professional", "")
	)
	if not bool(hire_result.get("ok", false)):
		return hire_result

	var updated: Dictionary = hire_result.get("participant", participant)
	_set_participant_by_id(participant_id, updated)

	EventBus.emit(EventCatalog.PROFESSIONAL_HIRED, {
		"participant_id": participant_id,
		"professional_type": type_id,
		"professional_name": ptype.get("name", ""),
		"monthly_cost": monthly_cost
	})

	return {
		"ok": true,
		"participant_id": participant_id,
		"professional_type": type_id,
		"professional": hire_result.get("professional", {}),
		"monthly_cost": monthly_cost
	}

## Demite um profissional do jogador.
## Retorna dicionário com resultado da operação.
func fire_professional(type_id: String, participant_id: String = "player") -> Dictionary:
	var participant := _get_participant_by_id(participant_id)
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "participant_id": participant_id}

	var fire_result := ProfessionalProcessor.fire_professional_from_participant(participant, type_id)
	if not bool(fire_result.get("ok", false)):
		return fire_result

	var updated: Dictionary = fire_result.get("participant", participant)
	_set_participant_by_id(participant_id, updated)

	EventBus.emit(EventCatalog.PROFESSIONAL_FIRED, {
		"participant_id": participant_id,
		"professional_type": type_id,
		"professional_name": fire_result.get("professional_name", type_id),
		"monthly_cost": float(fire_result.get("monthly_cost", 0.0))
	})

	return {
		"ok": true,
		"participant_id": participant_id,
		"professional_type": type_id,
		"professional_name": fire_result.get("professional_name", type_id)
	}

## Retorna lista de profissionais disponíveis para contratação dado o nível do participante.
func get_available_professionals(participant_id: String = "player") -> Array[Dictionary]:
	var participant := _get_participant_by_id(participant_id)
	if participant.is_empty():
		return []
	var level := int(participant.get("level", 1))
	return ProfessionalProcessor.get_professionals_for_level(professional_types, level)

## Retorna lista de profissionais contratados pelo participante.
func get_player_professionals() -> Array:
	return player.get("professionals", []).duplicate(true)

## Retorna os profissionais de um NPC específico.
func get_npc_professionals(npc_id: String) -> Array:
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		if str(npc.get("id", "")) == npc_id:
			return npc.get("professionals", []).duplicate(true)
	return []

func create_lot_config(grid_x: int, grid_z: int, grid_depth: int = DEFAULT_MAP_GRID_DEPTH) -> Dictionary:
	return MapState.create_lot_config(map_lots, neighborhood_rows, upt_lot_types, grid_x, grid_z, grid_depth)

func ensure_map_lots_initialized(
	grid_width: int = DEFAULT_MAP_GRID_WIDTH,
	grid_depth: int = DEFAULT_MAP_GRID_DEPTH
) -> void:
	MapState.ensure_lots_initialized(map_lots, neighborhood_rows, upt_lot_types, grid_width, grid_depth)

func update_lot_state(lot_state: Dictionary) -> void:
	MapState.update_lot_state(map_lots, lot_state)

func set_lot_visual_state(lot_id: String, visual_state: String, reason: String = "") -> Dictionary:
	ensure_map_lots_initialized()
	var result := MapState.set_lot_visual_state(map_lots, lot_id, visual_state, reason)
	if bool(result.get("ok", false)):
		EventBus.emit(EventCatalog.LOT_VISUAL_STATE_CHANGED, result)
	var lot: Dictionary = result.get("lot", {})
	if bool(result.get("ok", false)) and not str(lot.get("building_type", "")).is_empty():
		recalculate_regional_population_demand("visual_state_changed")
	return result

func get_lot_state(lot_id: String) -> Dictionary:
	return MapState.get_lot_state(map_lots, lot_id)

func _get_primary_building_lot_id(lot_id: String) -> String:
	var lot := get_lot_state(lot_id)
	var reserved_by_lot_id := str(lot.get("reserved_by_lot_id", ""))
	if not reserved_by_lot_id.is_empty():
		return reserved_by_lot_id
	return lot_id

func get_map_lots_snapshot() -> Dictionary:
	return MapState.get_map_lots_snapshot(map_lots)

func get_monthly_active_map_lots() -> Dictionary:
	ensure_map_lots_initialized()
	return MapState.get_monthly_active_lots(map_lots)

func get_regional_population_snapshot() -> Dictionary:
	if regional_population.is_empty():
		recalculate_regional_population_demand("snapshot")
	return regional_population.duplicate(true)

func get_regional_population_summary(neighborhood_id: String) -> Dictionary:
	if regional_population.is_empty() or not regional_population.has(neighborhood_id):
		recalculate_regional_population_demand("summary")
	return regional_population.get(neighborhood_id, {}).duplicate(true)

func recalculate_regional_population_demand(reason: String = "manual", lots_override: Dictionary = {}) -> Dictionary:
	ensure_map_lots_initialized()
	var source_lots: Dictionary = lots_override if not lots_override.is_empty() else map_lots

	var summaries: Dictionary = PopulationSystem.calculate_regional_summaries(
		source_lots,
		neighborhoods,
		building_types,
		population_rules,
		demand_rules,
		urban_growth_rules,
		occupancy_rules,
		regional_population,
		jobs_rules,
		decay_rules
	)

	regional_population = summaries.duplicate(true)
	var result := {
		"reason": reason,
		"regions": regional_population.duplicate(true)
	}
	EventBus.emit(EventCatalog.REGIONAL_POPULATION_UPDATED, result)
	return result

func recalculate_asset_revenues_from_regional_demand(reason: String = "manual") -> Dictionary:
	if regional_population.is_empty():
		recalculate_regional_population_demand("asset_revenue")

	var player_result := AssetRevenueProcessor.recalculate_participant_asset_revenues(
		player, building_types, regional_population, demand_rules
	)
	player = player_result.get("participant", player)
	_apply_lot_updates(player_result.get("lot_updates", {}))

	var updated_npcs: Array[Dictionary] = []
	var updated_npc_assets := 0
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_result := AssetRevenueProcessor.recalculate_participant_asset_revenues(
			npc, building_types, regional_population, demand_rules
		)
		updated_npcs.append(npc_result.get("participant", npc))
		updated_npc_assets += int(npc_result.get("updated_assets", 0))
		_apply_lot_updates(npc_result.get("lot_updates", {}))
	npcs = updated_npcs

	var result := {
		"reason": reason,
		"player_updated_assets": int(player_result.get("updated_assets", 0)),
		"npc_updated_assets": updated_npc_assets
	}
	EventBus.emit(EventCatalog.ASSET_REVENUES_RECALCULATED, result)
	return result

func get_region_upt_summary(neighborhood_id: String) -> Dictionary:
	ensure_map_lots_initialized()
	return MapState.get_region_upt_summary(map_lots, neighborhoods, neighborhood_id)

func get_all_region_upt_summaries() -> Dictionary:
	ensure_map_lots_initialized()
	return MapState.get_all_region_upt_summaries(map_lots, neighborhoods)

func get_map_upt_summary() -> Dictionary:
	ensure_map_lots_initialized()
	return MapState.get_map_upt_summary(map_lots)

func unlock_next_lots_for_region(neighborhood_id: String, count: int = 3) -> Array[String]:
	ensure_map_lots_initialized()
	return MapState.unlock_next_lots_for_region(map_lots, neighborhood_id, count)

func unlock_next_area_batch_for_region(neighborhood_id: String, area_percent: float = MapState.REGION_RELEASE_AREA_PERCENT) -> Array[String]:
	ensure_map_lots_initialized()
	return MapState.unlock_next_area_batch_for_region(map_lots, neighborhood_id, area_percent)

func get_region_adjacency_rows() -> Array[Dictionary]:
	return region_adjacency_rows.duplicate(true)

func get_region_unlock_rules() -> Dictionary:
	return region_unlock_rules.duplicate(true)

func get_region_unlock_projects_snapshot() -> Dictionary:
	return region_unlock_projects.duplicate(true)

func get_available_region_unlock_projects(participant_id: String = "player") -> Array[Dictionary]:
	ensure_map_lots_initialized()
	if regional_population.is_empty():
		recalculate_regional_population_demand("region_unlock_eval")
	var participant := _get_participant_by_id(participant_id)
	if participant.is_empty():
		return []
	return RegionUnlockProcessor.get_available_projects(
		region_unlock_rules,
		region_adjacency_rows,
		get_all_region_upt_summaries(),
		regional_population,
		participant,
		region_unlock_projects
	)

func get_region_expansion_visual_states(participant_id: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	if regional_population.is_empty():
		recalculate_regional_population_demand("region_expansion_visual")
	var participant := _get_participant_by_id(participant_id)
	if participant.is_empty():
		return {}
	return RegionUnlockProcessor.get_region_visual_states(
		region_unlock_rules,
		region_adjacency_rows,
		get_all_region_upt_summaries(),
		regional_population,
		participant,
		region_unlock_projects
	)

func get_region_expansion_visual_state(neighborhood_id: String, participant_id: String = "player") -> String:
	var states := get_region_expansion_visual_states(participant_id)
	return str(states.get(neighborhood_id, "none"))

func start_region_unlock_project(project_id: String, participant_id: String = "player") -> Dictionary:
	var available_projects := get_available_region_unlock_projects(participant_id)
	var start_result := RegionUnlockProcessor.start_project(available_projects, project_id, get_game_date_text())
	if not bool(start_result.get("ok", false)):
		return start_result

	var project: Dictionary = start_result.get("project", {})
	var cost := float(project.get("cost", 0.0))
	var participant := _get_participant_by_id(participant_id)
	if participant.is_empty():
		return {"ok": false, "reason": "Participante inexistente.", "project_id": project_id}
	if not Participant.can_afford(participant, cost):
		return {"ok": false, "reason": "Caixa insuficiente.", "project_id": project_id, "cost": cost}

	if cost > 0.0:
		var updated_participant := Participant.spend_cash(participant, cost)
		updated_participant = Participant.record_transaction(
			updated_participant,
			_create_transaction("region_unlock_project", -cost, "Projeto territorial: %s" % project_id, "expense", "map", project_id)
		)
		_set_participant_by_id(participant_id, updated_participant)
		project["participant_cash_after"] = float(updated_participant.get("cash", 0.0))

	region_unlock_projects[project_id] = project.duplicate(true)
	EventBus.emit(EventCatalog.REGION_UNLOCK_PROJECT_STARTED, project)

	var completed: Array[Dictionary] = []
	if str(project.get("status", "")) == RegionUnlockProcessor.STATUS_COMPLETED:
		completed = _complete_region_unlock_projects([project])

	return {
		"ok": true,
		"project": region_unlock_projects.get(project_id, project).duplicate(true),
		"completed": completed
	}

func manifest_interest_in_lot(lot_id: String, participant_id: String = "player") -> Dictionary:
	ensure_map_lots_initialized()
	var participant := player
	if participant_id != "player":
		participant = _get_npc_by_id(participant_id)
	return MapState.manifest_interest_in_lot(map_lots, lot_id, participant)

func _process_region_unlock_projects() -> Array[Dictionary]:
	if region_unlock_projects.is_empty():
		return []
	var result := RegionUnlockProcessor.process_projects(region_unlock_projects, get_game_date_text())
	region_unlock_projects = result.get("projects", region_unlock_projects)
	return _complete_region_unlock_projects(result.get("completed", []))

func _complete_region_unlock_projects(projects: Array) -> Array[Dictionary]:
	var completed_results: Array[Dictionary] = []
	for project in projects:
		if typeof(project) != TYPE_DICTIONARY:
			continue
		var project_data: Dictionary = project
		var target_id := str(project_data.get("unlock_target", ""))
		var area_percent := float(project_data.get("area_release_percent", MapState.REGION_RELEASE_AREA_PERCENT))
		var unlocked_lots := MapState.unlock_next_area_batch_for_region(map_lots, target_id, area_percent)
		project_data["unlocked_lots"] = unlocked_lots
		region_unlock_projects[str(project_data.get("id", ""))] = project_data.duplicate(true)
		var event_data := {
			"project": project_data.duplicate(true),
			"region_id": target_id,
			"unlocked_lots": unlocked_lots,
			"area_release_percent": area_percent,
			"date": get_game_date_text()
		}
		EventBus.emit(EventCatalog.REGION_UNLOCKED, event_data)
		EventBus.emit(EventCatalog.REGIONAL_INFRASTRUCTURE_UPDATED, event_data)
		completed_results.append(event_data)
	return completed_results

func calculate_land_price(neighborhood: Dictionary, lot_type_id: String) -> float:
	return MapState.calculate_land_price(neighborhood, lot_type_id, upt_lot_types)

func _get_neighborhood_for_lot(grid_x: int, grid_z: int, grid_depth: int) -> Dictionary:
	return MapState.get_neighborhood_for_lot(neighborhood_rows, grid_x, grid_z, grid_depth)

func _get_neighborhood_rows_by_access_order() -> Array[Dictionary]:
	return MapState.get_neighborhood_rows_by_access_order(neighborhood_rows)

func _select_lot_type_for_neighborhood(neighborhood: Dictionary, grid_x: int, grid_z: int) -> String:
	return MapState.select_lot_type_for_neighborhood(neighborhood, grid_x, grid_z)

func _get_location_class_factor(location_class: String) -> float:
	return MapState.get_location_class_factor(location_class)



# ═══════════════════════════════════════════════════════════
# Bancos, Crédito e Financiamentos (Módulo 11)
# ═══════════════════════════════════════════════════════════

## Processa cobrança de crédito no ciclo mensal para todos os participantes.
## Chamado por advance_day() quando month_changed.
func _process_monthly_credit_collection() -> void:
	var result := BankFlowProcessor.process_monthly_credit_collection(
		player, npcs, credit_rules, current_month, current_year
	)
	player = result.get("player", player)
	npcs = result.get("npcs", npcs)
	_emit_bank_events(result.get("events", []))

## Emite eventos de crédito baseados no resultado da cobrança mensal.
func _emit_bank_events(events: Array) -> void:
	for event in events:
		if typeof(event) != TYPE_DICTIONARY:
			continue
		EventBus.emit(str(event.get("name", "")), event.get("data", {}))

## Solicita um empréstimo para o jogador.
## Retorna dicionário com resultado da operação.
func request_loan(amount: float, term_months: int, guarantee_assets: Array = []) -> Dictionary:
	var result := BankFlowProcessor.request_player_loan(player, amount, term_months, credit_rules, guarantee_assets, get_game_date_text())
	if result.get("ok", false):
		player = result.get("participant", player)
		_emit_bank_events(result.get("events", []))
	return result

## Solicita um financiamento imobiliário para o jogador.
## Retorna dicionário com resultado da operação.
func request_financing(total_amount: float, down_payment: float, term_months: int, property_asset: Dictionary = {}) -> Dictionary:
	var result := BankFlowProcessor.request_player_financing(player, total_amount, down_payment, term_months, credit_rules, property_asset, get_game_date_text())
	if result.get("ok", false):
		player = result.get("participant", player)
		_emit_bank_events(result.get("events", []))
	return result

## Analisa crédito do jogador.
## Retorna dicionário com score, risco e elegibilidade.
func analyze_credit(amount: float = 0.0, guarantee_assets: Array = []) -> Dictionary:
	return BankProcessor.analyze_credit(player, credit_rules, amount, guarantee_assets)

## Retorna contratos ativos do jogador.
func get_player_active_loans() -> Array[Dictionary]:
	return BankProcessor.get_active_contracts(player)

## Retorna dívidas totais do jogador.
func get_player_total_debt() -> float:
	return BankProcessor.calculate_total_debt(player)

## Retorna um resumo financeiro completo do jogador (incluindo dívidas).
func get_player_complete_financial_summary() -> Dictionary:
	return BankFlowProcessor.get_player_complete_financial_summary(player, credit_rules)

func _round_to(value: float, decimals: int) -> float:
	var multiplier := pow(10.0, float(decimals))
	return round(value * multiplier) / multiplier

func _get_rule_value(rules: Dictionary, rule_id: String, fallback: float) -> float:
	var rule: Dictionary = rules.get(rule_id, {})
	if rule.is_empty():
		return fallback
	return float(rule.get("value", fallback))

## Aplica atualizações de receita/custo de ativos nos lotes do map_lots.
## lot_updates: {lot_id: {monthly_revenue, monthly_cost, monthly_income, ...}}
func _apply_lot_updates(lot_updates: Dictionary) -> void:
	for lot_id in lot_updates:
		if not map_lots.has(lot_id):
			continue
		var lot: Dictionary = map_lots.get(lot_id, {}).duplicate(true)
		var update: Dictionary = lot_updates[lot_id]
		for key in update:
			lot[key] = update[key]
		map_lots[lot_id] = lot

func _create_land_asset(lot: Dictionary) -> Dictionary:
	return TerrainProcessor.create_land_asset(lot)

func _create_concession_asset(auction: Dictionary) -> Dictionary:
	var concession_id := str(auction.get("concession_id", ""))
	var concession := get_concession_state(concession_id)
	var final_price := float(auction.get("final_price", auction.get("current_bid", 0.0)))
	var monthly_revenue := float(concession.get("monthly_revenue", 0.0))
	var monthly_cost := float(concession.get("monthly_cost", 0.0))
	return {
		"id": "concession_%s_%s" % [concession_id, str(auction.get("id", ""))],
		"type": "concession",
		"asset_type": "concession",
		"category": "concession",
		"concession_id": concession_id,
		"name": str(concession.get("name", auction.get("concession_name", concession_id))),
		"service_type": str(concession.get("service_type", auction.get("service_type", ""))),
		"market_value": max(final_price, float(concession.get("market_value", 0.0))),
		"purchase_price": final_price,
		"monthly_revenue": monthly_revenue,
		"monthly_cost": monthly_cost,
		"monthly_income": monthly_revenue - monthly_cost,
		"term_years": int(auction.get("term_years", concession.get("term_years", 5))),
		"remaining_months": int(auction.get("term_years", concession.get("term_years", 5))) * 12,
		"source_module": "auction",
		"status": "active"
	}

func _get_participant_by_id(participant_id: String) -> Dictionary:
	if participant_id == "player":
		return player
	return _get_npc_by_id(participant_id)

func _ensure_participant_visual_identities() -> void:
	player = Participant.ensure_visual_identity(player)
	for index in range(npcs.size()):
		npcs[index] = Participant.ensure_visual_identity(npcs[index])

func _sync_active_npcs_for_player_level() -> void:
	var catalog_rows: Array[Dictionary] = NpcCatalog.load_initial_npc_rows()
	if catalog_rows.is_empty():
		return

	var target_count: int = NpcCatalog.get_active_npc_limit_for_player_level(get_player_level(), catalog_rows.size())
	if npcs.size() >= target_count:
		return

	var existing_ids: Dictionary = {}
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		existing_ids[str(npc.get("id", ""))] = true

	for row in catalog_rows:
		if npcs.size() >= target_count:
			break
		var npc_id: String = str(row.get("id", ""))
		if npc_id.is_empty() or existing_ids.has(npc_id):
			continue
		var new_npcs: Array[Dictionary] = NpcCatalog.create_npcs_from_rows([row])
		if new_npcs.is_empty():
			continue
		npcs.append(Participant.ensure_visual_identity(new_npcs[0]))
		existing_ids[npc_id] = true

func _set_participant_by_id(participant_id: String, participant: Dictionary) -> void:
	if participant_id == "player":
		player = Participant.refresh_financials(participant)
		_sync_active_npcs_for_player_level()
		return

	for index in range(npcs.size()):
		if str(npcs[index].get("id", "")) == participant_id:
			npcs[index] = Participant.refresh_financials(participant)
			return

func _get_npc_by_id(npc_id: String) -> Dictionary:
	for npc in npcs:
		if str(npc.get("id", "")) == npc_id:
			return npc
	return {}
