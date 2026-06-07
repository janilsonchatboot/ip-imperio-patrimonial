extends RefCounted

# PropertyCatalogProcessor — catálogo e fórmulas derivadas de imóveis/negócios.
#
# Módulos envolvidos:
# - 4: Terrenos, Imóveis e Construções
# - 8: Negócios e Catálogo de Ativos
#
# Recebe CSVs/regras, calcula campos derivados e devolve dados prontos para
# GameState expor sem concentrar regra econômica inline.

const DataTableLoader := preload("res://scripts/core/data_table_loader.gd")
const SIMPLE_HOUSE_BUILDING_ID := "casa_simples"
const KITNET_BUILDING_PREFIX := "kitnet"
const CONDO_BUILDING_PREFIX := "condominio"

static func load_property_types(path: String, tax_rules: Dictionary, rent_rules: Dictionary = {}) -> Dictionary:
	var rows := DataTableLoader.load_csv_rows(path)
	var result: Dictionary = {}

	for row in rows:
		var building_id := str(row.get("id", ""))
		if building_id.is_empty():
			continue

		result[building_id] = build_property_type(row, tax_rules, rent_rules)

	return result

static func build_property_type(source_row: Dictionary, tax_rules: Dictionary, rent_rules: Dictionary = {}) -> Dictionary:
	var row := source_row.duplicate(true)
	var market_value := float(row.get("base_class_b_value", 0.0))
	var construction_cost := float(row.get("construction_cost", 0.0))
	var rent_rate := float(row.get("rent_rate", 0.01))
	var building_id := str(row.get("id", ""))
	var base_cash_rent := calculate_monthly_rent(construction_cost, rent_rate)
	if is_salary_based_residential_building_id(building_id):
		base_cash_rent = calculate_salary_based_unit_rent(row, rent_rules, 1, 1.0)
	if bool(row.get("tourism_sensitive", false)):
		base_cash_rent = calculate_tourism_monthly_revenue(construction_cost, rent_rate, 0.65)

	var raw_monthly_cost := market_value * float(row.get("monthly_cost_rate", 0.0))
	if is_salary_based_residential_building_id(building_id):
		raw_monthly_cost = calculate_salary_based_unit_utilities(row, rent_rules)
	var raw_monthly_property_tax := calculate_monthly_property_tax(row, tax_rules)
	var property_costs := {}
	if is_salary_based_residential_building_id(building_id):
		property_costs = {
			"monthly_cost": raw_monthly_cost,
			"monthly_property_tax": raw_monthly_property_tax,
			"pass_through_cap_rate": get_pass_through_cap_rate(row),
			"cost_model": "residential_salary_utilities_fixed"
		}
	else:
		property_costs = calculate_property_monthly_costs(
			base_cash_rent,
			raw_monthly_cost,
			raw_monthly_property_tax,
			row
		)
	var monthly_cost: float = property_costs["monthly_cost"]
	var monthly_property_tax: float = property_costs["monthly_property_tax"]
	var monthly_revenue := base_cash_rent + monthly_cost + monthly_property_tax
	if is_salary_based_residential_building_id(building_id):
		monthly_revenue = base_cash_rent + monthly_cost
	row["cost"] = construction_cost
	row["market_value"] = market_value
	row["base_monthly_cash_rent"] = base_cash_rent
	row["pass_through_cap_rate"] = property_costs["pass_through_cap_rate"]
	row["cost_model"] = property_costs["cost_model"]
	row["monthly_property_tax"] = monthly_property_tax
	row["monthly_revenue"] = monthly_revenue
	row["monthly_cost"] = monthly_cost
	row["monthly_income"] = base_cash_rent
	row["upt_cost"] = int(row.get("upt_cost", 1))
	row["height"] = float(row.get("visual_height", 1.4))
	row["color_offset"] = float(row.get("color_offset", 0.0))
	return row

static func calculate_monthly_rent(rent_base_value: float, rent_rate: float = 0.01) -> float:
	return rent_base_value * rent_rate

static func calculate_tourism_monthly_revenue(rent_base_value: float, rent_rate: float, occupancy_factor: float) -> float:
	return calculate_monthly_rent(rent_base_value, rent_rate) * occupancy_factor

static func calculate_salary_based_unit_rent(building_data: Dictionary, rent_rules: Dictionary, current_year: int = 1, occupancy_rate: float = 1.0) -> float:
	var salary_base: float = get_rent_rule_value(rent_rules, "minimum_salary_base", 1621.0)
	var salary_growth: float = get_rent_rule_value(rent_rules, "minimum_salary_annual_growth", 0.08)
	var building_id := str(building_data.get("id", ""))
	var rent_rate: float = get_rent_rule_value(rent_rules, "kitnet_salary_rent_rate", 0.27)
	var people_per_unit: float = max(1.0, get_rent_rule_value(rent_rules, "kitnet_people_per_unit", 2.0))
	if is_simple_house_building_id(building_id):
		rent_rate = get_rent_rule_value(rent_rules, "simple_house_salary_rent_rate", 0.30)
		people_per_unit = max(1.0, float(building_data.get("residential_capacity", 1.0)))
	elif is_condo_building_id(building_id):
		rent_rate = get_rent_rule_value(rent_rules, "condo_salary_rent_rate", 0.52)
		people_per_unit = max(1.0, get_rent_rule_value(rent_rules, "condo_people_per_unit", 3.0))
	var capacity: float = float(building_data.get("residential_capacity", 0.0))
	var total_units: float = max(1.0, capacity / people_per_unit)
	var year_index: int = max(0, current_year - 1)
	var minimum_salary: float = salary_base * pow(1.0 + salary_growth, year_index)
	return _round_to(total_units * clampf(occupancy_rate, 0.0, 1.0) * minimum_salary * rent_rate, 2)

