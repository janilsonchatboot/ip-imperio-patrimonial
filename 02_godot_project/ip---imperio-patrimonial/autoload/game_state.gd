extends Node

const AssetRevenueProcessor := preload("res://scripts/core/asset_revenue_processor.gd")
const AssetVisualStateProcessor := preload("res://scripts/core/asset_visual_state_processor.gd")
const AnnualCycleProcessor := preload("res://scripts/core/annual_cycle_processor.gd")
const AuctionFlowProcessor := preload("res://scripts/core/auction_flow_processor.gd")
const AuctionProcessor := preload("res://scripts/core/auction_processor.gd")
const BankFlowProcessor := preload("res://scripts/core/bank_flow_processor.gd")
const BankProcessor := preload("res://scripts/core/bank_processor.gd")
const BalanceCatalogLoader := preload("res://scripts/core/balance_catalog_loader.gd")
const Calendar := preload("res://scripts/core/calendar.gd")
const ConstructionProcessor := preload("res://scripts/core/construction_processor.gd")
const EconomyProcessor := preload("res://scripts/core/economy_processor.gd")
const ProfessionalProcessor := preload("res://scripts/professionals/professional_processor.gd")
const ProfessionalFlowProcessor := preload("res://scripts/professionals/professional_flow_processor.gd")
const EventCatalog := preload("res://scripts/core/event_catalog.gd")
const GameStateSnapshotProcessor := preload("res://scripts/core/game_state_snapshot_processor.gd")
const GovernanceProcessor := preload("res://scripts/core/governance_processor.gd")
const InvestmentProcessor := preload("res://scripts/core/investment_processor.gd")
const LocationVocationFitProcessor := preload("res://scripts/core/location_vocation_fit_processor.gd")
const RealEstateValuationProcessor := preload("res://scripts/core/real_estate_valuation_processor.gd")
const MapState := preload("res://scripts/map/map_state.gd")
const CivicLandmarkProcessor := preload("res://scripts/map/civic_landmark_processor.gd")
const StrategicLandmarkProgressProcessor := preload("res://scripts/map/strategic_landmark_progress_processor.gd")
const MonthlyCycleProcessor := preload("res://scripts/core/monthly_cycle_processor.gd")
const NpcActionExecutor := preload("res://scripts/npcs/npc_action_executor.gd")
const NpcAuctionExecutor := preload("res://scripts/npcs/npc_auction_executor.gd")
const NpcCatalog := preload("res://scripts/npcs/npc_catalog.gd")
const NpcDecisionProcessor := preload("res://scripts/npcs/npc_decision_processor.gd")
const NpcRelationshipProcessor := preload("res://scripts/npcs/npc_relationship_processor.gd")
const Participant := preload("res://scripts/participants/participant.gd")
const PopulationSystem := preload("res://scripts/population/population_system.gd")
const PopulationNewsConnector := preload("res://scripts/population/population_news_connector.gd")
const PropertyCatalogProcessor := preload("res://scripts/core/property_catalog_processor.gd")
const RegionUnlockProcessor := preload("res://scripts/map/region_unlock_processor.gd")
const RegionUnlockFlowProcessor := preload("res://scripts/map/region_unlock_flow_processor.gd")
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
const NPC_RELATIONSHIP_RULES_JSON := "res://data/npcs/relationship_rules.json"
const DEFAULT_MAP_GRID_WIDTH := 50
const DEFAULT_MAP_GRID_DEPTH := 40
const MAP_REFERENCE_UPT := 11000
const DEFAULT_GAME_HOUR := 8
const DEFAULT_GAME_MINUTE := 0
const DEFAULT_GAME_SECOND := 0
const REAL_SECONDS_PER_GAME_DAY := 600.0
const GAME_SECONDS_PER_REAL_SECOND := float(24 * 3600) / REAL_SECONDS_PER_GAME_DAY
const REALTIME_CLOCK_STEP_SECONDS := 60

var game_name: String = "IP — Império Patrimonial"
var current_day: int = 1
var current_month: int = 1
var current_year: int = 1
var current_hour: int = DEFAULT_GAME_HOUR
var current_minute: int = DEFAULT_GAME_MINUTE
var current_second: int = DEFAULT_GAME_SECOND
var realtime_clock_enabled: bool = true

var player: Dictionary = {}
var npcs: Array[Dictionary] = []
var map_lots: Dictionary = {}
var auctions: Dictionary = {}
var regional_population: Dictionary = {}
var region_unlock_projects: Dictionary = {}
var civic_landmarks_built: Dictionary = {}
var strategic_landmark_projects: Dictionary = {}
var lot_interest_history: Array = []

var _player_cash_fallback: float = 250000.0
var _player_net_worth_fallback: float = 250000.0
var _player_monthly_income_fallback: float = 0.0
var _population_news_connector: PopulationNewsConnector = null
var _realtime_game_seconds_accumulator: float = 0.0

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
var npc_relationship_rules: Dictionary = {}

func _ready() -> void:
	_initialize_participants()
	load_balance_data()
	_init_population_news()
	EventBus.emit(EventCatalog.GAME_STARTED, get_state_snapshot())

func _process(delta: float) -> void:
	if not realtime_clock_enabled or delta <= 0.0:
		return
	if get_tree() != null and get_tree().paused:
		return
	_advance_realtime_clock(delta)

