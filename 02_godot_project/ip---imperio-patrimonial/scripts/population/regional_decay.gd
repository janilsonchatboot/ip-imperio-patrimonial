extends RefCounted
## RegionalDecay — Módulo 6 Step E: Degradação e Recuperação Regional
##
## Responsável por:
##   - Calcular o score de degradação para cada bairro
##   - Aplicar efeitos de degradação na demanda, turismo e crescimento
##   - Considerar recuperação por imóveis em estado "em_recuperacao"
##
## Uso: Chamado internamente pelo PopulationSystem durante
## calculate_regional_summaries(). Não possui estado persistente.
##
## Regras:
##   - Imóveis degradados/abandonados reduzem atratividade da região
##   - Ocupação abaixo do threshold acelera a degradação
##   - Imóveis em recuperação reduzem o score de degradação
##   - Quanto maior o decay_score, menor a demanda e o crescimento

# ---------------------------------------------------------------------------
# Cálculo principal: degradação regional
# ---------------------------------------------------------------------------
static func calculate_decay(
	summaries: Dictionary,
	map_lots: Dictionary,
	decay_rules: Dictionary
) -> void:
	"""Calcula o score de degradação para cada bairro e aplica efeitos.

	Modifica os summaries in-place, adicionando campos de degradação.

	Parâmetros:
		summaries: dict {neighborhood_id: summary} — resumo regional em construção
		map_lots: dict {lot_id: lot_state} — todos os lotes do mapa
		decay_rules: dict — regras carregadas de decay_rules.csv
	"""
	if summaries.is_empty():
		return

	for neighborhood_id in summaries.keys():
		var summary: Dictionary = summaries[neighborhood_id]

		# Contar propriedades por estado visual no bairro
		var counts := _count_property_states(summaries, map_lots, neighborhood_id)
		var total_properties: int = counts["total"]
		var degraded: int = counts["degraded"]
		var recovery: int = counts["recovery"]

		# Armazenar contagens no summary
		summary["decayed_properties"] = degraded
		summary["recovery_properties"] = recovery
		summary["total_properties"] = total_properties

		# Calcular score de degradação
		var decay_score: float = _calculate_decay_score(
			counts, summary, decay_rules
		)
		summary["decay_score"] = _round_to(decay_score, 3)

		# Aplicar efeitos da degradação
		_apply_decay_effects(summary, decay_score, decay_rules)

# ---------------------------------------------------------------------------
# Contagem de estados visuais
# ---------------------------------------------------------------------------
static func _count_property_states(
	summaries: Dictionary,
	map_lots: Dictionary,
	neighborhood_id: String
) -> Dictionary:
	"""Conta propriedades construídas no bairro por estado visual.

	Retorna: {total, degraded, recovery}
	- total: número de lotes com construção (não vazios, não bloqueados)
	- degraded: lotes em estado degradado_abandonado ou interditado
	- recovery: lotes em estado em_recuperacao
	"""
	var result := {
		"total": 0,
		"degraded": 0,
		"recovery": 0
	}

	for lot in map_lots.values():
		if typeof(lot) != TYPE_DICTIONARY:
			continue

		if str(lot.get("neighborhood_id", "")) != neighborhood_id:
			continue

		var building_type := str(lot.get("building_type", ""))
		if building_type.is_empty():
			continue  # lote vazio, sem construção

		var visual_state := str(lot.get("visual_state", ""))
		result["total"] = int(result["total"]) + 1

		match visual_state:
			"degradado_abandonado", "interditado":
				result["degraded"] = int(result["degraded"]) + 1
			"em_recuperacao":
				result["recovery"] = int(result["recovery"]) + 1

	return result

