extends RefCounted
## PopulationSystem — Módulo 6: População, Demanda e Crescimento Urbano
##
## Responsável por:
##   - Calcular capacidade populacional por bairro/região
##   - Aplicar crescimento populacional gradual (atração mensal)
##   - Calcular índices de demanda comercial e de serviços
##   - Calcular score de crescimento urbano
##   - Calcular empregos gerados, consumidos e fluxo regional (via RegionalJobs)
##
## Uso: PopulationSystem é carregado como classe estática pelo GameState,
## que orquestra quando e por que recalcular. O PopulationSystem NÃO armazena
## estado persistente — recebe dados, processa, devolve resultado.

const RegionalJobs := preload("res://scripts/population/regional_jobs.gd")
const RegionalDecay := preload("res://scripts/population/regional_decay.gd")

const SECTOR_LOCAL_COMMERCE := "local_commerce"
const SECTOR_PROFESSIONAL_SERVICES := "professional_services"
const SECTOR_TOURISM := "tourism"
const SECTOR_LOGISTICS := "logistics"
const SECTOR_RESIDENTIAL := "residential"

# ---------------------------------------------------------------------------
# Cálculo principal: resumo regional completo
# ---------------------------------------------------------------------------
static func calculate_regional_summaries(
	map_lots: Dictionary,
	neighborhoods: Dictionary,
	building_types: Dictionary,
	population_rules: Dictionary,
	demand_rules: Dictionary,
	urban_growth_rules: Dictionary,
	occupancy_rules: Dictionary,
	previous_regional_population: Dictionary,
	jobs_rules: Dictionary = {},
	decay_rules: Dictionary = {}
) -> Dictionary:
	"""Calcula os resumos de população, demanda e crescimento para cada bairro.

	Parâmetros:
		- map_lots: dict {lot_id: lot_state} com todos os lotes do mapa
		- neighborhoods: dict {neighborhood_id: neighborhood_data}
		- building_types: dict {building_id: building_data} catálogo de construções
		- population_rules, demand_rules, urban_growth_rules, occupancy_rules: CSVs carregados
		- previous_regional_population: dict do cálculo anterior (para crescimento gradual)
		- jobs_rules: dict — regras de emprego (opcional, para Step D)

	Retorno: dict {neighborhood_id: summary} com todos os índices calculados.
	"""
	var summaries: Dictionary = _initialize_summaries(neighborhoods)

	# Primeira passada: acumular capacidade e população alvo por construção
	_accumulate_building_totals(summaries, map_lots, building_types, occupancy_rules, population_rules)

	# Segunda passada: aplicar crescimento gradual e calcular índices derivados
	_finalize_summaries(
		summaries,
		previous_regional_population,
		population_rules,
		demand_rules,
		urban_growth_rules
	)

	# Step D: Calcular empregos e fluxo regional (se jobs_rules foi fornecido)
	if not jobs_rules.is_empty():
		RegionalJobs.calculate_jobs(summaries, map_lots, building_types, jobs_rules)
		_apply_jobs_demand_adjustments(summaries, jobs_rules)

	# Step E: Calcular degradação/recuperação regional (se decay_rules foi fornecido)
	if not decay_rules.is_empty():
		RegionalDecay.calculate_decay(summaries, map_lots, decay_rules)

	# Step F/G: recalcular demanda setorial após emprego/degradação e ajustar vocação.
	_calculate_sector_demands(summaries, demand_rules)
	_apply_dynamic_vocations(summaries, urban_growth_rules)

	return summaries

