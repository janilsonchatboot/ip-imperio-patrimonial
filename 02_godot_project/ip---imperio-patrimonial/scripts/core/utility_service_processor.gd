extends RefCounted

## UtilityServiceProcessor — domínio do Módulo 10.
##
## Centraliza carga, tarifas estimadas, risco e cobertura territorial de
## utilidades. Outros módulos consomem este retrato em vez de recriar a regra.

const SERVICE_TYPES := ["energia", "agua", "saneamento", "telecom", "gas", "coleta"]

const SERVICE_TARIFFS := {
	"energia": 95.0,
	"agua": 58.0,
	"saneamento": 42.0,
	"telecom": 76.0,
	"gas": 64.0,
	"coleta": 38.0
}

const SERVICE_COST_RATES := {
	"energia": 0.42,
	"agua": 0.36,
	"saneamento": 0.44,
	"telecom": 0.33,
	"gas": 0.39,
	"coleta": 0.46
}

const SERVICE_REFERENCE_LOADS := {
	"energia": 220.0,
	"agua": 190.0,
	"saneamento": 170.0,
	"telecom": 180.0,
	"gas": 130.0,
	"coleta": 165.0
}

const SERVICE_COVERAGE_TARGETS := {
	"energia": 2,
	"agua": 2,
	"saneamento": 2,
	"agua_saneamento": 2,
	"telecom": 3,
	"gas": 3,
	"coleta": 2
}

const SERVICE_COVERAGE_OFFSETS := {
	"energia": 0,
	"agua": 1,
	"saneamento": 1,
	"agua_saneamento": 1,
	"telecom": 2,
	"gas": 3,
	"coleta": 4
}

static func get_service_types() -> Array:
	return SERVICE_TYPES.duplicate()

static func get_service_coverage_target(service_type: String) -> int:
	return int(SERVICE_COVERAGE_TARGETS.get(service_type, 2))

static func calculate_city_market_metrics(
	map_lots: Dictionary,
	building_types: Dictionary,
	regional_population: Dictionary
) -> Dictionary:
	var metrics := {
		"active_buildings": 0.0,
		"residential_buildings": 0.0,
		"commercial_buildings": 0.0,
		"tourism_buildings": 0.0,
		"utility_load": 0.0,
		"city_service_loads": _empty_service_float_map(),
		"service_loads": _empty_service_float_map(),
		"service_loads_by_neighborhood": {},
		"service_financials": {},
		"city_service_financials": {},
		"service_coverage": {},
		"residential_capacity": 0.0,
		"commercial_capacity": 0.0,
		"tourism_capacity": 0.0,
		"jobs_generated": 0.0,
		"asset_revenue": 0.0,
		"asset_income": 0.0,
		"population": 0.0,
		"commercial_demand": 0.0,
		"service_demand": 0.0,
		"urban_growth": 0.0
	}

	for lot_value in map_lots.values():
		if typeof(lot_value) != TYPE_DICTIONARY:
			continue
		var lot: Dictionary = lot_value
		var building_id := str(lot.get("building_type", ""))
		if building_id.is_empty():
			continue
		var visual_state := str(lot.get("visual_state", ""))
		if visual_state in ["degradado_abandonado", "interditado", "bloqueado"]:
			continue
		var building_data: Dictionary = building_types.get(building_id, {})
		if building_data.is_empty():
			continue
		var category := str(building_data.get("category", ""))
		metrics["active_buildings"] = float(metrics["active_buildings"]) + 1.0
		match category:
			"residential":
				metrics["residential_buildings"] = float(metrics["residential_buildings"]) + 1.0
			"commercial":
				metrics["commercial_buildings"] = float(metrics["commercial_buildings"]) + 1.0
			"tourism", "hotel":
				metrics["tourism_buildings"] = float(metrics["tourism_buildings"]) + 1.0
		metrics["utility_load"] = float(metrics["utility_load"]) + float(building_data.get("utility_consumption", 0.0))
		metrics["residential_capacity"] = float(metrics["residential_capacity"]) + float(building_data.get("residential_capacity", 0.0))
		metrics["commercial_capacity"] = float(metrics["commercial_capacity"]) + float(building_data.get("commercial_capacity", 0.0))
		metrics["tourism_capacity"] = float(metrics["tourism_capacity"]) + float(building_data.get("tourism_capacity", 0.0))
		metrics["jobs_generated"] = float(metrics["jobs_generated"]) + float(building_data.get("jobs_generated", 0.0))
		metrics["asset_revenue"] = float(metrics["asset_revenue"]) + float(lot.get("monthly_revenue", building_data.get("monthly_revenue", 0.0)))
		metrics["asset_income"] = float(metrics["asset_income"]) + float(lot.get("monthly_income", building_data.get("monthly_income", 0.0)))
		_add_building_service_load(metrics, building_data, str(lot.get("neighborhood_id", "")))

	for region_id_value in regional_population.keys():
		var region_id := str(region_id_value)
		var region_value = regional_population.get(region_id_value, {})
		if typeof(region_value) != TYPE_DICTIONARY:
			continue
		var region: Dictionary = region_value
		metrics["population"] = float(metrics["population"]) + float(region.get("population", 0.0))
		metrics["commercial_demand"] = float(metrics["commercial_demand"]) + float(region.get("commercial_demand_index", 0.0))
		metrics["service_demand"] = float(metrics["service_demand"]) + float(region.get("service_demand_index", 0.0))
		metrics["urban_growth"] = float(metrics["urban_growth"]) + float(region.get("urban_growth_score", 0.0))
		metrics["jobs_generated"] = max(float(metrics["jobs_generated"]), float(region.get("jobs_generated", 0.0)))
		_add_regional_service_load(metrics, region, region_id)

	_apply_service_coverage(metrics)
	return metrics

