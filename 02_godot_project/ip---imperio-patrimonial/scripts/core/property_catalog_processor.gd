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

static func load_property_types(path: String, tax_rules: Dictionary) -> Dictionary:
	var rows := DataTableLoader.load_csv_rows(path)
	var result: Dictionary = {}

	for row in rows:
		var building_id := str(row.get("id", ""))
		if building_id.is_empty():
			continue

		result[building_id] = build_property_type(row, tax_rules)

	return result

static func build_property_type(source_row: Dictionary, tax_rules: Dictionary) -> Dictionary:
	var row := source_row.duplicate(true)
	var market_value := float(row.get("base_class_b_value", 0.0))
	var construction_cost := float(row.get("construction_cost", 0.0))
	var rent_rate := float(row.get("rent_rate", 0.01))
	var base_cash_rent := calculate_monthly_rent(construction_cost, rent_rate)
	if bool(row.get("tourism_sensitive", false)):
		base_cash_rent = calculate_tourism_monthly_revenue(construction_cost, rent_rate, 0.65)

	var property_costs := calculate_property_monthly_costs(
		base_cash_rent,
		market_value * float(row.get("monthly_cost_rate", 0.0)),
		market_value * get_tax_rule_value(tax_rules, "property_tax_rate", 0.0001),
		row
	)
	var monthly_cost: float = property_costs["monthly_cost"]
	var monthly_property_tax: float = property_costs["monthly_property_tax"]
	var monthly_revenue := base_cash_rent + monthly_cost + monthly_property_tax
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

static func calculate_property_monthly_costs(
	base_cash_rent: float,
	monthly_cost: float,
	monthly_property_tax: float,
	building_data: Dictionary
) -> Dictionary:
	var cap_rate := get_pass_through_cap_rate(building_data)
	if uses_business_fixed_cost(building_data):
		var fixed_total: float = max(base_cash_rent * cap_rate, 0.0)
		var total_costs: float = monthly_cost + monthly_property_tax
		if total_costs <= 0.0:
			return {
				"monthly_cost": fixed_total,
				"monthly_property_tax": 0.0,
				"pass_through_cap_rate": cap_rate,
				"cost_model": "business_utilities_tax_fixed"
			}

		var scale: float = fixed_total / total_costs
		return {
			"monthly_cost": monthly_cost * scale,
			"monthly_property_tax": monthly_property_tax * scale,
			"pass_through_cap_rate": cap_rate,
			"cost_model": "business_utilities_tax_fixed"
		}

	var capped_costs := cap_rent_pass_through_costs(base_cash_rent, monthly_cost, monthly_property_tax, cap_rate)
	capped_costs["pass_through_cap_rate"] = cap_rate
	capped_costs["cost_model"] = "residential_pass_through"
	return capped_costs

static func cap_rent_pass_through_costs(
	base_cash_rent: float,
	monthly_cost: float,
	monthly_property_tax: float,
	cap_rate: float = 0.55
) -> Dictionary:
	var max_pass_through: float = max(base_cash_rent * cap_rate, 0.0)
	var total_pass_through: float = monthly_cost + monthly_property_tax
	if total_pass_through <= max_pass_through or total_pass_through <= 0.0:
		return {
			"monthly_cost": monthly_cost,
			"monthly_property_tax": monthly_property_tax
		}

	var scale: float = max_pass_through / total_pass_through
	return {
		"monthly_cost": monthly_cost * scale,
		"monthly_property_tax": monthly_property_tax * scale
	}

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