# ---------------------------------------------------------------------------
# Inicialização dos resumos
# ---------------------------------------------------------------------------
static func _initialize_summaries(neighborhoods: Dictionary) -> Dictionary:
	var summaries: Dictionary = {}

	for neighborhood_id in neighborhoods.keys():
		var neighborhood: Dictionary = neighborhoods.get(neighborhood_id, {})
		summaries[neighborhood_id] = {
			"neighborhood_id": str(neighborhood_id),
			"neighborhood_name": str(neighborhood.get("name", neighborhood_id)),
			"location_class": str(neighborhood.get("location_class", "")),
			"base_regional_vocation": str(neighborhood.get("vocation", "")),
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
			"service_sector_demand": {},
			"sector_upt": {},
			"tourism_demand_index": 0.0,
			"logistics_demand_index": 0.0,
			"dominant_demand_sector": "",
			"vocation_changed": false,
			"vocation_reason": "base",
			"urban_growth_score": 0.0,
			# Step D: Empregos e Fluxo Regional
			"jobs_generated": 0,
			"jobs_consumed": 0,
			"jobs_balance": 0,
			"jobs_flow": 0,
			"jobs_occupation_rate": 0.0,
			"employment_rate": 0.0,
			# Step E: Degradação e Recuperação
			"decay_score": 0.0,
			"decayed_properties": 0,
			"recovery_properties": 0,
			"total_properties": 0
		}

	return summaries

# ---------------------------------------------------------------------------
# Acumulação de capacidade e população alvo
# ---------------------------------------------------------------------------
static func _accumulate_building_totals(
	summaries: Dictionary,
	map_lots: Dictionary,
	building_types: Dictionary,
	occupancy_rules: Dictionary,
	population_rules: Dictionary
) -> void:
	"""Percorre todos os lotes e acumula capacidade e população alvo por bairro."""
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

		var building_data: Dictionary = building_types.get(building_id, {})
		if building_data.is_empty():
			continue

		_accumulate_lot(summaries[neighborhood_id], lot, building_data, occupancy_rules, population_rules)

static func _accumulate_lot(
	summary: Dictionary,
	lot: Dictionary,
	building_data: Dictionary,
	occupancy_rules: Dictionary,
	population_rules: Dictionary
) -> void:
	"""Acumula os dados de um único lote no resumo da região."""
	var category := str(building_data.get("category", ""))
	var upt_used := int(building_data.get("upt_cost", lot.get("upt_occupied", 0)))
	summary["active_buildings"] = int(summary["active_buildings"]) + 1
	_accumulate_sector_upt(summary, building_data, upt_used)

	match category:
		"residential":
			var capacity := _calculate_residential_capacity(building_data, lot, population_rules)
			var occupancy_factor := _calculate_lot_occupancy_factor(
				lot, occupancy_rules, population_rules
			)
			summary["population_capacity"] = int(summary["population_capacity"]) + capacity
			summary["population"] = int(summary["population"]) + int(round(float(capacity) * occupancy_factor))
			summary["residential_upt"] = int(summary["residential_upt"]) + upt_used
		"commercial":
			summary["commercial_upt"] = int(summary["commercial_upt"]) + upt_used
		"tourism":
			summary["tourism_upt"] = int(summary["tourism_upt"]) + upt_used
		_:
			summary["service_demand_index"] = float(summary["service_demand_index"]) + 0.05

# ---------------------------------------------------------------------------
# Finalização: crescimento gradual + índices
# ---------------------------------------------------------------------------
static func _finalize_summaries(
	summaries: Dictionary,
	previous_regional_population: Dictionary,
	population_rules: Dictionary,
	demand_rules: Dictionary,
	urban_growth_rules: Dictionary
) -> void:
	"""Aplica crescimento populacional gradual e calcula índices derivados."""
	var attraction_rate: float = _get_rule_value(population_rules, "default_population_attraction_rate", 0.12)

	for neighborhood_id in summaries.keys():
		var summary: Dictionary = summaries[neighborhood_id]
		var target_population := int(summary["population"])
		var capacity := int(summary["population_capacity"])

		# Aplicar crescimento gradual
		var new_population: int = _calculate_gradual_population(
			neighborhood_id,
			target_population,
			previous_regional_population,
			attraction_rate
		)
		summary["population"] = new_population

		# Calcular índices derivados
		var base_demand := float(summary["market_demand"])
		var tourism_factor := float(summary["tourism_factor"])
		var commercial_upt := int(summary["commercial_upt"])
		var tourism_upt := int(summary["tourism_upt"])
		var active_buildings := int(summary["active_buildings"])

		if capacity > 0:
			summary["occupancy_rate"] = _round_to(float(new_population) / float(capacity), 3)

		summary["commercial_demand_index"] = _round_to(
			base_demand
			+ (float(new_population) / _get_rule_value(demand_rules, "commercial_population_divisor", 1000.0))
			+ (float(tourism_upt) * tourism_factor * _get_rule_value(demand_rules, "tourism_upt_weight", 0.03)),
			3
		)

		summary["service_demand_index"] = _round_to(
			base_demand
			+ (float(new_population) / _get_rule_value(demand_rules, "service_population_divisor", 1200.0))
			+ (float(commercial_upt) * _get_rule_value(demand_rules, "commercial_upt_service_weight", 0.04)),
			3
		)

		summary["urban_growth_score"] = _round_to(
			(float(new_population) * _get_rule_value(urban_growth_rules, "population_growth_weight", 0.001))
			+ (float(active_buildings) * _get_rule_value(urban_growth_rules, "active_building_growth_weight", 0.08))
			+ (float(commercial_upt) * _get_rule_value(urban_growth_rules, "commercial_upt_growth_weight", 0.03))
			+ (float(tourism_upt) * _get_rule_value(urban_growth_rules, "tourism_upt_growth_weight", 0.03)),
			3
		)