func _advance_realtime_clock(delta: float) -> void:
	_realtime_game_seconds_accumulator += delta * GAME_SECONDS_PER_REAL_SECOND
	var game_seconds_to_apply := int(floor(_realtime_game_seconds_accumulator / REALTIME_CLOCK_STEP_SECONDS)) * REALTIME_CLOCK_STEP_SECONDS
	if game_seconds_to_apply <= 0:
		return
	_realtime_game_seconds_accumulator -= float(game_seconds_to_apply)
	advance_time_seconds(game_seconds_to_apply)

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
	var catalogs := BalanceCatalogLoader.load_catalogs({
		"rent_rules": RENT_RULES_CSV,
		"upt": UPT_CSV,
		"neighborhoods": NEIGHBORHOODS_CSV,
		"region_upt_distribution": REGION_UPT_DISTRIBUTION_CSV,
		"road_infrastructure": ROAD_INFRASTRUCTURE_CSV,
		"population_rules": POPULATION_RULES_CSV,
		"demand_rules": DEMAND_RULES_CSV,
		"occupancy_rules": OCCUPANCY_RULES_CSV,
		"urban_growth_rules": URBAN_GROWTH_RULES_CSV,
		"jobs_rules": JOBS_RULES_CSV,
		"decay_rules": DECAY_RULES_CSV,
		"tax_rules": TAX_RULES_CSV,
		"governance_rules": GOVERNANCE_RULES_CSV,
		"region_adjacency": REGION_ADJACENCY_CSV,
		"region_unlock_rules": REGION_UNLOCK_RULES_CSV,
		"property_types": PROPERTY_TYPES_CSV,
		"stocks": STOCKS_CSV
	})
	rent_rules = catalogs.get("rent_rules", {})
	upt_lot_types = catalogs.get("upt_lot_types", {})
	neighborhood_rows = catalogs.get("neighborhood_rows", [])
	region_upt_distribution = catalogs.get("region_upt_distribution", {})
	road_infrastructure = catalogs.get("road_infrastructure", {})
	neighborhoods = catalogs.get("neighborhoods", {})
	population_rules = catalogs.get("population_rules", {})
	demand_rules = catalogs.get("demand_rules", {})
	occupancy_rules = catalogs.get("occupancy_rules", {})
	urban_growth_rules = catalogs.get("urban_growth_rules", {})
	jobs_rules = catalogs.get("jobs_rules", {})
	decay_rules = catalogs.get("decay_rules", {})
	tax_rules = catalogs.get("tax_rules", {})
	credit_rules = catalogs.get("credit_rules", {})
	governance_rules = catalogs.get("governance_rules", {})
	professional_types = catalogs.get("professional_types", {})
	region_adjacency_rows = catalogs.get("region_adjacency_rows", [])
	region_unlock_rules = catalogs.get("region_unlock_rules", {})
	building_types = catalogs.get("building_types", {})
	stock_types = catalogs.get("stock_types", {})
	npc_relationship_rules = NpcRelationshipProcessor.load_relationship_rules(NPC_RELATIONSHIP_RULES_JSON)
	for error in catalogs.get("errors", []):
		push_error(str(error))

	ensure_map_lots_initialized()
	_sync_strategic_landmark_projects("initial_load")

func get_game_date_text() -> String:
	return Calendar.format_date_time(current_day, current_month, current_year, current_hour, current_minute, current_second)

func get_game_time_text() -> String:
	return Calendar.format_time(current_hour, current_minute, current_second)

func advance_day() -> Dictionary:
	var time_result := advance_time(24)
	var day_results: Array = time_result.get("day_results", [])
	if not day_results.is_empty():
		return day_results.back()
	return {
		"month_changed": false,
		"year_changed": false,
		"monthly_result": 0.0,
		"income_received": 0.0,
		"expense_paid": 0.0,
		"completed_constructions": [],
		"finalized_auctions": [],
		"completed_region_unlocks": [],
		"daily_business_income": {},
		"strategic_landmark_projects_started": [],
		"strategic_landmark_projects_completed": [],
		"npc_actions": [],
		"annual_result": {}
	}

func advance_time(hours: int = 1) -> Dictionary:
	return advance_time_seconds(maxi(0, hours) * 3600)

func advance_time_seconds(seconds: int = 1) -> Dictionary:
	var seconds_to_advance: int = maxi(0, seconds)
	var day_results: Array = []
	var remaining_seconds := seconds_to_advance
	while remaining_seconds > 0:
		var current_total_seconds := (current_hour * 3600) + (current_minute * 60) + current_second
		var seconds_until_day_close := (24 * 3600) - current_total_seconds
		if seconds_until_day_close <= 0:
			seconds_until_day_close = 24 * 3600
		var step: int = mini(remaining_seconds, seconds_until_day_close)
		current_total_seconds += step
		remaining_seconds -= step
		if current_total_seconds >= 24 * 3600:
			current_hour = 0
			current_minute = 0
			current_second = 0
			day_results.append(_complete_day_cycle())
		else:
			current_hour = int(current_total_seconds / 3600)
			current_minute = int((current_total_seconds % 3600) / 60)
			current_second = current_total_seconds % 60
	_emit_time_advanced(seconds_to_advance, day_results.size())
	return {
		"date": get_game_date_text(),
		"time": get_game_time_text(),
		"hour": current_hour,
		"minute": current_minute,
		"second": current_second,
		"seconds_advanced": seconds_to_advance,
		"hours_advanced": int(seconds_to_advance / 3600),
		"days_completed": day_results.size(),
		"day_results": day_results
	}

func _complete_day_cycle() -> Dictionary:
	_emit_day_started()
	var calendar_result := _advance_calendar_day()
	var month_changed: bool = bool(calendar_result["month_changed"])
	var year_changed: bool = bool(calendar_result["year_changed"])

	var construction_progress_result := _process_daily_construction_progress()
	var completed_constructions: Array = construction_progress_result.get("completed", [])
	var finalized_auctions := _process_auction_deadlines()
	var completed_region_unlocks := _process_region_unlock_projects()
	var landmark_sync_result := _sync_strategic_landmark_projects("daily")
	var landmark_progress_result := _process_strategic_landmark_progress()
	_emit_daily_domain_events(construction_progress_result, finalized_auctions, landmark_sync_result, landmark_progress_result)
	var daily_business_result := _process_daily_business_revenues()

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
		"daily_business_income": daily_business_result,
		"strategic_landmark_projects_started": landmark_sync_result.get("started", []),
		"strategic_landmark_projects_completed": landmark_progress_result.get("completed", []),
		"npc_actions": monthly_cycle_result.get("npc_actions", []),
		"annual_result": annual_cycle_result
	}

func _emit_time_advanced(seconds_advanced: int, days_completed: int) -> void:
	EventBus.emit(EventCatalog.TIME_ADVANCED, {
		"date": get_game_date_text(),
		"time": get_game_time_text(),
		"day": current_day,
		"month": current_month,
		"year": current_year,
		"hour": current_hour,
		"minute": current_minute,
		"second": current_second,
		"seconds_advanced": seconds_advanced,
		"hours_advanced": int(seconds_advanced / 3600),
		"days_completed": days_completed
	})

