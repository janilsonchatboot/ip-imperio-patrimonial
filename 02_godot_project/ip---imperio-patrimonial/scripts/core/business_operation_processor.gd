extends RefCounted

## BusinessOperationProcessor — risco operacional de empreendimentos.
##
## Processa, no fechamento mensal, o risco de operação declarado no catálogo de
## ativos. O GameState aplica o resultado em participantes, lotes, eventos e UI.

const Participant := preload("res://scripts/participants/participant.gd")

const STATUS_STABLE := "stable"
const STATUS_WARNING := "warning"
const STATUS_CRITICAL := "critical"
const STATUS_FAILED := "failed"

const FAILED_VISUAL_STATE := "degradado_abandonado"
const DEFAULT_MONTHLY_RISK_DECAY := 0.04

static func process_participant_operations(
	participant: Dictionary,
	date_text: String,
	month: int,
	year: int
) -> Dictionary:
	var updated := participant.duplicate(true)
	var assets: Array = updated.get("assets", [])
	var lot_updates: Dictionary = {}
	var events: Array[Dictionary] = []
	var updated_assets := 0

	for index in range(assets.size()):
		var asset_data = assets[index]
		if typeof(asset_data) != TYPE_DICTIONARY:
			continue
		var asset: Dictionary = asset_data.duplicate(true)
		if str(asset.get("type", "")) != "building":
			continue

		var previous_status := str(asset.get("operational_status", STATUS_STABLE))
		var previous_visual_state := str(asset.get("visual_state", ""))
		var risk := calculate_operational_risk(asset, updated)
		asset = _apply_operation_metadata(asset, risk, date_text, month, year)
		asset = _apply_professional_maturity_bonus(asset, risk)
		if str(risk.get("status", STATUS_STABLE)) == STATUS_FAILED:
			asset = _apply_operational_failure(asset, risk)

		assets[index] = asset
		updated_assets += 1

		var lot_id := str(asset.get("landplot_id", ""))
		if not lot_id.is_empty():
			lot_updates[lot_id] = _build_lot_update(asset)

		if _should_emit_status_event(previous_status, str(risk.get("status", STATUS_STABLE))):
			events.append(_build_status_event(updated, asset, risk, date_text, month, year))
		elif previous_visual_state != str(asset.get("visual_state", previous_visual_state)):
			events.append(_build_status_event(updated, asset, risk, date_text, month, year))

	updated["assets"] = assets
	updated = Participant.refresh_financials(updated)
	return {
		"participant": updated,
		"updated_assets": updated_assets,
		"lot_updates": lot_updates,
		"events": events
	}

static func calculate_operational_risk(asset: Dictionary, participant: Dictionary) -> Dictionary:
	var base_risk := float(asset.get("failure_risk", asset.get("base_failure_risk", 0.0)))
	var location_risk_factor := float(asset.get("location_risk_factor", 1.0))
	var demand_factor := float(asset.get("demand_revenue_factor", 1.0))
	var maturity := float(asset.get("business_maturity", 100.0))
	var visual_state := str(asset.get("visual_state", "ativo_concluido"))
	var professional := _get_required_professional_status(asset, participant)

	var risk_score := clampf(base_risk * location_risk_factor, 0.0, 1.0)
	var reasons: Array[String] = []

	if demand_factor < 0.85:
		var demand_penalty := clampf((0.85 - demand_factor) * 0.28, 0.0, 0.22)
		risk_score += demand_penalty
		reasons.append("demanda baixa")

	if maturity < 50.0:
		var maturity_penalty := clampf((50.0 - maturity) / 100.0 * 0.22, 0.0, 0.18)
		risk_score += maturity_penalty
		reasons.append("maturidade baixa")

	if bool(professional.get("required", false)):
		if bool(professional.get("covered", false)):
			risk_score -= 0.06
			reasons.append("profissional cobre risco")
		else:
			risk_score += 0.18
			reasons.append("profissional ausente")

	match visual_state:
		"degradado_abandonado":
			risk_score += 0.24
			reasons.append("ativo degradado")
		"interditado":
			risk_score += 0.35
			reasons.append("ativo interditado")
		"em_recuperacao":
			risk_score += 0.08
			reasons.append("em recuperação")

	risk_score = clampf(risk_score - DEFAULT_MONTHLY_RISK_DECAY, 0.0, 1.0)
	var status := _get_status_for_risk(risk_score)
	var reason_label := "operação estável"
	if not reasons.is_empty():
		reason_label = _join_reasons(reasons)
	return {
		"risk_score": _round_to(risk_score, 3),
		"status": status,
		"status_label": get_status_label(status),
		"reason_label": reason_label,
		"professional_required": bool(professional.get("required", false)),
		"professional_covered": bool(professional.get("covered", false)),
		"professional_label": str(professional.get("label", "sem exigência")),
		"missing_professional": str(professional.get("missing", "")),
		"failure_mode": str(asset.get("failure_mode", "operational_failure"))
	}

static func get_status_label(status: String) -> String:
	match status:
		STATUS_FAILED:
			return "Falha operacional"
		STATUS_CRITICAL:
			return "Crítico"
		STATUS_WARNING:
			return "Atenção"
		_:
			return "Estável"

static func _apply_operation_metadata(
	asset: Dictionary,
	risk: Dictionary,
	date_text: String,
	month: int,
	year: int
) -> Dictionary:
	var updated := asset.duplicate(true)
	updated["operational_risk_score"] = float(risk.get("risk_score", 0.0))
	updated["operational_status"] = str(risk.get("status", STATUS_STABLE))
	updated["operational_status_label"] = str(risk.get("status_label", "Estável"))
	updated["operational_reason_label"] = str(risk.get("reason_label", "operação estável"))
	updated["operational_failure_mode"] = str(risk.get("failure_mode", "operational_failure"))
	updated["operational_professional_required"] = bool(risk.get("professional_required", false))
	updated["operational_professional_covered"] = bool(risk.get("professional_covered", false))
	updated["operational_professional_status_label"] = str(risk.get("professional_label", "sem exigência"))
	updated["last_operation_check_date"] = date_text
	updated["last_operation_check_month"] = month
	updated["last_operation_check_year"] = year
	return updated