static func build_utility_service_summary(
	map_lots: Dictionary,
	building_types: Dictionary,
	regional_population: Dictionary
) -> Dictionary:
	var metrics := calculate_city_market_metrics(map_lots, building_types, regional_population)
	var services: Dictionary = {}
	for service_type in SERVICE_TYPES:
		services[service_type] = {
			"service_type": service_type,
			"coverage": get_service_coverage(metrics, service_type),
			"load": _round_to(get_service_load(metrics, service_type), 2),
			"financials": get_service_financial(metrics, service_type)
		}
	return {
		"active_buildings": float(metrics.get("active_buildings", 0.0)),
		"population": float(metrics.get("population", 0.0)),
		"utility_load": float(metrics.get("utility_load", 0.0)),
		"services": services
	}

static func get_service_load(metrics: Dictionary, service_type: String) -> float:
	if service_type.is_empty():
		return 0.0
	var service_loads: Dictionary = metrics.get("service_loads", {})
	if service_type == "agua_saneamento":
		return float(service_loads.get("agua", 0.0)) + float(service_loads.get("saneamento", 0.0))
	return float(service_loads.get(service_type, 0.0))

static func get_service_financial(metrics: Dictionary, service_type: String) -> Dictionary:
	var financials: Dictionary = metrics.get("service_financials", {})
	if service_type == "agua_saneamento":
		var water: Dictionary = financials.get("agua", {})
		var sanitation: Dictionary = financials.get("saneamento", {})
		return {
			"service_type": "agua_saneamento",
			"load": float(water.get("load", 0.0)) + float(sanitation.get("load", 0.0)),
			"monthly_revenue": float(water.get("monthly_revenue", 0.0)) + float(sanitation.get("monthly_revenue", 0.0)),
			"monthly_cost": float(water.get("monthly_cost", 0.0)) + float(sanitation.get("monthly_cost", 0.0)),
			"monthly_margin": float(water.get("monthly_margin", 0.0)) + float(sanitation.get("monthly_margin", 0.0)),
			"failure_risk": maxf(float(water.get("failure_risk", 0.0)), float(sanitation.get("failure_risk", 0.0))),
			"fiscalization_pressure": maxf(float(water.get("fiscalization_pressure", 0.0)), float(sanitation.get("fiscalization_pressure", 0.0)))
		}
	return financials.get(service_type, {})

static func get_service_coverage(metrics: Dictionary, service_type: String) -> Dictionary:
	var coverage: Dictionary = metrics.get("service_coverage", {})
	if service_type == "agua_saneamento":
		return coverage.get("agua_saneamento", coverage.get("agua", {})).duplicate(true)
	return coverage.get(service_type, {}).duplicate(true)