func _emit_day_started() -> void:
	EventBus.emit(EventCatalog.DAY_STARTED, {
		"date": get_game_date_text(),
		"time": get_game_time_text(),
		"day": current_day,
		"month": current_month,
		"year": current_year,
		"hour": current_hour,
		"minute": current_minute,
		"second": current_second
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

func _emit_daily_domain_events(
	construction_progress_result: Dictionary,
	finalized_auctions: Array,
	landmark_sync_result: Dictionary = {},
	landmark_progress_result: Dictionary = {}
) -> void:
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
	for started_value in landmark_sync_result.get("started", []):
		if typeof(started_value) == TYPE_DICTIONARY:
			EventBus.emit(EventCatalog.STRATEGIC_LANDMARK_PROJECT_STARTED, (started_value as Dictionary).duplicate(true))
	var landmark_updates: Array = landmark_progress_result.get("updated", [])
	if not landmark_updates.is_empty():
		EventBus.emit(EventCatalog.STRATEGIC_LANDMARK_PROGRESS_UPDATED, {
			"date": get_game_date_text(),
			"updated": landmark_updates
		})
	for completed_value in landmark_progress_result.get("completed", []):
		if typeof(completed_value) == TYPE_DICTIONARY:
			EventBus.emit(EventCatalog.STRATEGIC_LANDMARK_COMPLETED, (completed_value as Dictionary).duplicate(true))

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
	var visual_state_result := _process_monthly_asset_visual_states()
	if not (visual_state_result.get("changes", []) as Array).is_empty():
		monthly_lots = get_monthly_active_map_lots()
		regional_result = recalculate_regional_population_demand("monthly_visual_state", monthly_lots)
	var revenue_result := recalculate_asset_revenues_from_regional_demand("monthly_cycle")
	var market_result: Dictionary = revenue_result.get("market_assets", {})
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
		"visual_state_changes": visual_state_result.get("changes", []),
		"investment_market": market_result,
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
		completed_region_unlocks,
		governance_rules
	)
	player = result.get("updated_player", player)
	npcs = result.get("updated_npcs", npcs)
	var annual_rent_result := _apply_annual_rent_valuation()
	var event_payload := AnnualCycleProcessor.get_public_event_payload(result)
	event_payload["annual_rent_valuation"] = annual_rent_result
	EventBus.emit(EventCatalog.YEAR_STARTED, event_payload)
	return event_payload

func _apply_annual_rent_valuation() -> Dictionary:
	if regional_population.is_empty():
		recalculate_regional_population_demand("annual_rent_valuation")

	var player_rent_result := RealEstateValuationProcessor.apply_annual_rent_valuation(
		player,
		building_types,
		regional_population,
		rent_rules
	)
	player = player_rent_result.get("participant", player)
	var player_revenue_result := AssetRevenueProcessor.recalculate_participant_asset_revenues(
		player,
		building_types,
		regional_population,
		demand_rules,
		rent_rules,
		occupancy_rules,
		false
	)
	player = player_revenue_result.get("participant", player)
	_apply_lot_updates(player_revenue_result.get("lot_updates", {}))

	var updated_npcs: Array[Dictionary] = []
	var updated_npc_rents := 0
	var updated_npc_revenues := 0
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_rent_result := RealEstateValuationProcessor.apply_annual_rent_valuation(
			npc,
			building_types,
			regional_population,
			rent_rules
		)
		var updated_npc: Dictionary = npc_rent_result.get("participant", npc)
		var npc_revenue_result := AssetRevenueProcessor.recalculate_participant_asset_revenues(
			updated_npc,
			building_types,
			regional_population,
			demand_rules,
			rent_rules,
			occupancy_rules,
			false
		)
		updated_npc = npc_revenue_result.get("participant", updated_npc)
		_apply_lot_updates(npc_revenue_result.get("lot_updates", {}))
		updated_npcs.append(updated_npc)
		updated_npc_rents += int(npc_rent_result.get("updated_assets", 0))
		updated_npc_revenues += int(npc_revenue_result.get("updated_assets", 0))
	npcs = updated_npcs

	return {
		"player_updated_rents": int(player_rent_result.get("updated_assets", 0)),
		"player_updated_revenues": int(player_revenue_result.get("updated_assets", 0)),
		"npc_updated_rents": updated_npc_rents,
		"npc_updated_revenues": updated_npc_revenues
	}

func _process_player_monthly_finances() -> Dictionary:
	player = Participant.refresh_financials(player)
	var gross_revenue := float(player.get("gross_monthly_revenue", player_monthly_income))
	var monthly_cash_revenue := _calculate_monthly_cash_revenue_after_daily_sales(player, gross_revenue)
	var monthly_costs := float(player.get("monthly_costs", 0.0))
	var player_monthly_result := MonthlyCycleProcessor.process_player_monthly_cycle(
		player,
		gross_revenue,
		monthly_costs,
		player_net_worth,
		tax_rules,
		current_month,
		current_year,
		get_game_date_text(),
		monthly_cash_revenue
	)
	player = player_monthly_result.get("participant", player)
	var auto_payment_result := _apply_player_auto_bill_payment()
	player_monthly_result["auto_payment_result"] = auto_payment_result
	player_monthly_result["pending_total"] = float(Participant.get_pending_bills_total(player).get("total_unpaid", 0.0))
	_sync_active_npcs_for_player_level()
	return player_monthly_result

func _apply_player_auto_bill_payment() -> Dictionary:
	var payment_result := Participant.auto_pay_pending_bills(player)
	player = payment_result.get("participant", player)
	if float(payment_result.get("total_paid", 0.0)) > 0.0:
		var regularization_result := _try_regularize_player_after_bill_payment()
		payment_result["regularization_result"] = regularization_result
		EventBus.emit(EventCatalog.BILLS_PAID, {
			"date": get_game_date_text(),
			"total_paid": payment_result.get("total_paid", 0.0),
			"paid_bills": payment_result.get("paid_bills", []),
			"unpaid_bills": payment_result.get("unpaid_bills", []),
			"remaining_cash": payment_result.get("remaining_cash", player_cash),
			"payment_mode": "automatic"
		})
	return payment_result

func _emit_pending_bills_generated(player_monthly_result: Dictionary) -> void:
	EventBus.emit(EventCatalog.PENDING_BILLS_GENERATED, {
		"participant_id": "player",
		"bills": player_monthly_result.get("new_bills", []),
		"total_amount": float(player_monthly_result.get("pending_total", 0.0)),
		"month": current_month,
		"year": current_year
	})

func _process_daily_business_revenues() -> Dictionary:
	var player_result := AssetRevenueProcessor.process_daily_business_revenues(
		player,
		building_types,
		get_game_date_text()
	)
	player = player_result.get("participant", player)

	var updated_npcs: Array[Dictionary] = []
	var npc_results: Array[Dictionary] = []
	var npc_income := 0.0
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_result := AssetRevenueProcessor.process_daily_business_revenues(
			npc,
			building_types,
			get_game_date_text()
		)
		updated_npcs.append(npc_result.get("participant", npc))
		npc_income += float(npc_result.get("income_received", 0.0))
		if float(npc_result.get("income_received", 0.0)) > 0.0:
			npc_results.append({
				"participant_id": str(npc.get("id", "")),
				"income_received": float(npc_result.get("income_received", 0.0)),
				"asset_count": int(npc_result.get("asset_count", 0))
			})
	npcs = updated_npcs

	return {
		"player_income": float(player_result.get("income_received", 0.0)),
		"player_asset_count": int(player_result.get("asset_count", 0)),
		"player_details": player_result.get("details", []),
		"npc_income": npc_income,
		"npc_results": npc_results
	}

func _calculate_monthly_cash_revenue_after_daily_sales(participant: Dictionary, gross_revenue: float) -> float:
	if gross_revenue <= 0.0:
		return gross_revenue
	var daily_business_monthly_revenue := AssetRevenueProcessor.calculate_daily_business_monthly_revenue(
		participant,
		building_types
	)
	return max(0.0, gross_revenue - daily_business_monthly_revenue)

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
		"visual_state_changes": monthly_cycle_result.get("visual_state_changes", []),
		"npc_actions": monthly_cycle_result.get("npc_actions", [])
	})

