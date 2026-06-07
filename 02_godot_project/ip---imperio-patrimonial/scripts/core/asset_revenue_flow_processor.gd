extends RefCounted

## AssetRevenueFlowProcessor — fluxos de receita de ativos.
##
## AssetRevenueProcessor calcula regras por participante; este fluxo consolida
## jogador/NPCs para manter o GameState como fachada fina.

const AssetRevenueProcessor := preload("res://scripts/core/asset_revenue_processor.gd")
const InvestmentProcessor := preload("res://scripts/core/investment_processor.gd")
const RealEstateValuationProcessor := preload("res://scripts/core/real_estate_valuation_processor.gd")

static func process_daily_business_revenues(
	player: Dictionary,
	npcs: Array[Dictionary],
	building_types: Dictionary,
	date_text: String
) -> Dictionary:
	var player_result := AssetRevenueProcessor.process_daily_business_revenues(
		player,
		building_types,
		date_text
	)

	var updated_npcs: Array[Dictionary] = []
	var npc_results: Array[Dictionary] = []
	var npc_income := 0.0
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_result := AssetRevenueProcessor.process_daily_business_revenues(
			npc,
			building_types,
			date_text
		)
		updated_npcs.append(npc_result.get("participant", npc))
		var income_received := float(npc_result.get("income_received", 0.0))
		npc_income += income_received
		if income_received > 0.0:
			npc_results.append({
				"participant_id": str(npc.get("id", "")),
				"income_received": income_received,
				"asset_count": int(npc_result.get("asset_count", 0))
			})

	return {
		"player": player_result.get("participant", player),
		"npcs": updated_npcs,
		"player_income": float(player_result.get("income_received", 0.0)),
		"player_asset_count": int(player_result.get("asset_count", 0)),
		"player_details": player_result.get("details", []),
		"npc_income": npc_income,
		"npc_results": npc_results
	}

static func calculate_monthly_cash_revenue_after_daily_sales(
	participant: Dictionary,
	building_types: Dictionary,
	gross_revenue: float
) -> float:
	if gross_revenue <= 0.0:
		return gross_revenue
	var daily_business_monthly_revenue := AssetRevenueProcessor.calculate_daily_business_monthly_revenue(
		participant,
		building_types
	)
	return max(0.0, gross_revenue - daily_business_monthly_revenue)

static func recalculate_city_asset_market(
	player: Dictionary,
	npcs: Array[Dictionary],
	map_lots: Dictionary,
	building_types: Dictionary,
	regional_population: Dictionary,
	demand_rules: Dictionary,
	tax_rules: Dictionary,
	rent_rules: Dictionary,
	occupancy_rules: Dictionary,
	stock_catalog: Dictionary,
	concession_catalog: Dictionary,
	reason: String = "manual",
	current_year: int = 1,
	recalculate_property_tax: bool = false,
	advance_maturity: bool = true
) -> Dictionary:
	var updated_player := player
	var updated_npcs: Array[Dictionary] = []
	var updated_map_lots := map_lots.duplicate(true)

	var player_land_result := RealEstateValuationProcessor.recalculate_participant_land_values(updated_player, regional_population)
	updated_player = player_land_result.get("participant", updated_player)
	updated_map_lots = _apply_lot_updates(updated_map_lots, player_land_result.get("lot_updates", {}))

	var player_result := AssetRevenueProcessor.recalculate_participant_asset_revenues(
		updated_player, building_types, regional_population, demand_rules, rent_rules, occupancy_rules, advance_maturity, current_year, tax_rules, recalculate_property_tax
	)
	updated_player = player_result.get("participant", updated_player)
	updated_map_lots = _apply_lot_updates(updated_map_lots, player_result.get("lot_updates", {}))

	var updated_npc_assets := 0
	for npc in npcs:
		if typeof(npc) != TYPE_DICTIONARY:
			continue
		var npc_land_result := RealEstateValuationProcessor.recalculate_participant_land_values(npc, regional_population)
		var updated_npc: Dictionary = npc_land_result.get("participant", npc)
		updated_map_lots = _apply_lot_updates(updated_map_lots, npc_land_result.get("lot_updates", {}))

		var npc_result := AssetRevenueProcessor.recalculate_participant_asset_revenues(
			updated_npc, building_types, regional_population, demand_rules, rent_rules, occupancy_rules, advance_maturity, current_year, tax_rules, recalculate_property_tax
		)
		updated_npc = npc_result.get("participant", updated_npc)
		updated_map_lots = _apply_lot_updates(updated_map_lots, npc_result.get("lot_updates", {}))

		updated_npcs.append(updated_npc)
		updated_npc_assets += int(npc_result.get("updated_assets", 0)) + int(npc_land_result.get("updated_assets", 0))

	var map_result := _recalculate_map_lot_market_values_from_regional_growth(updated_map_lots, regional_population)
	updated_map_lots = map_result.get("map_lots", updated_map_lots)

	var dynamic_stocks := InvestmentProcessor.build_dynamic_stock_catalog(
		stock_catalog, updated_map_lots, building_types, regional_population
	)
	var dynamic_concessions := InvestmentProcessor.build_dynamic_concession_catalog(
		concession_catalog, updated_map_lots, building_types, regional_population
	)
	var market_result := recalculate_investment_market(
		updated_player, updated_npcs, dynamic_stocks, dynamic_concessions, reason
	)
	updated_player = market_result.get("player", updated_player)
	updated_npcs = market_result.get("npcs", updated_npcs)

	var summary := {
		"reason": reason,
		"player_updated_assets": int(player_result.get("updated_assets", 0)) + int(player_land_result.get("updated_assets", 0)),
		"npc_updated_assets": updated_npc_assets,
		"map_lot_market_values": int(map_result.get("updated_lots", 0)),
		"market_assets": market_result.get("summary", {})
	}
	return {
		"player": updated_player,
		"npcs": updated_npcs,
		"map_lots": updated_map_lots,
		"summary": summary
	}

