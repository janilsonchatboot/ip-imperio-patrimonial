extends RefCounted

# LocationVocationFitProcessor — Modulo 7: Vocacao Regional e Localizacao
#
# Calcula a adequacao entre lote/regiao e empreendimento. Nao acessa estado
# global; recebe lote/ativo, catalogo do empreendimento e retrato regional.

const BAND_GOOD := "adequado"
const BAND_NEUTRAL := "neutro"
const BAND_BAD := "ruim"

const CLASS_RANK := {
	"S": 5,
	"A": 4,
	"B": 3,
	"C": 2,
	"D": 1
}

static func calculate_fit(
	subject: Dictionary,
	building_data: Dictionary,
	regional_population: Dictionary = {}
) -> Dictionary:
	if subject.is_empty() or building_data.is_empty():
		return _build_result(1.0, BAND_NEUTRAL, "sem_dados", "", "", 0.0, 0.0, 0.0)

	var neighborhood_id := str(subject.get("neighborhood_id", ""))
	var summary: Dictionary = regional_population.get(neighborhood_id, {})
	var location_class := str(subject.get("location_class", building_data.get("location_class", "C")))
	var base_vocation := _get_base_vocation(subject, summary)
	var dynamic_vocation := _get_dynamic_vocation(subject, summary)
	var category := str(building_data.get("category", ""))
	var ideal_vocation := str(building_data.get("ideal_vocation", ""))

	var class_score := _calculate_class_score(location_class, building_data)
	var vocation_score := _calculate_vocation_score(category, ideal_vocation, base_vocation, dynamic_vocation)
	var demand_score := _calculate_demand_score(category, ideal_vocation, subject, summary)
	var score := clampf(1.0 + class_score + vocation_score + demand_score, 0.72, 1.22)
	var band := _get_band(score)
	var reason := _build_reason(class_score, vocation_score, demand_score, dynamic_vocation, base_vocation)
	return _build_result(score, band, reason, base_vocation, dynamic_vocation, class_score, vocation_score, demand_score)

static func calculate_revenue_factor(fit: Dictionary) -> float:
	return _round_to(clampf(1.0 + ((float(fit.get("score", 1.0)) - 1.0) * 0.65), 0.88, 1.12), 3)

static func calculate_valuation_factor(fit: Dictionary) -> float:
	return _round_to(clampf(1.0 + ((float(fit.get("score", 1.0)) - 1.0) * 0.35), 0.94, 1.08), 3)

static func calculate_risk_factor(fit: Dictionary) -> float:
	return _round_to(clampf(1.0 - ((float(fit.get("score", 1.0)) - 1.0) * 0.50), 0.90, 1.12), 3)

static func get_fit_label(fit: Dictionary) -> String:
	match str(fit.get("band", BAND_NEUTRAL)):
		BAND_GOOD:
			return "Adequado"
		BAND_BAD:
			return "Ruim"
	return "Neutro"

static func get_reason_label(fit: Dictionary) -> String:
	var reason := str(fit.get("reason", ""))
	if reason.is_empty() or reason == "sem_dados":
		return "Dados insuficientes"

	var labels: Array[String] = []
	var dynamic_vocation_text := ""
	for raw_token in reason.split("+", false):
		var token := str(raw_token).strip_edges()
		if token.begins_with("dinamica_"):
			dynamic_vocation_text = _humanize_vocation(token.substr("dinamica_".length()))
			continue
		match token:
			"classe_favoravel":
				labels.append("classe adequada")
			"classe_fraca":
				labels.append("classe abaixo do ideal")
			"vocacao_favoravel":
				labels.append("vocação favorável")
			"vocacao_desalinhada":
				labels.append("vocação desalinhada")
			"demanda_favoravel":
				labels.append("demanda regional forte")
			"demanda_fraca":
				labels.append("demanda regional fraca")

	if labels.is_empty():
		labels.append("sem vantagem clara")
	if not dynamic_vocation_text.is_empty():
		labels.append("vocação dinâmica: %s" % dynamic_vocation_text)
	return "; ".join(labels)

