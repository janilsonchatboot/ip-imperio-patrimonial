extends RefCounted
## RegionalJobs — Módulo 6 Step D: Empregos e Fluxo Regional
##
## Responsável por:
##   - Calcular empregos gerados por construções comerciais e turísticas
##   - Calcular empregos consumidos pela população residente
##   - Determinar saldo de empregos (superávit/déficit) por bairro
##   - Estimar fluxo regional de trabalhadores entre bairros
##   - Fornecer fatores de ajuste de demanda baseados em emprego/fluxo
##
## Uso: Chamado internamente pelo PopulationSystem durante
## calculate_regional_summaries(). Não possui estado persistente.

# ---------------------------------------------------------------------------
# Cálculo principal: empregos e fluxo
# ---------------------------------------------------------------------------
static func calculate_jobs(
	summaries: Dictionary,
	map_lots: Dictionary,
	building_types: Dictionary,
	jobs_rules: Dictionary
) -> void:
	"""Calcula empregos gerados, consumidos e fluxo para cada bairro.

	Modifica os summaries in-place, adicionando campos de emprego e fluxo.

	Parâmetros:
		summaries: dict {neighborhood_id: summary} — resumo regional em construção
		map_lots: dict {lot_id: lot_state} — todos os lotes do mapa
		building_types: dict {building_id: building_data} — catálogo de construções
		jobs_rules: dict — regras carregadas de jobs_rules.csv
	"""
	if summaries.is_empty():
		return

	# Passada 1: acumular empregos gerados por construção
	_accumulate_generated_jobs(summaries, map_lots, building_types, jobs_rules)

	# Passada 2: calcular consumo, saldo e fluxo
	_finalize_jobs_balances(summaries, jobs_rules)

# ---------------------------------------------------------------------------
# Acumulação de empregos gerados
# ---------------------------------------------------------------------------
static func _accumulate_generated_jobs(
	summaries: Dictionary,
	map_lots: Dictionary,
	building_types: Dictionary,
	jobs_rules: Dictionary
) -> void:
	"""Percorre lotes e acumula empregos gerados por tipo de construção."""
	var jobs_commercial_upt: float = _get_rule_value(jobs_rules, "jobs_per_commercial_upt", 2.5)
	var jobs_tourism_upt: float = _get_rule_value(jobs_rules, "jobs_per_tourism_upt", 1.8)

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

		var category := str(building_data.get("category", ""))
		var upt_used: int = max(1, int(building_data.get("upt_cost", lot.get("upt_occupied", 1))))

		var summary: Dictionary = summaries[neighborhood_id]
		match category:
			"commercial":
				summary["jobs_generated"] = int(summary["jobs_generated"]) + int(round(float(upt_used) * jobs_commercial_upt))
			"tourism":
				summary["jobs_generated"] = int(summary["jobs_generated"]) + int(round(float(upt_used) * jobs_tourism_upt))