static func _accumulate_sector_upt(summary: Dictionary, building_data: Dictionary, upt_used: int) -> void:
	var sector := get_building_sector(building_data)
	var sector_upt: Dictionary = summary.get("sector_upt", {})
	sector_upt[sector] = int(sector_upt.get(sector, 0)) + max(1, upt_used)
	summary["sector_upt"] = sector_upt

static func get_building_sector(building_data: Dictionary) -> String:
	var category := str(building_data.get("category", ""))
	var ideal_vocation := str(building_data.get("ideal_vocation", "")).to_lower()
	var operation_regime := str(building_data.get("operation_regime", "")).to_lower()

	if category == "tourism" or ideal_vocation.contains("turismo") or operation_regime.contains("tourism"):
		return SECTOR_TOURISM
	if ideal_vocation.contains("logistica") or operation_regime.contains("logistic"):
		return SECTOR_LOGISTICS
	if ideal_vocation.contains("servicos") or ideal_vocation.contains("profissionais"):
		return SECTOR_PROFESSIONAL_SERVICES
	if category == "commercial" or ideal_vocation.contains("comercio"):
		return SECTOR_LOCAL_COMMERCE
	if category == "residential":
		return SECTOR_RESIDENTIAL
	return SECTOR_PROFESSIONAL_SERVICES

static func _calculate_sector_demands(summaries: Dictionary, demand_rules: Dictionary) -> void:
	for neighborhood_id in summaries.keys():
		var summary: Dictionary = summaries[neighborhood_id]
		var sector_upt: Dictionary = summary.get("sector_upt", {})
		var base_demand := float(summary.get("market_demand", 1.0))
		var tourism_factor := float(summary.get("tourism_factor", 1.0))
		var population := float(summary.get("population", 0))
		var commercial_upt := float(summary.get("commercial_upt", 0))
		var tourism_upt := float(summary.get("tourism_upt", 0))
		var jobs_generated := float(summary.get("jobs_generated", 0))
		var jobs_flow := float(summary.get("jobs_flow", 0))
		var commercial_demand := float(summary.get("commercial_demand_index", base_demand))
		var service_demand := float(summary.get("service_demand_index", base_demand))
		var local_commerce_upt := float(sector_upt.get(SECTOR_LOCAL_COMMERCE, 0))
		var professional_upt := float(sector_upt.get(SECTOR_PROFESSIONAL_SERVICES, 0))
		var logistics_upt := float(sector_upt.get(SECTOR_LOGISTICS, 0))

		var local_commerce_demand: float = commercial_demand + (local_commerce_upt * 0.12)
		var professional_demand: float = service_demand + (professional_upt * 0.16) + (jobs_generated / 120.0)
		var tourism_demand: float = (
			base_demand * tourism_factor
			+ (tourism_upt * tourism_factor * _get_rule_value(demand_rules, "tourism_upt_weight", 0.03) * 4.0)
			+ (population / 3500.0)
		)
		var logistics_demand: float = (
			base_demand
			+ (logistics_upt * 0.20)
			+ (commercial_upt * 0.04)
			+ (max(jobs_flow, 0.0) / 80.0)
			+ _get_logistics_vocation_bonus(summary)
		)

		var sector_demand := {
			SECTOR_LOCAL_COMMERCE: _round_to(local_commerce_demand, 3),
			SECTOR_PROFESSIONAL_SERVICES: _round_to(professional_demand, 3),
			SECTOR_TOURISM: _round_to(tourism_demand, 3),
			SECTOR_LOGISTICS: _round_to(logistics_demand, 3)
		}
		summary["service_sector_demand"] = sector_demand
		summary["tourism_demand_index"] = sector_demand[SECTOR_TOURISM]
		summary["logistics_demand_index"] = sector_demand[SECTOR_LOGISTICS]
		summary["dominant_demand_sector"] = _get_dominant_sector(sector_demand)