static func get_npc_score_bonus(fit: Dictionary) -> float:
	return _round_to((float(fit.get("score", 1.0)) - 1.0) * 1.35, 3)

static func _build_result(
	score: float,
	band: String,
	reason: String,
	base_vocation: String,
	dynamic_vocation: String,
	class_score: float,
	vocation_score: float,
	demand_score: float
) -> Dictionary:
	var result := {
		"score": _round_to(score, 3),
		"band": band,
		"label": get_fit_label({"band": band}),
		"reason": reason,
		"base_vocation": base_vocation,
		"dynamic_vocation": dynamic_vocation,
		"class_score": _round_to(class_score, 3),
		"vocation_score": _round_to(vocation_score, 3),
		"demand_score": _round_to(demand_score, 3)
	}
	result["revenue_factor"] = calculate_revenue_factor(result)
	result["valuation_factor"] = calculate_valuation_factor(result)
	result["risk_factor"] = calculate_risk_factor(result)
	result["npc_score_bonus"] = get_npc_score_bonus(result)
	result["reason_label"] = get_reason_label(result)
	return result

static func _get_base_vocation(subject: Dictionary, summary: Dictionary) -> String:
	return str(summary.get("base_regional_vocation", subject.get("regional_vocation", ""))).to_lower()

static func _get_dynamic_vocation(subject: Dictionary, summary: Dictionary) -> String:
	return str(summary.get("dynamic_regional_vocation", summary.get("regional_vocation", subject.get("regional_vocation", "")))).to_lower()

static func _calculate_class_score(location_class: String, building_data: Dictionary) -> float:
	var recommended := str(building_data.get("recommended_class", building_data.get("class_hint", "")))
	if recommended.is_empty():
		return 0.0

	var accepted := _parse_class_list(recommended)
	if accepted.is_empty():
		return 0.0

	var rank := int(CLASS_RANK.get(location_class, 2))
	var min_rank := 99
	var max_rank := -1
	for class_text in accepted:
		var class_rank := int(CLASS_RANK.get(str(class_text), rank))
		min_rank = mini(min_rank, class_rank)
		max_rank = maxi(max_rank, class_rank)

	if accepted.has(location_class):
		return 0.06
	if rank > max_rank:
		return 0.03
	if rank < min_rank:
		return maxf(-0.16, -0.06 * float(min_rank - rank))
	return 0.0

static func _parse_class_list(value: String) -> Array[String]:
	var classes: Array[String] = []
	for token in value.replace("/", "_").split("_", false):
		var class_text := str(token).strip_edges().to_upper()
		if CLASS_RANK.has(class_text):
			classes.append(class_text)
	return classes

static func _calculate_vocation_score(category: String, ideal_vocation: String, base_vocation: String, dynamic_vocation: String) -> float:
	var score := 0.0
	if _vocation_matches(category, ideal_vocation, dynamic_vocation):
		score += 0.10
	elif _vocation_matches(category, ideal_vocation, base_vocation):
		score += 0.05
	else:
		score -= 0.06

	if dynamic_vocation.contains("degradada"):
		score -= 0.08
	if _is_expansion_vocation_for_category(dynamic_vocation, category, ideal_vocation):
		score += 0.06
	return clampf(score, -0.14, 0.16)

static func _vocation_matches(category: String, ideal_vocation: String, vocation: String) -> bool:
	var normalized_vocation := vocation.to_lower()
	var normalized_ideal := ideal_vocation.to_lower()
	if normalized_vocation.is_empty():
		return false

	for token in normalized_ideal.split("_", false):
		var clean_token := str(token).strip_edges()
		if clean_token.length() >= 4 and normalized_vocation.contains(clean_token):
			return true

	match category:
		"residential":
			return normalized_vocation.contains("residencial") or normalized_vocation.contains("moradia")
		"commercial":
			return normalized_vocation.contains("comercial") or normalized_vocation.contains("comercio") or normalized_vocation.contains("servicos") or normalized_vocation.contains("misto")
		"tourism":
			return normalized_vocation.contains("turismo") or normalized_vocation.contains("hotelaria") or normalized_vocation.contains("praia") or normalized_vocation.contains("dunas") or normalized_vocation.contains("costeiro")
	return normalized_vocation.contains(category)

