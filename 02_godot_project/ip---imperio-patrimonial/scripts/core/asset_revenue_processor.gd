extends RefCounted

# AssetRevenueProcessor — Processador de Receita de Ativos
#
# Módulo 7 — recalcula receitas de ativos com base em fatores de
# demanda regional e maturação do negócio.
#
# Padrão RefCounted estático (Módulo 6):
# recebe dados, processa regras, retorna resultados para o GameState aplicar.
#
# GameState.chama:
#   recalculate_participant_asset_revenues() — no advance_day() mensal
#                                    e após construção concluída
#   calculate_asset_revenue_demand_factor() — interno
#   calculate_asset_maturity_revenue_factor() — interno
#   advance_asset_maturity() — interno

const Participant := preload("res://scripts/participants/participant.gd")
const RealEstateValuationProcessor := preload("res://scripts/core/real_estate_valuation_processor.gd")
const LocationVocationFitProcessor := preload("res://scripts/core/location_vocation_fit_processor.gd")
const PopulationSystem := preload("res://scripts/population/population_system.gd")
const SIMPLE_HOUSE_BUILDING_ID := "casa_simples"
const DEFAULT_DAYS_PER_MONTH := 30.0
const DAILY_BUSINESS_REGIMES := ["day_business", "essential_business"]
const KITNET_BUILDING_PREFIX := "kitnet"
const CONDO_BUILDING_PREFIX := "condominio"

# ═══════════════════════════════════════════════════════════
# API Pública
# ═══════════════════════════════════════════════════════════