static func calculate_salary_based_unit_utilities(building_data: Dictionary, rent_rules: Dictionary) -> float:
	var building_id := str(building_data.get("id", ""))
	var house_utility: float = get_rent_rule_value(rent_rules, "simple_house_monthly_utility_base", 270.0)
	var people_per_unit: float = max(1.0, get_rent_rule_value(rent_rules, "kitnet_people_per_unit", 2.0))
	var utility_factor: float = get_rent_rule_value(rent_rules, "kitnet_utility_house_factor", 0.85)
	if is_simple_house_building_id(building_id):
		people_per_unit = max(1.0, float(building_data.get("residential_capacity", 1.0)))
		utility_factor = 1.0
	elif is_condo_building_id(building_id):
		people_per_unit = max(1.0, get_rent_rule_value(rent_rules, "condo_people_per_unit", 3.0))
		utility_factor = get_rent_rule_value(rent_rules, "condo_utility_house_factor", 1.0)
	var capacity: float = float(building_data.get("residential_capacity", 0.0))
	var total_units: float = max(1.0, capacity / people_per_unit)
	return _round_to(total_units * house_utility * utility_factor, 2)

static func is_simple_house_building_id(building_id: String) -> bool:
	return building_id == SIMPLE_HOUSE_BUILDING_ID

static func is_kitnet_building_id(building_id: String) -> bool:
	return building_id.begins_with(KITNET_BUILDING_PREFIX)

static func is_condo_building_id(building_id: String) -> bool:
	return building_id.begins_with(CONDO_BUILDING_PREFIX)

static func is_salary_based_residential_building_id(building_id: String) -> bool:
	return is_simple_house_building_id(building_id) or is_kitnet_building_id(building_id) or is_condo_building_id(building_id)

static func calculate_property_monthly_costs(
	base_cash_rent: float,
	monthly_cost: float,
	monthly_property_tax: float,
	building_data: Dictionary
) -> Dictionary:
	var cap_rate := get_pass_through_cap_rate(building_data)
	if uses_business_fixed_cost(building_data):
		var fixed_total: float = max(base_cash_rent * cap_rate, 0.0)
		return {
			"monthly_cost": fixed_total,
			"monthly_property_tax": monthly_property_tax,
			"pass_through_cap_rate": cap_rate,
			"cost_model": "business_utilities_fixed_tax_separate"
		}

	var capped_costs := cap_utility_pass_through_cost(base_cash_rent, monthly_cost, monthly_property_tax, cap_rate)
	capped_costs["pass_through_cap_rate"] = cap_rate
	capped_costs["cost_model"] = "residential_utilities_capped_tax_separate"
	return capped_costs

static func cap_utility_pass_through_cost(
	base_cash_rent: float,
	monthly_cost: float,
	monthly_property_tax: float,
	cap_rate: float = 0.55
) -> Dictionary:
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

static func calculate_monthly_property_tax(building_data: Dictionary, tax_rules: Dictionary) -> float:
	var annual_rate := get_property_tax_annual_rate(building_data, tax_rules)
	var tax_base := float(building_data.get("market_value", building_data.get("base_class_b_value", building_data.get("value", 0.0))))
	return _round_to(tax_base * annual_rate / 12.0, 2)

static func get_property_tax_annual_rate(building_data: Dictionary, tax_rules: Dictionary) -> float:
	var category := str(building_data.get("category", ""))
	var location_class := _get_primary_location_class(str(building_data.get("location_class", building_data.get("recommended_class", building_data.get("class_hint", "D")))))
	var band := _get_property_tax_class_band(location_class)
	if category in ["commercial", "tourism", "hotel", "business"]:
		match band:
			"strong":
				return get_tax_rule_value(tax_rules, "commercial_property_tax_strong_annual_rate", 0.03)
			"mid":
				return get_tax_rule_value(tax_rules, "commercial_property_tax_mid_annual_rate", 0.025)
			_:
				return get_tax_rule_value(tax_rules, "commercial_property_tax_weak_annual_rate", 0.02)
	match band:
		"strong":
			return get_tax_rule_value(tax_rules, "residential_property_tax_strong_annual_rate", 0.01)
		"mid":
			return get_tax_rule_value(tax_rules, "residential_property_tax_mid_annual_rate", 0.008)
		_:
			return get_tax_rule_value(tax_rules, "residential_property_tax_weak_annual_rate", 0.006)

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

static func get_pass_through_cap_rate(building_data: Dictionary) -> float:
	var category := str(building_data.get("category", ""))
	var asset_level := int(building_data.get("asset_level", 1))
	if asset_level <= 3 and category in ["commercial", "tourism", "hotel", "business"]:
		return 0.70
	return 0.55

static func uses_business_fixed_cost(building_data: Dictionary) -> bool:
	var category := str(building_data.get("category", ""))
	var asset_level := int(building_data.get("asset_level", 1))
	return asset_level <= 3 and category in ["commercial", "tourism", "hotel", "business"]

static func get_tax_rule_value(tax_rules: Dictionary, rule_id: String, fallback: float) -> float:
	var rule: Dictionary = tax_rules.get(rule_id, {})
	if rule.is_empty():
		return fallback
	return float(rule.get("value", fallback))

static func get_rent_rule_value(rent_rules: Dictionary, rule_id: String, fallback: float) -> float:
	var rule: Dictionary = rent_rules.get(rule_id, {})
	if rule.is_empty():
		return fallback
	return float(rule.get("value", fallback))

static func _round_to(value: float, decimals: int) -> float:
	var factor := pow(10.0, decimals)
	return round(value * factor) / factor