func _emit_day_finished(month_changed: bool, year_changed: bool) -> void:
	var payload := {
		"date": get_game_date_text(),
		"time": get_game_time_text(),
		"day": current_day,
		"month": current_month,
		"year": current_year,
		"hour": current_hour,
		"minute": current_minute,
		"second": current_second,
		"month_changed": month_changed,
		"year_changed": year_changed
	}
	EventBus.emit(EventCatalog.DAY_ENDED, payload)
	EventBus.emit(EventCatalog.DAY_ADVANCED, payload)

func get_state_snapshot() -> Dictionary:
	return GameStateSnapshotProcessor.build_snapshot(
		get_game_date_text(),
		current_day,
		current_month,
		current_year,
		current_hour,
		current_minute,
		current_second,
		player,
		npcs,
		map_lots,
		regional_population,
		region_unlock_projects,
		civic_landmarks_built,
		strategic_landmark_projects,
		lot_interest_history,
		auctions,
		_get_gazeta_news_snapshot()
	)

func save_game(path: String = "user://savegame.json") -> bool:
	return Persistence.save_json(path, get_state_snapshot())

func load_game(path: String = "user://savegame.json") -> bool:
	var data = Persistence.load_json(path)
	if typeof(data) != TYPE_DICTIONARY:
		return false

	var hydrate_result := GameStateSnapshotProcessor.hydrate_snapshot(
		data,
		current_day,
		current_month,
		current_year,
		current_hour,
		current_minute,
		current_second,
		player_cash,
		player_monthly_income,
		player_net_worth
	)
	if not bool(hydrate_result.get("ok", false)):
		return false

	current_day = int(hydrate_result.get("day", current_day))
	current_month = int(hydrate_result.get("month", current_month))
	current_year = int(hydrate_result.get("year", current_year))
	current_hour = int(hydrate_result.get("hour", current_hour))
	current_minute = int(hydrate_result.get("minute", current_minute))
	current_second = int(hydrate_result.get("second", current_second))
	player = hydrate_result.get("player", player)
	npcs = hydrate_result.get("npcs", npcs)
	_ensure_participant_visual_identities()
	map_lots = hydrate_result.get("map_lots", map_lots)
	regional_population = hydrate_result.get("regional_population", regional_population)
	region_unlock_projects = hydrate_result.get("region_unlock_projects", region_unlock_projects)
	civic_landmarks_built = hydrate_result.get("civic_landmarks", civic_landmarks_built)
	strategic_landmark_projects = hydrate_result.get("strategic_landmark_projects", strategic_landmark_projects)
	lot_interest_history = hydrate_result.get("lot_interest_history", lot_interest_history)
	_sync_strategic_landmark_projects("load_game")
	auctions = hydrate_result.get("auctions", auctions)

	var news_data: Array = hydrate_result.get("gazeta_news", [])
	if not news_data.is_empty() and has_node("/root/Gazeta"):
		Gazeta.load_news_snapshot(news_data)

	EventBus.emit(EventCatalog.GAME_LOADED, get_state_snapshot())
	return true

func _process_npc_monthly_income() -> void:
	var cash_revenue_overrides: Dictionary = {}
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_id := str(npc.get("id", ""))
		var gross_revenue := float(npc.get("gross_monthly_revenue", 0.0))
		cash_revenue_overrides[npc_id] = _calculate_monthly_cash_revenue_after_daily_sales(npc, gross_revenue)
	var npc_monthly_result := MonthlyCycleProcessor.process_npc_monthly_cycle(
		npcs,
		tax_rules,
		current_month,
		current_year,
		get_game_date_text(),
		cash_revenue_overrides
	)
	npcs = npc_monthly_result.get("npcs", npcs)

func process_npc_simple_actions(max_actions: int = 2, lots_override: Dictionary = {}) -> Array:
	ensure_map_lots_initialized()
	if regional_population.is_empty():
		recalculate_regional_population_demand("npc_actions")
	var source_lots: Dictionary = lots_override if not lots_override.is_empty() else map_lots
	var action_plan := NpcDecisionProcessor.plan_simple_monthly_actions(
		npcs,
		source_lots,
		building_types,
		professional_types,
		max_actions,
		regional_population
	)

	var actions: Array = NpcActionExecutor.execute_simple_monthly_action_plans(self, action_plan, max_actions)
	if not actions.is_empty():
		EventBus.emit(EventCatalog.NPC_SIMPLE_ACTIONS_PROCESSED, {
			"date": get_game_date_text(),
			"actions": actions
		})
	return actions

func _process_auction_deadlines() -> Array:
	_process_npc_auction_bids_before_deadline()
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

func _process_npc_auction_bids_before_deadline() -> void:
	for auction_id_data in auctions.keys():
		var auction_id := str(auction_id_data)
		var auction: Dictionary = get_auction_state(auction_id)
		if str(auction.get("status", "")) != "active":
			continue
		if int(auction.get("days_remaining", 0)) > 1:
			continue
		if str(auction.get("highest_bidder_id", "")) == "player":
			continue
		process_npc_auction_bids(auction_id, 1)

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

func get_player_bill_payment_settings() -> Dictionary:
	return Participant.get_bill_payment_settings(player)

func set_player_auto_bill_payment(enabled: bool, all_types: bool, selected_types: Array) -> Dictionary:
	player = Participant.set_auto_bill_payment(player, enabled, all_types, selected_types)
	return get_player_bill_payment_settings()

# Paga manualmente todas as contas pendentes do jogador
# Retorna dicionario com resultado da operacao
func pay_player_pending_bills() -> Dictionary:
	var payment_result := Participant.pay_pending_bills(player)
	player = payment_result.get("participant", player)

	if payment_result.get("total_paid", 0.0) > 0.0:
		var regularization_result := _try_regularize_player_after_bill_payment()
		payment_result["regularization_result"] = regularization_result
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
		var regularization_result := _try_regularize_player_after_bill_payment()
		payment_result["regularization_result"] = regularization_result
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