## Recalcula as receitas de todos os ativos de um participante.
##
## Parâmetros:
##   participant: Dictionary — participante (jogador ou NPC)
##   building_types: Dictionary — catálogo de tipos de construção
##   regional_population: Dictionary — dados de população/demanda por região
##   demand_rules: Dictionary — regras de demanda
##
## Retorna:
##   {
##     "participant": Dictionary,  # participante com assets atualizados
##     "updated_assets": int,       # quantidade de assets recalculados
##     "lot_updates": {lot_id: lot_dict, ...}  # lotes para atualizar no map_lots
##   }
static func recalculate_participant_asset_revenues(
	participant: Dictionary,
	building_types: Dictionary,
	regional_population: Dictionary,
	demand_rules: Dictionary,
	rent_rules: Dictionary = {},
	occupancy_rules: Dictionary = {},
	advance_maturity: bool = true,
	current_year: int = 1,
	tax_rules: Dictionary = {},
	recalculate_property_tax: bool = false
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
		var building_id := str(asset.get("building_type", ""))
		if building_id.is_empty():
			continue

		var building_data: Dictionary = building_types.get(building_id, {})
		if building_data.is_empty():
			continue

		var valuation_data := RealEstateValuationProcessor.calculate_building_valuation(
			asset, building_data, regional_population, rent_rules, tax_rules
		)
		var base_market_value: float = valuation_data["base_market_value"]
		var valuation_factor: float = valuation_data["valuation_factor"]
		var adjusted_market_value: float = valuation_data["market_value"]
		var taxable_market_value: float = valuation_data["taxable_market_value"]
		var base_cash_rent: float = valuation_data["base_monthly_cash_rent"]
		var demand_factor := _calculate_asset_revenue_demand_factor(asset, building_data, regional_population, demand_rules)
		var location_fit := LocationVocationFitProcessor.calculate_fit(asset, building_data, regional_population)
		var location_revenue_factor := _get_location_revenue_factor(building_data, location_fit)
		var location_risk_factor := float(location_fit.get("risk_factor", 1.0))
		var maturity_factor := _calculate_asset_maturity_revenue_factor(asset)
		var visual_revenue_factor := _calculate_asset_visual_revenue_factor(asset, occupancy_rules)
		var adjusted_cash_rent := _round_to(base_cash_rent * demand_factor * location_revenue_factor * maturity_factor * visual_revenue_factor, 2)
		var salary_rent_data := _calculate_salary_based_unit_rent(asset, building_data, regional_population, rent_rules, current_year)
		if not salary_rent_data.is_empty():
			adjusted_cash_rent = float(salary_rent_data.get("monthly_income", adjusted_cash_rent))
			demand_factor = float(salary_rent_data.get("occupancy_rate", demand_factor))
		var monthly_cost: float = valuation_data["monthly_cost"]
		var monthly_property_tax: float = valuation_data["monthly_property_tax"]
		var residential_occupancy_data := _calculate_residential_occupancy_data(asset, building_data, regional_population)
		if not salary_rent_data.is_empty():
			monthly_cost = float(salary_rent_data.get("monthly_cost", monthly_cost))
			residential_occupancy_data = salary_rent_data
		elif _is_residential_rental_building(building_data):
			monthly_cost = _calculate_catalog_residential_utilities(asset, building_data, regional_population, monthly_cost)
		var pass_through_cap_rate: float = float(building_data.get("pass_through_cap_rate", _get_pass_through_cap_rate(building_data)))
		var cost_model: String = str(building_data.get("cost_model", "residential_pass_through"))
		if salary_rent_data.is_empty():
			var property_costs := _calculate_property_monthly_costs(adjusted_cash_rent, monthly_cost, monthly_property_tax, asset, building_data)
			monthly_cost = property_costs["monthly_cost"]
			monthly_property_tax = property_costs["monthly_property_tax"]
			pass_through_cap_rate = property_costs["pass_through_cap_rate"]
			cost_model = property_costs["cost_model"]
		var land_market_value_for_asset: float = float(asset.get("land_market_value", 0.0))
		var sale_market_value_for_asset: float = (
			round(land_market_value_for_asset + adjusted_market_value)
			if land_market_value_for_asset > 0.0
			else round(taxable_market_value)
		)
		if recalculate_property_tax or not asset.has("property_tax_year"):
			monthly_property_tax = RealEstateValuationProcessor.calculate_monthly_property_tax(
				asset,
				building_data,
				sale_market_value_for_asset,
				tax_rules
			)
		else:
			monthly_property_tax = float(asset.get("monthly_property_tax", monthly_property_tax))
		var adjusted_revenue := _round_to(adjusted_cash_rent + monthly_cost + monthly_property_tax, 2)

		asset["base_market_value"] = base_market_value
		asset["market_value"] = adjusted_market_value
		asset["taxable_market_value"] = sale_market_value_for_asset
		asset["sale_market_value"] = sale_market_value_for_asset
		asset["valuation_factor"] = valuation_factor
		var catalog_base_cash_rent := float(asset.get(
			"catalog_base_monthly_cash_rent",
			asset.get("original_base_monthly_cash_rent", building_data.get("base_monthly_cash_rent", building_data.get("monthly_income", base_cash_rent)))
		))
		asset["catalog_base_monthly_cash_rent"] = catalog_base_cash_rent
		asset["original_base_monthly_cash_rent"] = catalog_base_cash_rent
		asset["base_monthly_cash_rent"] = base_cash_rent
		asset["base_monthly_revenue"] = base_cash_rent
		asset["valued_monthly_cash_rent"] = base_cash_rent
		asset["pass_through_cap_rate"] = pass_through_cap_rate
		asset["cost_model"] = cost_model
		asset["monthly_property_tax"] = monthly_property_tax
		if recalculate_property_tax or not asset.has("property_tax_year"):
			asset["property_tax_year"] = current_year
			asset["annual_property_tax_base_value"] = sale_market_value_for_asset
			asset["annual_property_tax_amount"] = _round_to(monthly_property_tax * 12.0, 2)
		asset["demand_revenue_factor"] = demand_factor
		asset["location_fit_score"] = float(location_fit.get("score", 1.0))
		asset["location_fit_band"] = str(location_fit.get("band", "neutro"))
		asset["location_fit_label"] = str(location_fit.get("label", "Neutro"))
		asset["location_fit_reason"] = str(location_fit.get("reason", "neutro"))
		asset["location_revenue_factor"] = location_revenue_factor
		asset["location_risk_factor"] = location_risk_factor
		var base_failure_risk := float(asset.get("base_failure_risk", building_data.get("base_failure_risk", 0.0)))
		asset["base_failure_risk"] = base_failure_risk
		asset["failure_risk"] = _round_to(clampf(base_failure_risk * location_risk_factor, 0.0, 1.0), 3)
		asset["maturity_revenue_factor"] = maturity_factor
		asset["visual_revenue_factor"] = visual_revenue_factor
		asset["monthly_revenue"] = adjusted_revenue
		asset["monthly_cost"] = monthly_cost
		asset["monthly_income"] = adjusted_cash_rent
		if not residential_occupancy_data.is_empty():
			asset["residential_capacity"] = float(residential_occupancy_data.get("capacity", 0.0))
			asset["residential_occupied_people"] = float(residential_occupancy_data.get("occupied_people", 0.0))
			asset["residential_occupancy_rate"] = float(residential_occupancy_data.get("occupancy_rate", 0.0))
			asset["residential_average_utility_people"] = float(residential_occupancy_data.get("average_utility_people", 0.0))
		if not salary_rent_data.is_empty():
			asset["salary_rent_model"] = str(salary_rent_data.get("model", "salary_unit_occupancy"))
			asset["salary_rent_rate"] = float(salary_rent_data.get("salary_rent_rate", 0.0))
			asset["minimum_salary_base_current"] = float(salary_rent_data.get("minimum_salary", 0.0))
			asset["salary_rent_total_units"] = float(salary_rent_data.get("total_units", 0.0))
			asset["salary_rent_occupied_units"] = float(salary_rent_data.get("occupied_units", 0.0))
			asset["salary_rent_occupied_people"] = float(salary_rent_data.get("occupied_people", 0.0))
			asset["salary_rent_people_per_unit"] = float(salary_rent_data.get("people_per_unit", 1.0))
			asset["salary_rent_utility_occupied_units"] = float(salary_rent_data.get("utility_occupied_units", 0.0))
			asset["salary_rent_occupancy_rate"] = float(salary_rent_data.get("occupancy_rate", 0.0))
			if _is_kitnet_building_id(building_id):
				asset["kitnet_total_units"] = float(salary_rent_data.get("total_units", 0.0))
				asset["kitnet_occupied_units"] = float(salary_rent_data.get("occupied_units", 0.0))
				asset["kitnet_occupied_people"] = float(salary_rent_data.get("occupied_people", 0.0))
				asset["kitnet_utility_occupied_units"] = float(salary_rent_data.get("utility_occupied_units", 0.0))
				asset["kitnet_occupancy_rate"] = float(salary_rent_data.get("occupancy_rate", 0.0))
			if _is_condo_building_id(building_id):
				asset["condo_total_apartments"] = float(salary_rent_data.get("total_units", 0.0))
				asset["condo_occupied_apartments"] = float(salary_rent_data.get("occupied_units", 0.0))
				asset["condo_occupied_people"] = float(salary_rent_data.get("occupied_people", 0.0))
				asset["condo_utility_occupied_apartments"] = float(salary_rent_data.get("utility_occupied_units", 0.0))
				asset["condo_occupancy_rate"] = float(salary_rent_data.get("occupancy_rate", 0.0))
		if advance_maturity:
			asset = _advance_asset_maturity(asset)
		assets[index] = asset
		updated_assets += 1

		# Prepara atualização do lote no mapa
		var lot_id := str(asset.get("landplot_id", ""))
		if not lot_id.is_empty():
			lot_updates[lot_id] = {
				"building_market_value": adjusted_market_value,
				"taxable_market_value": sale_market_value_for_asset,
				"sale_market_value": sale_market_value_for_asset,
				"monthly_revenue": adjusted_revenue,
				"monthly_cost": monthly_cost,
				"monthly_property_tax": monthly_property_tax,
				"property_tax_year": int(asset.get("property_tax_year", current_year)),
				"annual_property_tax_base_value": float(asset.get("annual_property_tax_base_value", sale_market_value_for_asset)),
				"annual_property_tax_amount": float(asset.get("annual_property_tax_amount", _round_to(monthly_property_tax * 12.0, 2))),
				"pass_through_cap_rate": pass_through_cap_rate,
				"cost_model": cost_model,
				"monthly_income": adjusted_cash_rent,
				"valuation_factor": valuation_factor,
				"demand_revenue_factor": demand_factor,
				"location_fit_score": float(location_fit.get("score", 1.0)),
				"location_fit_band": str(location_fit.get("band", "neutro")),
				"location_fit_label": str(location_fit.get("label", "Neutro")),
				"location_fit_reason": str(location_fit.get("reason", "neutro")),
				"location_revenue_factor": location_revenue_factor,
				"location_risk_factor": location_risk_factor,
				"failure_risk": float(asset.get("failure_risk", 0.0)),
				"maturity_revenue_factor": maturity_factor,
				"visual_revenue_factor": visual_revenue_factor,
				"business_maturity": float(asset.get("business_maturity", 100.0))
			}
			if not residential_occupancy_data.is_empty():
				lot_updates[lot_id]["residential_capacity"] = float(residential_occupancy_data.get("capacity", 0.0))
				lot_updates[lot_id]["residential_occupied_people"] = float(residential_occupancy_data.get("occupied_people", 0.0))
				lot_updates[lot_id]["residential_occupancy_rate"] = float(residential_occupancy_data.get("occupancy_rate", 0.0))
				lot_updates[lot_id]["residential_average_utility_people"] = float(residential_occupancy_data.get("average_utility_people", 0.0))
			if not salary_rent_data.is_empty():
				lot_updates[lot_id]["salary_rent_model"] = str(salary_rent_data.get("model", "salary_unit_occupancy"))
				lot_updates[lot_id]["salary_rent_rate"] = float(salary_rent_data.get("salary_rent_rate", 0.0))
				lot_updates[lot_id]["minimum_salary_base_current"] = float(salary_rent_data.get("minimum_salary", 0.0))
				lot_updates[lot_id]["salary_rent_total_units"] = float(salary_rent_data.get("total_units", 0.0))
				lot_updates[lot_id]["salary_rent_occupied_units"] = float(salary_rent_data.get("occupied_units", 0.0))
				lot_updates[lot_id]["salary_rent_occupied_people"] = float(salary_rent_data.get("occupied_people", 0.0))
				lot_updates[lot_id]["salary_rent_people_per_unit"] = float(salary_rent_data.get("people_per_unit", 1.0))
				lot_updates[lot_id]["salary_rent_utility_occupied_units"] = float(salary_rent_data.get("utility_occupied_units", 0.0))
				lot_updates[lot_id]["salary_rent_occupancy_rate"] = float(salary_rent_data.get("occupancy_rate", 0.0))
				if _is_kitnet_building_id(building_id):
					lot_updates[lot_id]["kitnet_total_units"] = float(salary_rent_data.get("total_units", 0.0))
					lot_updates[lot_id]["kitnet_occupied_units"] = float(salary_rent_data.get("occupied_units", 0.0))
					lot_updates[lot_id]["kitnet_occupied_people"] = float(salary_rent_data.get("occupied_people", 0.0))
					lot_updates[lot_id]["kitnet_utility_occupied_units"] = float(salary_rent_data.get("utility_occupied_units", 0.0))
					lot_updates[lot_id]["kitnet_occupancy_rate"] = float(salary_rent_data.get("occupancy_rate", 0.0))
				if _is_condo_building_id(building_id):
					lot_updates[lot_id]["condo_total_apartments"] = float(salary_rent_data.get("total_units", 0.0))
					lot_updates[lot_id]["condo_occupied_apartments"] = float(salary_rent_data.get("occupied_units", 0.0))
					lot_updates[lot_id]["condo_occupied_people"] = float(salary_rent_data.get("occupied_people", 0.0))
					lot_updates[lot_id]["condo_utility_occupied_apartments"] = float(salary_rent_data.get("utility_occupied_units", 0.0))
					lot_updates[lot_id]["condo_occupancy_rate"] = float(salary_rent_data.get("occupancy_rate", 0.0))

	updated["assets"] = assets
	updated = Participant.refresh_financials(updated)

	return {
		"participant": updated,
		"updated_assets": updated_assets,
		"lot_updates": lot_updates
	}

static func calculate_daily_business_monthly_revenue(
	participant: Dictionary,
	building_types: Dictionary
) -> float:
	var total := 0.0
	for asset_data in participant.get("assets", []):
		if typeof(asset_data) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = asset_data
		var building_data := _get_asset_building_data(asset, building_types)
		if not is_daily_cash_business_asset(asset, building_data):
			continue
		total += float(asset.get("monthly_revenue", building_data.get("monthly_revenue", 0.0)))
	return _round_to(total, 2)

static func process_daily_business_revenues(
	participant: Dictionary,
	building_types: Dictionary,
	transaction_date: String,
	days_per_month: float = DEFAULT_DAYS_PER_MONTH
) -> Dictionary:
	var updated := participant.duplicate(true)
	var daily_total := 0.0
	var details: Array[Dictionary] = []
	var safe_days: float = max(days_per_month, 1.0)

	for asset_data in updated.get("assets", []):
		if typeof(asset_data) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = asset_data
		var building_data := _get_asset_building_data(asset, building_types)
		if not is_daily_cash_business_asset(asset, building_data):
			continue
		var monthly_revenue := float(asset.get("monthly_revenue", building_data.get("monthly_revenue", 0.0)))
		if monthly_revenue <= 0.0:
			continue
		var daily_revenue := _round_to(monthly_revenue / safe_days, 2)
		if daily_revenue <= 0.0:
			continue
		daily_total += daily_revenue
		details.append({
			"asset_id": str(asset.get("id", asset.get("asset_id", ""))),
			"asset_name": str(asset.get("name", building_data.get("name", ""))),
			"building_type": str(asset.get("building_type", "")),
			"landplot_id": str(asset.get("landplot_id", "")),
			"operation_regime": str(asset.get("operation_regime", building_data.get("operation_regime", ""))),
			"monthly_revenue": monthly_revenue,
			"daily_revenue": daily_revenue
		})

	daily_total = _round_to(daily_total, 2)
	if daily_total > 0.0:
		updated = Participant.add_cash(updated, daily_total)
		updated = Participant.record_transaction(updated, {
			"date": transaction_date,
			"category": "daily_business_revenue",
			"amount": daily_total,
			"description": "Receita diaria de vendas comerciais",
			"flow_type": "income",
			"source_module": "asset_revenue",
			"asset_id": "daily_business"
		})
		updated = Participant.refresh_financials(updated)

	return {
		"participant": updated,
		"income_received": daily_total,
		"asset_count": details.size(),
		"details": details
	}

static func is_daily_cash_business_asset(asset: Dictionary, building_data: Dictionary) -> bool:
	var category := str(asset.get("category", building_data.get("category", "")))
	var operation_regime := str(asset.get("operation_regime", building_data.get("operation_regime", "")))
	return category == "commercial" and operation_regime in DAILY_BUSINESS_REGIMES

## Calcula o fator de demanda para um ativo comercial.
## Para ativos não-comerciais, retorna 1.0.
static func calculate_asset_revenue_demand_factor(
	asset: Dictionary,
	building_data: Dictionary,
	regional_population: Dictionary,
	demand_rules: Dictionary
) -> float:
	return _calculate_asset_revenue_demand_factor(asset, building_data, regional_population, demand_rules)

## Calcula o fator de maturação de um ativo.
## Negócios novos começam com fator ~0.30+ e sobem até 1.0.
static func calculate_asset_maturity_revenue_factor(asset: Dictionary) -> float:
	return _calculate_asset_maturity_revenue_factor(asset)

## Avança a maturidade de um ativo em 1 mês.
## Retorna o asset com business_maturity atualizado.
static func advance_asset_maturity(asset: Dictionary) -> Dictionary:
	return _advance_asset_maturity(asset)

static func calculate_location_revenue_factor(building_data: Dictionary, location_fit: Dictionary) -> float:
	return _get_location_revenue_factor(building_data, location_fit)

# ═══════════════════════════════════════════════════════════
# Métodos Internos
# ═══════════════════════════════════════════════════════════

static func _get_location_revenue_factor(building_data: Dictionary, location_fit: Dictionary) -> float:
	var category := str(building_data.get("category", ""))
	if category == "residential":
		return 1.0
	return float(location_fit.get("revenue_factor", 1.0))

## Calcula fator de demanda para ativos comerciais/turísticos/setoriais.
static func _calculate_asset_revenue_demand_factor(
	asset: Dictionary,
	building_data: Dictionary,
	regional_population: Dictionary,
	demand_rules: Dictionary
) -> float:
	var category := str(building_data.get("category", ""))
	if category not in ["commercial", "tourism"]:
		return 1.0

	var neighborhood_id := str(asset.get("neighborhood_id", ""))
	var summary: Dictionary = regional_population.get(neighborhood_id, {})
	if summary.is_empty():
		return 1.0

	var demand_index: float = _get_asset_sector_demand_index(building_data, summary)
	var upt_used: int = max(1, int(asset.get("upt_occupied", building_data.get("upt_cost", 1))))
	var required_per_upt: float = max(0.1, _get_rule_value(demand_rules, "common_business_required_demand_per_upt", 1.0))
	var required_demand: float = float(upt_used) * required_per_upt
	var min_factor: float = _get_rule_value(demand_rules, "empty_region_min_revenue_factor", 0.15)
	var max_factor: float = _get_rule_value(demand_rules, "full_demand_max_revenue_factor", 1.25)
	return _round_to(clamp(demand_index / required_demand, min_factor, max_factor), 3)

static func _calculate_salary_based_unit_rent(
	asset: Dictionary,
	building_data: Dictionary,
	regional_population: Dictionary,
	rent_rules: Dictionary,
	current_year: int
) -> Dictionary:
	var building_id := str(asset.get("building_type", building_data.get("id", "")))
	if not _is_salary_based_residential_building_id(building_id):
		return {}
	var neighborhood_id := str(asset.get("neighborhood_id", ""))
	var summary: Dictionary = regional_population.get(neighborhood_id, {})
	var occupancy_rate: float = clampf(float(summary.get("occupancy_rate", 1.0)), 0.0, 1.0)
	var capacity: float = float(building_data.get("residential_capacity", asset.get("residential_capacity", 0.0)))
	var people_per_unit: float = max(1.0, _get_rule_value(rent_rules, "kitnet_people_per_unit", 2.0))
	if _is_simple_house_building_id(building_id):
		people_per_unit = max(1.0, capacity)
	elif _is_condo_building_id(building_id):
		people_per_unit = max(1.0, _get_rule_value(rent_rules, "condo_people_per_unit", 3.0))
	var total_units: float = max(1.0, capacity / people_per_unit)
	var occupied_people: float = _calculate_occupied_people(capacity, occupancy_rate)
	var utility_occupied_units: float = occupied_people / people_per_unit
	var rented_units := total_units * occupancy_rate
	if not _is_simple_house_building_id(building_id) and occupied_people > 0.0:
		rented_units = minf(total_units, ceilf(occupied_people / people_per_unit))
	var salary_base: float = _get_rule_value(rent_rules, "minimum_salary_base", 1621.0)
	var salary_growth: float = _get_rule_value(rent_rules, "minimum_salary_annual_growth", 0.08)
	var year_index: int = max(0, current_year - 1)
	var minimum_salary: float = _round_to(salary_base * pow(1.0 + salary_growth, year_index), 2)
	var rent_rate: float = _get_rule_value(rent_rules, "kitnet_salary_rent_rate", 0.27)
	if _is_simple_house_building_id(building_id):
		rent_rate = _get_rule_value(rent_rules, "simple_house_salary_rent_rate", 0.30)
	elif _is_condo_building_id(building_id):
		rent_rate = _get_rule_value(rent_rules, "condo_salary_rent_rate", 0.52)
	var monthly_income: float = _round_to(rented_units * minimum_salary * rent_rate, 2)
	var monthly_cost: float = _calculate_salary_based_unit_utilities(
		building_id,
		occupied_people,
		people_per_unit,
		building_data,
		rent_rules
	)
	var model := "kitnet_salary_occupancy"
	if _is_simple_house_building_id(building_id):
		model = "simple_house_salary_occupancy"
	elif _is_condo_building_id(building_id):
		model = "condo_salary_occupancy"
	return {
		"model": model,
		"monthly_income": monthly_income,
		"minimum_salary": minimum_salary,
		"salary_rent_rate": rent_rate,
		"total_units": total_units,
		"occupied_units": _round_to(rented_units, 3),
		"occupied_people": occupied_people,
		"people_per_unit": people_per_unit,
		"monthly_cost": monthly_cost,
		"utility_occupied_units": _round_to(utility_occupied_units, 3),
		"capacity": capacity,
		"average_utility_people": _get_average_utility_people(building_data, people_per_unit),
		"occupancy_rate": occupancy_rate
	}

static func _calculate_residential_occupancy_data(
	asset: Dictionary,
	building_data: Dictionary,
	regional_population: Dictionary
) -> Dictionary:
	if not _is_residential_rental_building(building_data):
		return {}
	var capacity: float = float(building_data.get("residential_capacity", asset.get("residential_capacity", 0.0)))
	if capacity <= 0.0:
		return {}
	var neighborhood_id := str(asset.get("neighborhood_id", ""))
	var summary: Dictionary = regional_population.get(neighborhood_id, {})
	var occupancy_rate: float = clampf(float(summary.get("occupancy_rate", 1.0)), 0.0, 1.0)
	return {
		"capacity": capacity,
		"occupied_people": _calculate_occupied_people(capacity, occupancy_rate),
		"average_utility_people": _get_average_utility_people(building_data, capacity),
		"occupancy_rate": occupancy_rate
	}

static func _calculate_salary_based_unit_utilities(
	building_id: String,
	occupied_people: float,
	people_per_unit: float,
	building_data: Dictionary,
	rent_rules: Dictionary
) -> float:
	var house_utility: float = _get_rule_value(rent_rules, "simple_house_monthly_utility_base", 270.0)
	var utility_factor: float = _get_rule_value(rent_rules, "kitnet_utility_house_factor", 0.85)
	var average_people: float = people_per_unit
	if _is_simple_house_building_id(building_id):
		utility_factor = 1.0
		average_people = _get_average_utility_people(building_data, people_per_unit)
	elif _is_condo_building_id(building_id):
		utility_factor = _get_rule_value(rent_rules, "condo_utility_house_factor", 1.0)
	var equivalent_units: float = maxf(occupied_people, 0.0) / maxf(average_people, 1.0)
	return _round_to(equivalent_units * house_utility * utility_factor, 2)

static func _calculate_catalog_residential_utilities(
	asset: Dictionary,
	building_data: Dictionary,
	regional_population: Dictionary,
	base_monthly_cost: float
) -> float:
	if base_monthly_cost <= 0.0:
		return base_monthly_cost
	var capacity: float = float(building_data.get("residential_capacity", asset.get("residential_capacity", 0.0)))
	if capacity <= 0.0:
		return base_monthly_cost
	var neighborhood_id := str(asset.get("neighborhood_id", ""))
	var summary: Dictionary = regional_population.get(neighborhood_id, {})
	var occupancy_rate: float = clampf(float(summary.get("occupancy_rate", 1.0)), 0.0, 1.0)
	var occupied_people: float = _calculate_occupied_people(capacity, occupancy_rate)
	var average_people: float = _get_average_utility_people(building_data, capacity)
	var usage_factor: float = maxf(occupied_people, 0.0) / maxf(average_people, 1.0)
	return _round_to(base_monthly_cost * usage_factor, 2)

static func _calculate_occupied_people(capacity: float, occupancy_rate: float) -> float:
	var raw_people := maxf(capacity, 0.0) * clampf(occupancy_rate, 0.0, 1.0)
	if raw_people <= 0.0:
		return 0.0
	return minf(maxf(round(raw_people), 1.0), maxf(capacity, 1.0))

static func _get_average_utility_people(building_data: Dictionary, fallback: float) -> float:
	var average_people := float(building_data.get("utility_consumption", 0.0))
	if average_people <= 0.0:
		average_people = fallback
	return maxf(average_people, 1.0)

static func _get_asset_sector_demand_index(building_data: Dictionary, summary: Dictionary) -> float:
	var category := str(building_data.get("category", ""))
	if category == "tourism":
		return float(summary.get("tourism_demand_index", summary.get("market_demand", 1.0)))

	var sector := PopulationSystem.get_building_sector(building_data)
	var sector_demand: Dictionary = summary.get("service_sector_demand", {})
	match sector:
		PopulationSystem.SECTOR_PROFESSIONAL_SERVICES:
			return float(sector_demand.get(sector, summary.get("service_demand_index", summary.get("market_demand", 1.0))))
		PopulationSystem.SECTOR_LOGISTICS:
			return float(sector_demand.get(sector, summary.get("logistics_demand_index", summary.get("market_demand", 1.0))))
		PopulationSystem.SECTOR_TOURISM:
			return float(summary.get("tourism_demand_index", summary.get("market_demand", 1.0)))
		_:
			return float(sector_demand.get(sector, summary.get("commercial_demand_index", summary.get("market_demand", 1.0))))

static func _get_asset_building_data(asset: Dictionary, building_types: Dictionary) -> Dictionary:
	var building_id := str(asset.get("building_type", ""))
	if building_id.is_empty():
		return {}
	return building_types.get(building_id, {})

## Calcula o fator de maturidade da receita.
static func _calculate_asset_maturity_revenue_factor(asset: Dictionary) -> float:
	var maturity_months: int = int(asset.get("maturity_months", 0))
	if maturity_months <= 0:
		return 1.0
	var maturity: float = clamp(float(asset.get("business_maturity", 100.0)), 0.0, 100.0)
	return _round_to(0.30 + (maturity / 100.0) * 0.85, 3)

static func _calculate_asset_visual_revenue_factor(asset: Dictionary, occupancy_rules: Dictionary) -> float:
	var visual_state := str(asset.get("visual_state", "ativo_concluido"))
	for rule_data in occupancy_rules.values():
		if typeof(rule_data) != TYPE_DICTIONARY:
			continue
		var rule: Dictionary = rule_data
		if str(rule.get("visual_state", "")) == visual_state:
			return clampf(float(rule.get("occupancy_factor", 1.0)), 0.0, 1.5)
	return 1.0

## Avança a maturidade do negócio em 1 mês.
static func _advance_asset_maturity(asset: Dictionary) -> Dictionary:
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

## Busca valor de regra em dicionário.
static func _get_rule_value(rules: Dictionary, rule_id: String, fallback: float) -> float:
	var rule: Dictionary = rules.get(rule_id, {})
	if rule.is_empty():
		return fallback
	return float(rule.get("value", fallback))

static func _is_simple_house_building_id(building_id: String) -> bool:
	return building_id == SIMPLE_HOUSE_BUILDING_ID

static func _is_kitnet_building_id(building_id: String) -> bool:
	return building_id.begins_with(KITNET_BUILDING_PREFIX)

static func _is_condo_building_id(building_id: String) -> bool:
	return building_id.begins_with(CONDO_BUILDING_PREFIX)

static func _is_salary_based_residential_building_id(building_id: String) -> bool:
	return _is_simple_house_building_id(building_id) or _is_kitnet_building_id(building_id) or _is_condo_building_id(building_id)

static func _is_residential_rental_building(building_data: Dictionary) -> bool:
	return str(building_data.get("category", "")) == "residential"

## Arredonda para casas decimais.
static func _round_to(value: float, decimals: int) -> float:
	var multiplier := pow(10.0, float(decimals))
	return round(value * multiplier) / multiplier

static func _calculate_property_monthly_costs(
	base_cash_rent: float,
	monthly_cost: float,
	monthly_property_tax: float,
	asset: Dictionary,
	building_data: Dictionary
) -> Dictionary:
	var cap_rate := float(asset.get("pass_through_cap_rate", building_data.get("pass_through_cap_rate", _get_pass_through_cap_rate(building_data))))
	if _uses_business_fixed_cost(asset, building_data):
		var fixed_total: float = max(base_cash_rent * cap_rate, 0.0)
		return {
			"monthly_cost": fixed_total,
			"monthly_property_tax": monthly_property_tax,
			"pass_through_cap_rate": cap_rate,
			"cost_model": "business_utilities_fixed_tax_separate"
		}

	var capped_costs := _cap_utility_pass_through_cost(base_cash_rent, monthly_cost, monthly_property_tax, cap_rate)
	capped_costs["pass_through_cap_rate"] = cap_rate
	capped_costs["cost_model"] = "residential_utilities_capped_tax_separate"
	return capped_costs

static func _cap_utility_pass_through_cost(base_cash_rent: float, monthly_cost: float, monthly_property_tax: float, cap_rate: float = 0.55) -> Dictionary:
	var max_pass_through: float = max(base_cash_rent * cap_rate, 0.0)
	if monthly_cost <= max_pass_through or monthly_cost <= 0.0:
		return {
			"monthly_cost": monthly_cost,
			"monthly_property_tax": monthly_property_tax
		}

	return {
		"monthly_cost": max_pass_through,
		"monthly_property_tax": monthly_property_tax
	}

static func _get_pass_through_cap_rate(building_data: Dictionary) -> float:
	var category := str(building_data.get("category", ""))
	var asset_level := int(building_data.get("asset_level", 1))
	if asset_level <= 3 and category in ["commercial", "tourism", "hotel", "business"]:
		return 0.70
	return 0.55

static func _uses_business_fixed_cost(asset: Dictionary, building_data: Dictionary) -> bool:
	var category := str(asset.get("category", building_data.get("category", "")))
	var asset_level := int(asset.get("asset_level", building_data.get("asset_level", 1)))
	return asset_level <= 3 and category in ["commercial", "tourism", "hotel", "business"]