static func _apply_dynamic_vocations(summaries: Dictionary, urban_growth_rules: Dictionary) -> void:
	var growth_threshold := _get_rule_value(urban_growth_rules, "vocation_change_growth_threshold", 2.5)

	for neighborhood_id in summaries.keys():
		var summary: Dictionary = summaries[neighborhood_id]
		var base_vocation := str(summary.get("base_regional_vocation", summary.get("regional_vocation", "")))
		var new_vocation := base_vocation
		var reason := "base"
		var decay_score := float(summary.get("decay_score", 0.0))
		var growth_score := float(summary.get("urban_growth_score", 0.0))
		var occupancy_rate := float(summary.get("occupancy_rate", 0.0))
		var population_capacity := int(summary.get("population_capacity", 0))
		var commercial_demand := float(summary.get("commercial_demand_index", 0.0))
		var service_demand := float(summary.get("service_demand_index", 0.0))
		var tourism_demand := float(summary.get("tourism_demand_index", 0.0))
		var logistics_demand := float(summary.get("logistics_demand_index", 0.0))

		if decay_score >= 0.30:
			new_vocation = "degradada"
			reason = "decay_critical"
		elif growth_score >= growth_threshold:
			if tourism_demand >= max(commercial_demand, service_demand) and tourism_demand >= 1.2:
				new_vocation = "turismo_em_expansao"
				reason = "tourism_demand"
			elif logistics_demand >= max(commercial_demand, service_demand) and logistics_demand >= 1.2:
				new_vocation = "logistica_em_expansao"
				reason = "logistics_demand"
			elif commercial_demand >= service_demand and commercial_demand >= 1.4:
				new_vocation = "comercial_em_expansao"
				reason = "commercial_demand"
			elif service_demand >= 1.4:
				new_vocation = "servicos_em_expansao"
				reason = "service_demand"
			elif population_capacity > 0 and occupancy_rate >= 0.82:
				new_vocation = "residencial_consolidada"
				reason = "residential_occupancy"

		summary["regional_vocation"] = new_vocation
		summary["dynamic_regional_vocation"] = new_vocation
		summary["vocation_changed"] = new_vocation != base_vocation
		summary["vocation_reason"] = reason

static func _get_logistics_vocation_bonus(summary: Dictionary) -> float:
	var vocation := str(summary.get("base_regional_vocation", summary.get("regional_vocation", ""))).to_lower()
	if vocation.contains("logistica") or vocation.contains("porto"):
		return 0.35
	return 0.0

static func _get_dominant_sector(sector_demand: Dictionary) -> String:
	var dominant := ""
	var dominant_value := -INF
	for sector in sector_demand.keys():
		var value := float(sector_demand.get(sector, 0.0))
		if value > dominant_value:
			dominant = str(sector)
			dominant_value = value
	return dominant

# ---------------------------------------------------------------------------
# Crescimento populacional gradual
# ---------------------------------------------------------------------------
static func _calculate_gradual_population(
	neighborhood_id: String,
	target_population: int,
	previous_regional_population: Dictionary,
	attraction_rate: float
) -> int:
	"""Move a população atual gradualmente em direção à população alvo.

	Regras:
	- Se é o primeiro cálculo (sem dado anterior), usa o alvo diretamente.
	- Caso contrário, aplica: novo = atual + (alvo - atual) * taxa_atração
	- Garante movimento mínimo de 1 pessoa quando há diferença.
	"""
	var existing_summary: Dictionary = previous_regional_population.get(neighborhood_id, {})
	var current_population := int(existing_summary.get("population", -1))

	if current_population < 0:
		return target_population

	var delta: float = float(target_population) - float(current_population)
	var step: float = delta * attraction_rate

	# Garante movimento mínimo de 1 pessoa quando há diferença
	if delta != 0.0 and abs(step) < 1.0:
		step = 1.0 if delta > 0.0 else -1.0

	return max(0, int(round(float(current_population) + step)))