func _try_regularize_player_after_bill_payment() -> Dictionary:
	var regularization_result := GovernanceProcessor.try_regularize_participant(player, governance_rules)
	player = regularization_result.get("participant", player)
	if bool(regularization_result.get("regularized", false)):
		EventBus.emit(EventCatalog.GOVERNANCE_LEGAL_STATE_CHANGED, {
			"participant_id": "player",
			"previous_state": regularization_result.get("previous_legal_state", "regular"),
			"new_state": regularization_result.get("new_legal_state", "regular"),
			"infraction_count": int(player.get("governance_infraction_count", 0)),
			"reason": regularization_result.get("reason", "")
		})
	return regularization_result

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
	return _get_dynamic_concession_catalog()

func get_concession_state(concession_id: String) -> Dictionary:
	return _get_dynamic_concession_catalog().get(concession_id, {})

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
		get_game_date_text(),
		get_concession_state(concession_id)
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

	var participant := _get_participant_by_id(participant_id)
	var bid_result := AuctionFlowProcessor.place_bid(
		auctions,
		auction_id,
		participant,
		participant_id,
		amount,
		get_active_purchase_auction_count(participant_id),
		get_active_concession_auction_count(participant_id),
		get_game_date_text()
	)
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

	var result := NpcAuctionExecutor.execute_auction_bid_rounds(
		self,
		npcs,
		auction_id,
		auction,
		auction_subject,
		max_rounds
	)
	if bool(result.get("ok", false)) and not (result.get("bids", []) as Array).is_empty():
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
	var participant := _get_participant_by_id(winner_id)
	var close_result := AuctionFlowProcessor.finalize_public_land(auctions, auction_id, lot, participant, get_game_date_text())
	if not bool(close_result.get("ok", false)):
		return close_result

	auctions = close_result.get("auctions", auctions)
	map_lots[lot_id] = (close_result.get("lot", lot) as Dictionary).duplicate(true)
	if not str(close_result.get("participant_id", "")).is_empty():
		_set_participant_by_id(str(close_result.get("participant_id", "")), close_result.get("participant", participant))

	var result := {
		"ok": true,
		"auction": get_auction_state(auction_id),
		"lot": get_lot_state(lot_id),
		"winner": _get_participant_by_id(winner_id)
	}
	_apply_npc_relationships_from_finalized_auction(result)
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
	var accept_result := AuctionFlowProcessor.accept_private_sale(
		auctions,
		auction_id,
		lot,
		map_lots,
		seller,
		buyer,
		seller_id,
		get_building_types(),
		get_game_date_text()
	)
	if not bool(accept_result.get("ok", false)):
		return accept_result

	auctions = accept_result.get("auctions", auctions)
	map_lots = accept_result.get("map_lots", map_lots)
	_set_participant_by_id(seller_id, accept_result.get("seller", seller))
	_set_participant_by_id(buyer_id, accept_result.get("buyer", buyer))

	var result := {
		"ok": true,
		"auction": get_auction_state(auction_id),
		"lot": get_lot_state(lot_id),
		"seller": _get_participant_by_id(seller_id),
		"buyer": _get_participant_by_id(buyer_id)
	}
	_apply_npc_relationships_from_finalized_auction(result)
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

	var reject_result := AuctionFlowProcessor.reject_private_sale(auctions, auction_id, lot, seller_id)
	if not bool(reject_result.get("ok", false)):
		return reject_result

	auctions = reject_result.get("auctions", auctions)
	map_lots[lot_id] = (reject_result.get("lot", lot) as Dictionary).duplicate(true)

	var result := {"ok": true, "auction": get_auction_state(auction_id), "lot": get_lot_state(lot_id)}
	_apply_npc_relationships_from_finalized_auction(result)
	EventBus.emit(EventCatalog.AUCTION_FINALIZED, result)
	return result

func _finalize_private_sale_auction_deadline(auction_id: String, auction: Dictionary) -> Dictionary:
	var lot_id := str(auction.get("lot_id", ""))
	var lot := get_lot_state(lot_id)
	if lot.is_empty():
		return {"ok": false, "reason": "Lote inexistente.", "auction_id": auction_id, "lot_id": lot_id}

	var flow_result := AuctionFlowProcessor.finalize_private_sale_deadline(auctions, auction_id, lot)
	if not bool(flow_result.get("ok", false)):
		return flow_result
	auctions = flow_result.get("auctions", auctions)
	map_lots[lot_id] = (flow_result.get("lot", lot) as Dictionary).duplicate(true)
	var result := {"ok": true, "auction": get_auction_state(auction_id), "lot": get_lot_state(lot_id)}
	_apply_npc_relationships_from_finalized_auction(result)
	EventBus.emit(EventCatalog.AUCTION_FINALIZED, result)
	return result

func _finalize_concession_auction(auction_id: String, auction: Dictionary) -> Dictionary:
	var winner_id := str(auction.get("highest_bidder_id", ""))
	var participant := _get_participant_by_id(winner_id)
	var close_result := AuctionFlowProcessor.finalize_concession(auctions, auction_id, participant, get_game_date_text())
	if not bool(close_result.get("ok", false)):
		return close_result
	auctions = close_result.get("auctions", auctions)
	if not winner_id.is_empty():
		_set_participant_by_id(winner_id, close_result.get("participant", participant))

	var result := {
		"ok": true,
		"auction": get_auction_state(auction_id),
		"concession": close_result.get("concession", {}),
		"winner": _get_participant_by_id(winner_id)
	}
	_apply_npc_relationships_from_finalized_auction(result)
	EventBus.emit(EventCatalog.AUCTION_FINALIZED, result)
	return result

func apply_npc_relationship_event(npc_id: String, event_id: String, context: Dictionary = {}) -> Dictionary:
	var npc := _get_npc_by_id(npc_id)
	if npc.is_empty():
		return {"ok": false, "reason": "NPC inexistente.", "npc_id": npc_id, "event": event_id}
	var event_result := NpcRelationshipProcessor.apply_player_event(
		npc,
		event_id,
		npc_relationship_rules,
		get_game_date_text(),
		context
	)
	if not bool(event_result.get("ok", false)):
		event_result["npc_id"] = npc_id
		return event_result
	_set_participant_by_id(npc_id, event_result.get("npc", npc))
	var update := event_result.duplicate(true)
	update.erase("npc")
	update["npc_id"] = npc_id
	update["relationship"] = _get_npc_by_id(npc_id).get("relationship_with_player", {}).duplicate(true)
	EventBus.emit(EventCatalog.NPC_RELATIONSHIP_UPDATED, update)
	return update