static func calculate_sector_score(sector: String, metrics: Dictionary) -> float:
	var normalized_utility := _normalized(float(metrics.get("utility_load", 0.0)), 160.0)
	var normalized_buildings := _normalized(float(metrics.get("active_buildings", 0.0)), 60.0)
	var normalized_population := _normalized(float(metrics.get("population", 0.0)), 1200.0)
	var normalized_commercial := _normalized(float(metrics.get("commercial_demand", 0.0)) + float(metrics.get("service_demand", 0.0)), 24.0)
	var normalized_jobs := _normalized(float(metrics.get("jobs_generated", 0.0)), 220.0)
	var normalized_revenue := _normalized(float(metrics.get("asset_income", 0.0)), 120000.0)
	var normalized_tourism := _normalized(float(metrics.get("tourism_capacity", 0.0)) + (float(metrics.get("tourism_buildings", 0.0)) * 20.0), 180.0)
	match sector:
		"energia":
			return _round_to((_service_score("energia", metrics) * 0.58) + (normalized_buildings * 0.14) + (normalized_population * 0.10) + (normalized_revenue * 0.18), 3)
		"saneamento":
			var water_sanitation_score := (_service_score("agua", metrics) * 0.48) + (_service_score("saneamento", metrics) * 0.52)
			return _round_to((water_sanitation_score * 0.58) + (normalized_population * 0.18) + (_normalized(float(metrics.get("residential_buildings", 0.0)), 40.0) * 0.16) + (normalized_buildings * 0.08), 3)
		"telecom":
			return _round_to((_service_score("telecom", metrics) * 0.48) + (normalized_commercial * 0.22) + (normalized_jobs * 0.18) + (normalized_population * 0.12), 3)
		"gas":
			return _round_to((_service_score("gas", metrics) * 0.56) + (_normalized(float(metrics.get("commercial_buildings", 0.0)) + float(metrics.get("tourism_buildings", 0.0)), 35.0) * 0.24) + (normalized_population * 0.10) + (normalized_revenue * 0.10), 3)
		"coleta":
			return calculate_concession_score("coleta", metrics)
		"imoveis_shoppings":
			return _round_to((normalized_commercial * 0.45) + (normalized_population * 0.30) + (normalized_revenue * 0.25), 3)
		"turismo":
			return _round_to((normalized_tourism * 0.45) + (normalized_commercial * 0.25) + (normalized_revenue * 0.20) + (normalized_buildings * 0.10), 3)
		"logistica":
			return _round_to((normalized_commercial * 0.30) + (normalized_jobs * 0.25) + (normalized_buildings * 0.18) + (_service_score("coleta", metrics) * 0.17) + (normalized_utility * 0.10), 3)
		"bancos", "seguros":
			return _round_to((normalized_revenue * 0.35) + (normalized_buildings * 0.25) + (normalized_commercial * 0.25) + (normalized_population * 0.15), 3)
	return 0.25

static func calculate_concession_score(service_type: String, metrics: Dictionary) -> float:
	match service_type:
		"energia":
			return calculate_sector_score("energia", metrics)
		"agua":
			return _round_to((_service_score("agua", metrics) * 0.68) + (calculate_sector_score("saneamento", metrics) * 0.32), 3)
		"saneamento":
			return _round_to((_service_score("saneamento", metrics) * 0.68) + (calculate_sector_score("saneamento", metrics) * 0.32), 3)
		"agua_saneamento":
			return calculate_sector_score("saneamento", metrics)
		"telecom":
			return calculate_sector_score("telecom", metrics)
		"gas":
			return _round_to((_service_score("gas", metrics) * 0.70) + (_normalized(float(metrics.get("commercial_buildings", 0.0)) + float(metrics.get("tourism_buildings", 0.0)), 35.0) * 0.30), 3)
		"coleta":
			var normalized_buildings := _normalized(float(metrics.get("active_buildings", 0.0)), 60.0)
			var normalized_commercial := _normalized(float(metrics.get("commercial_demand", 0.0)) + float(metrics.get("service_demand", 0.0)), 24.0)
			var normalized_population := _normalized(float(metrics.get("population", 0.0)), 1200.0)
			return _round_to((_service_score("coleta", metrics) * 0.52) + (normalized_buildings * 0.18) + (normalized_commercial * 0.14) + (normalized_population * 0.16), 3)
	return calculate_sector_score("logistica", metrics)