# ---------------------------------------------------------------------------
# Finalização: consumo, saldo e fluxo
# ---------------------------------------------------------------------------
static func _finalize_jobs_balances(
	summaries: Dictionary,
	jobs_rules: Dictionary
) -> void:
	"""Calcula empregos consumidos, saldo, taxa de ocupação e fluxo estimado."""
	var jobs_consumed_rate: float = _get_rule_value(jobs_rules, "jobs_consumed_per_resident", 0.35)
	var flow_capacity_ratio: float = _get_rule_value(jobs_rules, "flow_capacity_ratio", 1.5)

	# Primeiro: calcular consumo interno para todos os bairros
	for neighborhood_id in summaries.keys():
		var summary: Dictionary = summaries[neighborhood_id]
		var population := int(summary.get("population", 0))

		# Garantir que campos existam
		if not summary.has("jobs_generated"):
			summary["jobs_generated"] = 0
		if not summary.has("jobs_consumed"):
			summary["jobs_consumed"] = 0
		if not summary.has("jobs_balance"):
			summary["jobs_balance"] = 0
		if not summary.has("jobs_flow"):
			summary["jobs_flow"] = 0
		if not summary.has("jobs_occupation_rate"):
			summary["jobs_occupation_rate"] = 0.0

		var consumed: int = int(round(float(population) * jobs_consumed_rate))
		summary["jobs_consumed"] = consumed

	var total_generated: int = _sum_jobs_field(summaries, "jobs_generated")
	var total_consumed: int = _sum_jobs_field(summaries, "jobs_consumed")

	if total_generated <= 0:
		# Sem empregos no mapa ainda — tudo zerado
		for neighborhood_id in summaries.keys():
			var summary: Dictionary = summaries[neighborhood_id]
			summary["jobs_balance"] = 0
			summary["jobs_flow"] = 0
			summary["jobs_occupation_rate"] = 0.0
		return

	# Calcular saldo e fluxo para cada bairro
	var surplus_regions: Array[Dictionary] = []  # regiões com excesso de trabalhadores
	var deficit_regions: Array[Dictionary] = []  # regiões com déficit de trabalhadores

	for neighborhood_id in summaries.keys():
		var summary: Dictionary = summaries[neighborhood_id]
		var generated := int(summary["jobs_generated"])
		var consumed := int(summary["jobs_consumed"])
		var balance: int = consumed - generated  # positivo = excesso de trabalhadores, negativo = falta

		summary["jobs_balance"] = balance

		if generated > 0:
			var occupation_rate: float = clamp(float(consumed) / float(generated), 0.0, 2.0)
			summary["jobs_occupation_rate"] = _round_to(occupation_rate, 3)
		else:
			summary["jobs_occupation_rate"] = 0.0

		if balance > 0:
			surplus_regions.append({
				"id": neighborhood_id,
				"summary": summary,
				"surplus_workers": balance
			})
		elif balance < 0:
			deficit_regions.append({
				"id": neighborhood_id,
				"summary": summary,
				"deficit_jobs": -balance
			})

	# Fluxo: trabalhadores de regiões com superávit podem ocupar vagas em regiões com déficit
	_estimate_regional_flow(summaries, surplus_regions, deficit_regions, flow_capacity_ratio)

# ---------------------------------------------------------------------------
# Estimativa de fluxo regional
# ---------------------------------------------------------------------------
static func _estimate_regional_flow(
	summaries: Dictionary,
	surplus_regions: Array[Dictionary],
	deficit_regions: Array[Dictionary],
	flow_capacity_ratio: float
) -> void:
	"""Estima o fluxo de trabalhadores entre bairros com superávit e déficit.

	O fluxo é uma estimativa simplificada: trabalhadores de regiões vizinhas
	(ou próximas) ocupam vagas em regiões com déficit de mão-de-obra.

	Cada região com déficit pode receber fluxo de até flow_capacity_ratio
	vezes seus empregos gerados.

	O fluxo estimado é registrado como jobs_flow (positivo = recebeu trabalhadores,
	negativo = enviou trabalhadores).
	"""
	if surplus_regions.is_empty() or deficit_regions.is_empty():
		return

	# Ordenar surplus por maior excedente primeiro
	surplus_regions.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["surplus_workers"]) > int(b["surplus_workers"])
	)

	# Ordenar deficit por maior déficit primeiro
	deficit_regions.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["deficit_jobs"]) > int(b["deficit_jobs"])
	)

	var remaining_surplus: Array[Dictionary] = surplus_regions.duplicate()

	for deficit in deficit_regions:
		var deficit_id: String = str(deficit["id"])
		var deficit_summary: Dictionary = summaries[deficit_id]
		var needed: int = int(deficit["deficit_jobs"])
		var generated: int = int(deficit_summary["jobs_generated"])
		var max_flow: int = max(0, int(round(float(generated) * flow_capacity_ratio) - generated))
		var assigned_flow: int = 0

		if max_flow <= 0:
			continue

		# Distribuir trabalhadores das regiões com superávit
		var i: int = 0
		while i < remaining_surplus.size() and assigned_flow < min(needed, max_flow):
			var surplus = remaining_surplus[i]
			var available: int = int(surplus["surplus_workers"])

			if available <= 0:
				remaining_surplus.remove_at(i)
				continue

			var to_assign: int = min(available, needed - assigned_flow, max_flow - assigned_flow)
			assigned_flow += to_assign
			surplus["surplus_workers"] = available - to_assign

			# Atualizar fluxo na região de origem (negativo = enviou)
			var origin_id: String = str(surplus["id"])
			var origin_summary: Dictionary = summaries[origin_id]
			origin_summary["jobs_flow"] = int(origin_summary["jobs_flow"]) - to_assign

			if int(surplus["surplus_workers"]) <= 0:
				remaining_surplus.remove_at(i)
			else:
				i += 1

		deficit_summary["jobs_flow"] = int(deficit_summary["jobs_flow"]) + assigned_flow

