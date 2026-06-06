extends RefCounted

# RealEstateValuationProcessor — valorização imobiliária
#
# Calcula o valor atualizado de mercado de terrenos e prédios físicos a partir
# do retrato urbano regional. O GameState aplica os resultados; este processor
# não acessa estado global.

const Participant := preload("res://scripts/participants/participant.gd")
const LocationVocationFitProcessor := preload("res://scripts/core/location_vocation_fit_processor.gd")

static func calculate_building_valuation(
	asset: Dictionary,
	building_data: Dictionary,
	regional_population: Dictionary,
	rent_rules: Dictionary = {}
) -> Dictionary:
	var base_market_value := float(asset.get("base_market_value", asset.get("market_value", building_data.get("market_value", 0.0))))
	var valuation_factor := calculate_real_estate_valuation_factor(asset, building_data, regional_population)
	var adjusted_market_value := _round_to(base_market_value * valuation_factor, 2)
	return {
		"base_market_value": base_market_value,
		"market_value": adjusted_market_value,
		"valuation_factor": valuation_factor,
		"base_monthly_cash_rent": calculate_current_base_cash_rent(asset, building_data, rent_rules),
		"monthly_cost": calculate_valued_monthly_cost(adjusted_market_value, valuation_factor, asset, building_data),
		"monthly_property_tax": calculate_valued_monthly_property_tax(valuation_factor, asset, building_data)
	}

static func apply_annual_rent_valuation(
	participant: Dictionary,
	building_types: Dictionary,
	regional_population: Dictionary,
	rent_rules: Dictionary = {}
) -> Dictionary:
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
		var building_data: Dictionary = building_types.get(building_id, {})
		if building_data.is_empty():
			continue

		var valuation_factor := calculate_real_estate_valuation_factor(asset, building_data, regional_population)
		var catalog_base_rent := calculate_catalog_base_cash_rent(asset, building_data, rent_rules)
		var annual_base_rent := _round_to(catalog_base_rent * valuation_factor, 2)
		asset["catalog_base_monthly_cash_rent"] = catalog_base_rent
		asset["original_base_monthly_cash_rent"] = catalog_base_rent
		asset["annual_base_monthly_cash_rent"] = annual_base_rent
		asset["annual_rent_valuation_factor"] = valuation_factor
		assets[index] = asset
		updated_assets += 1

	updated["assets"] = assets
	updated = Participant.refresh_financials(updated)
	return {
		"participant": updated,
		"updated_assets": updated_assets
	}

static func recalculate_participant_land_values(
	participant: Dictionary,
	regional_population: Dictionary
) -> Dictionary:
	var updated := participant.duplicate(true)
	var assets: Array = updated.get("assets", [])
	var updated_assets := 0
	var lot_updates: Dictionary = {}

	for index in range(assets.size()):
		var asset_data = assets[index]
		if typeof(asset_data) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = asset_data.duplicate(true)
		if str(asset.get("type", "")) != "land":
			continue

		var base_market_value := float(asset.get("base_market_value", asset.get("market_value", asset.get("value", 0.0))))
		if base_market_value <= 0.0:
			continue

		var valuation_factor := calculate_real_estate_valuation_factor(asset, {}, regional_population)
		var adjusted_market_value := _round_to(base_market_value * valuation_factor, 2)
		asset["base_market_value"] = base_market_value
		asset["market_value"] = adjusted_market_value
		asset["valuation_factor"] = valuation_factor
		assets[index] = asset
		updated_assets += 1

		var lot_id := str(asset.get("id", ""))
		if not lot_id.is_empty():
			lot_updates[lot_id] = {
				"market_value": adjusted_market_value,
				"valuation_factor": valuation_factor
			}

	updated["assets"] = assets
	updated = Participant.refresh_financials(updated)
	return {
		"participant": updated,
		"updated_assets": updated_assets,
		"lot_updates": lot_updates
	}