static func recalculate_investment_market(
	player: Dictionary,
	npcs: Array[Dictionary],
	dynamic_stocks: Dictionary,
	dynamic_concessions: Dictionary,
	reason: String = "manual"
) -> Dictionary:
	var player_result := InvestmentProcessor.recalculate_participant_market_assets(
		player,
		dynamic_stocks,
		dynamic_concessions
	)
	var updated_player: Dictionary = player_result.get("participant", player)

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

	return {
		"player": updated_player,
		"npcs": updated_npcs,
		"summary": {
			"reason": reason,
			"player_updated_assets": int(player_result.get("updated_assets", 0)),
			"npc_updated_assets": npc_updated_assets
		}
	}

static func _recalculate_map_lot_market_values_from_regional_growth(
	map_lots: Dictionary,
	regional_population: Dictionary
) -> Dictionary:
	var updated_lots := 0
	var updated_map_lots := map_lots.duplicate(true)
	for lot_id in updated_map_lots.keys():
		var lot: Dictionary = updated_map_lots.get(lot_id, {})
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
		var building_market_value := float(updated_lot.get("building_market_value", 0.0))
		if building_market_value > 0.0:
			updated_lot["sale_market_value"] = round(adjusted_market_value + building_market_value)
			updated_lot["taxable_market_value"] = float(updated_lot.get("sale_market_value", 0.0))
		elif str(updated_lot.get("status", "")) == "owned":
			updated_lot["sale_market_value"] = round(adjusted_market_value)
			updated_lot["taxable_market_value"] = float(updated_lot.get("sale_market_value", 0.0))
		updated_map_lots[lot_id] = updated_lot
		updated_lots += 1
	return {
		"map_lots": updated_map_lots,
		"updated_lots": updated_lots
	}

static func _apply_lot_updates(map_lots: Dictionary, lot_updates: Dictionary) -> Dictionary:
	if lot_updates.is_empty():
		return map_lots
	var updated_map_lots := map_lots.duplicate(true)
	for lot_id_value in lot_updates.keys():
		var lot_id := str(lot_id_value)
		if not updated_map_lots.has(lot_id):
			continue
		var updated_lot: Dictionary = updated_map_lots.get(lot_id, {}).duplicate(true)
		var lot_update: Dictionary = lot_updates.get(lot_id_value, {})
		for key in lot_update.keys():
			updated_lot[key] = lot_update[key]
		updated_map_lots[lot_id] = updated_lot
	return updated_map_lots

static func _round_to(value: float, decimals: int) -> float:
	var factor := pow(10.0, decimals)
	return round(value * factor) / factor