# ---------------------------------------------------------------------------
# Cálculo de capacidade residencial
# ---------------------------------------------------------------------------
static func _calculate_residential_capacity(
	building_data: Dictionary,
	lot: Dictionary,
	population_rules: Dictionary
) -> int:
	"""Calcula quantas pessoas um imóvel residencial pode abrigar."""
	var declared_capacity := int(building_data.get("residential_capacity", 0))
	if declared_capacity > 0:
		return declared_capacity

	var base_area_m2 := float(building_data.get("base_area_m2", 0.0))
	var upt_used: int = max(1, int(building_data.get("upt_cost", lot.get("upt_occupied", 1))))
	var area_per_unit: float = max(1.0, _get_rule_value(population_rules, "area_per_residential_unit_m2", 45.0))
	var people_per_unit: int = max(1, int(_get_rule_value(population_rules, "people_per_unit", 4.0)))
	var units: int = max(1, int(round(base_area_m2 / area_per_unit)))
	return max(1, units * people_per_unit * upt_used)

# ---------------------------------------------------------------------------
# Cálculo de fator de ocupação de lote
# ---------------------------------------------------------------------------
static func _calculate_lot_occupancy_factor(
	lot: Dictionary,
	occupancy_rules: Dictionary,
	population_rules: Dictionary
) -> float:
	"""Retorna o fator de ocupação (0 a 1) para um lote, considerando
	demanda de mercado, classe de localização e estado visual."""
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

# ---------------------------------------------------------------------------
# Fator de classe de localização
# ---------------------------------------------------------------------------
static func _get_location_class_factor(location_class: String) -> float:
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

# ---------------------------------------------------------------------------
# Utilitários
# ---------------------------------------------------------------------------
static func _round_to(value: float, decimals: int) -> float:
	var multiplier := pow(10.0, float(decimals))
	return round(value * multiplier) / multiplier

static func _get_rule_value(rules: Dictionary, rule_id: String, fallback: float) -> float:
	var rule: Dictionary = rules.get(rule_id, {})
	if rule.is_empty():
		return fallback
	return float(rule.get("value", fallback))

# ---------------------------------------------------------------------------
# Step D: Ajustes de demanda por emprego/fluxo
# ---------------------------------------------------------------------------
static func _apply_jobs_demand_adjustments(
	summaries: Dictionary,
	jobs_rules: Dictionary
) -> void:
	"""Aplica ajustes de demanda baseados em emprego e fluxo regional."""
	for neighborhood_id in summaries.keys():
		var summary: Dictionary = summaries[neighborhood_id]

		# Calcular taxa de emprego regional
		var employment_rate: float = RegionalJobs.calculate_regional_employment_rate(summary, jobs_rules)
		summary["employment_rate"] = employment_rate

		# Ajustar demanda comercial com base no boost de empregos
		var jobs_boost: float = RegionalJobs.calculate_jobs_demand_boost(summary, jobs_rules)
		var current_commercial_demand: float = float(summary["commercial_demand_index"])
		summary["commercial_demand_index"] = _round_to(current_commercial_demand * jobs_boost, 3)

		# Ajustar demanda por serviços com base no emprego
		var current_service_demand: float = float(summary["service_demand_index"])
		var service_boost: float = 1.0 + (employment_rate * 0.15)
		summary["service_demand_index"] = _round_to(current_service_demand * service_boost, 3)

		# Ajustar crescimento urbano com base no saldo de empregos
		var current_growth: float = float(summary["urban_growth_score"])
		var jobs_balance: int = int(summary["jobs_balance"])
		var growth_jobs_boost: float = 1.0 + (float(jobs_balance) * 0.0005)
		summary["urban_growth_score"] = _round_to(current_growth * clamp(growth_jobs_boost, 0.8, 1.5), 3)
