extends RefCounted

# RealEstateValuationProcessor — valorização imobiliária
#
# Calcula o valor atualizado de mercado de terrenos e prédios físicos a partir
# do retrato urbano regional. O GameState aplica os resultados; este processor
# não acessa estado global.

const Participant := preload("res://scripts/participants/participant.gd")
const LocationVocationFitProcessor := preload("res://scripts/core/location_vocation_fit_processor.gd")
const SIMPLE_HOUSE_BUILDING_ID := "casa_simples"
const KITNET_BUILDING_PREFIX := "kitnet"
const CONDO_BUILDING_PREFIX := "condominio"

static func calculate_building_valuation(
	asset: Dictionary,
	building_data: Dictionary,
	regional_population: Dictionary,
	rent_rules: Dictionary = {},
	tax_rules: Dictionary = {}
) -> Dictionary:
	var base_market_value := float(asset.get("base_market_value", asset.get("market_value", building_data.get("market_value", 0.0))))
	var valuation_factor := calculate_real_estate_valuation_factor(asset, building_data, regional_population)
	var adjusted_market_value := _round_to(base_market_value * valuation_factor, 2)
	var taxable_market_value := calculate_taxable_market_value(asset, building_data, adjusted_market_value)
	return {
		"base_market_value": base_market_value,
		"market_value": adjusted_market_value,
		"taxable_market_value": taxable_market_value,
		"valuation_factor": valuation_factor,
		"base_monthly_cash_rent": calculate_current_base_cash_rent(asset, building_data, rent_rules),
		"monthly_cost": calculate_valued_monthly_cost(adjusted_market_value, valuation_factor, asset, building_data),
		"monthly_property_tax": calculate_monthly_property_tax(asset, building_data, taxable_market_value, tax_rules)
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
		if is_salary_based_residential_building_id(building_id):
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
	var land_values_by_lot: Dictionary = {}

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
		asset["taxable_market_value"] = adjusted_market_value
		asset["sale_market_value"] = adjusted_market_value
		asset["valuation_factor"] = valuation_factor
		assets[index] = asset
		updated_assets += 1

		var lot_id := str(asset.get("id", ""))
		if not lot_id.is_empty():
			land_values_by_lot[lot_id] = adjusted_market_value
			lot_updates[lot_id] = {
				"market_value": adjusted_market_value,
				"taxable_market_value": adjusted_market_value,
				"sale_market_value": adjusted_market_value,
				"valuation_factor": valuation_factor
			}

	for index in range(assets.size()):
		var asset_data = assets[index]
		if typeof(asset_data) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = asset_data.duplicate(true)
		if str(asset.get("type", "")) == "land":
			continue
		var landplot_id := str(asset.get("landplot_id", ""))
		if land_values_by_lot.has(landplot_id):
			asset["land_market_value"] = float(land_values_by_lot.get(landplot_id, 0.0))
			assets[index] = asset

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

	var growth_score: float = float(summary.get("urban_growth_score", 0.0))
	var decay_score: float = clampf(float(summary.get("decay_score", 0.0)), 0.0, 1.0)

	var neighborhood_growth_factor: float = clampf(growth_score * 0.35, 0.0, 0.55)
	var neighborhood_decay_factor: float = clampf(decay_score * 0.55, 0.0, 0.55)

	var location_fit := LocationVocationFitProcessor.calculate_fit(asset, building_data, regional_population)
	var location_valuation_factor := float(location_fit.get("valuation_factor", 1.0)) if not building_data.is_empty() else 1.0
	var location_adjustment: float = clampf((location_valuation_factor - 1.0) * 0.35, -0.08, 0.08)
	var factor: float = 1.0 + neighborhood_growth_factor - neighborhood_decay_factor + location_adjustment
	var class_ceiling: float = _get_location_class_valuation_ceiling(str(asset.get("location_class", building_data.get("location_class", "B"))))
	return _round_to(clampf(factor, 0.45, class_ceiling), 3)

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

static func is_simple_house_building_id(building_id: String) -> bool:
	return building_id == SIMPLE_HOUSE_BUILDING_ID

static func is_kitnet_building_id(building_id: String) -> bool:
	return building_id.begins_with(KITNET_BUILDING_PREFIX)

static func is_condo_building_id(building_id: String) -> bool:
	return building_id.begins_with(CONDO_BUILDING_PREFIX)

static func is_salary_based_residential_building_id(building_id: String) -> bool:
	return is_simple_house_building_id(building_id) or is_kitnet_building_id(building_id) or is_condo_building_id(building_id)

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

static func calculate_monthly_property_tax(
	asset: Dictionary,
	building_data: Dictionary,
	asset_value: float,
	tax_rules: Dictionary
) -> float:
	var annual_rate := get_property_tax_annual_rate(asset, building_data, tax_rules)
	return _round_to(maxf(asset_value, 0.0) * annual_rate / 12.0, 2)

static func calculate_taxable_market_value(asset: Dictionary, building_data: Dictionary, fallback_market_value: float) -> float:
	var land_value := float(asset.get("land_market_value", asset.get("land_price", 0.0)))
	if land_value > 0.0:
		return _round_to(land_value + maxf(fallback_market_value, 0.0), 2)
	var explicit_value := float(asset.get("taxable_market_value", asset.get("sale_market_value", 0.0)))
	if explicit_value > 0.0:
		return _round_to(explicit_value, 2)
	var building_cost := float(asset.get("building_cost", building_data.get("cost", 0.0)))
	if land_value > 0.0 or building_cost > 0.0:
		return _round_to(max(land_value + building_cost, land_value, building_cost), 2)
	return _round_to(maxf(fallback_market_value, 0.0), 2)

static func calculate_private_sale_market_value(lot: Dictionary, building_data: Dictionary = {}) -> float:
	var land_value := float(lot.get("price", lot.get("market_value", 0.0)))
	var building_cost := float(lot.get("building_cost", building_data.get("cost", 0.0)))
	return max(1.0, round(max(land_value + building_cost, land_value, building_cost) * 1.05))

static func get_property_tax_annual_rate(asset: Dictionary, building_data: Dictionary, tax_rules: Dictionary) -> float:
	var category := str(asset.get("category", building_data.get("category", "")))
	var location_class := _get_primary_location_class(str(asset.get("location_class", building_data.get("location_class", building_data.get("recommended_class", building_data.get("class_hint", "D"))))))
	var band := _get_property_tax_class_band(location_class)
	if category in ["commercial", "tourism", "hotel", "business"]:
		match band:
			"strong":
				return _get_rule_value(tax_rules, "commercial_property_tax_strong_annual_rate", 0.03)
			"mid":
				return _get_rule_value(tax_rules, "commercial_property_tax_mid_annual_rate", 0.025)
			_:
				return _get_rule_value(tax_rules, "commercial_property_tax_weak_annual_rate", 0.02)
	match band:
		"strong":
			return _get_rule_value(tax_rules, "residential_property_tax_strong_annual_rate", 0.01)
		"mid":
			return _get_rule_value(tax_rules, "residential_property_tax_mid_annual_rate", 0.008)
		_:
			return _get_rule_value(tax_rules, "residential_property_tax_weak_annual_rate", 0.006)

static func _get_primary_location_class(class_text: String) -> String:
	if class_text.contains("_"):
		return class_text.split("_")[0]
	return class_text

static func _get_property_tax_class_band(location_class: String) -> String:
	match location_class:
		"S", "A":
			return "strong"
		"B":
			return "mid"
		_:
			return "weak"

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