static func _apply_professional_maturity_bonus(asset: Dictionary, risk: Dictionary) -> Dictionary:
	var updated := asset.duplicate(true)
	if not bool(risk.get("professional_required", false)):
		return updated
	if not bool(risk.get("professional_covered", false)):
		return updated
	if str(risk.get("status", STATUS_STABLE)) == STATUS_FAILED:
		return updated

	var maturity_months := int(updated.get("maturity_months", 0))
	if maturity_months <= 0:
		return updated
	var maturity := float(updated.get("business_maturity", 100.0))
	var bonus := (100.0 / float(maturity_months)) * 0.25
	updated["business_maturity"] = _round_to(clampf(maturity + bonus, 0.0, 100.0), 2)
	return updated

static func _apply_operational_failure(asset: Dictionary, risk: Dictionary) -> Dictionary:
	var updated := asset.duplicate(true)
	var total_cost := float(updated.get("monthly_cost", 0.0)) + float(updated.get("monthly_property_tax", 0.0))
	updated["monthly_revenue"] = 0.0
	updated["monthly_income"] = _round_to(-total_cost, 2)
	updated["visual_state"] = FAILED_VISUAL_STATE
	updated["operational_failure_reason"] = str(risk.get("reason_label", "falha operacional"))
	return updated

static func _build_lot_update(asset: Dictionary) -> Dictionary:
	return {
		"operational_risk_score": float(asset.get("operational_risk_score", 0.0)),
		"operational_status": str(asset.get("operational_status", STATUS_STABLE)),
		"operational_status_label": str(asset.get("operational_status_label", "Estável")),
		"operational_reason_label": str(asset.get("operational_reason_label", "operação estável")),
		"operational_professional_required": bool(asset.get("operational_professional_required", false)),
		"operational_professional_covered": bool(asset.get("operational_professional_covered", false)),
		"operational_professional_status_label": str(asset.get("operational_professional_status_label", "sem exigência")),
		"last_operation_check_date": str(asset.get("last_operation_check_date", "")),
		"visual_state": str(asset.get("visual_state", "")),
		"monthly_revenue": float(asset.get("monthly_revenue", 0.0)),
		"monthly_cost": float(asset.get("monthly_cost", 0.0)),
		"monthly_property_tax": float(asset.get("monthly_property_tax", 0.0)),
		"monthly_income": float(asset.get("monthly_income", 0.0)),
		"business_maturity": float(asset.get("business_maturity", 100.0))
	}

static func _build_status_event(
	participant: Dictionary,
	asset: Dictionary,
	risk: Dictionary,
	date_text: String,
	month: int,
	year: int
) -> Dictionary:
	return {
		"participant_id": str(participant.get("id", "")),
		"participant_name": str(participant.get("name", participant.get("id", ""))),
		"asset_id": str(asset.get("id", "")),
		"building_type": str(asset.get("building_type", "")),
		"landplot_id": str(asset.get("landplot_id", "")),
		"status": str(risk.get("status", STATUS_STABLE)),
		"status_label": str(risk.get("status_label", "Estável")),
		"risk_score": float(risk.get("risk_score", 0.0)),
		"reason_label": str(risk.get("reason_label", "operação estável")),
		"date": date_text,
		"month": month,
		"year": year
	}

static func _should_emit_status_event(previous_status: String, new_status: String) -> bool:
	return previous_status != new_status

static func _get_required_professional_status(asset: Dictionary, participant: Dictionary) -> Dictionary:
	var required_professional := str(asset.get("required_professional", "")).strip_edges()
	var requires_accountant := bool(asset.get("requires_accountant", false))
	var requires_manager := bool(asset.get("requires_manager", false))
	var accepted_categories: Array[String] = []
	var required_label := ""

	if requires_accountant or required_professional.begins_with("contador"):
		accepted_categories.append("contador")
		required_label = "Contador"
	elif requires_manager or required_professional.begins_with("gerente"):
		accepted_categories.append("gerente")
		required_label = "Gerente"

	if accepted_categories.is_empty():
		return {
			"required": false,
			"covered": true,
			"label": "sem exigência",
			"missing": ""
		}

	var covered := _participant_has_professional_category(participant, accepted_categories)
	var professional_label := "atendido: %s" % required_label if covered else "ausente: %s" % required_label
	return {
		"required": true,
		"covered": covered,
		"label": professional_label,
		"missing": "" if covered else required_label
	}

static func _participant_has_professional_category(participant: Dictionary, accepted_categories: Array[String]) -> bool:
	for prof in participant.get("professionals", []):
		if typeof(prof) != TYPE_DICTIONARY:
			continue
		var category := str(prof.get("category", ""))
		if accepted_categories.has(category):
			return true
	return false

static func _get_status_for_risk(risk_score: float) -> String:
	if risk_score >= 0.72:
		return STATUS_FAILED
	if risk_score >= 0.50:
		return STATUS_CRITICAL
	if risk_score >= 0.28:
		return STATUS_WARNING
	return STATUS_STABLE

static func _round_to(value: float, decimals: int) -> float:
	var factor := pow(10.0, decimals)
	return round(value * factor) / factor

static func _join_reasons(reasons: Array[String]) -> String:
	var text := ""
	for reason in reasons:
		if not text.is_empty():
			text += ", "
		text += reason
	return text