func _apply_npc_relationships_from_finalized_auction(result: Dictionary) -> void:
	var relationship_result := NpcRelationshipProcessor.process_auction_finalized(
		npcs,
		result,
		npc_relationship_rules,
		get_game_date_text()
	)
	var updates: Array = relationship_result.get("updates", [])
	if updates.is_empty():
		return
	npcs = relationship_result.get("npcs", npcs)
	result["relationship_updates"] = updates.duplicate(true)
	for update in updates:
		if typeof(update) != TYPE_DICTIONARY:
			continue
		EventBus.emit(EventCatalog.NPC_RELATIONSHIP_UPDATED, (update as Dictionary).duplicate(true))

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
	return InvestmentProcessor.calculate_monthly_dividend(invested_value, annual_dividend_yield)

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

func get_lot_building_location_fit(lot_id: String, building_id: String) -> Dictionary:
	ensure_map_lots_initialized()
	var lot := get_lot_state(lot_id)
	var neighborhood_id := str(lot.get("neighborhood_id", ""))
	if regional_population.is_empty() or (not neighborhood_id.is_empty() and not regional_population.has(neighborhood_id)):
		recalculate_regional_population_demand("location_fit")
	var building_data := get_building_data(building_id)
	if lot.is_empty() or building_data.is_empty():
		return LocationVocationFitProcessor.calculate_fit({}, {})
	return LocationVocationFitProcessor.calculate_fit(lot, building_data, regional_population)

func get_building_name(building_id: String) -> String:
	return building_types.get(building_id, {}).get("name", "Desconhecido")

func get_all_building_ids() -> PackedStringArray:
	return PackedStringArray(building_types.keys())

func get_stock_types() -> Dictionary:
	return _get_dynamic_stock_catalog()

func get_stock_data(ticker: String) -> Dictionary:
	return _get_dynamic_stock_catalog().get(ticker.to_upper(), {})

func get_all_stock_tickers() -> PackedStringArray:
	return PackedStringArray(stock_types.keys())

func get_player_stock_market_summary() -> Dictionary:
	return InvestmentProcessor.build_market_summary(player, _get_dynamic_stock_catalog())

func buy_player_stock(ticker: String, quantity: int) -> Dictionary:
	var stock_data := get_stock_data(ticker.to_upper())
	var result := InvestmentProcessor.buy_stock(player, stock_data, quantity, get_game_date_text())
	if not bool(result.get("ok", false)):
		return result

	player = result.get("participant", player)
	EventBus.emit(EventCatalog.STOCK_PURCHASED, {
		"participant_id": "player",
		"ticker": str(result.get("ticker", ticker.to_upper())),
		"quantity": int(result.get("quantity", 0)),
		"amount": float(result.get("amount", 0.0)),
		"price": float(result.get("price", 0.0))
	})
	return result

func sell_player_stock(ticker: String, quantity: int) -> Dictionary:
	var stock_data := get_stock_data(ticker.to_upper())
	var result := InvestmentProcessor.sell_stock(player, stock_data, quantity, get_game_date_text())
	if not bool(result.get("ok", false)):
		return result

	player = result.get("participant", player)
	EventBus.emit(EventCatalog.STOCK_SOLD, {
		"participant_id": "player",
		"ticker": str(result.get("ticker", ticker.to_upper())),
		"quantity": int(result.get("quantity", 0)),
		"amount": float(result.get("amount", 0.0)),
		"price": float(result.get("price", 0.0))
	})
	return result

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
	var participant := _get_participant_by_id(participant_id)
	var hire_result := ProfessionalFlowProcessor.hire_professional(
		participant,
		participant_id,
		type_id,
		professional_types,
		get_game_date_text()
	)
	if not bool(hire_result.get("ok", false)):
		return hire_result

	var updated: Dictionary = hire_result.get("participant", participant)
	_set_participant_by_id(participant_id, updated)
	EventBus.emit(EventCatalog.PROFESSIONAL_HIRED, hire_result.get("event", {}))

	return {
		"ok": true,
		"participant_id": participant_id,
		"professional_type": type_id,
		"professional": hire_result.get("professional", {}),
		"monthly_cost": float(hire_result.get("monthly_cost", 0.0))
	}

## Demite um profissional do jogador.
## Retorna dicionário com resultado da operação.
func fire_professional(type_id: String, participant_id: String = "player") -> Dictionary:
	var participant := _get_participant_by_id(participant_id)
	var fire_result := ProfessionalFlowProcessor.fire_professional(participant, participant_id, type_id)
	if not bool(fire_result.get("ok", false)):
		return fire_result

	var updated: Dictionary = fire_result.get("participant", participant)
	_set_participant_by_id(participant_id, updated)
	EventBus.emit(EventCatalog.PROFESSIONAL_FIRED, fire_result.get("event", {}))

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
		_sync_asset_visual_state_for_lot(lot_id, visual_state, reason)
		EventBus.emit(EventCatalog.LOT_VISUAL_STATE_CHANGED, result)
	var lot: Dictionary = result.get("lot", {})
	if bool(result.get("ok", false)) and not str(lot.get("building_type", "")).is_empty():
		recalculate_regional_population_demand("visual_state_changed")
	return result

func _process_monthly_asset_visual_states() -> Dictionary:
	var result := AssetVisualStateProcessor.process_monthly_visual_states(
		map_lots,
		player,
		npcs,
		regional_population,
		decay_rules,
		get_game_date_text()
	)
	map_lots = result.get("map_lots", map_lots)
	player = result.get("player", player)
	npcs = result.get("npcs", npcs)
	for change_data in result.get("changes", []):
		if typeof(change_data) != TYPE_DICTIONARY:
			continue
		var change: Dictionary = change_data
		EventBus.emit(EventCatalog.LOT_VISUAL_STATE_CHANGED, change.duplicate(true))
	return result

func _sync_asset_visual_state_for_lot(lot_id: String, visual_state: String, reason: String = "") -> void:
	var lot := get_lot_state(lot_id)
	var owner_id := str(lot.get("owner_id", ""))
	var date_text := get_game_date_text()
	if owner_id == "player":
		player = AssetVisualStateProcessor.sync_participant_asset_visual_state(player, lot_id, visual_state, reason, date_text)
		return
	for index in range(npcs.size()):
		if typeof(npcs[index]) != TYPE_DICTIONARY:
			continue
		if str(npcs[index].get("id", "")) != owner_id:
			continue
		npcs[index] = AssetVisualStateProcessor.sync_participant_asset_visual_state(npcs[index], lot_id, visual_state, reason, date_text)
		return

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