static func build_market_driver_summary(sector: String, metrics: Dictionary) -> String:
	var service_type := get_sector_service_type(sector)
	var service_text := "serv. %s %.1f" % [service_type, get_service_load(metrics, service_type)] if not service_type.is_empty() else "util. %.0f" % float(metrics.get("utility_load", 0.0))
	return "%s | predios %.0f | pop. %.0f | %s | comercio %.1f" % [
		sector,
		float(metrics.get("active_buildings", 0.0)),
		float(metrics.get("population", 0.0)),
		service_text,
		float(metrics.get("commercial_demand", 0.0)) + float(metrics.get("service_demand", 0.0))
	]

static func get_sector_service_type(sector: String) -> String:
	match sector:
		"energia":
			return "energia"
		"saneamento":
			return "agua_saneamento"
		"telecom":
			return "telecom"
		"gas":
			return "gas"
		"coleta":
			return "coleta"
	return ""

static func _apply_service_coverage(metrics: Dictionary) -> void:
	var ordered_neighborhoods := _get_ordered_neighborhood_ids(metrics)
	var global_loads: Dictionary = metrics.get("city_service_loads", _empty_service_float_map())
	var covered_loads := _empty_service_float_map()
	var coverage_by_service: Dictionary = {}
	for service_type in SERVICE_TYPES:
		var coverage := _build_service_coverage(service_type, ordered_neighborhoods)
		var service_load := _sum_service_load_for_coverage(metrics, service_type, coverage.get("neighborhood_ids", []))
		covered_loads[service_type] = service_load if service_load > 0.0 else float(global_loads.get(service_type, 0.0))
		coverage["service_load"] = _round_to(float(covered_loads.get(service_type, 0.0)), 2)
		coverage_by_service[service_type] = coverage
	coverage_by_service["agua_saneamento"] = _merge_water_sanitation_coverage(coverage_by_service)
	metrics["service_coverage"] = coverage_by_service
	metrics["service_loads"] = covered_loads
	metrics["city_service_financials"] = _calculate_service_financials_from_loads(global_loads, metrics)
	metrics["service_financials"] = _calculate_service_financials_from_loads(covered_loads, metrics)

static func _build_service_coverage(service_type: String, ordered_neighborhoods: Array[String]) -> Dictionary:
	var target := get_service_coverage_target(service_type)
	var neighborhood_ids: Array[String] = []
	if not ordered_neighborhoods.is_empty():
		var offset := int(SERVICE_COVERAGE_OFFSETS.get(service_type, 0)) % ordered_neighborhoods.size()
		var limit: int = mini(target, ordered_neighborhoods.size())
		for index in range(limit):
			neighborhood_ids.append(ordered_neighborhoods[(offset + index) % ordered_neighborhoods.size()])
	return {
		"service_type": service_type,
		"coverage_target": target,
		"neighborhood_ids": neighborhood_ids,
		"neighborhood_count": neighborhood_ids.size(),
		"coverage_summary": _build_coverage_summary(service_type, neighborhood_ids, target)
	}

static func _merge_water_sanitation_coverage(coverage_by_service: Dictionary) -> Dictionary:
	var water: Dictionary = coverage_by_service.get("agua", {})
	var sanitation: Dictionary = coverage_by_service.get("saneamento", {})
	var merged_ids: Array[String] = []
	for list_value in [water.get("neighborhood_ids", []), sanitation.get("neighborhood_ids", [])]:
		for id_value in list_value:
			var neighborhood_id := str(id_value)
			if not merged_ids.has(neighborhood_id):
				merged_ids.append(neighborhood_id)
	return {
		"service_type": "agua_saneamento",
		"coverage_target": get_service_coverage_target("agua_saneamento"),
		"neighborhood_ids": merged_ids,
		"neighborhood_count": merged_ids.size(),
		"service_load": float(water.get("service_load", 0.0)) + float(sanitation.get("service_load", 0.0)),
		"coverage_summary": _build_coverage_summary("agua_saneamento", merged_ids, get_service_coverage_target("agua_saneamento"))
	}

static func _get_ordered_neighborhood_ids(metrics: Dictionary) -> Array[String]:
	var by_neighborhood: Dictionary = metrics.get("service_loads_by_neighborhood", {})
	var scored: Array[Dictionary] = []
	for neighborhood_id_value in by_neighborhood.keys():
		var neighborhood_id := str(neighborhood_id_value)
		var loads: Dictionary = by_neighborhood.get(neighborhood_id_value, {})
		var total := 0.0
		for service_type in SERVICE_TYPES:
			total += float(loads.get(service_type, 0.0))
		if total > 0.0:
			scored.append({"id": neighborhood_id, "load": total})
	scored.sort_custom(_compare_neighborhood_service_load)
	var result: Array[String] = []
	for row in scored:
		result.append(str(row.get("id", "")))
	return result