# ---------------------------------------------------------------------------
# Cálculo do score de degradação
# ---------------------------------------------------------------------------
static func _calculate_decay_score(
	counts: Dictionary,
	summary: Dictionary,
	decay_rules: Dictionary
) -> float:
	"""Calcula o score de degradação (0.0 a 1.0) para um bairro.

	Fórmula:
		decay_ratio = degraded_properties / max(1, total_properties)
		occupancy_penalty = max(0, threshold - occupancy_rate) se occupancy < threshold
		decay_score = (decay_ratio * degraded_weight) + (occupancy_penalty * occupancy_weight)
		decay_score -= (recovery_ratio * recovery_bonus)  # bônus de recuperação
		clamp(0.0, 1.0)
	"""
	var total_properties: int = int(counts["total"])
	if total_properties <= 0:
		return 0.0

	var degraded: int = int(counts["degraded"])
	var recovery: int = int(counts["recovery"])
	var occupancy_rate: float = float(summary.get("occupancy_rate", 0.5))

	var degraded_weight: float = _get_rule_value(decay_rules, "decay_degraded_weight", 0.55)
	var occupancy_weight: float = _get_rule_value(decay_rules, "decay_low_occupancy_weight", 0.45)
	var recovery_bonus: float = _get_rule_value(decay_rules, "decay_recovery_bonus", 0.25)
	var low_occupancy_threshold: float = 0.25

	# Proporção de propriedades degradadas
	var decay_ratio: float = float(degraded) / float(max(1, total_properties))

	# Penalidade por baixa ocupação (se ocupação < threshold)
	var occupancy_penalty: float = 0.0
	if occupancy_rate < low_occupancy_threshold:
		occupancy_penalty = low_occupancy_threshold - occupancy_rate

	# Bônus de recuperação (reduz o decay)
	var recovery_ratio: float = float(recovery) / float(max(1, total_properties))
	var recovery_reduction: float = recovery_ratio * recovery_bonus

	# Score final
	var decay_score: float = (decay_ratio * degraded_weight) + (occupancy_penalty * occupancy_weight)
	decay_score -= recovery_reduction

	return clamp(decay_score, 0.0, 1.0)

# ---------------------------------------------------------------------------
# Aplicação dos efeitos da degradação
# ---------------------------------------------------------------------------
static func _apply_decay_effects(
	summary: Dictionary,
	decay_score: float,
	decay_rules: Dictionary
) -> void:
	"""Aplica os efeitos do score de degradação nos índices do bairro.

	Efeitos:
		- market_demand reduzido proporcionalmente ao decay_score
		- tourism_factor reduzido proporcionalmente ao decay_score
		- commercial_demand_index reduzido pelo decay
		- service_demand_index reduzido pelo decay
		- urban_growth_score reduzido pelo decay
	"""
	if decay_score <= 0.0:
		return

	var demand_reduction: float = _get_rule_value(decay_rules, "decay_demand_reduction_factor", 0.4)
	var tourism_reduction: float = _get_rule_value(decay_rules, "decay_tourism_reduction_factor", 0.3)
	var growth_reduction_weight: float = _get_rule_value(decay_rules, "decay_growth_reduction_weight", 0.3)

	# Reduzir market_demand (armazenado no summary, usado como base)
	var current_demand: float = float(summary.get("market_demand", 1.0))
	var decay_demand_mult: float = 1.0 - (decay_score * demand_reduction)
	summary["market_demand"] = _round_to(clamp(current_demand * decay_demand_mult, 0.1, current_demand), 3)

	# Reduzir tourism_factor
	var current_tourism: float = float(summary.get("tourism_factor", 1.0))
	var decay_tourism_mult: float = 1.0 - (decay_score * tourism_reduction)
	summary["tourism_factor"] = _round_to(clamp(current_tourism * decay_tourism_mult, 0.1, current_tourism), 3)

	# Reduzir índices de demanda (já calculados em _finalize_summaries)
	var demand_indices_mult: float = 1.0 - (decay_score * demand_reduction * 0.5)
	var current_commercial: float = float(summary.get("commercial_demand_index", 0.0))
	summary["commercial_demand_index"] = _round_to(current_commercial * clamp(demand_indices_mult, 0.5, 1.0), 3)

	var current_service: float = float(summary.get("service_demand_index", 0.0))
	summary["service_demand_index"] = _round_to(current_service * clamp(demand_indices_mult, 0.5, 1.0), 3)

	# Reduzir growth score
	var current_growth: float = float(summary.get("urban_growth_score", 0.0))
	var growth_reduction: float = decay_score * growth_reduction_weight
	summary["urban_growth_score"] = _round_to(max(0.0, current_growth - growth_reduction), 3)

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