func get_civic_landmarks_snapshot() -> Dictionary:
	return civic_landmarks_built.duplicate(true)

func get_strategic_landmark_catalog() -> Array[Dictionary]:
	var landmarks: Array[Dictionary] = StrategicLandmarkProgressProcessor.get_base_landmarks()
	for region_value in civic_landmarks_built.values():
		if typeof(region_value) != TYPE_DICTIONARY:
			continue
		var region_landmarks: Dictionary = region_value
		for landmark_value in region_landmarks.values():
			if typeof(landmark_value) != TYPE_DICTIONARY:
				continue
			var landmark: Dictionary = landmark_value
			landmarks.append({
				"node_name": str(landmark.get("node_name", landmark.get("id", ""))),
				"region_id": str(landmark.get("region_id", "")),
				"kind": str(landmark.get("kind", "")),
				"anchor_x": float(landmark.get("anchor_x", 0.5)),
				"anchor_z": float(landmark.get("anchor_z", 0.5))
			})
	return landmarks

func get_strategic_landmark_projects_snapshot() -> Dictionary:
	return strategic_landmark_projects.duplicate(true)

func recalculate_regional_population_demand(reason: String = "manual", lots_override: Dictionary = {}) -> Dictionary:
	ensure_map_lots_initialized()
	var source_lots: Dictionary = lots_override if not lots_override.is_empty() else map_lots
	var previous_regional_population := regional_population.duplicate(true)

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
	_sync_civic_landmarks_from_population(reason)
	var result := {
		"reason": reason,
		"regions": regional_population.duplicate(true)
	}
	EventBus.emit(EventCatalog.REGIONAL_POPULATION_UPDATED, result)
	_emit_regional_vocation_changes(previous_regional_population, regional_population, reason)
	return result

func _emit_regional_vocation_changes(previous_summaries: Dictionary, current_summaries: Dictionary, reason: String) -> void:
	for region_id in current_summaries.keys():
		var current: Dictionary = current_summaries.get(region_id, {})
		if current.is_empty():
			continue
		var previous: Dictionary = previous_summaries.get(region_id, {})
		var previous_vocation := str(previous.get(
			"dynamic_regional_vocation",
			previous.get("regional_vocation", current.get("base_regional_vocation", ""))
		))
		var new_vocation := str(current.get("dynamic_regional_vocation", current.get("regional_vocation", "")))
		if previous_vocation.is_empty() or new_vocation.is_empty() or previous_vocation == new_vocation:
			continue
		EventBus.emit(EventCatalog.REGIONAL_VOCATION_CHANGED, {
			"region_id": str(region_id),
			"region_name": str(current.get("neighborhood_name", region_id)),
			"previous_vocation": previous_vocation,
			"new_vocation": new_vocation,
			"reason": str(current.get("vocation_reason", "")),
			"trigger": reason
		})

func _sync_civic_landmarks_from_population(reason: String = "manual") -> Dictionary:
	var sync_result: Dictionary = CivicLandmarkProcessor.sync_from_population(
		regional_population,
		civic_landmarks_built,
		reason,
		current_year
	)
	civic_landmarks_built = sync_result.get("landmarks", civic_landmarks_built)
	var landmark_sync_result := _sync_strategic_landmark_projects("%s_civic_landmark" % reason)
	for created_value in sync_result.get("created", []):
		if typeof(created_value) != TYPE_DICTIONARY:
			continue
		var created: Dictionary = created_value
		EventBus.emit(EventCatalog.CIVIC_LANDMARK_BUILT, created.duplicate(true))
	for started_value in landmark_sync_result.get("started", []):
		if typeof(started_value) == TYPE_DICTIONARY:
			EventBus.emit(EventCatalog.STRATEGIC_LANDMARK_PROJECT_STARTED, (started_value as Dictionary).duplicate(true))
	return sync_result

func _sync_strategic_landmark_projects(reason: String = "manual") -> Dictionary:
	ensure_map_lots_initialized()
	var sync_result: Dictionary = StrategicLandmarkProgressProcessor.sync_projects(
		map_lots,
		strategic_landmark_projects,
		get_strategic_landmark_catalog(),
		get_game_date_text(),
		current_day,
		current_month,
		current_year,
		reason
	)
	strategic_landmark_projects = sync_result.get("projects", strategic_landmark_projects)
	return sync_result

func _process_strategic_landmark_progress() -> Dictionary:
	if strategic_landmark_projects.is_empty():
		return {"projects": strategic_landmark_projects, "updated": [], "completed": []}
	var progress_result: Dictionary = StrategicLandmarkProgressProcessor.process_daily(
		strategic_landmark_projects,
		get_game_date_text()
	)
	strategic_landmark_projects = progress_result.get("projects", strategic_landmark_projects)
	return progress_result

func recalculate_asset_revenues_from_regional_demand(reason: String = "manual") -> Dictionary:
	if regional_population.is_empty():
		recalculate_regional_population_demand("asset_revenue")

	var player_result := AssetRevenueProcessor.recalculate_participant_asset_revenues(
		player, building_types, regional_population, demand_rules, rent_rules, occupancy_rules
	)
	player = player_result.get("participant", player)
	_apply_lot_updates(player_result.get("lot_updates", {}))
	var player_land_result := RealEstateValuationProcessor.recalculate_participant_land_values(player, regional_population)
	player = player_land_result.get("participant", player)
	_apply_lot_updates(player_land_result.get("lot_updates", {}))

	var updated_npcs: Array[Dictionary] = []
	var updated_npc_assets := 0
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_result := AssetRevenueProcessor.recalculate_participant_asset_revenues(
			npc, building_types, regional_population, demand_rules, rent_rules, occupancy_rules
		)
		var updated_npc: Dictionary = npc_result.get("participant", npc)
		_apply_lot_updates(npc_result.get("lot_updates", {}))
		var npc_land_result := RealEstateValuationProcessor.recalculate_participant_land_values(updated_npc, regional_population)
		updated_npc = npc_land_result.get("participant", updated_npc)
		_apply_lot_updates(npc_land_result.get("lot_updates", {}))
		updated_npcs.append(updated_npc)
		updated_npc_assets += int(npc_result.get("updated_assets", 0)) + int(npc_land_result.get("updated_assets", 0))
	npcs = updated_npcs
	var updated_map_lands := _recalculate_map_lot_market_values_from_regional_growth()
	var market_result := recalculate_investment_market_from_city(reason)

	var result := {
		"reason": reason,
		"player_updated_assets": int(player_result.get("updated_assets", 0)) + int(player_land_result.get("updated_assets", 0)),
		"npc_updated_assets": updated_npc_assets,
		"map_lot_market_values": updated_map_lands,
		"market_assets": market_result
	}
	EventBus.emit(EventCatalog.ASSET_REVENUES_RECALCULATED, result)
	return result