static func _compare_neighborhood_service_load(a: Dictionary, b: Dictionary) -> bool:
	var load_a := float(a.get("load", 0.0))
	var load_b := float(b.get("load", 0.0))
	if is_equal_approx(load_a, load_b):
		return str(a.get("id", "")) < str(b.get("id", ""))
	return load_a > load_b

static func _sum_service_load_for_coverage(metrics: Dictionary, service_type: String, neighborhood_ids: Array) -> float:
	var by_neighborhood: Dictionary = metrics.get("service_loads_by_neighborhood", {})
	var total := 0.0
	for id_value in neighborhood_ids:
		var loads: Dictionary = by_neighborhood.get(str(id_value), {})
		total += float(loads.get(service_type, 0.0))
	return total

static func _build_coverage_summary(service_type: String, neighborhood_ids: Array[String], target: int) -> String:
	if neighborhood_ids.is_empty():
		return "%s sem bairro ativo" % service_type
	return "%s cobre %d/%d bairros: %s" % [service_type, neighborhood_ids.size(), target, ", ".join(neighborhood_ids)]

static func _empty_service_float_map() -> Dictionary:
	var result: Dictionary = {}
	for service_type in SERVICE_TYPES:
		result[service_type] = 0.0
	return result

static func _add_building_service_load(metrics: Dictionary, building_data: Dictionary, neighborhood_id: String) -> void:
	var category := str(building_data.get("category", ""))
	var utility := float(building_data.get("utility_consumption", 0.0))
	var residential_capacity := float(building_data.get("residential_capacity", 0.0))
	var commercial_capacity := float(building_data.get("commercial_capacity", 0.0))
	var tourism_capacity := float(building_data.get("tourism_capacity", 0.0))
	var jobs := float(building_data.get("jobs_generated", 0.0))
	match category:
		"residential":
			_add_service_load(metrics, "energia", utility * 1.00 + residential_capacity * 0.08, neighborhood_id)
			_add_service_load(metrics, "agua", utility * 0.82 + residential_capacity * 0.12, neighborhood_id)
			_add_service_load(metrics, "saneamento", utility * 0.70 + residential_capacity * 0.10, neighborhood_id)
			_add_service_load(metrics, "telecom", utility * 0.42 + residential_capacity * 0.04, neighborhood_id)
			_add_service_load(metrics, "gas", utility * 0.18 + residential_capacity * 0.02, neighborhood_id)
			_add_service_load(metrics, "coleta", utility * 0.52 + residential_capacity * 0.05, neighborhood_id)
		"commercial":
			_add_service_load(metrics, "energia", utility * 1.18 + commercial_capacity * 0.04 + jobs * 0.05, neighborhood_id)
			_add_service_load(metrics, "agua", utility * 0.58 + commercial_capacity * 0.02, neighborhood_id)
			_add_service_load(metrics, "saneamento", utility * 0.50 + commercial_capacity * 0.02, neighborhood_id)
			_add_service_load(metrics, "telecom", utility * 0.88 + commercial_capacity * 0.03 + jobs * 0.06, neighborhood_id)
			_add_service_load(metrics, "gas", utility * 0.34 + commercial_capacity * 0.02, neighborhood_id)
			_add_service_load(metrics, "coleta", utility * 0.92 + commercial_capacity * 0.04, neighborhood_id)
		"tourism", "hotel":
			_add_service_load(metrics, "energia", utility * 1.30 + tourism_capacity * 0.05 + jobs * 0.04, neighborhood_id)
			_add_service_load(metrics, "agua", utility * 1.05 + tourism_capacity * 0.08, neighborhood_id)
			_add_service_load(metrics, "saneamento", utility * 0.92 + tourism_capacity * 0.07, neighborhood_id)
			_add_service_load(metrics, "telecom", utility * 0.72 + tourism_capacity * 0.03 + jobs * 0.04, neighborhood_id)
			_add_service_load(metrics, "gas", utility * 0.55 + tourism_capacity * 0.04, neighborhood_id)
			_add_service_load(metrics, "coleta", utility * 1.00 + tourism_capacity * 0.06, neighborhood_id)
		_:
			for service_type in SERVICE_TYPES:
				_add_service_load(metrics, service_type, utility * 0.45, neighborhood_id)