static func calculate_real_estate_valuation_factor(
	asset: Dictionary,
	building_data: Dictionary,
	regional_population: Dictionary
) -> float:
	var neighborhood_id := str(asset.get("neighborhood_id", ""))
	var summary: Dictionary = regional_population.get(neighborhood_id, {})
	if summary.is_empty():
		return 1.0

	var population: float = float(summary.get("population", 0.0))
	var occupancy: float = clampf(float(summary.get("occupancy_rate", 0.0)), 0.0, 1.0)
	var commercial_demand: float = float(summary.get("commercial_demand_index", summary.get("market_demand", 1.0)))
	var service_demand: float = float(summary.get("service_demand_index", summary.get("market_demand", 1.0)))
	var demand_average: float = (commercial_demand + service_demand) / 2.0
	var growth_score: float = float(summary.get("urban_growth_score", 0.0))
	var jobs_balance: float = float(summary.get("jobs_balance", 0.0))
	var decay_score: float = clampf(float(summary.get("decay_score", 0.0)), 0.0, 1.0)

	var population_factor: float = 1.0 + minf(population / 5000.0, 1.0) * 0.25
	var occupancy_factor: float = 1.0 + occupancy * 0.18
	var demand_factor: float = 1.0 + clampf((demand_average - 1.0) * 0.08, -0.08, 0.20)
	var growth_factor: float = 1.0 + clampf(growth_score * 0.18, 0.0, 0.45)
	var jobs_factor: float = 1.0 + clampf(jobs_balance / 5000.0, -0.08, 0.10)
	var decay_factor: float = 1.0 - (decay_score * 0.35)

	var location_fit := LocationVocationFitProcessor.calculate_fit(asset, building_data, regional_population)
	var location_valuation_factor := float(location_fit.get("valuation_factor", 1.0)) if not building_data.is_empty() else 1.0
	var factor: float = population_factor * occupancy_factor * demand_factor * growth_factor * jobs_factor * decay_factor * location_valuation_factor
	if decay_score <= 0.0:
		factor = maxf(1.0, factor)
	var class_ceiling: float = _get_location_class_valuation_ceiling(str(asset.get("location_class", building_data.get("location_class", "B"))))
	return _round_to(clampf(factor, 0.65, class_ceiling), 3)

static func calculate_current_base_cash_rent(
	asset: Dictionary,
	building_data: Dictionary,
	rent_rules: Dictionary
) -> float:
	if asset.has("annual_base_monthly_cash_rent"):
		return _round_to(float(asset.get("annual_base_monthly_cash_rent", 0.0)), 2)
	return calculate_catalog_base_cash_rent(asset, building_data, rent_rules)

static func calculate_catalog_base_cash_rent(
	asset: Dictionary,
	building_data: Dictionary,
	rent_rules: Dictionary
) -> float:
	if (
		asset.has("catalog_base_monthly_cash_rent")
		or asset.has("original_base_monthly_cash_rent")
		or building_data.has("base_monthly_cash_rent")
		or asset.has("base_monthly_cash_rent")
	):
		var original_base_rent := float(asset.get(
			"catalog_base_monthly_cash_rent",
			asset.get(
				"original_base_monthly_cash_rent",
				building_data.get(
					"base_monthly_cash_rent",
					asset.get("base_monthly_cash_rent", building_data.get("monthly_income", 0.0))
				)
			)
		))
		return _round_to(original_base_rent, 2)
	var rent_rate := _get_rule_value(rent_rules, "base_rent_rate", float(building_data.get("rent_rate", 0.01)))
	var base_market_value := float(asset.get("base_market_value", asset.get("market_value", building_data.get("market_value", 0.0))))
	var base_cash_rent := base_market_value * rent_rate
	if bool(asset.get("tourism_sensitive", building_data.get("tourism_sensitive", false))):
		base_cash_rent *= 0.65
	return _round_to(base_cash_rent, 2)

static func calculate_valued_monthly_cost(
	adjusted_market_value: float,
	valuation_factor: float,
	asset: Dictionary,
	building_data: Dictionary
) -> float:
	var monthly_cost_rate := float(building_data.get("monthly_cost_rate", -1.0))
	if monthly_cost_rate >= 0.0:
		return _round_to(adjusted_market_value * monthly_cost_rate, 2)
	var base_cost := float(asset.get("base_monthly_cost", building_data.get("monthly_cost", asset.get("monthly_cost", 0.0))))
	return _round_to(base_cost * valuation_factor, 2)

static func calculate_valued_monthly_property_tax(
	valuation_factor: float,
	asset: Dictionary,
	building_data: Dictionary
) -> float:
	var base_property_tax := float(asset.get(
		"base_monthly_property_tax",
		building_data.get("monthly_property_tax", asset.get("monthly_property_tax", 0.0))
	))
	return _round_to(base_property_tax * valuation_factor, 2)

static func _get_rule_value(rules: Dictionary, rule_id: String, fallback: float) -> float:
	var rule: Dictionary = rules.get(rule_id, {})
	if rule.is_empty():
		return fallback
	return float(rule.get("value", fallback))

static func _get_location_class_valuation_ceiling(location_class: String) -> float:
	match location_class:
		"S":
			return 2.40
		"A":
			return 2.10
		"B":
			return 1.80
		"C":
			return 1.55
		"D":
			return 1.35
		_:
			return 1.65

static func _round_to(value: float, decimals: int) -> float:
	var multiplier := pow(10.0, float(decimals))
	return round(value * multiplier) / multiplier