# ---------------------------------------------------------------------------
# Fatores derivados para demanda
# ---------------------------------------------------------------------------
static func calculate_jobs_demand_boost(
	summary: Dictionary,
	jobs_rules: Dictionary
) -> float:
	"""Retorna um fator de boost/redução de demanda baseado em emprego e fluxo.

	Retorna:
		- Valor > 1.0 quando há fluxo positivo (trabalhadores chegando)
		- Valor < 1.0 quando há desemprego alto ou falta de trabalhadores
	"""
	var flow: int = int(summary.get("jobs_flow", 0))
	var generated: int = int(summary.get("jobs_generated", 0))
	var consumed: int = int(summary.get("jobs_consumed", 0))
	var occupation_rate: float = float(summary.get("jobs_occupation_rate", 0.0))

	if generated <= 0:
		return 1.0

	var flow_weight: float = _get_rule_value(jobs_rules, "jobs_flow_demand_boost_weight", 0.04)
	var boost: float = 1.0 + (float(flow) * flow_weight)

	# Penalidade por desemprego alto (ocupação baixa = pouca demanda)
	var high_threshold: float = _get_rule_value(jobs_rules, "jobs_high_occupation_threshold", 0.92)
	var low_threshold: float = _get_rule_value(jobs_rules, "jobs_low_occupation_threshold", 0.45)

	if occupation_rate < low_threshold:
		boost *= 0.85
	elif occupation_rate > high_threshold:
		boost *= 1.08

	return _round_to(clamp(boost, 0.5, 2.0), 3)

static func calculate_regional_employment_rate(
	summary: Dictionary,
	jobs_rules: Dictionary
) -> float:
	"""Retorna a taxa de emprego regional (0.0 a 1.0).

	Considera empregos gerados localmente + fluxo recebido.
	"""
	var population := int(summary.get("population", 0))
	if population <= 0:
		return 0.0

	var generated: int = int(summary.get("jobs_generated", 0))
	var flow: int = int(summary.get("jobs_flow", 0))
	var effective_jobs: int = max(0, generated + flow)
	var jobs_consumed_rate: float = _get_rule_value(jobs_rules, "jobs_consumed_per_resident", 0.35)
	var needed_jobs: int = max(1, int(round(float(population) * jobs_consumed_rate)))

	return _round_to(clamp(float(effective_jobs) / float(needed_jobs), 0.0, 1.0), 3)

# ---------------------------------------------------------------------------
# Utilitários
# ---------------------------------------------------------------------------
static func _sum_jobs_field(summaries: Dictionary, field: String) -> int:
	var total: int = 0
	for neighborhood_id in summaries.keys():
		var summary: Dictionary = summaries[neighborhood_id]
		total += int(summary.get(field, 0))
	return total

static func _round_to(value: float, decimals: int) -> float:
	var multiplier := pow(10.0, float(decimals))
	return round(value * multiplier) / multiplier

static func _get_rule_value(rules: Dictionary, rule_id: String, fallback: float) -> float:
	var rule: Dictionary = rules.get(rule_id, {})
	if rule.is_empty():
		return fallback
	return float(rule.get("value", fallback))