static func _is_expansion_vocation_for_category(vocation: String, category: String, ideal_vocation: String) -> bool:
	if vocation.contains("turismo") and (category == "tourism" or ideal_vocation.to_lower().contains("turismo")):
		return true
	if vocation.contains("logistica") and ideal_vocation.to_lower().contains("logistica"):
		return true
	if vocation.contains("comercial") and category == "commercial":
		return true
	if vocation.contains("servicos") and ideal_vocation.to_lower().contains("servicos"):
		return true
	if vocation.contains("residencial") and category == "residential":
		return true
	return false

static func _calculate_demand_score(category: String, ideal_vocation: String, subject: Dictionary, summary: Dictionary) -> float:
	var demand := float(subject.get("market_demand", summary.get("market_demand", 1.0)))
	match category:
		"residential":
			var occupancy := float(summary.get("occupancy_rate", 0.0))
			demand += clampf(occupancy, 0.0, 1.0) * 0.25
		"tourism":
			demand = float(summary.get("tourism_demand_index", demand * float(subject.get("tourism_factor", 1.0))))
		"commercial":
			demand = _get_commercial_sector_demand(ideal_vocation, summary, demand)
	if ideal_vocation.to_lower().contains("logistica"):
		demand = float(summary.get("logistics_demand_index", demand * float(subject.get("logistics_access_factor", 1.0))))
	return clampf((demand - 1.0) * 0.05, -0.06, 0.10)

static func _get_commercial_sector_demand(ideal_vocation: String, summary: Dictionary, fallback: float) -> float:
	var ideal := ideal_vocation.to_lower()
	var sector_demand: Dictionary = summary.get("service_sector_demand", {})
	if ideal.contains("servicos") or ideal.contains("profissionais"):
		return float(sector_demand.get("professional_services", summary.get("service_demand_index", fallback)))
	if ideal.contains("logistica"):
		return float(sector_demand.get("logistics", summary.get("logistics_demand_index", fallback)))
	if ideal.contains("turismo"):
		return float(sector_demand.get("tourism", summary.get("tourism_demand_index", fallback)))
	return float(sector_demand.get("local_commerce", summary.get("commercial_demand_index", fallback)))

static func _get_band(score: float) -> String:
	if score >= 1.08:
		return BAND_GOOD
	if score <= 0.94:
		return BAND_BAD
	return BAND_NEUTRAL

static func _build_reason(class_score: float, vocation_score: float, demand_score: float, dynamic_vocation: String, base_vocation: String) -> String:
	var parts: Array[String] = []
	if class_score > 0.0:
		parts.append("classe_favoravel")
	elif class_score < 0.0:
		parts.append("classe_fraca")
	if vocation_score > 0.0:
		parts.append("vocacao_favoravel")
	elif vocation_score < 0.0:
		parts.append("vocacao_desalinhada")
	if demand_score > 0.0:
		parts.append("demanda_favoravel")
	elif demand_score < 0.0:
		parts.append("demanda_fraca")
	if parts.is_empty():
		parts.append("neutro")
	if not dynamic_vocation.is_empty() and dynamic_vocation != base_vocation:
		parts.append("dinamica_%s" % dynamic_vocation)
	return "+".join(parts)

static func _humanize_vocation(vocation: String) -> String:
	return vocation.replace("_", " ").strip_edges()

static func _round_to(value: float, decimals: int) -> float:
	var multiplier := pow(10.0, float(decimals))
	return round(value * multiplier) / multiplier