func _recalculate_map_lot_market_values_from_regional_growth() -> int:
	var updated_lots := 0
	for lot_id in map_lots.keys():
		var lot: Dictionary = map_lots.get(lot_id, {})
		if lot.is_empty():
			continue
		var base_market_value := float(lot.get("base_market_value", lot.get("price", 0.0)))
		if base_market_value <= 0.0:
			base_market_value = float(lot.get("market_value", 0.0))
		if base_market_value <= 0.0:
			continue

		var valuation_factor := RealEstateValuationProcessor.calculate_real_estate_valuation_factor(lot, {}, regional_population)
		var adjusted_market_value := _round_to(base_market_value * valuation_factor, 2)
		var updated_lot := lot.duplicate(true)
		updated_lot["base_market_value"] = base_market_value
		updated_lot["market_value"] = adjusted_market_value
		updated_lot["valuation_factor"] = valuation_factor
		map_lots[lot_id] = updated_lot
		updated_lots += 1
	return updated_lots

func recalculate_investment_market_from_city(reason: String = "manual") -> Dictionary:
	if regional_population.is_empty():
		recalculate_regional_population_demand("investment_market")
	var dynamic_stocks := _get_dynamic_stock_catalog()
	var dynamic_concessions := _get_dynamic_concession_catalog()

	var player_result := InvestmentProcessor.recalculate_participant_market_assets(
		player,
		dynamic_stocks,
		dynamic_concessions
	)
	player = player_result.get("participant", player)

	var updated_npcs: Array[Dictionary] = []
	var npc_updated_assets := 0
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_result := InvestmentProcessor.recalculate_participant_market_assets(
			npc,
			dynamic_stocks,
			dynamic_concessions
		)
		updated_npcs.append(npc_result.get("participant", npc))
		npc_updated_assets += int(npc_result.get("updated_assets", 0))
	npcs = updated_npcs

	return {
		"reason": reason,
		"player_updated_assets": int(player_result.get("updated_assets", 0)),
		"npc_updated_assets": npc_updated_assets
	}

func _get_dynamic_stock_catalog() -> Dictionary:
	if regional_population.is_empty():
		recalculate_regional_population_demand("stock_catalog")
	return InvestmentProcessor.build_dynamic_stock_catalog(
		stock_types,
		map_lots,
		building_types,
		regional_population
	)

func _get_dynamic_concession_catalog() -> Dictionary:
	if regional_population.is_empty():
		recalculate_regional_population_demand("concession_catalog")
	return InvestmentProcessor.build_dynamic_concession_catalog(
		AuctionProcessor.get_concession_catalog(),
		map_lots,
		building_types,
		regional_population
	)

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

func get_lot_interest_history_snapshot() -> Array:
	return lot_interest_history.duplicate(true)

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
	var participant := _get_participant_by_id(participant_id)
	var start_result := RegionUnlockFlowProcessor.start_project(
		available_projects,
		project_id,
		participant,
		participant_id,
		region_unlock_projects,
		get_game_date_text()
	)
	if not bool(start_result.get("ok", false)):
		return start_result

	region_unlock_projects = start_result.get("projects", region_unlock_projects)
	_set_participant_by_id(participant_id, start_result.get("participant", participant))

	var project: Dictionary = start_result.get("project", {})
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
	var previous_lot := get_lot_state(lot_id)
	var result := MapState.manifest_interest_in_lot(map_lots, lot_id, participant)
	var history_entry := _build_lot_interest_history_entry(lot_id, participant_id, participant, result)
	lot_interest_history.append(history_entry.duplicate(true))
	EventBus.emit(EventCatalog.LOCKED_LOT_INTEREST_REGISTERED, history_entry.duplicate(true))
	if bool(result.get("unlocked", false)):
		EventBus.emit(EventCatalog.LOT_VISUAL_STATE_CHANGED, {
			"lot_id": lot_id,
			"previous_state": str(previous_lot.get("visual_state", "")),
			"new_state": str(get_lot_state(lot_id).get("visual_state", "")),
			"owner_id": "",
			"reason": "locked_lot_interest"
		})
	result["history_entry"] = history_entry.duplicate(true)
	result["lot"] = get_lot_state(lot_id)
	return result

func _build_lot_interest_history_entry(lot_id: String, participant_id: String, participant: Dictionary, result: Dictionary) -> Dictionary:
	var lot := get_lot_state(lot_id)
	var current_reputation := float(participant.get("reputation", {}).get("institutional", result.get("current_reputation", 0.0)))
	var required_reputation := float(result.get("required_reputation", 0.0))
	if not lot.is_empty():
		required_reputation = MapState.get_unlock_reputation_requirement(str(lot.get("location_class", "C")))
	return {
		"date": get_game_date_text(),
		"time": get_game_time_text(),
		"participant_id": participant_id,
		"lot_id": lot_id,
		"neighborhood_id": str(result.get("neighborhood_id", lot.get("neighborhood_id", ""))),
		"unlocked": bool(result.get("unlocked", false)),
		"reason": str(result.get("reason", "")),
		"required_reputation": required_reputation,
		"current_reputation": current_reputation,
		"lot_status_after": str(lot.get("status", "")),
		"visual_state_after": str(lot.get("visual_state", ""))
	}

func _process_region_unlock_projects() -> Array[Dictionary]:
	if region_unlock_projects.is_empty():
		return []
	var result := RegionUnlockProcessor.process_projects(region_unlock_projects, get_game_date_text())
	region_unlock_projects = result.get("projects", region_unlock_projects)
	return _complete_region_unlock_projects(result.get("completed", []))

func _complete_region_unlock_projects(projects: Array) -> Array[Dictionary]:
	var flow_result := RegionUnlockFlowProcessor.complete_projects(
		projects,
		map_lots,
		region_unlock_projects,
		get_game_date_text()
	)
	region_unlock_projects = flow_result.get("projects", region_unlock_projects)
	var completed_results: Array[Dictionary] = flow_result.get("completed", [])
	for event_data in completed_results:
		EventBus.emit(EventCatalog.REGION_UNLOCKED, event_data)
		EventBus.emit(EventCatalog.REGIONAL_INFRASTRUCTURE_UPDATED, event_data)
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