static func _add_regional_service_load(metrics: Dictionary, region: Dictionary, neighborhood_id: String) -> void:
	var population := float(region.get("population", 0.0))
	var commercial_demand := float(region.get("commercial_demand_index", 0.0))
	var service_demand := float(region.get("service_demand_index", 0.0))
	_add_service_load(metrics, "energia", population * 0.030 + commercial_demand * 1.30 + service_demand * 0.90, neighborhood_id)
	_add_service_load(metrics, "agua", population * 0.038 + commercial_demand * 0.45 + service_demand * 0.35, neighborhood_id)
	_add_service_load(metrics, "saneamento", population * 0.034 + commercial_demand * 0.38 + service_demand * 0.30, neighborhood_id)
	_add_service_load(metrics, "telecom", population * 0.024 + commercial_demand * 1.05 + service_demand * 1.15, neighborhood_id)
	_add_service_load(metrics, "gas", population * 0.010 + commercial_demand * 0.45 + service_demand * 0.20, neighborhood_id)
	_add_service_load(metrics, "coleta", population * 0.018 + commercial_demand * 0.95 + service_demand * 0.55, neighborhood_id)

static func _add_service_load(metrics: Dictionary, service_type: String, amount: float, neighborhood_id: String) -> void:
	if amount <= 0.0:
		return
	var service_loads: Dictionary = metrics.get("city_service_loads", _empty_service_float_map())
	service_loads[service_type] = float(service_loads.get(service_type, 0.0)) + amount
	metrics["city_service_loads"] = service_loads
	if neighborhood_id.is_empty():
		return
	var by_neighborhood: Dictionary = metrics.get("service_loads_by_neighborhood", {})
	var neighborhood_loads: Dictionary = by_neighborhood.get(neighborhood_id, _empty_service_float_map())
	neighborhood_loads[service_type] = float(neighborhood_loads.get(service_type, 0.0)) + amount
	by_neighborhood[neighborhood_id] = neighborhood_loads
	metrics["service_loads_by_neighborhood"] = by_neighborhood

static func _calculate_service_financials_from_loads(service_loads: Dictionary, metrics: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for service_type in SERVICE_TYPES:
		var load := float(service_loads.get(service_type, 0.0))
		var tariff := float(SERVICE_TARIFFS.get(service_type, 0.0))
		var monthly_revenue := load * tariff
		var monthly_cost := monthly_revenue * float(SERVICE_COST_RATES.get(service_type, 0.40))
		var pressure := _normalized(load, float(SERVICE_REFERENCE_LOADS.get(service_type, 1.0)))
		var fiscalization := clampf((pressure * 0.42) + (_normalized(float(metrics.get("active_buildings", 0.0)), 85.0) * 0.22) + (_normalized(float(metrics.get("population", 0.0)), 1500.0) * 0.22) + (_normalized(float(metrics.get("commercial_demand", 0.0)) + float(metrics.get("service_demand", 0.0)), 28.0) * 0.14), 0.0, 2.0)
		result[service_type] = {
			"service_type": service_type,
			"load": _round_to(load, 2),
			"tariff": tariff,
			"monthly_revenue": _round_to(monthly_revenue, 2),
			"monthly_cost": _round_to(monthly_cost, 2),
			"monthly_margin": _round_to(monthly_revenue - monthly_cost, 2),
			"failure_risk": _round_to(clampf((pressure - 0.72) * 0.45, 0.0, 0.65), 3),
			"fiscalization_pressure": _round_to(fiscalization, 3)
		}
	return result

static func _service_score(service_type: String, metrics: Dictionary) -> float:
	return _normalized(get_service_load(metrics, service_type), float(SERVICE_REFERENCE_LOADS.get(service_type, 160.0)))

static func _normalized(value: float, reference: float) -> float:
	if reference <= 0.0:
		return 0.0
	return clamp(value / reference, 0.0, 2.0)

static func _round_to(value: float, decimals: int) -> float:
	var multiplier := pow(10.0, float(decimals))
	return round(value * multiplier) / multiplier
